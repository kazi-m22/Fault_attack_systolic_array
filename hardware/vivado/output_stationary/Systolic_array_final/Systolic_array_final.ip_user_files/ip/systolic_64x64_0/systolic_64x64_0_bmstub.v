// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// -------------------------------------------------------------------------------

`timescale 1 ps / 1 ps

(* BLOCK_STUB = "true" *)
module systolic_64x64_0 (
  ap_clk,
  ap_rst,
  ap_done,
  ap_idle,
  ap_ready,
  ap_start,
  A_mem_Addr_A,
  A_mem_Clk_A,
  A_mem_Din_A,
  A_mem_Dout_A,
  A_mem_EN_A,
  A_mem_Rst_A,
  A_mem_WEN_A,
  B_mem_Addr_A,
  B_mem_Clk_A,
  B_mem_Din_A,
  B_mem_Dout_A,
  B_mem_EN_A,
  B_mem_Rst_A,
  B_mem_WEN_A,
  C_mem_Addr_A,
  C_mem_Clk_A,
  C_mem_Din_A,
  C_mem_Dout_A,
  C_mem_EN_A,
  C_mem_Rst_A,
  C_mem_WEN_A
);

  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 ap_clk CLK" *)
  (* X_INTERFACE_MODE = "slave ap_clk" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_clk, ASSOCIATED_RESET ap_rst, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, CLK_DOMAIN , ASSOCIATED_BUSIF , ASSOCIATED_PORT , INSERT_VIP 0" *)
  input ap_clk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 ap_rst RST" *)
  (* X_INTERFACE_MODE = "slave ap_rst" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_rst, POLARITY ACTIVE_HIGH, INSERT_VIP 0" *)
  input ap_rst;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl done" *)
  (* X_INTERFACE_MODE = "slave ap_ctrl" *)
  output ap_done;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl idle" *)
  output ap_idle;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl ready" *)
  output ap_ready;
  (* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl start" *)
  input ap_start;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA ADDR" *)
  (* X_INTERFACE_MODE = "master A_mem_PORTA" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME A_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE, READ_WRITE_MODE " *)
  output [31:0]A_mem_Addr_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA CLK" *)
  output A_mem_Clk_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA DIN" *)
  output [7:0]A_mem_Din_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA DOUT" *)
  input [7:0]A_mem_Dout_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA EN" *)
  output A_mem_EN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA RST" *)
  output A_mem_Rst_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA WE" *)
  output A_mem_WEN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA ADDR" *)
  (* X_INTERFACE_MODE = "master B_mem_PORTA" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME B_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE, READ_WRITE_MODE " *)
  output [31:0]B_mem_Addr_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA CLK" *)
  output B_mem_Clk_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA DIN" *)
  output [7:0]B_mem_Din_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA DOUT" *)
  input [7:0]B_mem_Dout_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA EN" *)
  output B_mem_EN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA RST" *)
  output B_mem_Rst_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA WE" *)
  output B_mem_WEN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA ADDR" *)
  (* X_INTERFACE_MODE = "master C_mem_PORTA" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME C_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 16384, MEM_WIDTH 32, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE, READ_WRITE_MODE " *)
  output [31:0]C_mem_Addr_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA CLK" *)
  output C_mem_Clk_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA DIN" *)
  output [31:0]C_mem_Din_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA DOUT" *)
  input [31:0]C_mem_Dout_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA EN" *)
  output C_mem_EN_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA RST" *)
  output C_mem_Rst_A;
  (* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA WE" *)
  output [3:0]C_mem_WEN_A;

  // stub module has no contents

endmodule
