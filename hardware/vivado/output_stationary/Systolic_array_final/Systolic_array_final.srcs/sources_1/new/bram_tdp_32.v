// True dual-port 32-bit BRAM with byte write enables.
// Port A: systolic IP  |  Port B: host
module bram_tdp_32 #(
    parameter ADDR_W = 12,
    parameter DEPTH  = 4096
)(
    input  wire                clk,
    // Port A (systolic IP)
    input  wire                en_a,
    input  wire [3:0]          we_a,
    input  wire [ADDR_W-1:0]   addr_a,
    input  wire [31:0]         din_a,
    output reg  [31:0]         dout_a,
    // Port B (host)
    input  wire                en_b,
    input  wire [3:0]          we_b,
    input  wire [ADDR_W-1:0]   addr_b,
    input  wire [31:0]         din_b,
    output reg  [31:0]         dout_b
);
    (* ram_style = "block" *) reg [31:0] mem [0:DEPTH-1];

    always @(posedge clk) begin
        if (en_a) begin
            if (we_a[0]) mem[addr_a][7:0]   <= din_a[7:0];
            if (we_a[1]) mem[addr_a][15:8]  <= din_a[15:8];
            if (we_a[2]) mem[addr_a][23:16] <= din_a[23:16];
            if (we_a[3]) mem[addr_a][31:24] <= din_a[31:24];
            dout_a <= mem[addr_a];
        end
    end

    always @(posedge clk) begin
        if (en_b) begin
            if (we_b[0]) mem[addr_b][7:0]   <= din_b[7:0];
            if (we_b[1]) mem[addr_b][15:8]  <= din_b[15:8];
            if (we_b[2]) mem[addr_b][23:16] <= din_b[23:16];
            if (we_b[3]) mem[addr_b][31:24] <= din_b[31:24];
            dout_b <= mem[addr_b];
        end
    end
endmodule
