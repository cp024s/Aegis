`ifndef RR_ARBITER_TB_SV
`define RR_ARBITER_TB_SV

`timescale 1ns/1ps

module rr_arbiter_tb;

    // =========================================================================
    // Parameters
    // =========================================================================
    localparam int unsigned NUM_REQS = 8;
    localparam int unsigned NUM_CYCLES = 1000;
    localparam int unsigned IDX_WIDTH = (NUM_REQS > 1) ? $clog2(NUM_REQS) : 1;

    // =========================================================================
    // Clock / Reset
    // =========================================================================
    logic clk;
    logic rst_n;

    // =========================================================================
    // DUT Interface
    // =========================================================================
    logic [NUM_REQS-1:0] req;
    logic                grant_accept;
    logic [NUM_REQS-1:0] grant;
    logic                grant_valid;
    logic [IDX_WIDTH-1:0] grant_idx;

    // =========================================================================
    // Fairness Tracking
    // =========================================================================
    int unsigned grant_count [NUM_REQS-1:0];
    int unsigned max_grant;
    int unsigned min_grant;

    // =========================================================================
    // DUT
    // =========================================================================
    rr_arbiter #(
        .NUM_REQS(NUM_REQS)
    ) u_rr_arbiter (
        .clk          (clk),
        .rst_n        (rst_n),
        .req          (req),
        .grant_accept (grant_accept),
        .grant        (grant),
        .grant_valid  (grant_valid),
        .grant_idx    (grant_idx)
    );


    // =========================================================================
    // Clock / Reset Generator
    // =========================================================================

    clock_reset_gen #(
        .CLK_PERIOD  (10ns),
        .RESET_CYCLES(10)
    ) u_clock_reset_gen (
        .clk   (clk),
        .rst_n (rst_n)
    );


    // =========================================================================
    // Randomized Request Generation
    // =========================================================================

    initial begin
        req          = '0;
        grant_accept = 1'b0;

        wait(rst_n);

        $display("\033[0;36m[TB]\033[0m Starting RR arbiter verification...");

        for (int cycle = 0; cycle < NUM_CYCLES; cycle++) begin

            @(posedge clk);

            // -------------------------------------------------------------
            // Randomized requester activity
            // -------------------------------------------------------------

            for (int i = 0; i < NUM_REQS; i++) begin
                req[i] = $urandom_range(0, 1);
            end

            // -------------------------------------------------------------
            // Randomized downstream acceptance
            // -------------------------------------------------------------

            grant_accept = $urandom_range(0, 1);

        end

        @(posedge clk);

        req          = '0;
        grant_accept = 1'b0;

    end


    // =========================================================================
    // Grant Integrity Checks
    // =========================================================================

    always_ff @(posedge clk) begin
        if (rst_n) begin
            if (grant_valid) begin

                // ---------------------------------------------------------
                // Onehot grant check
                // ---------------------------------------------------------

                assert ($onehot(grant))
                else begin

                    $error("\033[0;31m[ERROR]\033[0m Multiple grants detected");
                    $fatal;

                end

                // ---------------------------------------------------------
                // Granted requester must actually request
                // ---------------------------------------------------------

                assert (req[grant_idx])
                else begin

                    $error("\033[0;31m[ERROR]\033[0m Invalid grant issued");
                    $fatal;
                end
            end
        end
    end

    // =========================================================================
    // Fairness Tracking
    // =========================================================================

    always_ff @(posedge clk) begin

        if (rst_n) begin

            if (grant_valid && grant_accept) begin

                grant_count[grant_idx]++;

                $display("\033[0;32m[PASS]\033[0m Grant accepted idx=%0d count=%0d",
                         grant_idx,
                         grant_count[grant_idx]);

            end

        end

    end


    // =========================================================================
    // Fairness Evaluation
    // =========================================================================

    initial begin

        wait(rst_n);

        repeat (NUM_CYCLES + 50) @(posedge clk);

        max_grant = grant_count[0];
        min_grant = grant_count[0];

        for (int i = 1; i < NUM_REQS; i++) begin

            if (grant_count[i] > max_grant) begin
                max_grant = grant_count[i];
            end

            if (grant_count[i] < min_grant) begin
                min_grant = grant_count[i];
            end

        end

        // -------------------------------------------------------------
        // Simple fairness sanity check
        // -------------------------------------------------------------
        // Large imbalance likely indicates starvation or
        // broken rotation behavior.
        // -------------------------------------------------------------

        assert ((max_grant - min_grant) < (NUM_CYCLES / 4))
        else begin

            $error("\033[0;31m[ERROR]\033[0m Fairness imbalance detected");
            $fatal;

        end

        $display("\033[0;32m[PASS]\033[0m RR arbiter verification PASSED");

        $finish;

    end

    // =========================================================================
    // Timeout Protection
    // =========================================================================
    initial begin
        #2ms;
        $error("\033[0;31m[ERROR]\033[0m RR arbiter TB timeout");
        $fatal;

    end

    // =========================================================================
    // Wave Dump
    // =========================================================================
    initial begin
        $dumpfile("build/waves/rr_arbiter_tb.vcd");
        $dumpvars(0, rr_arbiter_tb);
    end

endmodule : rr_arbiter_tb

`endif
