"""Print ground truth and predicted class for one paper configuration.

Does not write figures. Each inference is one line:

  PRED index=<i> ground_truth=<id> ground_truth_name=<name> predicted=<id> predicted_name=<name> pattern=<mask>

After each mask, a SUMMARY line gives the correct-count and, when a destination
is known, the targeted success rate TSR = P(predicted name = destination | source).

Examples (from artifacts/python, ChipWhisperer environment):

  python run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role surrogate --mode sweep --classes airplane --samples-per-class 10
  python run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role victim --paper-pair "ship,airplane" --samples-per-class 100
  python run_predictions.py --list-pairs
"""
from __future__ import annotations

import argparse
import importlib.util
import inspect
import sys
from collections import Counter
from pathlib import Path

import paper_config as cfg


def parse_args(argv=None):
    p = argparse.ArgumentParser(description="Print per-image ground truth and predicted class")
    p.add_argument("--dataset", choices=("cifar10", "gtsrb"), default="cifar10")
    p.add_argument("--model", choices=("alexnet", "resnet18", "vgg16"), default="alexnet")
    p.add_argument("--dataflow", choices=("os", "is", "ws", "parallel"), default="os")
    p.add_argument("--role", choices=("surrogate", "victim", "shuffled"), default="surrogate")
    p.add_argument(
        "--mode",
        choices=("clean", "mask", "sweep", "random"),
        default="mask",
        help="clean: no glitch. mask: one --pattern or --paper-pair. "
             "sweep: one tile at a time (or a 4-tile window). "
             "random: glitch every tile (Table I, severe glitch).",
    )
    p.add_argument("--sweep", choices=("single", "four"), default="single",
                   help="single: one-hot tile masks (Fig. 5, most of Table II). "
                        "four: four consecutive tiles (CIFAR-10 ResNet-18 in Table II).")
    p.add_argument("--pattern", default="", help="Explicit 0/1 glitch mask. Length must match the tile count.")
    p.add_argument("--paper-pair", default="", help='Table II pair, e.g. "ship,airplane" or "keep left,keep right"')
    p.add_argument("--classes", default="", help="Comma-separated source classes (name or model index). Default: all.")
    p.add_argument("--samples-per-class", "-n", type=int, default=0,
                   help="Images per source class. 0 uses every image in the NPZ.")
    p.add_argument("--tiles", default="", help="Comma-separated tile indexes to sweep. Default: all tiles.")
    p.add_argument("--trigger-mode", default="ext_continuous",
                   choices=("ext_continuous", "ext_single", "continuous"))
    p.add_argument("--width", type=float, default=None)
    p.add_argument("--offset", type=float, default=None)
    p.add_argument("--ext-offset", type=int, default=None)
    p.add_argument("--repeat", type=int, default=None)
    p.add_argument("--weights", default="")
    p.add_argument("--data", default="")
    p.add_argument("--bitfile", default="")
    p.add_argument("--list-pairs", action="store_true", help="Print Table II pairs and exit.")
    p.add_argument("--dry-run", action="store_true", help="Print the resolved configuration and exit.")
    return p.parse_args(argv)


def load_shuffled_names():
    text = cfg.SHUFFLED_LABEL_MAP.read_text(encoding="utf-8")
    import re
    orig_to_new = {}
    for m in re.finditer(r"Original:\s*(\d+)\s*\(([^)]+)\)\s*->\s*New Label:\s*(\d+)", text):
        orig_to_new[int(m.group(1))] = int(m.group(3))
    new_to_orig = {n: o for o, n in orig_to_new.items()}
    names = {n: cfg.CIFAR10_NAMES[new_to_orig[n]] for n in range(10)}
    return names


def class_names(dataset: str, role: str) -> dict[int, str]:
    if role == "shuffled":
        if dataset != "cifar10":
            raise SystemExit("--role shuffled is the CIFAR-10 label permutation in Table III")
        return load_shuffled_names()
    if dataset == "cifar10":
        return dict(cfg.CIFAR10_NAMES)
    return dict(cfg.GTSRB_NAMES)


def canonical_name(dataset: str, raw: str, names: dict[int, str]) -> str:
    key = cfg._norm_name(raw)
    if dataset == "gtsrb" and key in cfg.GTSRB_ALIASES:
        return cfg.GTSRB_ALIASES[key]
    for name in names.values():
        if cfg._norm_name(name) == key:
            return name
    raise SystemExit(f"Unknown class {raw!r} for {dataset}")


def index_of(names: dict[int, str], class_name: str) -> int:
    for idx, name in names.items():
        if name == class_name:
            return idx
    raise SystemExit(f"Class {class_name} is not in the label table")


def parse_class_list(raw: str, dataset: str, names: dict[int, str]) -> list[int] | None:
    if not raw.strip():
        return None
    out = []
    for part in raw.split(","):
        part = part.strip()
        if not part:
            continue
        if part.isdigit():
            out.append(int(part))
        else:
            out.append(index_of(names, canonical_name(dataset, part, names)))
    return out


def one_hot(bit: int, n_bits: int) -> str:
    return "0" * bit + "1" + "0" * (n_bits - 1 - bit)


def window_mask(start: int, width: int, n_bits: int) -> str:
    chars = ["0"] * n_bits
    for i in range(start, min(n_bits, start + width)):
        chars[i] = "1"
    return "".join(chars)


def build_patterns(args, n_bits: int, paper_mask: str) -> list[str]:
    if args.mode == "clean":
        return ["0" * n_bits]
    if args.mode == "random":
        return ["1" * n_bits]
    if paper_mask:
        if len(paper_mask) != n_bits:
            raise SystemExit(
                f"Table II mask {paper_mask} is {len(paper_mask)} bits, but this "
                f"dataflow uses {n_bits} tiles. Pass --pattern with {n_bits} bits."
            )
        return [paper_mask]
    if args.pattern:
        pat = args.pattern.strip()
        if len(pat) != n_bits or any(c not in "01" for c in pat):
            raise SystemExit(f"--pattern must be {n_bits} characters of 0 or 1, got {pat!r}")
        return [pat]
    if args.mode != "sweep":
        raise SystemExit("mask mode needs --pattern or --paper-pair")
    tiles = list(range(n_bits))
    if args.tiles.strip():
        tiles = [int(x) for x in args.tiles.split(",") if x.strip()]
    if args.sweep == "single":
        return [one_hot(b, n_bits) for b in tiles]
    width = 4
    starts = [b for b in tiles if b + width <= n_bits]
    if not starts:
        raise SystemExit(f"four-tile windows do not fit in {n_bits} tiles")
    return [window_mask(s, width, n_bits) for s in starts]


def load_engine(path: Path):
    if not path.is_file():
        raise SystemExit(f"missing offload script: {path}")
    spec = importlib.util.spec_from_file_location("paper_fpga_engine", path)
    if spec is None or spec.loader is None:
        raise SystemExit(f"cannot import {path}")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def apply_norm(mod, mean, std) -> None:
    import numpy as np
    mod.NORM_MEAN = np.array(mean, dtype=np.float32)
    mod.NORM_STD = np.array(std, dtype=np.float32)


def load_split(mod, npz_path: Path, samples: int):
    sig = inspect.signature(mod.load_all_per_class)
    if "samples_per_class" in sig.parameters:
        return mod.load_all_per_class(npz_path, samples_per_class=samples if samples > 0 else 0)
    images, labels, by_class = mod.load_all_per_class(npz_path)
    if samples > 0:
        for c in list(by_class):
            by_class[c] = by_class[c][:samples]
    return images, labels, by_class


def n_bits_of(mod, model) -> int:
    if hasattr(mod, "infer_first_conv_gemm") and hasattr(mod, "set_num_bits"):
        gemm = mod.infer_first_conv_gemm(model)
        mod.set_num_bits(int(gemm["n_tiles"]), gemm)
        print(
            f"CONFIG gemm M={gemm['M']} K={gemm['K']} N={gemm['N']} tiles={gemm['n_tiles']}",
            flush=True,
        )
    return int(getattr(mod, "NUM_BITS", 16))


def predict_one(mod, model, offload, image, dev):
    import torch
    xb = mod.dataset_row_to_model_input(image).to(dev)
    with torch.inference_mode():
        qx = model.quant(xb)
        logits = mod.forward_offload_first_conv(model, qx, offload)
        return int(logits.argmax(dim=-1).item())


def grouped_rows(rows: list[tuple[int, str, int, str]]):
    by_src: dict[str, list[tuple[int, str]]] = {}
    for gt, gt_name, pred, pred_name in rows:
        by_src.setdefault(gt_name, []).append((pred, pred_name))
    return by_src


def emit_summary(pattern: str, rows: list[tuple[int, str, int, str]], dest_name: str | None) -> None:
    by_src: dict[int, list[tuple[int, str]]] = {}
    for gt, _gt_name, pred, pred_name in rows:
        by_src.setdefault(gt, []).append((pred, pred_name))
    for gt, items in sorted(by_src.items()):
        n = len(items)
        correct = sum(1 for pred, _ in items if pred == gt)
        gt_name = next(name for g, name, _, _ in rows if g == gt)
        hist = Counter(pred_name for _, pred_name in items)
        hist_txt = ",".join(f"{name}:{cnt}" for name, cnt in sorted(hist.items()))
        line = (
            f"SUMMARY pattern={pattern} ground_truth={gt} ground_truth_name={gt_name} "
            f"n={n} correct={correct} accuracy={correct / n:.4f} histogram={hist_txt}"
        )
        if dest_name:
            hits = hist.get(dest_name, 0)
            line += f" destination={dest_name} destination_hits={hits} tsr={hits / n:.4f}"
        mis = n - correct
        line += f" misclassified={mis} misclassification_rate={mis / n:.4f}"
        print(line, flush=True)


def main(argv=None) -> int:
    args = parse_args(argv)
    if args.list_pairs:
        print("dataset,model,source,destination,mask")
        for ds, md, src, dst, mask in cfg.PAPER_PAIRS:
            print(f"{ds},{md},{src},{dst},{mask}")
        return 0
    if args.role == "shuffled" and args.dataset != "cifar10":
        raise SystemExit("--role shuffled applies to CIFAR-10 AlexNet (Table III)")
    if args.role == "shuffled" and args.model != "alexnet":
        raise SystemExit("Table III uses AlexNet. Pass --model alexnet with --role shuffled")

    ck_key = (args.dataset, args.model, args.role)
    if ck_key not in cfg.CHECKPOINTS:
        raise SystemExit(f"no checkpoint mapping for {ck_key}")
    weights, npz, mean, std = cfg.CHECKPOINTS[ck_key]
    if args.weights:
        weights = Path(args.weights)
    if args.data:
        npz = Path(args.data)
    glitch = dict(cfg.GLITCH[args.dataflow])
    if args.width is not None:
        glitch["width"] = args.width
    if args.offset is not None:
        glitch["offset"] = args.offset
    if args.ext_offset is not None:
        glitch["ext_offset"] = args.ext_offset
    if args.repeat is not None:
        glitch["repeat"] = args.repeat
    elif args.trigger_mode == "ext_single":
        glitch["repeat"] = 1
    bit = Path(args.bitfile) if args.bitfile else cfg.bitfile(cfg.BITFILES[args.dataflow])
    engine = cfg.ENGINES[(args.dataset, args.model, args.dataflow)]

    paper_mask = ""
    dest_name = None
    if args.paper_pair:
        if "," not in args.paper_pair:
            raise SystemExit('--paper-pair must look like "ship,airplane"')
        src_raw, dst_raw = (part.strip() for part in args.paper_pair.split(",", 1))
        paper_mask = cfg.lookup_pair(args.dataset, args.model, src_raw, dst_raw)
        names_for_pair = class_names(args.dataset, args.role)
        src_name = canonical_name(args.dataset, src_raw, names_for_pair)
        dest_name = canonical_name(args.dataset, dst_raw, names_for_pair)
        if not args.classes:
            args.classes = src_name
        args.mode = "mask"

    print(
        "CONFIG "
        f"dataset={args.dataset} model={args.model} dataflow={args.dataflow} role={args.role} "
        f"mode={args.mode} trigger={args.trigger_mode} "
        f"width={glitch['width']} offset={glitch['offset']} ext_offset={glitch['ext_offset']} "
        f"repeat={glitch['repeat']}",
        flush=True,
    )
    print(f"CONFIG weights={weights}", flush=True)
    print(f"CONFIG data={npz}", flush=True)
    print(f"CONFIG bitfile={bit}", flush=True)
    print(f"CONFIG engine={engine}", flush=True)
    if paper_mask:
        print(f"CONFIG paper_mask={paper_mask} destination={dest_name}", flush=True)
    for label, path in (("weights", weights), ("data", npz), ("bitfile", bit)):
        print(f"CONFIG {label}_exists={path.is_file()}", flush=True)
    if args.dry_run:
        return 0
    for label, path in (("weights", weights), ("data", npz), ("bitfile", bit)):
        if not path.is_file():
            raise SystemExit(f"missing {label}: {path}")

    mod = load_engine(engine)
    mod.BITFILE = str(bit)
    mod.GLITCH_WIDTH = float(glitch["width"])
    mod.GLITCH_OFFSET = float(glitch["offset"])
    mod.GLITCH_EXT_OFFSET = int(glitch["ext_offset"])
    mod.GLITCH_REPEAT = int(glitch["repeat"])
    mod.GLITCH_TRIGGER_MODE = args.trigger_mode
    mod.WEIGHTS_PATH = str(weights)
    if hasattr(mod, "TEST_NPZ_PATH"):
        mod.TEST_NPZ_PATH = str(npz)
    apply_norm(mod, mean, std)

    import torch
    backend = mod.pick_quantized_engine(getattr(mod, "BACKEND", "auto"))
    model = mod.load_int8_model(str(weights), backend, getattr(mod, "DEVICE", "cpu"))
    n_bits = n_bits_of(mod, model)
    patterns = build_patterns(args, n_bits, paper_mask)
    names = class_names(args.dataset, args.role)
    selected = parse_class_list(args.classes, args.dataset, names)
    images, _labels, by_class = load_split(mod, npz, args.samples_per_class)
    classes = selected if selected is not None else sorted(int(c) for c in by_class)
    for c in classes:
        if c not in by_class or len(by_class[c]) == 0:
            raise SystemExit(f"class {c} has no images in {npz}")

    scope = target = None
    try:
        scope, target, iface = mod.init_hardware()
        offload = mod.make_mat_mul_offload(scope, target, iface)
        dev = torch.device(getattr(mod, "DEVICE", "cpu"))
        # source name -> dest name -> (best tsr, pattern)
        best: dict[str, dict[str, tuple[float, str]]] = {}
        for pattern in patterns:
            mod.apply_glitch_scope_settings(scope, pattern)
            rows = []
            sample_i = 0
            for class_idx in classes:
                gt_name = names.get(class_idx, str(class_idx))
                for img_idx in by_class[class_idx]:
                    pred = predict_one(mod, model, offload, images[img_idx], dev)
                    pred_name = names.get(pred, str(pred))
                    print(
                        f"PRED index={sample_i} ground_truth={class_idx} "
                        f"ground_truth_name={gt_name} predicted={pred} "
                        f"predicted_name={pred_name} pattern={pattern}",
                        flush=True,
                    )
                    rows.append((class_idx, gt_name, pred, pred_name))
                    sample_i += 1
            emit_summary(pattern, rows, dest_name)
            for gt, items_name in grouped_rows(rows).items():
                n = len(items_name)
                counts = Counter(pred_name for _, pred_name in items_name)
                slot = best.setdefault(gt, {})
                for pred_name, cnt in counts.items():
                    tsr = cnt / n
                    prev = slot.get(pred_name)
                    if prev is None or tsr > prev[0]:
                        slot[pred_name] = (tsr, pattern)
        if len(patterns) > 1:
            for src_name, dests in sorted(best.items()):
                for pred_name, (tsr, pattern) in sorted(dests.items()):
                    print(
                        f"TSR_MAX ground_truth_name={src_name} predicted_name={pred_name} "
                        f"tsr={tsr:.4f} pattern={pattern}",
                        flush=True,
                    )
        return 0
    finally:
        if scope is not None or target is not None:
            mod.close_hardware(scope, target)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except KeyboardInterrupt:
        print("interrupted", flush=True)
        raise SystemExit(130)
