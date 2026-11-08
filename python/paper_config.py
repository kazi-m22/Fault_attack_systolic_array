"""Paths, glitch presets, and Table II masks for the artifact runners.

The classification runner imports the existing FPGA offload scripts and only
changes the bitfile, glitch preset, weights, and dataset selected here.
"""
from __future__ import annotations

import os
from pathlib import Path

PYTHON_DIR = Path(__file__).resolve().parent
ARTIFACT_ROOT = PYTHON_DIR.parent
# surrogate_cifar10_alexnet/artifacts/python -> Systolic_array/
REPO_ROOT = ARTIFACT_ROOT.parents[3]
EXP_ROOT = REPO_ROOT / "100MHz_experiments"
E1 = EXP_ROOT / "experiment_1"
E2 = EXP_ROOT / "experiment_2"

TIFS26_ROOT = Path(os.environ.get(
    "TIFS26_ROOT",
    r"C:/Users/kmejbaulislam/Documents/Fault_attack/TIFS26",
))

BITFILE_DIR_CANDIDATES = (
    ARTIFACT_ROOT / "hardware" / "bitfiles",
    EXP_ROOT / "bitfiles",
)


def bitfile(name: str) -> Path:
    for folder in BITFILE_DIR_CANDIDATES:
        path = folder / name
        if path.is_file():
            return path
    return BITFILE_DIR_CANDIDATES[0] / name


# Paper Section VII-B. ext_offset=1 and repeat=1000 for every dataflow.
GLITCH = {
    "os": {"width": -30, "offset": -30, "ext_offset": 1, "repeat": 1000},
    "is": {"width": -17, "offset": -9, "ext_offset": 1, "repeat": 1000},
    "ws": {"width": -8, "offset": -24, "ext_offset": 1, "repeat": 1000},
    "parallel": {"width": -30, "offset": 17, "ext_offset": 1, "repeat": 1000},
}

BITFILES = {
    "os": "100mhz_os.bit",
    "is": "100mhz_is.bit",
    "ws": "100mhz_ws.bit",
    "parallel": "100mhz_parallel.bit",
}

# AlexNet / VGG first-conv GEMM is 16 tiles of 64x64.
# Parallel AlexNet uses 8 macro-tiles of 128x64 (two OS arrays).
DEFAULT_NBITS = {"os": 16, "is": 16, "ws": 16, "parallel": 8}

CIFAR10_NAMES = {
    0: "airplane", 1: "automobile", 2: "bird", 3: "cat", 4: "deer",
    5: "dog", 6: "frog", 7: "horse", 8: "ship", 9: "truck",
}

# Model-index names after the Table III permutation
# (0:ship, 1:truck, 2:bird, 3:automobile, 4:horse, 5:deer, 6:dog, 7:airplane, 8:cat, 9:frog).
SHUFFLED_LABEL_MAP = TIFS26_ROOT / "dataset" / "shuffled_cifar10" / "label_map.txt"

GTSRB_NAMES = {
    0: "limit_20", 1: "limit_30", 2: "limit_50", 3: "limit_60", 4: "limit_70",
    5: "limit_80", 6: "end_limit_80", 7: "limit_100", 8: "limit_120",
    9: "no_passing", 10: "no_pass_truck", 11: "right_of_way", 12: "priority",
    13: "yield", 14: "stop", 15: "no_vehicles", 16: "no_trucks", 17: "no_entry",
    18: "caution", 19: "curve_left", 20: "curve_right", 21: "double_curve",
    22: "bumpy", 23: "slippery", 24: "narrows", 25: "road_work",
    26: "signals", 27: "pedestrian", 28: "children", 29: "bicycles",
    30: "ice_snow", 31: "animals", 32: "end_limits", 33: "turn_right",
    34: "turn_left", 35: "ahead", 36: "ahead_right", 37: "ahead_left",
    38: "keep_right", 39: "keep_left", 40: "roundabout", 41: "end_no_pass",
    42: "end_no_pass_trk",
}

GTSRB_ALIASES = {
    "limit 20": "limit_20", "limit 30": "limit_30", "limit 50": "limit_50",
    "limit 60": "limit_60", "limit 70": "limit_70", "limit 80": "limit_80",
    "limit 100": "limit_100", "limit 120": "limit_120",
    "no pass": "no_passing", "no passing": "no_passing",
    "no pass truck": "no_pass_truck", "no passing truck": "no_pass_truck",
    "animal": "animals", "animals": "animals",
    "double curve": "double_curve", "right of way": "right_of_way",
    "pedestrian": "pedestrian", "stop": "stop", "no entry": "no_entry",
    "turn right": "turn_right", "turn left": "turn_left",
    "keep left": "keep_left", "keep right": "keep_right",
    "end no pass": "end_no_pass", "end no pass truck": "end_no_pass_trk",
    "end no passing": "end_no_pass", "end no passing truck": "end_no_pass_trk",
}


def _w(*parts: str) -> Path:
    return TIFS26_ROOT.joinpath(*parts)


# role -> (weights, npz, norm_mean). norm None keeps the engine default.
# Surrogate CIFAR-10 AlexNet is the STL-10 + ImageNet-frog model.
# Victim CIFAR-10 is the model trained on the original CIFAR-10 set.
CHECKPOINTS = {
    ("cifar10", "alexnet", "surrogate"): (
        _w("weights", "quantized_alexnet_custom_cifar10_weights.pth"),
        _w("dataset", "custom_cifar10", "quantized_correct_100_per_class.npz"),
        (0.4914, 0.4822, 0.4465),
        (0.2023, 0.1994, 0.2010),
    ),
    ("cifar10", "alexnet", "victim"): (
        _w("weights", "quantized_alexnet_cifar10.pth"),
        _w("dataset", "cifar10", "cifar10_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("cifar10", "alexnet", "shuffled"): (
        _w("weights", "shuffeled_cifar10_quantized_alexnet_cifar10_2.pth"),
        _w("dataset", "shuffled_cifar10", "shuffled_cifar10_correct_100.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("cifar10", "resnet18", "surrogate"): (
        _w("weights", "cifar10", "custom_cifar10_quantized_resnet18.pth"),
        _w("dataset", "custom_cifar10", "quantized_correct_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("cifar10", "resnet18", "victim"): (
        _w("dataset", "cifar10", "cifar10_quantized_resnet18.pth"),
        _w("dataset", "cifar10", "cifar10_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("cifar10", "vgg16", "surrogate"): (
        _w("weights", "cifar10", "cifar10_quantized_vgg16.pth"),
        _w("dataset", "cifar10", "cifar10_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("cifar10", "vgg16", "victim"): (
        _w("weights", "cifar10", "cifar10_quantized_vgg16.pth"),
        _w("dataset", "cifar10", "cifar10_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("gtsrb", "alexnet", "surrogate"): (
        _w("dataset", "GTSRB", "unseen_dataset", "surrogate_gtsrb_quantized_alexnet.pth"),
        _w("dataset", "GTSRB", "original_label", "gtsrb_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("gtsrb", "alexnet", "victim"): (
        _w("weights", "gtsrb", "gtsrb_quantized_alexnet_orignal_label_no_shuffle.pth"),
        _w("dataset", "GTSRB", "original_label", "gtsrb_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("gtsrb", "resnet18", "surrogate"): (
        _w("weights", "gtsrb", "gtsrb_quantized_resnet18_orignal_label_no_shuffle.pth"),
        _w("dataset", "GTSRB", "original_label", "gtsrb_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("gtsrb", "resnet18", "victim"): (
        _w("weights", "gtsrb", "gtsrb_quantized_resnet18_orignal_label_no_shuffle.pth"),
        _w("dataset", "GTSRB", "original_label", "gtsrb_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("gtsrb", "vgg16", "surrogate"): (
        _w("weights", "gtsrb", "gtsrb_quantized_vgg16_orignal_label_no_shuffle.pth"),
        _w("dataset", "GTSRB", "original_label", "gtsrb_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
    ("gtsrb", "vgg16", "victim"): (
        _w("weights", "gtsrb", "gtsrb_quantized_vgg16_orignal_label_no_shuffle.pth"),
        _w("dataset", "GTSRB", "original_label", "gtsrb_quantized_100_per_class.npz"),
        (0.5, 0.5, 0.5),
        (0.5, 0.5, 0.5),
    ),
}

_ALEX_OS = E1 / "surrogate_cifar10_alexnet" / "run_cifar10_single_bit_sweep.py"
_ALEX_PAR = E1 / "surrogate_cifar10_alexnet" / "run_cifar10_parallel_single_bit_sweep.py"
_GTSRB_ALEX = E1 / "gtsrb_alexnet" / "run_gtsrb_single_bit_sweep.py"
_RESNET = E2 / "resnet" / "run_resnet18_single_bit_sweep.py"
_VGG = E2 / "vgg" / "run_vgg16_single_bit_sweep.py"
_GTSRB_RESNET = E2 / "resnet" / "run_gtsrb_resnet18_single_bit_sweep.py"
_GTSRB_VGG = E2 / "vgg" / "run_gtsrb_vgg16_single_bit_sweep.py"

ENGINES = {
    ("cifar10", "alexnet", "os"): _ALEX_OS,
    ("cifar10", "alexnet", "is"): _ALEX_OS,
    ("cifar10", "alexnet", "ws"): _ALEX_OS,
    ("cifar10", "alexnet", "parallel"): _ALEX_PAR,
    ("cifar10", "resnet18", "os"): _RESNET,
    ("cifar10", "resnet18", "is"): _RESNET,
    ("cifar10", "resnet18", "ws"): _RESNET,
    ("cifar10", "resnet18", "parallel"): _RESNET,
    ("cifar10", "vgg16", "os"): _VGG,
    ("cifar10", "vgg16", "is"): _VGG,
    ("cifar10", "vgg16", "ws"): _VGG,
    ("cifar10", "vgg16", "parallel"): _VGG,
    ("gtsrb", "alexnet", "os"): _GTSRB_ALEX,
    ("gtsrb", "alexnet", "is"): _GTSRB_ALEX,
    ("gtsrb", "alexnet", "ws"): _GTSRB_ALEX,
    ("gtsrb", "alexnet", "parallel"): _GTSRB_ALEX,
    ("gtsrb", "resnet18", "os"): _GTSRB_RESNET,
    ("gtsrb", "resnet18", "is"): _GTSRB_RESNET,
    ("gtsrb", "resnet18", "ws"): _GTSRB_RESNET,
    ("gtsrb", "resnet18", "parallel"): _GTSRB_RESNET,
    ("gtsrb", "vgg16", "os"): _GTSRB_VGG,
    ("gtsrb", "vgg16", "is"): _GTSRB_VGG,
    ("gtsrb", "vgg16", "ws"): _GTSRB_VGG,
    ("gtsrb", "vgg16", "parallel"): _GTSRB_VGG,
}

# Table II glitch masks. One mask per pair; the same mask is applied on every dataflow.
# Parallel AlexNet hardware uses 8-bit macro-tile masks, so these 16-bit strings apply
# to OS, IS, and WS (and to ResNet/VGG, whose first-conv GEMM is 16 tiles).
PAPER_PAIRS = [
    ("cifar10", "alexnet", "ship", "airplane", "0000000001000000"),
    ("cifar10", "alexnet", "bird", "cat", "0010000000000000"),
    ("cifar10", "alexnet", "deer", "cat", "0100000000000000"),
    ("cifar10", "alexnet", "dog", "cat", "0100000000000000"),
    ("cifar10", "alexnet", "frog", "cat", "0001000000000000"),
    ("cifar10", "resnet18", "ship", "airplane", "0000000001111000"),
    ("cifar10", "resnet18", "deer", "cat", "0000000111100000"),
    ("cifar10", "resnet18", "automobile", "truck", "0001111000000000"),
    ("cifar10", "vgg16", "dog", "cat", "0001000000000000"),
    ("gtsrb", "alexnet", "limit 70", "limit 30", "0000000100000000"),
    ("gtsrb", "alexnet", "limit 80", "limit 50", "0000100000000000"),
    ("gtsrb", "alexnet", "limit 80", "limit 100", "1000000000000000"),
    ("gtsrb", "alexnet", "limit 120", "limit 100", "0010000000000000"),
    ("gtsrb", "alexnet", "no pass", "no pass truck", "0010000000000000"),
    ("gtsrb", "alexnet", "animal", "no pass truck", "0000010000000000"),
    ("gtsrb", "alexnet", "double curve", "right of way", "0000000000100000"),
    ("gtsrb", "alexnet", "pedestrian", "right of way", "0000000001000000"),
    ("gtsrb", "alexnet", "stop", "no entry", "0000001000000000"),
    ("gtsrb", "alexnet", "turn right", "turn left", "0000001000000000"),
    ("gtsrb", "alexnet", "turn left", "turn right", "0000001000000000"),
    ("gtsrb", "alexnet", "end no pass truck", "end no pass", "0000100000000000"),
    ("gtsrb", "resnet18", "limit 20", "limit 30", "0000000100000000"),
    ("gtsrb", "resnet18", "limit 70", "limit 30", "0000001000000000"),
    ("gtsrb", "resnet18", "limit 80", "limit 30", "0000100000000000"),
    ("gtsrb", "resnet18", "limit 120", "limit 100", "0000000100000000"),
    ("gtsrb", "resnet18", "keep left", "keep right", "0000001000000000"),
    ("gtsrb", "vgg16", "keep left", "keep right", "1000000000000000"),
    ("gtsrb", "vgg16", "turn left", "turn right", "0000001000000000"),
    ("gtsrb", "vgg16", "limit 80", "limit 50", "0000100000000000"),
]


def lookup_pair(dataset: str, model: str, source: str, dest: str) -> str:
    src = _norm_name(source)
    dst = _norm_name(dest)
    for ds, md, s, d, mask in PAPER_PAIRS:
        if ds == dataset and md == model and _norm_name(s) == src and _norm_name(d) == dst:
            return mask
    known = [
        f"{s} -> {d}" for ds, md, s, d, _ in PAPER_PAIRS
        if ds == dataset and md == model
    ]
    raise SystemExit(
        f"No Table II mask for {dataset} {model} {source}->{dest}. "
        f"Known pairs: {', '.join(known) or '(none)'}"
    )


def _norm_name(name: str) -> str:
    return " ".join(name.strip().lower().replace("_", " ").replace("-", " ").split())
