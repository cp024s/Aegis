`timescale 1ns/1ps

`ifndef SKID_BUFFER_SV
`define SKID_BUFFER_SV

module skid_buffer #(

    parameter int unsigned DATA_WIDTH = 64

)(

    input  logic                    clk,
    input  logic                    rst_n,

    // =========================================================================
    // Upstream Interface
    // =========================================================================

    input  logic                    in_valid,
    output logic                    in_ready,
    input  logic [DATA_WIDTH-1:0]   in_data,

    // =========================================================================
    // Downstream Interface
    // =========================================================================

    output logic                    out_valid,
    input  logic                    out_ready,
    output logic [DATA_WIDTH-1:0]   out_data

);

    // =========================================================================
    // Internal Storage
    // =========================================================================

    logic                  valid_q;
    logic [DATA_WIDTH-1:0] data_q;


    // =========================================================================
    // Interface Control
    // =========================================================================

    assign in_ready =
        !valid_q || out_ready;

    assign out_valid =
        valid_q;

    assign out_data =
        data_q;


    // =========================================================================
    // Sequential Logic
    // =========================================================================

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            valid_q <= 1'b0;
            data_q  <= '0;

        end

        else begin

            // -------------------------------------------------------------
            // Simultaneous dequeue + enqueue
            // -------------------------------------------------------------
            //
            // If downstream consumes current entry and upstream provides
            // another one immediately, preserve valid ownership.
            //
            // -------------------------------------------------------------

            if (in_ready) begin

                valid_q <= in_valid;

                if (in_valid) begin

                    data_q <= in_data;

                end

            end

        end

    end


    // =========================================================================
    // Assertions
    // =========================================================================

`ifndef SYNTHESIS

    // -------------------------------------------------------------------------
    // Data stability during continuous stall
    // -------------------------------------------------------------------------

    property p_stable_when_stalled;

        @(posedge clk)
        disable iff (!rst_n)

        (out_valid && !out_ready &&
         $past(out_valid && !out_ready))
        |-> $stable(out_data);

    endproperty

    assert property (p_stable_when_stalled)
    else begin
        $error("skid_buffer: output changed during stall");
    end


    // -------------------------------------------------------------------------
    // Valid persistence under stall
    // -------------------------------------------------------------------------

    property p_valid_persistence;

        @(posedge clk)
        disable iff (!rst_n)

        (out_valid && !out_ready)
        |=> out_valid;

    endproperty

    assert property (p_valid_persistence)
    else begin

        $error("skid_buffer: valid dropped before acceptance");

    end


    // -------------------------------------------------------------------------
    // No unknown payload propagation
    // -------------------------------------------------------------------------

    property p_no_x_when_valid;

        @(posedge clk)
        disable iff (!rst_n)

        out_valid |-> !$isunknown(out_data);

    endproperty

    assert property (p_no_x_when_valid)
    else begin
        $error("skid_buffer: unknown output detected");
    end

`endif


endmodule : skid_buffer

`endif

