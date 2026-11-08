"""Tables IV and V: FTC codes under targeted glitches and a broad clock disruption.

The FTC sensor is in hardware/vivado/ftc_protected. Its live debug word
(cw305_top.v, DEBUG_SHOW_FTC=1) is:

  [3:0] LVT, [7:4] HVT, [11:8] DIFF, [12] fault flag, [13] sample valid

This script programs an FTC bitstream, applies the glitch, reads that word,
and prints:

  FTC trial=<i> condition=<name> width=<w> offset=<o> lvt=<n> hvt=<n> diff=<n> fault_flag=<0|1> in_accepted_range=<0|1> raw=<hex>

Table IV accepted ranges used for in_accepted_range (LVT comparison disabled):
  HVT in [4, 8], DIFF in [7, 11]
A fault is raised when the code leaves that range. Table V: targeted trials
stay inside the range (no fault); the broad continuous disruption does not.
"""
from __future__ import annotations

import argparse
import time
from pathlib import Path

# Paper Table IV.
HVT_LO, HVT_HI = 4, 8
DIFF_LO, DIFF_HI = 7, 11

# Section VII-G targeted (width, offset) pairs. ext_offset = 1.
TARGETED = ((-30, -30), (-17, -9), (-8, -24))


def parse_args(argv=None):
    p = argparse.ArgumentParser(description="Print FTC LVT/HVT/DIFF codes under clock glitch")
    p.add_argument("--bitfile", required=True, help="Bitstream built from the FTC Vivado project")
    p.add_argument("--condition", choices=("targeted", "broad", "both"), default="both")
    p.add_argument("--trials", type=int, default=30)
    p.add_argument("--debug-reg", type=lambda s: int(s, 0), default=0x09,
                   help="CW305 register that returns the 16-bit FTC debug word")
    p.add_argument("--ext-offset", type=int, default=1)
    p.add_argument("--repeat", type=int, default=1000)
    p.add_argument("--dry-run", action="store_true")
    return p.parse_args(argv)


def in_range(hvt: int, diff: int) -> int:
    return int(HVT_LO <= hvt <= HVT_HI and DIFF_LO <= diff <= DIFF_HI)


def decode(raw: bytes) -> tuple[int, int, int, int, int]:
    word = int.from_bytes(raw[:2], "little")
    lvt = word & 0xF
    hvt = (word >> 4) & 0xF
    diff = (word >> 8) & 0xF
    fault = (word >> 12) & 0x1
    valid = (word >> 13) & 0x1
    return lvt, hvt, diff, fault, valid


def program(bitfile: str, width: float, offset: float, ext_offset: int, repeat: int, trigger: str):
    import chipwhisperer as cw

    scope = cw.scope()
    scope.gain.db = 25
    scope.adc.samples = 129
    scope.clock.clkgen_freq = 100e6
    scope.clock.adc_src = "clkgen_x4"
    scope.trigger.triggers = "tio4"
    scope.io.hs2 = "glitch"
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
    scope.arm()
    target.fpga_write(0x05, [1])  # REG_CRYPT_GO
    time.sleep(0.05)
    try:
        scope.capture()
    except Exception:
        pass
    return scope, target


def read_code(target, reg: int) -> bytes:
    raw = bytes(list(target.fpga_read(reg, 2)))
    return raw


def run_condition(bitfile, condition, width, offset, trigger, trials, reg, ext_offset, repeat) -> tuple[int, int]:
    inside = 0
    flagged = 0
    scope = target = None
    try:
        for trial in range(trials):
            scope, target = program(bitfile, width, offset, ext_offset, repeat, trigger)
            raw = read_code(target, reg)
            lvt, hvt, diff, fault, valid = decode(raw)
            ok = in_range(hvt, diff)
            inside += ok
            flagged += fault
            print(
                f"FTC trial={trial} condition={condition} width={width} offset={offset} "
                f"trigger={trigger} lvt={lvt} hvt={hvt} diff={diff} fault_flag={fault} "
                f"sample_valid={valid} in_accepted_range={ok} raw=0x{raw.hex()}",
                flush=True,
            )
            try:
                target.dis()
                scope.dis()
            except Exception:
                pass
            scope = target = None
    finally:
        for obj in (target, scope):
            if obj is not None:
                try:
                    obj.dis()
                except Exception:
                    pass
    print(
        f"SUMMARY condition={condition} width={width} offset={offset} trials={trials} "
        f"inside_accepted_range={inside} sensor_fault_flag={flagged}",
        flush=True,
    )
    return inside, flagged


def main(argv=None) -> int:
    args = parse_args(argv)
    bit = Path(args.bitfile)
    print(
        "CONFIG table_iv lvt_range=0-15 lvt_check=disabled "
        f"hvt_accepted={HVT_LO}-{HVT_HI} diff_accepted={DIFF_LO}-{DIFF_HI}",
        flush=True,
    )
    print(f"CONFIG bitfile={bit} condition={args.condition} trials={args.trials} debug_reg={args.debug_reg:#x}", flush=True)
    if args.dry_run:
        print(f"CONFIG bitfile_exists={bit.is_file()}", flush=True)
        return 0
    if not bit.is_file():
        raise SystemExit(f"missing bitfile: {bit}")

    jobs = []
    if args.condition in ("targeted", "both"):
        per = max(1, args.trials // len(TARGETED))
        for width, offset in TARGETED:
            jobs.append(("targeted", width, offset, "ext_continuous", per))
    if args.condition in ("broad", "both"):
        jobs.append(("broad", -30, -30, "continuous", args.trials))
    for condition, width, offset, trigger, trials in jobs:
        run_condition(str(bit), condition, width, offset, trigger, trials, args.debug_reg, args.ext_offset, args.repeat)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
