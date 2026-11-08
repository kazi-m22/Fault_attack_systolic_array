// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2024 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2024.2 (win64) Build 5239630 Fri Nov 08 22:35:27 MST 2024
// Date        : Wed Jul  8 17:30:58 2026
// Host        : ece-d4000-kazi running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode synth_stub
//               D:/Users/kmejbaulislam/Documents/Research/Systolic_array/final_OS_systolic_array/Systolic_array_final.xpr/Systolic_array_final/Systolic_array_final.runs/systolic_64x64_0_synth_1/systolic_64x64_0_stub.v
// Design      : systolic_64x64_0
// Purpose     : Stub declaration of top-level module interface
// Device      : xc7a100tftg256-1
// --------------------------------------------------------------------------------

// This empty module with port declaration file causes synthesis tools to infer a black box for IP.
// The synthesis directives are for Synopsys Synplify support to prevent IO buffer insertion.
// Please paste the declaration into a Verilog source file or add the file as an additional source.
(* CHECK_LICENSE_TYPE = "systolic_64x64_0,systolic_64x64,{}" *) (* CORE_GENERATION_INFO = "systolic_64x64_0,systolic_64x64,{x_ipProduct=Vivado 2024.2,x_ipVendor=xilinx.com,x_ipLibrary=hls,x_ipName=systolic_64x64,x_ipVersion=1.0,x_ipCoreRevision=2114687887,x_ipLanguage=VERILOG,x_ipSimLanguage=MIXED}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) 
(* IP_DEFINITION_SOURCE = "HLS" *) (* X_CORE_INFO = "systolic_64x64,Vivado 2024.2" *) (* hls_module = "yes" *) 
module systolic_64x64_0(ap_clk, ap_rst, ap_done, ap_idle, ap_ready, 
  ap_start, A_mem_Addr_A, A_mem_Clk_A, A_mem_Din_A, A_mem_Dout_A, A_mem_EN_A, A_mem_Rst_A, 
  A_mem_WEN_A, B_mem_Addr_A, B_mem_Clk_A, B_mem_Din_A, B_mem_Dout_A, B_mem_EN_A, B_mem_Rst_A, 
  B_mem_WEN_A, C_mem_Addr_A, C_mem_Clk_A, C_mem_Din_A, C_mem_Dout_A, C_mem_EN_A, C_mem_Rst_A, 
  C_mem_WEN_A)
/* synthesis syn_black_box black_box_pad_pin="ap_rst,ap_done,ap_idle,ap_ready,ap_start,A_mem_Addr_A[31:0],A_mem_Din_A[7:0],A_mem_Dout_A[7:0],A_mem_EN_A,A_mem_Rst_A,A_mem_WEN_A,B_mem_Addr_A[31:0],B_mem_Din_A[7:0],B_mem_Dout_A[7:0],B_mem_EN_A,B_mem_Rst_A,B_mem_WEN_A,C_mem_Addr_A[31:0],C_mem_Din_A[31:0],C_mem_Dout_A[31:0],C_mem_EN_A,C_mem_Rst_A,C_mem_WEN_A[3:0]" */
/* synthesis syn_force_seq_prim="ap_clk" */
/* synthesis syn_force_seq_prim="A_mem_Clk_A" */
/* synthesis syn_force_seq_prim="B_mem_Clk_A" */
/* synthesis syn_force_seq_prim="C_mem_Clk_A" */;
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 ap_clk CLK" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_clk, ASSOCIATED_RESET ap_rst, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0" *) input ap_clk /* synthesis syn_isclock = 1 */;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 ap_rst RST" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_rst, POLARITY ACTIVE_HIGH, INSERT_VIP 0" *) input ap_rst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl done" *) (* X_INTERFACE_MODE = "slave" *) output ap_done;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl idle" *) output ap_idle;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl ready" *) output ap_ready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl start" *) input ap_start;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA ADDR" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME A_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE" *) output [31:0]A_mem_Addr_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA CLK" *) output A_mem_Clk_A /* synthesis syn_isclock = 1 */;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA DIN" *) output [7:0]A_mem_Din_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA DOUT" *) input [7:0]A_mem_Dout_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA EN" *) output A_mem_EN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA RST" *) output A_mem_Rst_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA WE" *) output A_mem_WEN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA ADDR" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME B_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE" *) output [31:0]B_mem_Addr_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA CLK" *) output B_mem_Clk_A /* synthesis syn_isclock = 1 */;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA DIN" *) output [7:0]B_mem_Din_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA DOUT" *) input [7:0]B_mem_Dout_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA EN" *) output B_mem_EN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA RST" *) output B_mem_Rst_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA WE" *) output B_mem_WEN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA ADDR" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME C_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 16384, MEM_WIDTH 32, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE" *) output [31:0]C_mem_Addr_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA CLK" *) output C_mem_Clk_A /* synthesis syn_isclock = 1 */;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA DIN" *) output [31:0]C_mem_Din_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA DOUT" *) input [31:0]C_mem_Dout_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA EN" *) output C_mem_EN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA RST" *) output C_mem_Rst_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA WE" *) output [3:0]C_mem_WEN_A;
endmodule
