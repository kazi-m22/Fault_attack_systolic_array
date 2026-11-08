transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

vlib work
vlib riviera/xil_defaultlib

vmap xil_defaultlib riviera/xil_defaultlib

vlog -work xil_defaultlib  -incr -v2k5 -l xil_defaultlib \
"../../../ipstatic/hdl/verilog/systolic_64x64_flow_control_loop_pipe_sequential_init.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_localA_RAM_AUTO_1R1W.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_localC_RAM_AUTO_1R1W.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_mac_muladd_8s_8s_32s_32_4_1.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_sparsemux_129_6_8_1_1.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_sparsemux_129_6_32_1_1.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_systolic_64x64_Pipeline_VITIS_LOOP_43_1_VITIS_LOOP_45_2.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_systolic_64x64_Pipeline_VITIS_LOOP_59_3_VITIS_LOOP_61_4.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_systolic_64x64_Pipeline_VITIS_LOOP_75_5_VITIS_LOOP_77_6.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_systolic_64x64_Pipeline_VITIS_LOOP_91_7_VITIS_LOOP_93_8.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64_systolic_64x64_Pipeline_VITIS_LOOP_113_10_VITIS_LOOP_115_11.v" \
"../../../ipstatic/hdl/verilog/systolic_64x64.v" \
"../../../ip/systolic_64x64_0/sim/systolic_64x64_0.v" \


vlog -work xil_defaultlib \
"glbl.v"

