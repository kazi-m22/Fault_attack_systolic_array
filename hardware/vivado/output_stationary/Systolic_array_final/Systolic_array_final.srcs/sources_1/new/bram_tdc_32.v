module bram_sdp_32 (
    input  wire        clk,

    // Write port
    input  wire        en_w,
    input  wire        we_w,
    input  wire [11:0] addr_w,
    input  wire [31:0] din_w,

    // Read port
    input  wire        en_r,
    input  wire [11:0] addr_r,
    output reg  [31:0] dout_r
);

(* ram_style = "block" *) reg [31:0] ram [0:4095];

always @(posedge clk) begin
    if (en_w && we_w)
        ram[addr_w] <= din_w;

    if (en_r)
        dout_r <= ram[addr_r];
end

endmodule