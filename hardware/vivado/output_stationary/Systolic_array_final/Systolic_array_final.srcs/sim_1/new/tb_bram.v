`timescale 1ns/1ps

module tb_bram_tdc_32;

    reg         clka;
    reg         clkb;
    reg         ena;
    reg         enb;
    reg         wea;
    reg         web;
    reg [15:0]  addra;
    reg [15:0]  addrb;
    reg [31:0]  dia;
    reg [31:0]  dib;
    wire [31:0] doa;
    wire [31:0] dob;

    bram_tdc_32 dut (
        .clka (clka),
        .clkb (clkb),
        .ena  (ena),
        .enb  (enb),
        .wea  (wea),
        .web  (web),
        .addra(addra),
        .addrb(addrb),
        .dia  (dia),
        .dib  (dib),
        .doa  (doa),
        .dob  (dob)
    );

    // Clock A: 10 ns period
    initial clka = 0;
    always #5 clka = ~clka;

    // Clock B: 14 ns period
    initial clkb = 0;
    always #7 clkb = ~clkb;

    initial begin
        // init
        ena   = 0;
        enb   = 0;
        wea   = 0;
        web   = 0;
        addra = 0;
        addrb = 0;
        dia   = 0;
        dib   = 0;

        // wait a little
        #20;

        // -------------------------
        // Port A write
        // -------------------------
        @(posedge clka);
        ena   <= 1;
        wea   <= 1;
        addra <= 16'h0004;
        dia   <= 32'hDEADBEEF;

        @(posedge clka);
        wea   <= 0;

        // Port A read back
        @(posedge clka);
        ena   <= 1;
        addra <= 16'h0004;

        @(posedge clka);
        $display("Port A read @ addr 0x0004 = 0x%08X", doa);
        if (doa !== 32'hDEADBEEF)
            $display("ERROR: Port A read mismatch");

        // -------------------------
        // Port B write
        // -------------------------
        @(posedge clkb);
        enb   <= 1;
        web   <= 1;
        addrb <= 16'h0010;
        dib   <= 32'h12345678;

        @(posedge clkb);
        web   <= 0;

        // Port B read back
        @(posedge clkb);
        enb   <= 1;
        addrb <= 16'h0010;

        @(posedge clkb);
        $display("Port B read @ addr 0x0010 = 0x%08X", dob);
        if (dob !== 32'h12345678)
            $display("ERROR: Port B read mismatch");

        // -------------------------
        // Cross-port read
        // A reads what B wrote
        // -------------------------
        @(posedge clka);
        ena   <= 1;
        wea   <= 0;
        addra <= 16'h0010;

        @(posedge clka);
        $display("Port A cross-read @ addr 0x0010 = 0x%08X", doa);
        if (doa !== 32'h12345678)
            $display("ERROR: Port A cross-read mismatch");

        // B reads what A wrote
        @(posedge clkb);
        enb   <= 1;
        web   <= 0;
        addrb <= 16'h0004;

        @(posedge clkb);
        $display("Port B cross-read @ addr 0x0004 = 0x%08X", dob);
        if (dob !== 32'hDEADBEEF)
            $display("ERROR: Port B cross-read mismatch");

        // -------------------------
        // Simultaneous writes to different addresses
        // -------------------------
        fork
            begin
                @(posedge clka);
                ena   <= 1;
                wea   <= 1;
                addra <= 16'h0020;
                dia   <= 32'hAAAAAAAA;
                @(posedge clka);
                wea   <= 0;
            end
            begin
                @(posedge clkb);
                enb   <= 1;
                web   <= 1;
                addrb <= 16'h0021;
                dib   <= 32'h55555555;
                @(posedge clkb);
                web   <= 0;
            end
        join

        // verify simultaneous writes
        @(posedge clka);
        addra <= 16'h0020;
        wea   <= 0;
        @(posedge clka);
        $display("Port A read @ addr 0x0020 = 0x%08X", doa);
        if (doa !== 32'hAAAAAAAA)
            $display("ERROR: addr 0x0020 mismatch");

        @(posedge clkb);
        addrb <= 16'h0021;
        web   <= 0;
        @(posedge clkb);
        $display("Port B read @ addr 0x0021 = 0x%08X", dob);
        if (dob !== 32'h55555555)
            $display("ERROR: addr 0x0021 mismatch");

        $display("Testbench finished");
        #20;
        $finish;
    end

endmodule