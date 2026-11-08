# Artifact: surrogate-based clock-glitch attack on systolic-array CNNs

This folder reproduces the measurements in *Surrogate-Based Transferable Fault Injection Attack for Targeted CNN Misclassification on Systolic Arrays*. The Python entry points print raw values. They do not write the paper figures.

Classification lines look like:

```
PRED index=0 ground_truth=8 ground_truth_name=ship predicted=0 predicted_name=airplane pattern=0000000001000000
SUMMARY pattern=0000000001000000 ground_truth=8 ground_truth_name=ship n=100 correct=6 accuracy=0.0600 histogram=airplane:90,ship:6 destination=airplane destination_hits=90 tsr=0.9000 misclassified=94 misclassification_rate=0.9400
```

`TSR` is the targeted success rate from Section VII-D: the fraction of source-class images predicted as the destination class under that glitch mask. A sweep also prints `TSR_MAX`, the largest TSR of each source/destination pair over the masks that were run. That is the number drawn in Figure 5.

## What you need

- ChipWhisperer CW305 (Artix-7 `xc7a100t`) and ChipWhisperer-Lite, USB connected.
- The ChipWhisperer Python environment (`cwenv`), which provides `chipwhisperer`.
- PyTorch with a quantized CPU engine (`fbgemm` or `onednn`).
- Weights and NPZ files under `C:\Users\kmejbaulislam\Documents\Fault_attack\TIFS26`. Override that root with the environment variable `TIFS26_ROOT`.
- Close any Jupyter kernel that is holding the CW305 USB before a run.

From this folder:

```powershell
cd artifacts\python
& C:\Users\kmejbaulislam\ChipWhisperer\cwenv\Scripts\python.exe -u run_predictions.py --help
```

`--samples-per-class 10` is enough to check a setup. The paper tables use the full NPZ (100 images per class). `--dry-run` prints the resolved weights, NPZ, bitfile, and glitch settings and does not open the board.

Common arguments:

| Argument | Values |
| --- | --- |
| `--dataset` | `cifar10`, `gtsrb` |
| `--model` | `alexnet`, `resnet18`, `vgg16` |
| `--dataflow` | `os`, `is`, `ws`, `parallel` |
| `--role` | `surrogate` (attacker model), `victim` (independent weights), `shuffled` (Table III label permutation, CIFAR-10 AlexNet) |
| `--mode` | `clean` (no glitch), `mask` (one mask), `sweep` (every tile), `random` (every tile glitched) |
| `--paper-pair` | A Table II pair, for example `"ship,airplane"` or `"keep left,keep right"` |
| `--pattern` | Explicit `0`/`1` mask whose length equals the tile count |
| `--trigger-mode` | `ext_continuous` (paper default), `ext_single`, `continuous` |
| `--classes` | Source classes by name or model index |
| `--samples-per-class` | `0` means every image in the NPZ |

Glitch presets from Section VII-B (all use `ext_offset=1`, `repeat=1000`, XOR glitch, 100 MHz):

| Dataflow | Bitfile | Width | Offset |
| --- | --- | --- | --- |
| `os` | `hardware/bitfiles/100mhz_os.bit` | -30 | -30 |
| `is` | `hardware/bitfiles/100mhz_is.bit` | -17 | -9 |
| `ws` | `hardware/bitfiles/100mhz_ws.bit` | -8 | -24 |
| `parallel` | `hardware/bitfiles/100mhz_parallel.bit` | -30 | 17 |

CIFAR-10 AlexNet on `parallel` is an 8-macro-tile 128×64 offload, so a Table II 16-bit mask does not apply there. Pass an 8-bit `--pattern`. Every other model/dataflow combination uses the 16-tile first-convolution mask from Table II. `--list-pairs` prints those masks.

The 100-per-class NPZ files contain images the corresponding FPGA model already classifies correctly. Clean accuracy on those files is the sanity check, not the full validation accuracy in Table I.

## Figure and table map

Commands below are run from `artifacts/python` with the `cwenv` interpreter. Repeat `--dataflow os`, `is`, `ws`, and `parallel` wherever the paper reports all four organizations. Swap `--role surrogate` and `--role victim` for the two columns of Table II.

### Figure 1 — weight-stationary, input-stationary, and output-stationary arrays

No host script. The three dataflows are the Vivado/HLS sources in `hardware/`:

- Output-stationary project: `hardware/vivado/output_stationary/Systolic_array_final/Systolic_array_final.xpr`. The 64×64 core is `Systolic_array_final.srcs/sources_1/ip/systolic_64x64_0.xcix`.
- Input-stationary project archive: `hardware/vivado/input_stationary/Systolic_array_input_stationary.xpr.zip`
- Weight-stationary design: `hardware/vivado/weight_stationary/`. There is no separate CW305 `.xpr` for this dataflow on disk. `hls/` holds `ws_64x64.cpp`, the testbench, and `hls_config.cfg`. `ip/` is the packaged `WS_64x64` IP (`component.xml`, Verilog, VHDL).
- The same three packaged IPs are also under `hardware/ips/output_stationary/`, `hardware/ips/input_stationary/`, and `hardware/ips/weight_stationary/`.

The parallel array is two output-stationary 64×64 engines in `100mhz_parallel.bit`.

### Figure 2 — matrix-multiply errors under three glitch modes

`python/run_matmul_glitch.py` runs one 64×64 multiply on the output-stationary array and prints `golden` and `fpga` for every cell, then the corrupted fraction.

```powershell
python -u run_matmul_glitch.py --dataflow os --modes ext_single,ext_continuous,continuous
```

Section V-A reports about 3.1% (`ext_single`), 54.7% (`ext_continuous`), and 99.3% (`continuous`) of PEs wrong at width=-30, offset=-30.

### Figure 3 — first convolution of quantized AlexNet, CIFAR-10 airplane

Same classification runner, one airplane image, every tile glitched, three trigger modes. The printed `predicted_name` is the class shown on the figure (cat under ext-continuous, bird under continuous, for the image used in the paper).

```powershell
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role victim --mode random --classes airplane --samples-per-class 1 --trigger-mode ext_single
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role victim --mode random --classes airplane --samples-per-class 1 --trigger-mode ext_continuous
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role victim --mode random --classes airplane --samples-per-class 1 --trigger-mode continuous
```

### Figure 4 — power onset of the first convolution

`python/run_power_onset.py`. Each line is one capture: `ground_truth_sample` is the idle/compute boundary (Npre = 400) and `detected_sample` is the first sample where the sliding RMS stays above mean + 6·std for 8 samples.

```powershell
python -u run_power_onset.py --n-exec 40 --n-idle 40 --presamples 400 --window 16 --hold 8 --k-sigma 6
```

`SUMMARY success_rate` is the 100% detection rate in Section VII-C.

### Figure 5 — surrogate class-pair TSR and airplane tile sensitivity

Figure 5(a) is surrogate AlexNet on GTSRB, output-stationary. Figure 5(b) is the same model on surrogate CIFAR-10. `TSR_MAX` is the heatmap cell. Figure 5(c) is the per-tile `misclassification_rate` on the `SUMMARY` lines for class `airplane`.

```powershell
python -u run_predictions.py --dataset gtsrb --model alexnet --dataflow os --role surrogate --mode sweep --sweep single
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role surrogate --mode sweep --sweep single
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role surrogate --mode sweep --sweep single --classes airplane
```

### Figure 6 and Tables IV–V — FTC on the systolic array

The integrated sensor, the `ftc_sensor` RTL, and the systolic IP are the Vivado project `hardware/vivado/ftc_protected/` (open `Systolic_array_final.xpr`). Build that project to produce the FTC bitstream, then:

```powershell
python -u run_ftc_response.py --bitfile <path-to-ftc.bit> --condition both --trials 30
```


### Table I — accuracy with no glitch and under a severe glitch

Clean run (mask of all zeros) and severe run (mask of all ones, the calibrated ext-continuous glitch). Repeat for each dataset and model. The paper’s “random glitch” column is this all-tile glitch: CIFAR-10 accuracy falls to about 10% and GTSRB to about 2–3%.

```powershell
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role surrogate --mode clean
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role surrogate --mode random
python -u run_predictions.py --dataset gtsrb --model alexnet --dataflow os --role surrogate --mode clean
python -u run_predictions.py --dataset gtsrb --model alexnet --dataflow os --role surrogate --mode random
```

Use `--model resnet18` and `--model vgg16` the same way. Read `accuracy` on the `SUMMARY` lines. The full validation percentages in the table (89–94%) come from the training evaluation of each checkpoint. The NPZ shipped for the attack contains only images that are already correct on the FPGA, so a clean run on that NPZ stays near 1.0. Point `--data` at a full validation NPZ if you want the validation column from this script.

### Table II — surrogate profiling and transfer to the victim

One command per pair, dataflow, and role. `--paper-pair` selects the source class and the mask in the rightmost column of the table. `tsr` on the `SUMMARY` line is the table entry. Run the surrogate first, then the victim with the same mask (no retune).

```powershell
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role surrogate --paper-pair "ship,airplane"
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role victim --paper-pair "ship,airplane"
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow is --role victim --paper-pair "dog,cat"
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow ws --role victim --paper-pair "frog,cat"
```

CIFAR-10 ResNet-18 has no single-tile pair. The table uses four consecutive tiles (`--sweep four` to search, or the mask from `--paper-pair`, which is already four bits):

```powershell
python -u run_predictions.py --dataset cifar10 --model resnet18 --dataflow os --role surrogate --paper-pair "ship,airplane"
python -u run_predictions.py --dataset cifar10 --model resnet18 --dataflow os --role victim --paper-pair "deer,cat"
python -u run_predictions.py --dataset cifar10 --model vgg16 --dataflow os --role victim --paper-pair "dog,cat"
```

GTSRB examples:

```powershell
python -u run_predictions.py --dataset gtsrb --model alexnet --dataflow os --role surrogate --paper-pair "limit 70,limit 30"
python -u run_predictions.py --dataset gtsrb --model alexnet --dataflow os --role victim --paper-pair "keep left,keep right"
python -u run_predictions.py --dataset gtsrb --model resnet18 --dataflow ws --role victim --paper-pair "keep left,keep right"
python -u run_predictions.py --dataset gtsrb --model vgg16 --dataflow parallel --role victim --paper-pair "turn left,turn right"
```

`--list-pairs` prints every Table II pair and mask. A pair is counted in the “effective class-pair transfer” column when both the surrogate TSR and the victim TSR are at least 0.5.

### Table III — victim label permutation

CIFAR-10 AlexNet trained with the permutation in `dataset/shuffled_cifar10/label_map.txt` (0:ship, 1:truck, 2:bird, 3:automobile, 4:horse, 5:deer, 6:dog, 7:airplane, 8:cat, 9:frog). The printed names are the semantic classes, not the original CIFAR-10 index. Use the same masks as Table II.

```powershell
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow os --role shuffled --paper-pair "ship,airplane"
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow is --role shuffled --paper-pair "bird,cat"
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow ws --role shuffled --paper-pair "dog,cat"
python -u run_predictions.py --dataset cifar10 --model alexnet --dataflow parallel --role shuffled --classes frog --pattern 00010000
```

The last command is the parallel row: that AlexNet offload is 8 macro-tiles, so pass an 8-bit `--pattern`. The 16-bit Table II mask is the one used for `os`, `is`, and `ws`.

## Checkpoints the runner selects

Override any of these with `--weights` and `--data`.

| Dataset | Model | Role | Weights |
| --- | --- | --- | --- |
| CIFAR-10 | AlexNet | surrogate | `weights/quantized_alexnet_custom_cifar10_weights.pth` (STL-10 + ImageNet frog) |
| CIFAR-10 | AlexNet | victim | `weights/quantized_alexnet_cifar10.pth` |
| CIFAR-10 | AlexNet | shuffled | `weights/shuffeled_cifar10_quantized_alexnet_cifar10_2.pth` |
| CIFAR-10 | ResNet-18 | surrogate | `weights/cifar10/custom_cifar10_quantized_resnet18.pth` |
| CIFAR-10 | ResNet-18 | victim | `dataset/cifar10/cifar10_quantized_resnet18.pth` |
| CIFAR-10 | VGG-16 | both | `weights/cifar10/cifar10_quantized_vgg16.pth` (only one CIFAR-10 VGG checkpoint is in the tree; pass `--weights` for the other) |
| GTSRB | AlexNet | surrogate | `dataset/GTSRB/unseen_dataset/surrogate_gtsrb_quantized_alexnet.pth` |
| GTSRB | AlexNet | victim | `weights/gtsrb/gtsrb_quantized_alexnet_orignal_label_no_shuffle.pth` |
| GTSRB | ResNet-18, VGG-16 | both | `weights/gtsrb/gtsrb_quantized_*_orignal_label_no_shuffle.pth` |

Test images are the `quantized_*_100_per_class.npz` files next to those datasets (the shuffled NPZ for Table III).

## Hardware included here

- `hardware/bitfiles/` — `100mhz_os.bit`, `100mhz_is.bit`, `100mhz_ws.bit`, `100mhz_parallel.bit` (CW305, 100 MHz).
- `hardware/vivado/output_stationary/` — output-stationary Vivado project and its IP files.
- `hardware/vivado/input_stationary/` — input-stationary project archive.
- `hardware/vivado/weight_stationary/` — weight-stationary HLS kernel (`hls/`) and packaged `WS_64x64` IP (`ip/`). The bitstream is `hardware/bitfiles/100mhz_ws.bit`.
- `hardware/ips/` — the same three packaged HLS IPs.
- `hardware/vivado/ftc_protected/` — FTC-integrated project (`Systolic_array_final.xpr`), including `ftc_sensor.v` and the systolic IP. Generated runs, simulation dumps, and Vivado logs are omitted; reopen the `.xpr` in Vivado 2024.2 and rebuild to get a bitstream.

Host register I/O for the unprotected arrays is `sys_array_interface_2.py` and `sys_array_interface_parallel.py` in the Systolic_array repository. The runners add that repository to `sys.path`.
