// (c) Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// (c) Copyright 2022-2026 Advanced Micro Devices, Inc. All rights reserved.
// 
// This file contains confidential and proprietary information
// of AMD and is protected under U.S. and international copyright
// and other intellectual property laws.
// 
// DISCLAIMER
// This disclaimer is not a license and does not grant any
// rights to the materials distributed herewith. Except as
// otherwise provided in a valid license issued to you by
// AMD, and to the maximum extent permitted by applicable
// law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
// WITH ALL FAULTS, AND AMD HEREBY DISCLAIMS ALL WARRANTIES
// AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
// BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
// INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
// (2) AMD shall not be liable (whether in contract or tort,
// including negligence, or under any other theory of
// liability) for any loss or damage of any kind or nature
// related to, arising under or in connection with these
// materials, including for any direct, or any indirect,
// special, incidental, or consequential loss or damage
// (including loss of data, profits, goodwill, or any type of
// loss or damage suffered as a result of any action brought
// by a third party) even if such damage or loss was
// reasonably foreseeable or AMD had been advised of the
// possibility of the same.
// 
// CRITICAL APPLICATIONS
// AMD products are not designed or intended to be fail-
// safe, or for use in any application requiring fail-safe
// performance, such as life-support or safety devices or
// systems, Class III medical devices, nuclear facilities,
// applications related to the deployment of airbags, or any
// other applications that could lead to death, personal
// injury, or severe property or environmental damage
// (individually and collectively, "Critical
// Applications"). Customer assumes the sole risk and
// liability of any use of AMD products in Critical
// Applications, subject only to applicable laws and
// regulations governing limitations on product liability.
// 
// THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
// PART OF THIS FILE AT ALL TIMES.
// 
// DO NOT MODIFY THIS FILE.


// IP VLNV: xilinx.com:hls:systolic_64x64:1.0
// IP Revision: 2114687887

`timescale 1ns/1ps

(* IP_DEFINITION_SOURCE = "HLS" *)
(* DowngradeIPIdentifiedWarnings = "yes" *)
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
(* X_INTERFACE_MODE = "slave" *)
(* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_clk, ASSOCIATED_RESET ap_rst, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0" *)
input wire ap_clk;
(* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 ap_rst RST" *)
(* X_INTERFACE_MODE = "slave" *)
(* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME ap_rst, POLARITY ACTIVE_HIGH, INSERT_VIP 0" *)
input wire ap_rst;
(* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl done" *)
(* X_INTERFACE_MODE = "slave" *)
output wire ap_done;
(* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl idle" *)
output wire ap_idle;
(* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl ready" *)
output wire ap_ready;
(* X_INTERFACE_INFO = "xilinx.com:interface:acc_handshake:1.0 ap_ctrl start" *)
input wire ap_start;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA ADDR" *)
(* X_INTERFACE_MODE = "master" *)
(* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME A_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE" *)
output wire [31 : 0] A_mem_Addr_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA CLK" *)
output wire A_mem_Clk_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA DIN" *)
output wire [7 : 0] A_mem_Din_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA DOUT" *)
input wire [7 : 0] A_mem_Dout_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA EN" *)
output wire A_mem_EN_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA RST" *)
output wire A_mem_Rst_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 A_mem_PORTA WE" *)
output wire A_mem_WEN_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA ADDR" *)
(* X_INTERFACE_MODE = "master" *)
(* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME B_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE" *)
output wire [31 : 0] B_mem_Addr_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA CLK" *)
output wire B_mem_Clk_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA DIN" *)
output wire [7 : 0] B_mem_Din_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA DOUT" *)
input wire [7 : 0] B_mem_Dout_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA EN" *)
output wire B_mem_EN_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA RST" *)
output wire B_mem_Rst_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 B_mem_PORTA WE" *)
output wire B_mem_WEN_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA ADDR" *)
(* X_INTERFACE_MODE = "master" *)
(* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME C_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 16384, MEM_WIDTH 32, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE" *)
output wire [31 : 0] C_mem_Addr_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA CLK" *)
output wire C_mem_Clk_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA DIN" *)
output wire [31 : 0] C_mem_Din_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA DOUT" *)
input wire [31 : 0] C_mem_Dout_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA EN" *)
output wire C_mem_EN_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA RST" *)
output wire C_mem_Rst_A;
(* X_INTERFACE_INFO = "xilinx.com:interface:bram:1.0 C_mem_PORTA WE" *)
output wire [3 : 0] C_mem_WEN_A;

(* SDX_KERNEL = "true" *)
(* SDX_KERNEL_TYPE = "hls" *)
(* SDX_KERNEL_SIM_INST = "" *)
  systolic_64x64 inst (
    .ap_clk(ap_clk),
    .ap_rst(ap_rst),
    .ap_done(ap_done),
    .ap_idle(ap_idle),
    .ap_ready(ap_ready),
    .ap_start(ap_start),
    .A_mem_Addr_A(A_mem_Addr_A),
    .A_mem_Clk_A(A_mem_Clk_A),
    .A_mem_Din_A(A_mem_Din_A),
    .A_mem_Dout_A(A_mem_Dout_A),
    .A_mem_EN_A(A_mem_EN_A),
    .A_mem_Rst_A(A_mem_Rst_A),
    .A_mem_WEN_A(A_mem_WEN_A),
    .B_mem_Addr_A(B_mem_Addr_A),
    .B_mem_Clk_A(B_mem_Clk_A),
    .B_mem_Din_A(B_mem_Din_A),
    .B_mem_Dout_A(B_mem_Dout_A),
    .B_mem_EN_A(B_mem_EN_A),
    .B_mem_Rst_A(B_mem_Rst_A),
    .B_mem_WEN_A(B_mem_WEN_A),
    .C_mem_Addr_A(C_mem_Addr_A),
    .C_mem_Clk_A(C_mem_Clk_A),
    .C_mem_Din_A(C_mem_Din_A),
    .C_mem_Dout_A(C_mem_Dout_A),
    .C_mem_EN_A(C_mem_EN_A),
    .C_mem_Rst_A(C_mem_Rst_A),
    .C_mem_WEN_A(C_mem_WEN_A)
  );
endmodule
