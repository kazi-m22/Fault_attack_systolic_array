"""Figure 4: detect the start of the first convolution from the CW305 power trace.

Prints one line per capture (no figure):

  TRACE kind=<exec|idle> index=<i> ground_truth_sample=<n> detected_sample=<n|none> abs_error=<n|none> success=<0|1>

The detector is the paper's sliding-window RMS: idle baseline = median of the
first Npre samples, threshold = mean + c*std, hold = H.
Defaults match Section VII-C: Npre=400, W=16, c=6, H=8.
"""
from __future__ import annotations

import argparse
import importlib.util
from pathlib import Path

import paper_config as cfg

ONSET_SCRIPT = (
    cfg.E1 / "surrogate_cifar10_alexnet" / "run_conv1_power_onset_detection.py"
)


def parse_args(argv=None):
    p = argparse.ArgumentParser(description="Print power-onset detections for the first convolution")
    p.add_argument("--n-exec", type=int, default=40)
    p.add_argument("--n-idle", type=int, default=40)
    p.add_argument("--samples", type=int, default=2000)
    p.add_argument("--presamples", type=int, default=400)
    p.add_argument("--gain", type=float, default=25.0)
    p.add_argument("--window", type=int, default=16)
    p.add_argument("--hold", type=int, default=8)
    p.add_argument("--k-sigma", type=float, default=6.0)
    p.add_argument("--tol", type=int, default=40)
    p.add_argument("--bitfile", default="")
    p.add_argument("--dry-run", action="store_true")
    return p.parse_args(argv)


def load_onset():
    spec = importlib.util.spec_from_file_location("conv1_onset", ONSET_SCRIPT)
    if spec is None or spec.loader is None:
        raise SystemExit(f"cannot import {ONSET_SCRIPT}")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def main(argv=None) -> int:
    args = parse_args(argv)
    bit = Path(args.bitfile) if args.bitfile else cfg.bitfile("100mhz_os.bit")
    print(
        f"CONFIG bitfile={bit} n_exec={args.n_exec} n_idle={args.n_idle} "
        f"presamples={args.presamples} window={args.window} hold={args.hold} "
        f"k_sigma={args.k_sigma} tol={args.tol}",
        flush=True,
    )
    print(f"CONFIG bitfile_exists={bit.is_file()}", flush=True)
    if args.dry_run:
        return 0 if bit.is_file() else 2

    mod = load_onset()
    ns = mod.parse_args([
        "--n-exec", str(args.n_exec),
        "--n-idle", str(args.n_idle),
        "--samples", str(args.samples),
        "--presamples", str(args.presamples),
        "--gain", str(args.gain),
        "--window", str(args.window),
        "--hold", str(args.hold),
        "--k-sigma", str(args.k_sigma),
        "--tol", str(args.tol),
        "--bitfile", str(bit),
    ])
    bundle = mod.collect_traces(ns)
    stats = mod.analyze(bundle)
    gt = int(stats["gt_sample"])
    n_ok = 0
    for i, detected in enumerate(stats["detected"]):
        if detected is None:
            print(
                f"TRACE kind=exec index={i} ground_truth_sample={gt} "
                f"detected_sample=none abs_error=none success=0",
                flush=True,
            )
            continue
        err = int(detected) - gt
        ok = int(abs(err) <= args.tol)
        n_ok += ok
        print(
            f"TRACE kind=exec index={i} ground_truth_sample={gt} "
            f"detected_sample={int(detected)} abs_error={err} success={ok}",
            flush=True,
        )
    for i, detected in enumerate(stats.get("idle_detected") or []):
        if detected is None:
            print(
                f"TRACE kind=idle index={i} ground_truth_sample={gt} "
                f"detected_sample=none abs_error=none success=1",
                flush=True,
            )
            continue
        err = int(detected) - gt
        # An idle capture should not look like inference onset.
        false = int(abs(err) <= args.tol)
        print(
            f"TRACE kind=idle index={i} ground_truth_sample={gt} "
            f"detected_sample={int(detected)} abs_error={err} success={1 - false}",
            flush=True,
        )
    n_exec = int(stats["n_exec"])
    print(
        f"SUMMARY n_exec={n_exec} n_success={n_ok} success_rate={stats['success_rate']:.4f} "
        f"threshold={stats['thresh']:.6f} idle_mean={stats['idle_energy_mean']:.6f} "
        f"idle_std={stats['idle_energy_std']:.6f}",
        flush=True,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
