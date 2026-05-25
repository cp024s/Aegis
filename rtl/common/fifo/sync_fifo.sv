`timescale 1ns/1ps

`ifndef SYNC_FIFO_SV
`define SYNC_FIFO_SV

module sync_fifo #(

    parameter int unsigned DATA_WIDTH = 64,
    parameter int unsigned DEPTH      = 8,

    parameter bit FALLTHROUGH_MODE    = 1'b0

)(

    input  logic                          clk,
    input  logic                          rst_n,

    // =========================================================================
    // Write Interface
    // =========================================================================

    input  logic                          wr_valid,
    output logic                          wr_ready,

    input  logic [DATA_WIDTH-1:0]         wr_data,

    // =========================================================================
    // Read Interface
    // =========================================================================

    input  logic                          rd_ready,
    output logic                          rd_valid,

    output logic [DATA_WIDTH-1:0]         rd_data,

    // =========================================================================
    // Status Outputs
    // =========================================================================

    output logic                          full,
    output logic                          empty,

    output logic                          almost_full,
    output logic                          almost_empty,

    output logic [$clog2(DEPTH+1)-1:0]   occupancy

);

    // =========================================================================
    // Local Parameters
    // =========================================================================

    localparam int unsigned PTR_WIDTH =
        (DEPTH > 1) ? $clog2(DEPTH) : 1;

    localparam int unsigned COUNT_WIDTH =
        $clog2(DEPTH + 1);


    // =========================================================================
    // Storage Array
    // =========================================================================

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];


    // =========================================================================
    // State Registers
    // =========================================================================

    logic [PTR_WIDTH-1:0] wr_ptr_q;
    logic [PTR_WIDTH-1:0] rd_ptr_q;

    logic [COUNT_WIDTH-1:0] count_q;


    // =========================================================================
    // Handshake Signals
    // =========================================================================

    logic wr_fire;
    logic rd_fire;


    // =========================================================================
    // Status Logic
    // =========================================================================

    assign full =
        (count_q == COUNT_WIDTH'(DEPTH));

    assign empty =
        (count_q == 0);

    assign almost_full =
        (count_q >= COUNT_WIDTH'(DEPTH - 1));

    assign almost_empty =
        (count_q <= COUNT_WIDTH'(1));

    assign occupancy =
        count_q;


    // =========================================================================
    // Interface Handshake
    // =========================================================================

    assign wr_ready =
        !full;

    assign rd_valid =
        !empty;

    assign wr_fire =
        wr_valid && wr_ready;

    assign rd_fire =
        rd_valid && rd_ready;


    // =========================================================================
    // Read Datapath
    // =========================================================================

    generate

        if (FALLTHROUGH_MODE) begin : gen_fallthrough

            assign rd_data =
                mem[rd_ptr_q];

        end

        else begin : gen_registered_output

            logic [DATA_WIDTH-1:0] rd_data_q;

            assign rd_data =
                rd_data_q;

            always_ff @(posedge clk) begin

                if (rd_fire) begin

                    rd_data_q <= mem[rd_ptr_q];

                end

            end

        end

    endgenerate


    // =========================================================================
    // Sequential Logic
    // =========================================================================

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            wr_ptr_q <= '0;
            rd_ptr_q <= '0;

            count_q  <= '0;

        end

        else begin

            // -----------------------------------------------------------------
            // Write Path
            // -----------------------------------------------------------------

            if (wr_fire) begin

                mem[wr_ptr_q] <= wr_data;

                if (wr_ptr_q == PTR_WIDTH'(DEPTH - 1)) begin

                    wr_ptr_q <= '0;

                end

                else begin

                    wr_ptr_q <= wr_ptr_q + 1'b1;

                end

            end


            // -----------------------------------------------------------------
            // Read Pointer Advance
            // -----------------------------------------------------------------

            if (rd_fire) begin

                if (rd_ptr_q == PTR_WIDTH'(DEPTH - 1)) begin

                    rd_ptr_q <= '0;

                end

                else begin

                    rd_ptr_q <= rd_ptr_q + 1'b1;

                end

            end


            // -----------------------------------------------------------------
            // Occupancy Tracking
            // -----------------------------------------------------------------

            unique case ({wr_fire, rd_fire})

                2'b10: begin

                    count_q <= count_q + 1'b1;

                end

                2'b01: begin

                    count_q <= count_q - 1'b1;

                end

                default: begin

                    count_q <= count_q;

                end

            endcase

        end

    end


    // =========================================================================
    // Local Safety Assertions
    // =========================================================================

`ifndef SYNTHESIS

    // -------------------------------------------------------------------------
    // Overflow Protection
    // -------------------------------------------------------------------------

    property p_no_overflow;

        @(posedge clk)
        disable iff (!rst_n)

        !(wr_valid && full);

    endproperty

    assert property (p_no_overflow)
    else begin

        $error("sync_fifo: overflow detected");

    end


    // -------------------------------------------------------------------------
    // Underflow Protection
    // -------------------------------------------------------------------------

    property p_no_underflow;

        @(posedge clk)
        disable iff (!rst_n)

        !(rd_fire && empty);

    endproperty

    assert property (p_no_underflow)
    else begin

        $error("sync_fifo: underflow detected");

    end


    // -------------------------------------------------------------------------
    // Occupancy Bounds
    // -------------------------------------------------------------------------

    property p_occupancy_legal;

        @(posedge clk)
        disable iff (!rst_n)

        (count_q <= COUNT_WIDTH'(DEPTH))

    endproperty

    assert property (p_occupancy_legal)
    else begin

        $error("sync_fifo: illegal occupancy detected");

    end


    // -------------------------------------------------------------------------
    // Simultaneous Read/Write Stability
    // -------------------------------------------------------------------------

    property p_simultaneous_rw_stable;

        @(posedge clk)
        disable iff (!rst_n)

        (wr_fire && rd_fire)
        |=> (count_q == $past(count_q));

    endproperty

    assert property (p_simultaneous_rw_stable)
    else begin

        $error("sync_fifo: simultaneous read/write occupancy corruption");

    end

`endif


endmodule : sync_fifo

`endif
