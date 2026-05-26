`ifndef FIFO_TB_SV
`define FIFO_TB_SV

`timescale 1ns/1ps

module fifo_tb;

    // =========================================================================
    // Parameters
    // =========================================================================

    localparam int unsigned DATA_WIDTH = 64;
    localparam int unsigned DEPTH      = 16;


    // =========================================================================
    // Clock / Reset
    // =========================================================================

    logic clk;
    logic rst_n;


    // =========================================================================
    // DUT Interface Signals
    // =========================================================================

    logic                    wr_valid;
    logic                    wr_ready;

    logic [DATA_WIDTH-1:0]   wr_data;

    logic                    rd_ready;
    logic                    rd_valid;

    logic [DATA_WIDTH-1:0]   rd_data;

    logic                    full;
    logic                    empty;

    logic                    almost_full;
    logic                    almost_empty;

    logic [$clog2(DEPTH+1)-1:0] occupancy;


    // =========================================================================
    // Scoreboard
    // =========================================================================

    logic [DATA_WIDTH-1:0] expected_queue [$];

    logic [DATA_WIDTH-1:0] expected_data;


    // =========================================================================
    // DUT
    // =========================================================================

    sync_fifo #(

        .DATA_WIDTH      (DATA_WIDTH),
        .DEPTH           (DEPTH),
        .FALLTHROUGH_MODE(1'b0)

    ) u_sync_fifo (

        .clk             (clk),
        .rst_n           (rst_n),

        .wr_valid        (wr_valid),
        .wr_ready        (wr_ready),
        .wr_data         (wr_data),

        .rd_ready        (rd_ready),
        .rd_valid        (rd_valid),
        .rd_data         (rd_data),

        .full            (full),
        .empty           (empty),

        .almost_full     (almost_full),
        .almost_empty    (almost_empty),

        .occupancy       (occupancy)

    );


    // =========================================================================
    // Clock Generator
    // =========================================================================

    clock_reset_gen #(

        .CLK_PERIOD  (10ns),
        .RESET_CYCLES(10)

    ) u_clock_reset_gen (

        .clk   (clk),
        .rst_n (rst_n)

    );


    // =========================================================================
    // Write Task
    // =========================================================================

    task automatic fifo_write (

        input logic [DATA_WIDTH-1:0] data

    );

        begin

            wr_valid = 1'b1;
            wr_data  = data;

            // -------------------------------------------------------------
            // Wait for successful transfer
            // -------------------------------------------------------------

            while (!(wr_valid && wr_ready)) begin
                @(posedge clk);
            end

            @(posedge clk);

            wr_valid = 1'b0;
            wr_data  = '0;

            expected_queue.push_back(data);

        end

    endtask


    // =========================================================================
    // Read Task
    // =========================================================================

    task automatic fifo_read;

        begin

            rd_ready = 1'b1;

            // -------------------------------------------------------------
            // Wait for successful transfer
            // -------------------------------------------------------------

            while (!(rd_valid && rd_ready)) begin
                @(posedge clk);
            end

            expected_data = expected_queue.pop_front();

            @(posedge clk);

            assert (rd_data == expected_data)
            else begin

                $error("fifo_tb: data mismatch exp=0x%0h got=0x%0h",
                       expected_data,
                       rd_data);

                $fatal;

            end

            rd_ready = 1'b0;

        end

    endtask

    // =========================================================================
    // Test Sequence
    // =========================================================================

    initial begin

        wr_valid = 1'b0;
        wr_data  = '0;

        rd_ready = 1'b0;

        wait(rst_n);

        $display("[TB] Starting FIFO verification...");


        // ---------------------------------------------------------------------
        // Test 1: Single Push/Pop
        // ---------------------------------------------------------------------

        $display("[TB] Test 1: Single push/pop");

        fifo_write(64'h1111222233334444);
        fifo_read();


        // ---------------------------------------------------------------------
        // Test 2: Multi-entry FIFO Ordering
        // ---------------------------------------------------------------------

        $display("[TB] Test 2: FIFO ordering");

        fifo_write(64'hAAAA000000000001);
        fifo_write(64'hAAAA000000000002);
        fifo_write(64'hAAAA000000000003);

        fifo_read();
        fifo_read();
        fifo_read();


        // ---------------------------------------------------------------------
        // Test 3: FIFO Fill
        // ---------------------------------------------------------------------

        $display("[TB] Test 3: FIFO fill");

        for (int i = 0; i < DEPTH; i++) begin

            fifo_write(64'h1000 + 64'(i));

        end

        assert(full)
        else begin

            $error("fifo_tb: FIFO full flag not asserted");
            $fatal;

        end


        // ---------------------------------------------------------------------
        // Test 4: FIFO Drain
        // ---------------------------------------------------------------------

        $display("[TB] Test 4: FIFO drain");

        for (int i = 0; i < DEPTH; i++) begin

            fifo_read();

        end

        assert(empty)
        else begin

            $error("fifo_tb: FIFO empty flag not asserted");
            $fatal;

        end


        // ---------------------------------------------------------------------
        // Test 5: Wraparound
        // ---------------------------------------------------------------------

        $display("[TB] Test 5: Pointer wraparound");

        for (int i = 0; i < (DEPTH * 2); i++) begin

            fifo_write(64'hABC00000 + 64'(i));
            fifo_read();

        end


        // ---------------------------------------------------------------------
        // Test Complete
        // ---------------------------------------------------------------------

        $display("[TB] FIFO verification PASSED");

        repeat (10) @(posedge clk);

        $finish;

    end


    // =========================================================================
    // Wave Dump
    // =========================================================================

    initial begin

        $dumpfile("build/waves/fifo_tb.vcd");
        $dumpvars(0, fifo_tb);

    end


endmodule : fifo_tb

`endif

