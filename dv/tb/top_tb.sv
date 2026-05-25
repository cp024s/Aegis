`ifndef TOP_TB_SV
`define TOP_TB_SV

`timescale 1ns/1ps

module top_tb;

    import mem_subsys_pkg::*;
    import cache_defs_pkg::*;
    import axi_pkg::*;
    import coherency_pkg::*;

    // =========================================================================
    // Clock / Reset
    // =========================================================================

    logic clk;
    logic rst_n;


    // =========================================================================
    // DUT Connections
    // =========================================================================

    logic         fifo_wr_valid;
    logic         fifo_wr_ready;

    logic [63:0]  fifo_wr_data;

    logic         fifo_rd_ready;
    logic         fifo_rd_valid;

    logic [63:0]  fifo_rd_data;

    logic         fifo_full;
    logic         fifo_empty;

    logic         fifo_almost_full;
    logic         fifo_almost_empty;

    logic [4:0]   fifo_occupancy;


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
    // DUT Instance
    // =========================================================================

    sync_fifo #(

        .DATA_WIDTH      (64),
        .DEPTH           (16),
        .FALLTHROUGH_MODE(1'b0)

    ) u_sync_fifo (

        .clk             (clk),
        .rst_n           (rst_n),

        .wr_valid        (fifo_wr_valid),
        .wr_ready        (fifo_wr_ready),
        .wr_data         (fifo_wr_data),

        .rd_ready        (fifo_rd_ready),
        .rd_valid        (fifo_rd_valid),
        .rd_data         (fifo_rd_data),

        .full            (fifo_full),
        .empty           (fifo_empty),

        .almost_full     (fifo_almost_full),
        .almost_empty    (fifo_almost_empty),

        .occupancy       (fifo_occupancy)

    );


    // =========================================================================
    // Stimulus
    // =========================================================================

    initial begin

        fifo_wr_valid = 1'b0;
        fifo_wr_data  = '0;

        fifo_rd_ready = 1'b0;

        wait(rst_n);

        @(posedge clk);

        // ---------------------------------------------------------------------
        // Push Transaction
        // ---------------------------------------------------------------------

        fifo_wr_valid = 1'b1;
        fifo_wr_data  = 64'hDEADBEEFCAFEBABE;

        @(posedge clk);

        fifo_wr_valid = 1'b0;

        // ---------------------------------------------------------------------
        // Pop Transaction
        // ---------------------------------------------------------------------

        repeat (2) @(posedge clk);

        wait(fifo_rd_valid);

        @(posedge clk);

        fifo_rd_ready = 1'b1;

        @(posedge clk);

        fifo_rd_ready = 1'b0;

        // ---------------------------------------------------------------------
        // End Simulation
        // ---------------------------------------------------------------------

        repeat (10) @(posedge clk);

        $finish;

    end


    // =========================================================================
    // Waveform Dump
    // =========================================================================

    initial begin

        $dumpfile("build/waves/top_tb.vcd");
        $dumpvars(0, top_tb);

    end


endmodule : top_tb

`endif
