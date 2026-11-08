/* 
ChipWhisperer Artix Target - Example of connections between example registers
and rest of system.

Copyright (c) 2016-2020, NewAE Technology Inc.
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted without restriction. Note that modules within
the project may have additional restrictions, please carefully inspect
additional licenses.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR
ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

The views and conclusions contained in the software and documentation are those
of the authors and should not be interpreted as representing official policies,
either expressed or implied, of NewAE Technology Inc.
*/

`include "cw305_aes_defines.v"
`timescale 1ns / 1ps
`default_nettype none 

module cw305_top #(
    parameter pBYTECNT_SIZE = 7,
    parameter pADDR_WIDTH = 21,
    parameter pPT_WIDTH = `PT_WIDTH,
    parameter pCT_WIDTH = `CT_WIDTH,
    parameter pKEY_WIDTH = `KEY_WIDTH
)(
    // USB Interface
    input wire                          usb_clk,        // Clock
    output wire [`DEBUG_WIDTH - 1:0]                  debug,
`ifdef SS2_WRAPPER
    output wire                         usb_clk_buf,    // if needed by parent module
    input  wire [7:0]                   usb_data,
    output wire [7:0]                   usb_dout,
`else
    inout wire [7:0]                    usb_data,       // Data for write/read
`endif
    input wire [pADDR_WIDTH-1:0]        usb_addr,       // Address
    input wire                          usb_rdn,        // !RD, low when addr valid for read
    input wire                          usb_wrn,        // !WR, low when data+addr valid for write
    input wire                          usb_cen,        // !CE, active low chip enable
    input wire                          usb_trigger,    // High when trigger requested

    // Buttons/LEDs on Board
    input wire                          j16_sel,        // DIP switch J16
    input wire                          k16_sel,        // DIP switch K16
    input wire                          k15_sel,        // DIP switch K15
    input wire                          l14_sel,        // DIP Switch L14
    input wire                          pushbutton,     // Pushbutton SW4, connected to R1, used here as reset
    output wire                         led1,           // red LED
    output wire                         led2,           // green LED
    output wire                         led3,           // blue LED

    // PLL
    input wire                          pll_clk1,       //PLL Clock Channel #1
    //input wire                        pll_clk2,       //PLL Clock Channel #2 (unused in this example)

    // 20-Pin Connector Stuff
    output wire                         tio_trigger,
    output wire                         tio_clkout,
    input  wire                         tio_clkin

    // Block Interface to Crypto Core
`ifdef USE_BLOCK_INTERFACE
   ,output wire                         crypto_clk,
    output wire                         crypto_rst,
    output wire [pPT_WIDTH-1:0]         crypto_textout,
    output wire [pKEY_WIDTH-1:0]        crypto_keyout,
    input  wire [pCT_WIDTH-1:0]         crypto_cipherin,
    output wire                         crypto_start,
    input wire                          crypto_ready,
    input wire                          crypto_done,
    input wire                          crypto_busy,
    input wire                          crypto_idle
`endif
    );

`ifndef SS2_WRAPPER
    wire usb_clk_buf;
    wire [7:0] usb_dout;
    assign usb_data = isout? usb_dout : 8'bZ;
`endif

    wire [pKEY_WIDTH-1:0] crypt_key;
    wire [pPT_WIDTH-1:0] crypt_textout;
    wire [pCT_WIDTH-1:0] crypt_cipherin;
    wire [`B_DATA_WIDTH-1:0] dob, dib;
    wire [`B_CTRL_REG_WIDTH-1:0] b_ctrl;
    wire [`MYREG_WIDTH-1:0] myreg1;
    wire [`MYREG_WIDTH-1:0] myreg2;
    wire [`MYREG_WIDTH-1:0] myreg3;
    wire [`ADDRESS_REG_WIDTH-1:0] address_reg;
    wire [`STATUS_REG_WIDTH-1:0] status_reg;
    wire crypt_init;
    wire crypt_ready;
    wire crypt_start;
    wire crypt_done;
    wire crypt_busy;

    wire isout;
    wire [pADDR_WIDTH-pBYTECNT_SIZE-1:0] reg_address;
    wire [pBYTECNT_SIZE-1:0] reg_bytecnt;
    wire reg_addrvalid;
    wire [7:0] write_data;
    wire [7:0] read_data;
    wire reg_read;
    wire reg_write;
    wire [4:0] clk_settings;
    wire crypt_clk;    

    wire resetn = pushbutton;
    wire reset = !resetn;


    // USB CLK Heartbeat
    reg [24:0] usb_timer_heartbeat;
    always @(posedge usb_clk_buf) usb_timer_heartbeat <= usb_timer_heartbeat +  25'd1;
    assign led1 = usb_timer_heartbeat[24];

    // CRYPT CLK Heartbeat
    reg [22:0] crypt_clk_heartbeat;
    always @(posedge crypt_clk) crypt_clk_heartbeat <= crypt_clk_heartbeat +  23'd1;
    assign led2 = crypt_clk_heartbeat[22];


    cw305_usb_reg_fe #(
       .pBYTECNT_SIZE           (pBYTECNT_SIZE),
       .pADDR_WIDTH             (pADDR_WIDTH)
    ) U_usb_reg_fe (
       .rst                     (reset),
       .usb_clk                 (usb_clk_buf), 
       .usb_din                 (usb_data), 
       .usb_dout                (usb_dout), 
       .usb_rdn                 (usb_rdn), 
       .usb_wrn                 (usb_wrn),
       .usb_cen                 (usb_cen),
       .usb_alen                (1'b0),                 // unused
       .usb_addr                (usb_addr),
       .usb_isout               (isout), 
       .reg_address             (reg_address), 
       .reg_bytecnt             (reg_bytecnt), 
       .reg_datao               (write_data), 
       .reg_datai               (read_data),
       .reg_read                (reg_read), 
       .reg_write               (reg_write), 
       .reg_addrvalid           (reg_addrvalid)
    );


    cw305_reg_aes #(
       .pBYTECNT_SIZE           (pBYTECNT_SIZE),
       .pADDR_WIDTH             (pADDR_WIDTH),
       .pPT_WIDTH               (pPT_WIDTH),
       .pCT_WIDTH               (pCT_WIDTH),
       .pKEY_WIDTH              (pKEY_WIDTH)
    ) U_reg_aes (
       .reset_i                 (reset),
       .crypto_clk              (crypt_clk),
       .usb_clk                 (usb_clk_buf), 
       .reg_address             (reg_address[pADDR_WIDTH-pBYTECNT_SIZE-1:0]), 
       .reg_bytecnt             (reg_bytecnt), 
       .read_data               (read_data), 
       .write_data              (write_data),
       .reg_read                (reg_read), 
       .reg_write               (reg_write), 
       .reg_addrvalid           (reg_addrvalid),

       .exttrigger_in           (usb_trigger),

       .I_textout               ({pPT_WIDTH{1'b0}}),   // unused
       .I_cipherout             (crypt_cipherin),
       .I_ready                 (crypt_ready),
       .I_done                  (crypt_done),
       .I_busy                  (crypt_busy),

       .O_clksettings           (clk_settings),
       .O_user_led              (),
       .O_key                   (crypt_key),
       .O_textin                (crypt_textout),
       .O_cipherin              (),                     // unused
       .O_myreg1                (myreg1),
       .O_myreg2                (myreg2),
       .O_myreg3                (myreg3),
       .O_address_reg           (address_reg),
       .O_status_reg            (status_reg),
       .O_b_data_o              (dob),
       .O_b_data_in              (dib),
       .O_b_ctrl_reg            (b_ctrl),
       .O_start                 (crypt_start)
    );

 

`ifdef ICE40
    assign usb_clk_buf = usb_clk;
    assign crypt_clk = usb_clk;
    assign tio_clkout = usb_clk;
`else
    clocks U_clocks (
       .usb_clk                 (usb_clk),
       .usb_clk_buf             (usb_clk_buf),
       .I_j16_sel               (j16_sel),
       .I_k16_sel               (k16_sel),
       .I_clock_reg             (clk_settings),
       .I_cw_clkin              (tio_clkin),
       .I_pll_clk1              (pll_clk1),
       .O_cw_clkout             (tio_clkout),
       .O_cryptoclk             (crypt_clk)
    );
`endif



  // Block interface is used by the IP Catalog. If you are using block-based
  // design define USE_BLOCK_INTERFACE.
`ifdef USE_BLOCK_INTERFACE
    assign crypto_clk = crypt_clk;
    assign crypto_rst = crypt_init;
    assign crypto_keyout = crypt_key;
    assign crypto_textout = crypt_textout;
    assign crypt_cipherin = crypto_cipherin;
    assign crypto_start = crypt_start;
    assign crypt_ready = crypto_ready;
    assign crypt_done = crypto_done;
    assign crypt_busy = crypto_busy;
    assign tio_trigger = ~crypto_idle;
`endif

  // START CRYPTO MODULE CONNECTIONS
  // The following can have your crypto module inserted.
  // This is an example of the Google Vault AES module.
  // You can use the ILA to view waveforms if needed, which
  // requires an external USB-JTAG adapter (such as Xilinx Platform
  // Cable USB).



   wire aes_clk;
   wire [pKEY_WIDTH-1:0] aes_key;
   wire [pPT_WIDTH-1:0] aes_pt;
   wire [pCT_WIDTH-1:0] aes_ct;
   wire aes_load;
   wire aes_busy;
   wire ftc_fault_flag;
   wire ftc_sample_valid;
   wire [3:0] ftc_lvt_code;
   wire [3:0] ftc_hvt_code;
   wire [3:0] ftc_diff_code;
   wire [3:0] ftc_baseline_lvt_code;
   wire [3:0] ftc_baseline_hvt_code;
   wire [3:0] ftc_baseline_diff_code;
   wire [3:0] ftc_selected_baseline_lvt;
   wire [3:0] ftc_selected_baseline_hvt;
   wire [3:0] ftc_selected_baseline_diff;
   wire [3:0] ftc_selected_threshold_lvt;
   wire [3:0] ftc_selected_threshold_hvt;
   wire [3:0] ftc_selected_threshold_diff;
   wire ftc_monitor_en;
   reg  [7:0] ftc_warmup_count;
   wire [15:0] ftc_debug_live_word;
   wire [15:0] ftc_debug_baseline_word;
   wire [15:0] ftc_debug_mux_word;
   reg  [3:0] ftc_lvt_code_sticky;
   reg  [3:0] ftc_hvt_code_sticky;
   reg  [3:0] ftc_diff_code_sticky;
   reg        ftc_fault_sticky;
   
   
   wire [`DEBUG_WIDTH-1:0] dut_debug;
   
    


   localparam DEBUG_SHOW_FTC          = 1'b1;
   localparam FTC_DEBUG_SHOW_BASELINE = 1'b0;
   localparam ENABLE_DUT              = 1'b0;
   
   
   
   assign aes_clk = crypt_clk;
   assign aes_key = crypt_key;
   assign aes_pt = crypt_textout;
   assign crypt_cipherin = aes_ct;
   assign aes_load = crypt_start;
//   assign aes_load = crypt_start & ~ftc_fault_flag;
   assign crypt_ready = 1'b1;
   assign crypt_done = ~aes_busy;
   assign crypt_busy = aes_busy;


   //----------Simulated profiles for 20Mhz----------------
//   localparam [3:0] FTC_20MHZ_BASELINE_LVT   = 4'd10;
//   localparam [3:0] FTC_20MHZ_BASELINE_HVT   = 4'd3;
//   localparam [3:0] FTC_20MHZ_BASELINE_DIFF  = 4'd7;
//   localparam [3:0] FTC_20MHZ_THRESHOLD_LVT  = 4'd1;
//   localparam [3:0] FTC_20MHZ_THRESHOLD_HVT  = 4'd1;
//   localparam [3:0] FTC_20MHZ_THRESHOLD_DIFF = 4'd1;

//   assign ftc_selected_baseline_lvt   = FTC_20MHZ_BASELINE_LVT;
//   assign ftc_selected_baseline_hvt   = FTC_20MHZ_BASELINE_HVT;
//   assign ftc_selected_baseline_diff  = FTC_20MHZ_BASELINE_DIFF;
//   assign ftc_selected_threshold_lvt  = FTC_20MHZ_THRESHOLD_LVT;
//   assign ftc_selected_threshold_hvt  = FTC_20MHZ_THRESHOLD_HVT;
//   assign ftc_selected_threshold_diff = FTC_20MHZ_THRESHOLD_DIFF;

//----------Simulated profiles for 50Mhz----------------
//   localparam [3:0] FTC_50MHZ_BASELINE_LVT   = 4'd10;
//   localparam [3:0] FTC_50MHZ_BASELINE_HVT   = 4'd4;
//   localparam [3:0] FTC_50MHZ_BASELINE_DIFF  = 4'd6;
//   localparam [3:0] FTC_50MHZ_THRESHOLD_LVT  = 4'd1;
//   localparam [3:0] FTC_50MHZ_THRESHOLD_HVT  = 4'd1;
//   localparam [3:0] FTC_50MHZ_THRESHOLD_DIFF = 4'd1;

//   assign ftc_selected_baseline_lvt   = FTC_50MHZ_BASELINE_LVT;
//   assign ftc_selected_baseline_hvt   = FTC_50MHZ_BASELINE_HVT;
//   assign ftc_selected_baseline_diff  = FTC_50MHZ_BASELINE_DIFF;
//   assign ftc_selected_threshold_lvt  = FTC_50MHZ_THRESHOLD_LVT;
//   assign ftc_selected_threshold_hvt  = FTC_50MHZ_THRESHOLD_HVT;
//   assign ftc_selected_threshold_diff = FTC_50MHZ_THRESHOLD_DIFF;

//for 100 MHZ
   localparam [3:0] FTC_100MHZ_BASELINE_LVT   = 4'd15;
   localparam [3:0] FTC_100MHZ_BASELINE_HVT   = 4'd0;
   localparam [3:0] FTC_100MHZ_BASELINE_DIFF  = 4'd15;
   localparam [3:0] FTC_100MHZ_THRESHOLD_LVT  = 4'd2;
   localparam [3:0] FTC_100MHZ_THRESHOLD_HVT  = 4'd15;
   localparam [3:0] FTC_100MHZ_THRESHOLD_DIFF = 4'd2;

   assign ftc_selected_baseline_lvt   = FTC_100MHZ_BASELINE_LVT;
   assign ftc_selected_baseline_hvt   = FTC_100MHZ_BASELINE_HVT;
   assign ftc_selected_baseline_diff  = FTC_100MHZ_BASELINE_DIFF;
   assign ftc_selected_threshold_lvt  = FTC_100MHZ_THRESHOLD_LVT;
   assign ftc_selected_threshold_hvt  = FTC_100MHZ_THRESHOLD_HVT;
   assign ftc_selected_threshold_diff = FTC_100MHZ_THRESHOLD_DIFF;

   // Monitoring starts only after a short warmup interval. 
   assign ftc_monitor_en = (ftc_warmup_count == 8'hff);

   
  (*DONT_TOUCH = "yes"*) ftc_sensor #(
       .NUM_TAPS(16),
       .CODE_W(4),
       .LVT_LUTS_PER_TAP(1),
       .HVT_LUTS_PER_TAP(2),
       .SAMPLE_DIV(1),
       .SAMPLE_DELAY_STAGES(10)
   ) U_ftc_sensor (
       .clk_in             (aes_clk),
       .rst_n              (resetn),
       .monitor_en         (ftc_monitor_en),
       .baseline_lvt_in    (ftc_selected_baseline_lvt),
       .baseline_hvt_in    (ftc_selected_baseline_hvt),
       .baseline_diff_in   (ftc_selected_baseline_diff),
       .lvt_threshold_in   (ftc_selected_threshold_lvt),
       .hvt_threshold_in   (ftc_selected_threshold_hvt),
       .diff_threshold_in  (ftc_selected_threshold_diff),
       .fault_flag         (ftc_fault_flag),
       .sample_valid       (ftc_sample_valid),
       .lvt_code           (ftc_lvt_code),
       .hvt_code           (ftc_hvt_code),
       .diff_code          (ftc_diff_code),
       .baseline_lvt_code  (ftc_baseline_lvt_code),
       .baseline_hvt_code  (ftc_baseline_hvt_code),
       .baseline_diff_code (ftc_baseline_diff_code),
       .lvt_sampled        (),
       .hvt_sampled        ()
   );

   
   always @(posedge aes_clk or posedge reset) begin
       if (reset) begin
           ftc_warmup_count <= 8'd0;
       end else if (ftc_warmup_count != 8'hff) begin
           ftc_warmup_count <= ftc_warmup_count + 8'd1;
       end
   end
   
   always @(posedge aes_clk or posedge reset) begin
    if (reset) begin
        ftc_lvt_code_sticky  <= 4'd0;
        ftc_hvt_code_sticky  <= 4'd0;
        ftc_diff_code_sticky <= 4'd0;
        ftc_fault_sticky     <= 1'b0;
    end else if (ftc_fault_flag && !ftc_fault_sticky) begin
        ftc_lvt_code_sticky  <= ftc_lvt_code;
        ftc_hvt_code_sticky  <= ftc_hvt_code;
        ftc_diff_code_sticky <= ftc_diff_code;
        ftc_fault_sticky     <= 1'b1;
    end
end
   
   
//      assign ftc_debug_live_word = {
//       2'b00,
//       ftc_sample_valid,
//       ftc_fault_flag,
//       ftc_diff_code,
//       ftc_hvt_code,
//       ftc_lvt_code
//   };
   
   assign ftc_debug_live_word = ftc_fault_sticky ? {
       2'b00,
       ftc_sample_valid,
       ftc_fault_sticky,
       ftc_diff_code_sticky,
       ftc_hvt_code_sticky,
       ftc_lvt_code_sticky
   } : {
       2'b00,
       ftc_sample_valid,
       ftc_fault_flag,
       ftc_diff_code,
       ftc_hvt_code,
       ftc_lvt_code
   };
   
   
      assign ftc_debug_baseline_word = {
       4'b0000,
       ftc_baseline_diff_code,
       ftc_baseline_hvt_code,
       ftc_baseline_lvt_code
   };

   assign ftc_debug_mux_word = FTC_DEBUG_SHOW_BASELINE ?
                               ftc_debug_baseline_word :
                               ftc_debug_live_word;

   generate
       if (`DEBUG_WIDTH >= 16) begin : gen_debug_16bit_mux
           assign debug = DEBUG_SHOW_FTC ? ftc_debug_mux_word : dut_debug[`DEBUG_WIDTH-1:0];
       end else begin : gen_debug_narrow
           assign debug = DEBUG_SHOW_FTC ? ftc_debug_mux_word[`DEBUG_WIDTH-1:0]
                                         : dut_debug[`DEBUG_WIDTH-1:0];
       end
   endgenerate
   
   
    /*
   aes_core aes_core (
       .clk             (aes_clk),
       .load_i          (aes_load),
       //.key_i           ({aes_key, 128'h0}),
       .key_i           (256'h0),
       //.key_i           (256'hffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff),
       //.key_i           (256'h001122334455667799aabbccddeeff001122334455667799aabbccddeeff),
       .data_i          (aes_pt),
       .size_i          (2'd2), 
       .dec_i           (1'b0),//enc mode
       .data_o          (aes_ct),
       .busy_o          (aes_busy)
   ); */


//(*DONT_TOUCH = "true"*) bram_sdp_32 dut( 
//        .clk (aes_clk),
//        .en_w (aes_pt[2]),
//        .we_w  (aes_pt[2]),
//        .addr_w (aes_pt[15:4]),
//        .din_w  (dib),
//        .en_r  (aes_pt[1]),
//        .addr_r (aes_pt[15:4]),
//        .dout_r  (crypt_cipherin[31:0])
//    );

//  assign debug[0] = aes_clk;
//  assign debug[1] = C_mem_WEN_A;
//  assign debug[2] = C_mem_EN_A;
  
  
  
//wire temp;

//assign temp = aes_pt[2] || aes_pt[1];
//    bram_tdp_32 #(
//    .ADDR_W(12),
//    .DEPTH(4096)
//) bramC (
//    .clk   (aes_clk),
//    .en_a  (aes_pt[2]),
//    .we_a  (aes_pt[2]),
//    .addr_a(aes_pt[15:4]),
//    .din_a (dib),
//    .en_b  (aes_pt[1]),
//    .addr_b(aes_pt[15:4]),
//    .dout_b(crypt_cipherin[31:0])
//);
 

    
    
//   // Example AES Core
//   dut DUT(
//       .clk         (aes_clk),
//       .clk_skewed  (aes_clk),
//       .rst_n       (resetn),
//       .i_text      (aes_pt),
//       .key         (aes_key),
//       .load_i      (aes_load),
//       .o_text      (aes_ct),
//       .busy_o      (aes_busy),
//       .myreg1      (myreg1),
//       .myreg2      (myreg2),
//       .myreg3      (myreg3),
//       .address_reg (address_reg),
//       .status_reg  (status_reg),
//       .debug       ()
//   ); 
   //assign aes_ct = resetn;
//   assign tio_trigger = aes_busy;
//   assign led3 = aes_busy;

generate
       if (ENABLE_DUT) begin : gen_full_dut
           dut DUT(
               .clk         (aes_clk),
               .clk_skewed  (aes_clk),
               .rst_n       (resetn),
               .i_text      (aes_pt),
               .key         (aes_key),
               .load_i      (aes_load),
               .o_text      (aes_ct),
               .busy_o      (aes_busy),
               .myreg1      (myreg1),
               .myreg2      (myreg2),
               .myreg3      (myreg3),
               .address_reg (address_reg),
               .status_reg  (status_reg),
               .debug       (dut_debug)
           );
       end else begin : gen_ftc_only_stub
           assign aes_ct    = {pCT_WIDTH{1'b0}};
           assign aes_busy  = 1'b0;
           assign dut_debug = {`DEBUG_WIDTH{1'b0}};
       end
   endgenerate

//   assign tio_trigger = aes_busy;
   assign tio_trigger = ENABLE_DUT ? aes_busy : ftc_fault_flag;
   assign led3 = ftc_fault_flag;


endmodule

`default_nettype wire

