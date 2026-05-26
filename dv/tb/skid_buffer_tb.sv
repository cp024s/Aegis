`ifndef SKID_BUFFER_TB_SV
`define SKID_BUFFER_TB_SV

`timescale 1ns/1ps

module skid_buffer_tb;

    // =========================================================================
    // Parameters
    // =========================================================================

    localparam int unsigned DATA_WIDTH = 64;
    localparam int unsigned NUM_TXNS   = 128;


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


    // =========================================================================
    // Scoreboard
    // =========================================================================

    logic [DATA_WIDTH-1:0] expected_queue [$];

    logic [DATA_WIDTH-1:0] expected_data;

    int unsigned sent_count;
    int unsigned recv_count;


    // =========================================================================
    // DUT
    // =========================================================================

    skid_buffer #(

        .DATA_WIDTH(DATA_WIDTH)

    ) u_skid_buffer (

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

        .CLK_PERIOD  (10ns),
        .RESET_CYCLES(10)

    ) u_clock_reset_gen (

        .clk   (clk),
        .rst_n (rst_n)

    );


    // =========================================================================
    // Upstream Driver
    // =========================================================================

    initial begin

        in_valid = 1'b0;
        in_data  = '0;

        sent_count = 0;

        wait(rst_n);

        $display("\033[0;36m[TB]\033[0m Starting skid buffer stimulus...");

        for (int i = 0; i < NUM_TXNS; i++) begin

            @(posedge clk);

            in_valid = 1'b1;
            in_data  = 64'h1000_0000 + 64'(i);

            // -------------------------------------------------------------
            // Hold VALID until accepted
            // -------------------------------------------------------------

            while (!(in_valid && in_ready)) begin
                @(posedge clk);
            end

            expected_queue.push_back(in_data);

            sent_count++;

        end

        @(posedge clk);

        in_valid = 1'b0;
        in_data  = '0;

    end


    // =========================================================================
    // Downstream Backpressure Generator
    // =========================================================================

    initial begin

        out_ready = 1'b0;

        wait(rst_n);

        forever begin

            @(posedge clk);

            // -------------------------------------------------------------
            // Randomized backpressure
            // -------------------------------------------------------------

            out_ready = $urandom_range(0, 1);

        end

    end

        // =========================================================================
    // Output Monitor / Scoreboard
    // =========================================================================

    always_ff @(posedge clk) begin

        if (rst_n) begin

            if (out_valid && out_ready) begin

                assert(expected_queue.size() > 0)
                else begin

                    $error("\033[0;31m[ERROR]\033[0m Unexpected output transaction");
                    $fatal;

                end

                expected_data = expected_queue.pop_front();

                assert(out_data == expected_data)
                else begin

                    $error("\033[0;31m[ERROR]\033[0m Data mismatch exp=0x%0h got=0x%0h",
                           expected_data,
                           out_data);

                    $fatal;

                end

                recv_count++;

                $display("\033[0;32m[PASS]\033[0m Received transaction %0d data=0x%0h",
                         recv_count,
                         out_data);

            end

        end

    end


    // =========================================================================
    // Completion Watchdog
    // =========================================================================

    initial begin

        recv_count = 0;

        wait(rst_n);

        wait(recv_count == NUM_TXNS);

        repeat (10) @(posedge clk);

        $display("\033[0;32m[PASS]\033[0m Skid buffer verification PASSED");

        $finish;

    end


    // =========================================================================
    // Timeout Protection
    // =========================================================================

    initial begin

        #1ms;

        $error("\033[0;31m[ERROR]\033[0m Skid buffer TB timeout");

        $fatal;

    end


    // =========================================================================
    // Wave Dump
    // =========================================================================

    initial begin

        $dumpfile("build/waves/skid_buffer_tb.vcd");
        $dumpvars(0, skid_buffer_tb);

    end


endmodule : skid_buffer_tb

`endif