`timescale 1ns/1ps

`ifndef PIPELINE_REG_TB_SV
`define PIPELINE_REG_TB_SV

module pipeline_reg_tb;

    // =========================================================================
    // Parameters
    // =========================================================================

    localparam int unsigned DATA_WIDTH = 64;


    // =========================================================================
    // Clock / Reset
    // =========================================================================

    logic clk;
    logic rst_n;


    // =========================================================================
    // DUT Interface
    // =========================================================================

    logic                    in_valid;
    logic                    in_ready;
    logic [DATA_WIDTH-1:0]   in_data;

    logic                    out_valid;
    logic                    out_ready;
    logic [DATA_WIDTH-1:0]   out_data;

    logic [DATA_WIDTH-1:0]   prev_out_data;


    // =========================================================================
    // DUT
    // =========================================================================

    pipeline_reg #(

        .DATA_WIDTH(DATA_WIDTH)

    ) u_pipeline_reg (

        .clk       (clk),
        .rst_n     (rst_n),

        .in_valid  (in_valid),
        .in_ready  (in_ready),
        .in_data   (in_data),

        .out_valid (out_valid),
        .out_ready (out_ready),
        .out_data  (out_data)

    );


    // =========================================================================
    // Clock / Reset Generator
    // =========================================================================

    clock_reset_gen #(

        .CLK_PERIOD   (10ns),
        .RESET_CYCLES (10)

    ) u_clock_reset_gen (

        .clk   (clk),
        .rst_n (rst_n)

    );


    // =========================================================================
    // Previous Output Tracking
    // =========================================================================

    always_ff @(posedge clk) begin

        prev_out_data <= out_data;

    end


    // =========================================================================
    // Main Test Sequence
    // =========================================================================

    initial begin

        in_valid  = 1'b0;
        in_data   = '0;

        out_ready = 1'b0;

        wait(rst_n);

        $display("\033[0;36m[TB]\033[0m Starting pipeline register verification...");

        @(posedge clk);


        // ---------------------------------------------------------------------
        // TEST1: Basic Transfer
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST1: basic transfer");

        in_valid  = 1'b1;
        in_data   = 64'h1111_0000;

        out_ready = 1'b1;

        @(posedge clk);

        assert (out_valid)
        else begin

            $error("[ERROR] out_valid not asserted");
            $fatal;

        end

        assert (out_data == 64'h1111_0000)
        else begin

            $error("[ERROR] incorrect output data");
            $fatal;

        end

        $display("\033[0;32m[PASS]\033[0m TEST1 passed");


        // ---------------------------------------------------------------------
        // TEST2: Downstream Stall
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST2: downstream stall");

        out_ready = 1'b0;

        @(posedge clk);

        assert (out_valid)
        else begin

            $error("[ERROR] valid dropped during stall");
            $fatal;

        end

        assert (!in_ready)
        else begin

            $error("[ERROR] in_ready asserted during stall");
            $fatal;

        end

        assert (out_data == prev_out_data)
        else begin

            $error("[ERROR] output changed during stall");
            $fatal;

        end

        $display("\033[0;32m[PASS]\033[0m TEST2 passed");


        // ---------------------------------------------------------------------
        // TEST3: Stall Recovery
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST3: stall recovery");

        out_ready = 1'b1;

        @(posedge clk);

        in_data = 64'h2222_0000;

        @(posedge clk);

        assert (out_valid)
        else begin

            $error("[ERROR] valid missing after recovery");
            $fatal;

        end

        assert (out_data == 64'h2222_0000)
        else begin

            $error("[ERROR] recovery output mismatch");
            $fatal;

        end

        $display("\033[0;32m[PASS]\033[0m TEST3 passed");


        // ---------------------------------------------------------------------
        // TEST4: Continuous Transfers
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST4: continuous traffic");

        out_ready = 1'b1;

        for (int i = 0; i < 16; i++) begin

            in_data = 64'h1000_0000 + 64'(i);

            @(posedge clk);

            assert (out_valid)
            else begin

                $error("[ERROR] continuous valid failure");
                $fatal;

            end

            assert (out_data == (64'h1000_0000 + 64'(i)))
            else begin

                $error("[ERROR] continuous transfer mismatch");
                $fatal;

            end

        end

        $display("\033[0;32m[PASS]\033[0m TEST4 passed");


        // ---------------------------------------------------------------------
        // TEST5: Alternating Backpressure
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST5: alternating backpressure");

        for (int i = 0; i < 12; i++) begin

            in_data = 64'hABC0_0000 + 64'(i);

            out_ready = logic'(i[0]);

            @(posedge clk);

            if (!out_ready) begin

                assert (out_data == prev_out_data)
                else begin

                    $error("[ERROR] unstable output during stall");
                    $fatal;

                end

            end

        end

        $display("\033[0;32m[PASS]\033[0m TEST5 passed");


        // ---------------------------------------------------------------------
        // TEST6: Bubble Injection
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST6: bubble propagation");

        in_valid = 1'b0;

        repeat (4) begin

            @(posedge clk);

            assert (!out_valid)
            else begin

                $error("[ERROR] unexpected valid during bubble");
                $fatal;

            end

        end

        $display("\033[0;32m[PASS]\033[0m TEST6 passed");


        // ---------------------------------------------------------------------
        // Finish
        // ---------------------------------------------------------------------

        $display("\033[0;32m[PASS]\033[0m pipeline register verification PASSED");

        $finish;

    end


    // =========================================================================
    // Timeout Protection
    // =========================================================================

    initial begin

        #2ms;

        $error("\033[0;31m[ERROR]\033[0m pipeline register TB timeout");

        $fatal;

    end


    // =========================================================================
    // Wave Dump
    // =========================================================================

    initial begin

        $dumpfile("build/waves/pipeline_reg_tb.vcd");
        $dumpvars(0, pipeline_reg_tb);

    end


endmodule : pipeline_reg_tb

`endif

