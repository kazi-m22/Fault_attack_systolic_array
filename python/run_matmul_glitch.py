"""Figure 2: 64x64 output-stationary matrix multiply under three glitch modes.

Prints one line per output element (no figure):

  CELL mode=<mode> row=<r> col=<c> golden=<int> fpga=<int> match=<0|1>

Then one SUMMARY line with the fraction of processing-element results that differ.
Paper reference points, OS array, width=-30, offset=-30:
  ext_single       about 3.1% corrupted
  ext_continuous   about 54.7% corrupted
  continuous       about 99.3% corrupted
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np

import paper_config as cfg

sys.path.insert(0, str(cfg.REPO_ROOT))
sys.path.insert(0, str(cfg.EXP_ROOT))


def parse_args(argv=None):
    p = argparse.ArgumentParser(description="Print golden vs FPGA matmul cells under clock glitch")
    p.add_argument("--dataflow", choices=("os", "is", "ws", "parallel"), default="os")
    p.add_argument(
        "--modes",
        default="ext_single,ext_continuous,continuous",
        help="Comma-separated ChipWhisperer trigger sources",
    )
    p.add_argument("--width", type=float, default=None)
    p.add_argument("--offset", type=float, default=None)
    p.add_argument("--ext-offset", type=int, default=1)
    p.add_argument("--repeat", type=int, default=1000)
    p.add_argument("--seed", type=int, default=1)
    p.add_argument("--bitfile", default="")
    p.add_argument("--dry-run", action="store_true")
    return p.parse_args(argv)


def init_scope(bitfile: str, width: float, offset: float, ext_offset: int, repeat: int, trigger: str):
    import chipwhisperer as cw
    import sys_array_interface_2 as sai

    scope = cw.scope()
    scope.gain.db = 25
    scope.adc.samples = 129
    scope.adc.offset = 0
    scope.adc.basic_mode = "rising_edge"
    scope.clock.clkgen_freq = 100e6
    scope.clock.adc_src = "clkgen_x4"
    scope.trigger.triggers = "tio4"
    scope.io.tio1 = "serial_rx"
    scope.io.tio2 = "serial_tx"
    scope.io.hs2 = "clkgen"
    target = cw.target(scope, cw.targets.CW305, fpga_id="100t", force=True, bsfile=bitfile)
    target.vccint_set(1.0)
    target.pll.pll_enable_set(True)
    target.pll.pll_outenable_set(False, 0)
    target.pll.pll_outenable_set(True, 1)
    target.pll.pll_outenable_set(False, 2)
    target.pll.pll_outfreq_set(100e6, 1)
    scope.glitch.clk_src = "clkgen"
    scope.glitch.output = "clock_xor"
    scope.glitch.trigger_src = trigger
    scope.glitch.repeat = int(repeat)
    scope.glitch.width = float(width)
    scope.glitch.offset = float(offset)
    scope.glitch.ext_offset = int(ext_offset)
    scope.io.glitch_lp = False
    return scope, target, sai


def run_once(scope, target, sai, a: np.ndarray, b: np.ndarray, trigger: str, repeat: int):
    scope.glitch.trigger_src = trigger
    scope.glitch.repeat = 1 if trigger == "ext_single" else int(repeat)
    scope.io.hs2 = "glitch"
    sai.load_matrices_A_B(target, a, b, timeout_s=120.0)
    sai.run_systolic_ip(target, timeout_s=120.0)
    return np.asarray(
        sai.read_matrix_c(target, rows=64, cols=64, signed=True, timeout_s=60.0, fix_layout=True),
        dtype=np.int32,
    )


def main(argv=None) -> int:
    args = parse_args(argv)
    preset = cfg.GLITCH[args.dataflow]
    width = preset["width"] if args.width is None else args.width
    offset = preset["offset"] if args.offset is None else args.offset
    bit = Path(args.bitfile) if args.bitfile else cfg.bitfile(cfg.BITFILES[args.dataflow])
    modes = [m.strip() for m in args.modes.split(",") if m.strip()]
    print(
        f"CONFIG dataflow={args.dataflow} bitfile={bit} width={width} offset={offset} "
        f"ext_offset={args.ext_offset} repeat={args.repeat} seed={args.seed} modes={','.join(modes)}",
        flush=True,
    )
    if args.dry_run:
        print(f"CONFIG bitfile_exists={bit.is_file()}", flush=True)
        return 0
    if not bit.is_file():
        raise SystemExit(f"missing bitfile: {bit}")

    rng = np.random.default_rng(args.seed)
    a = rng.integers(-8, 8, size=(64, 64), dtype=np.int8)
    b = rng.integers(-8, 8, size=(64, 64), dtype=np.int8)
    golden = np.matmul(a.astype(np.int32), b.astype(np.int32))

    scope = target = None
    try:
        scope, target, sai = init_scope(str(bit), width, offset, args.ext_offset, args.repeat, modes[0])
        for mode in modes:
            fpga = run_once(scope, target, sai, a, b, mode, args.repeat)
            mismatch = 0
            total = 64 * 64
            for r in range(64):
                for c in range(64):
                    match = int(int(fpga[r, c]) == int(golden[r, c]))
                    mismatch += 1 - match
                    print(
                        f"CELL mode={mode} row={r} col={c} golden={int(golden[r, c])} "
                        f"fpga={int(fpga[r, c])} match={match}",
                        flush=True,
                    )
            print(
                f"SUMMARY mode={mode} cells={total} mismatched={mismatch} "
                f"corrupted_fraction={mismatch / total:.4f}",
                flush=True,
            )
        return 0
    finally:
        for obj in (target, scope):
            if obj is not None:
                try:
                    obj.dis()
                except Exception:
                    pass


if __name__ == "__main__":
    raise SystemExit(main())
