`timescale 1ns / 1ps
`default_nettype none


module ftc_sensor #(
    parameter integer NUM_TAPS            = 16,
    parameter integer CODE_W              = 4,
    parameter integer LVT_LUTS_PER_TAP    = 1,
    parameter integer HVT_LUTS_PER_TAP    = 2,
    parameter integer SAMPLE_DIV          = 8,
    parameter integer SAMPLE_DELAY_STAGES = 12
) (
    input  wire clk_in,
    input  wire rst_n,
    input  wire monitor_en,

    // Provisioned baseline profile for the active operating frequency.
    input  wire [CODE_W-1:0] baseline_lvt_in,
    input  wire [CODE_W-1:0] baseline_hvt_in,
    input  wire [CODE_W-1:0] baseline_diff_in,

    // Allowed error window around the provisioned baseline.
    input  wire [CODE_W-1:0] lvt_threshold_in,
    input  wire [CODE_W-1:0] hvt_threshold_in,
    input  wire [CODE_W-1:0] diff_threshold_in,

    output reg  fault_flag,
    output reg  sample_valid,

    // Live encoded outputs.
    output reg  [CODE_W-1:0] lvt_code,
    output reg  [CODE_W-1:0] hvt_code,
    output reg  [CODE_W-1:0] diff_code,

    // Forward the currently selected trusted baseline for observability.
    output wire [CODE_W-1:0] baseline_lvt_code,
    output wire [CODE_W-1:0] baseline_hvt_code,
    output wire [CODE_W-1:0] baseline_diff_code,

    // Raw sampled delay-line state for deeper debugging if needed.
    output reg  [NUM_TAPS-1:0] lvt_sampled,
    output reg  [NUM_TAPS-1:0] hvt_sampled
);

    // Total delay stages present in each sensing branch.
    localparam integer LVT_STAGES = NUM_TAPS * LVT_LUTS_PER_TAP;
    localparam integer HVT_STAGES = NUM_TAPS * HVT_LUTS_PER_TAP;

    // Divider state that spaces out sample events when SAMPLE_DIV > 1.
    reg [15:0] sample_div_ctr;
    reg        sample_arm;

    // Delay-line nodes. Stage 0 is driven directly by the monitored clock.
    (* keep = "true", dont_touch = "true" *) wire [LVT_STAGES:0] lvt_chain;
    (* keep = "true", dont_touch = "true" *) wire [HVT_STAGES:0] hvt_chain;

    // Observation taps captured when the internal sample pulse occurs.
    wire [NUM_TAPS-1:0] lvt_taps;
    wire [NUM_TAPS-1:0] hvt_taps;

    // Sampling branch derived from the same clock source, matching the paper's
    // one-clock concept.
    (* keep = "true", dont_touch = "true" *) wire [SAMPLE_DELAY_STAGES:0] sample_delay_chain;
    wire sample_source;
    wire sample_pulse;

    // Encoded live measurements.
    wire [CODE_W-1:0] lvt_code_next;
    wire [CODE_W-1:0] hvt_code_next;
    wire [CODE_W-1:0] diff_code_next;

    // Per-metric fault comparisons before combining them into one flag.
    wire lvt_fault;
    wire hvt_fault;
    wire diff_fault;

    // Expose the active baseline profile directly for readback/debug.
    assign baseline_lvt_code  = baseline_lvt_in;
    assign baseline_hvt_code  = baseline_hvt_in;
    assign baseline_diff_code = baseline_diff_in;

    // Launch the monitored runtime clock edge into both sensing branches.
    assign lvt_chain[0] = clk_in;
    assign hvt_chain[0] = clk_in;

    // Derive the internal sampling branch from the same source clock.
    assign sample_source = (SAMPLE_DIV == 1) ? clk_in : sample_arm;
    assign sample_delay_chain[0] = sample_source;
    assign sample_pulse = sample_delay_chain[SAMPLE_DELAY_STAGES];

    genvar gi;
    generate
        for (gi = 0; gi < LVT_STAGES; gi = gi + 1) begin : gen_lvt_chain
            // Short / fast branch used to emulate an LVT-like path.
            (* keep = "true", dont_touch = "true" *)
            LUT1 #(
                .INIT(2'b10)
            ) lvt_delay_lut (
                .I0(lvt_chain[gi]),
                .O(lvt_chain[gi + 1])
            );
        end

        for (gi = 0; gi < HVT_STAGES; gi = gi + 1) begin : gen_hvt_chain
            // Long / slow branch used to emulate an HVT-like path.
            (* keep = "true", dont_touch = "true" *)
            LUT1 #(
                .INIT(2'b10)
            ) hvt_delay_lut (
                .I0(hvt_chain[gi]),
                .O(hvt_chain[gi + 1])
            );
        end

        for (gi = 0; gi < SAMPLE_DELAY_STAGES; gi = gi + 1) begin : gen_sample_delay
            // Internal delay branch that determines the sample instant.
            (* keep = "true", dont_touch = "true" *)
            LUT1 #(
                .INIT(2'b10)
            ) sample_delay_lut (
                .I0(sample_delay_chain[gi]),
                .O(sample_delay_chain[gi + 1])
            );
        end

        for (gi = 0; gi < NUM_TAPS; gi = gi + 1) begin : gen_taps
            // One observation point per tap from each branch.
            assign lvt_taps[gi] = lvt_chain[(gi + 1) * LVT_LUTS_PER_TAP];
            assign hvt_taps[gi] = hvt_chain[(gi + 1) * HVT_LUTS_PER_TAP];
        end
    endgenerate

    // Encode the sampled tap vectors into compact integer-like values.
    assign lvt_code_next  = encode_last_one(lvt_sampled);
    assign hvt_code_next  = encode_last_one(hvt_sampled);
    assign diff_code_next = abs_diff(lvt_code_next, hvt_code_next);

    // Compare live codes to the provisioned baseline window.
    assign lvt_fault  = abs_diff(lvt_code_next, baseline_lvt_in)   > lvt_threshold_in;
    assign hvt_fault  = abs_diff(hvt_code_next, baseline_hvt_in)   > hvt_threshold_in;
    assign diff_fault = abs_diff(diff_code_next, baseline_diff_in) > diff_threshold_in;

    // Internal sample scheduler derived from the same external clock source.
    always @(posedge clk_in or negedge rst_n) begin
        if (!rst_n) begin
            sample_div_ctr <= 16'd0;
            sample_arm     <= 1'b0;
        end else if (SAMPLE_DIV == 1) begin
            sample_div_ctr <= 16'd0;
            sample_arm     <= 1'b0;
        end else if (sample_div_ctr == (SAMPLE_DIV - 1)) begin
            sample_div_ctr <= 16'd0;
            sample_arm     <= 1'b1;
        end else begin
            sample_div_ctr <= sample_div_ctr + 16'd1;
            sample_arm     <= 1'b0;
        end
    end

    // Capture the delay-line state at the generated sample instant.
    always @(posedge sample_pulse or negedge rst_n) begin
        if (!rst_n) begin
            fault_flag   <= 1'b0;
            sample_valid <= 1'b0;
            lvt_code     <= {CODE_W{1'b0}};
            hvt_code     <= {CODE_W{1'b0}};
            diff_code    <= {CODE_W{1'b0}};
            lvt_sampled  <= {NUM_TAPS{1'b0}};
            hvt_sampled  <= {NUM_TAPS{1'b0}};
        end else begin
           
            lvt_sampled  <= lvt_taps;
            hvt_sampled  <= hvt_taps;

            // Publish the encoded live measurement.
            lvt_code     <= lvt_code_next;
            hvt_code     <= hvt_code_next;
            diff_code    <= diff_code_next;
            sample_valid <= 1'b1;

            // Runtime monitoring only. Baseline is provisioned offline.
            if (monitor_en)
                fault_flag <= lvt_fault | hvt_fault | diff_fault;
            else
                fault_flag <= 1'b0;
        end
    end

    function [CODE_W-1:0] encode_last_one;
        input [NUM_TAPS-1:0] value;
        integer idx;
        begin
            encode_last_one = {CODE_W{1'b0}};
            for (idx = 0; idx < NUM_TAPS; idx = idx + 1) begin
                if (value[idx])
                    encode_last_one = idx[CODE_W-1:0];
            end
        end
    endfunction

    function [CODE_W-1:0] abs_diff;
        input [CODE_W-1:0] a;
        input [CODE_W-1:0] b;
        begin
            if (a >= b)
                abs_diff = a - b;
            else
                abs_diff = b - a;
        end
    endfunction

endmodule

`default_nettype wire
