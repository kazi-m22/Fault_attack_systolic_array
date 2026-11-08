//module bram_tdp_32 #(
//    parameter ADDR_W = 12,
//    parameter DEPTH  = 4096
//)(
//    input  wire                clk,
//    // Port A (Used by IP)
//    input  wire                en_a,
//    input  wire                   we_a,   // Byte-write enables
//    input  wire [ADDR_W-1:0]   addr_a,
//    input  wire [31:0]         din_a,
//    output reg  [31:0]         dout_a,

//    // Port B (Used by Host)
//    input  wire                en_b,
//    input  wire                   we_b,
//    input  wire [ADDR_W-1:0]   addr_b,
//    input  wire [31:0]         din_b,
//    output reg  [31:0]         dout_b
//);
//    (* ram_style = "block" *) reg [31:0] mem [0:DEPTH-1];

//    always @(posedge clk) begin
//        if (en_a) begin
//            if(we_a) mem[addr_a]<= din_a;
//            dout_a <= mem[addr_a];
//        end

//        if (en_b) begin
////            if (we_b) mem[addr_b] <= din_b;
//            dout_b <= mem[addr_b];
//        end
//    end
//endmodule


module bram_tdp_32 #(
    parameter ADDR_W = 12,
    parameter DEPTH  = 4096
)(
    input  wire              clk,

    // Port A: write-only
    input  wire              en_a,
    input  wire              we_a,
    input  wire [ADDR_W-1:0] addr_a,
    input  wire [31:0]       din_a,

    // Port B: read-only
    input  wire              en_b,
    input  wire [ADDR_W-1:0] addr_b,
    output reg  [31:0]       dout_b
);

    (* ram_style = "block" *) reg [31:0] mem [0:DEPTH-1];

    always @(posedge clk) begin
        if (en_a && we_a)
            mem[addr_a] <= din_a;

        if (en_b)
            dout_b <= mem[addr_b];
    end

endmodule
