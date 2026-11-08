-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2024 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2024.2 (win64) Build 5239630 Fri Nov 08 22:35:27 MST 2024
-- Date        : Wed Jul  8 17:30:58 2026
-- Host        : ece-d4000-kazi running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode synth_stub
--               D:/Users/kmejbaulislam/Documents/Research/Systolic_array/final_OS_systolic_array/Systolic_array_final.xpr/Systolic_array_final/Systolic_array_final.runs/systolic_64x64_0_synth_1/systolic_64x64_0_stub.vhdl
-- Design      : systolic_64x64_0
-- Purpose     : Stub declaration of top-level module interface
-- Device      : xc7a100tftg256-1
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity systolic_64x64_0 is
  Port ( 
    ap_clk : in STD_LOGIC;
    ap_rst : in STD_LOGIC;
    ap_done : out STD_LOGIC;
    ap_idle : out STD_LOGIC;
    ap_ready : out STD_LOGIC;
    ap_start : in STD_LOGIC;
    A_mem_Addr_A : out STD_LOGIC_VECTOR ( 31 downto 0 );
    A_mem_Clk_A : out STD_LOGIC;
    A_mem_Din_A : out STD_LOGIC_VECTOR ( 7 downto 0 );
    A_mem_Dout_A : in STD_LOGIC_VECTOR ( 7 downto 0 );
    A_mem_EN_A : out STD_LOGIC;
    A_mem_Rst_A : out STD_LOGIC;
    A_mem_WEN_A : out STD_LOGIC;
    B_mem_Addr_A : out STD_LOGIC_VECTOR ( 31 downto 0 );
    B_mem_Clk_A : out STD_LOGIC;
    B_mem_Din_A : out STD_LOGIC_VECTOR ( 7 downto 0 );
    B_mem_Dout_A : in STD_LOGIC_VECTOR ( 7 downto 0 );
    B_mem_EN_A : out STD_LOGIC;
    B_mem_Rst_A : out STD_LOGIC;
    B_mem_WEN_A : out STD_LOGIC;
    C_mem_Addr_A : out STD_LOGIC_VECTOR ( 31 downto 0 );
    C_mem_Clk_A : out STD_LOGIC;
    C_mem_Din_A : out STD_LOGIC_VECTOR ( 31 downto 0 );
    C_mem_Dout_A : in STD_LOGIC_VECTOR ( 31 downto 0 );
    C_mem_EN_A : out STD_LOGIC;
    C_mem_Rst_A : out STD_LOGIC;
    C_mem_WEN_A : out STD_LOGIC_VECTOR ( 3 downto 0 )
  );

  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of systolic_64x64_0 : entity is "systolic_64x64_0,systolic_64x64,{}";
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of systolic_64x64_0 : entity is "systolic_64x64_0,systolic_64x64,{x_ipProduct=Vivado 2024.2,x_ipVendor=xilinx.com,x_ipLibrary=hls,x_ipName=systolic_64x64,x_ipVersion=1.0,x_ipCoreRevision=2114687887,x_ipLanguage=VERILOG,x_ipSimLanguage=MIXED}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of systolic_64x64_0 : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of systolic_64x64_0 : entity is "HLS";
  attribute hls_module : string;
  attribute hls_module of systolic_64x64_0 : entity is "yes";
end systolic_64x64_0;

architecture stub of systolic_64x64_0 is
  attribute syn_black_box : boolean;
  attribute black_box_pad_pin : string;
  attribute syn_black_box of stub : architecture is true;
  attribute black_box_pad_pin of stub : architecture is "ap_clk,ap_rst,ap_done,ap_idle,ap_ready,ap_start,A_mem_Addr_A[31:0],A_mem_Clk_A,A_mem_Din_A[7:0],A_mem_Dout_A[7:0],A_mem_EN_A,A_mem_Rst_A,A_mem_WEN_A,B_mem_Addr_A[31:0],B_mem_Clk_A,B_mem_Din_A[7:0],B_mem_Dout_A[7:0],B_mem_EN_A,B_mem_Rst_A,B_mem_WEN_A,C_mem_Addr_A[31:0],C_mem_Clk_A,C_mem_Din_A[31:0],C_mem_Dout_A[31:0],C_mem_EN_A,C_mem_Rst_A,C_mem_WEN_A[3:0]";
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of ap_clk : signal is "xilinx.com:signal:clock:1.0 ap_clk CLK";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of ap_clk : signal is "slave";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of ap_clk : signal is "XIL_INTERFACENAME ap_clk, ASSOCIATED_RESET ap_rst, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of ap_rst : signal is "xilinx.com:signal:reset:1.0 ap_rst RST";
  attribute X_INTERFACE_MODE of ap_rst : signal is "slave";
  attribute X_INTERFACE_PARAMETER of ap_rst : signal is "XIL_INTERFACENAME ap_rst, POLARITY ACTIVE_HIGH, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of ap_done : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl done";
  attribute X_INTERFACE_MODE of ap_done : signal is "slave";
  attribute X_INTERFACE_INFO of ap_idle : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl idle";
  attribute X_INTERFACE_INFO of ap_ready : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl ready";
  attribute X_INTERFACE_INFO of ap_start : signal is "xilinx.com:interface:acc_handshake:1.0 ap_ctrl start";
  attribute X_INTERFACE_INFO of A_mem_Addr_A : signal is "xilinx.com:interface:bram:1.0 A_mem_PORTA ADDR";
  attribute X_INTERFACE_MODE of A_mem_Addr_A : signal is "master";
  attribute X_INTERFACE_PARAMETER of A_mem_Addr_A : signal is "XIL_INTERFACENAME A_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE";
  attribute X_INTERFACE_INFO of A_mem_Clk_A : signal is "xilinx.com:interface:bram:1.0 A_mem_PORTA CLK";
  attribute X_INTERFACE_INFO of A_mem_Din_A : signal is "xilinx.com:interface:bram:1.0 A_mem_PORTA DIN";
  attribute X_INTERFACE_INFO of A_mem_Dout_A : signal is "xilinx.com:interface:bram:1.0 A_mem_PORTA DOUT";
  attribute X_INTERFACE_INFO of A_mem_EN_A : signal is "xilinx.com:interface:bram:1.0 A_mem_PORTA EN";
  attribute X_INTERFACE_INFO of A_mem_Rst_A : signal is "xilinx.com:interface:bram:1.0 A_mem_PORTA RST";
  attribute X_INTERFACE_INFO of A_mem_WEN_A : signal is "xilinx.com:interface:bram:1.0 A_mem_PORTA WE";
  attribute X_INTERFACE_INFO of B_mem_Addr_A : signal is "xilinx.com:interface:bram:1.0 B_mem_PORTA ADDR";
  attribute X_INTERFACE_MODE of B_mem_Addr_A : signal is "master";
  attribute X_INTERFACE_PARAMETER of B_mem_Addr_A : signal is "XIL_INTERFACENAME B_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 4096, MEM_WIDTH 8, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE";
  attribute X_INTERFACE_INFO of B_mem_Clk_A : signal is "xilinx.com:interface:bram:1.0 B_mem_PORTA CLK";
  attribute X_INTERFACE_INFO of B_mem_Din_A : signal is "xilinx.com:interface:bram:1.0 B_mem_PORTA DIN";
  attribute X_INTERFACE_INFO of B_mem_Dout_A : signal is "xilinx.com:interface:bram:1.0 B_mem_PORTA DOUT";
  attribute X_INTERFACE_INFO of B_mem_EN_A : signal is "xilinx.com:interface:bram:1.0 B_mem_PORTA EN";
  attribute X_INTERFACE_INFO of B_mem_Rst_A : signal is "xilinx.com:interface:bram:1.0 B_mem_PORTA RST";
  attribute X_INTERFACE_INFO of B_mem_WEN_A : signal is "xilinx.com:interface:bram:1.0 B_mem_PORTA WE";
  attribute X_INTERFACE_INFO of C_mem_Addr_A : signal is "xilinx.com:interface:bram:1.0 C_mem_PORTA ADDR";
  attribute X_INTERFACE_MODE of C_mem_Addr_A : signal is "master";
  attribute X_INTERFACE_PARAMETER of C_mem_Addr_A : signal is "XIL_INTERFACENAME C_mem_PORTA, MASTER_TYPE BRAM_CTRL, MEM_SIZE 16384, MEM_WIDTH 32, MEM_ADDRESS_MODE BYTE_ADDRESS, READ_LATENCY 1, MEM_ECC NONE";
  attribute X_INTERFACE_INFO of C_mem_Clk_A : signal is "xilinx.com:interface:bram:1.0 C_mem_PORTA CLK";
  attribute X_INTERFACE_INFO of C_mem_Din_A : signal is "xilinx.com:interface:bram:1.0 C_mem_PORTA DIN";
  attribute X_INTERFACE_INFO of C_mem_Dout_A : signal is "xilinx.com:interface:bram:1.0 C_mem_PORTA DOUT";
  attribute X_INTERFACE_INFO of C_mem_EN_A : signal is "xilinx.com:interface:bram:1.0 C_mem_PORTA EN";
  attribute X_INTERFACE_INFO of C_mem_Rst_A : signal is "xilinx.com:interface:bram:1.0 C_mem_PORTA RST";
  attribute X_INTERFACE_INFO of C_mem_WEN_A : signal is "xilinx.com:interface:bram:1.0 C_mem_PORTA WE";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of stub : architecture is "systolic_64x64,Vivado 2024.2";
begin
end;
