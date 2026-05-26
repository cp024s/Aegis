`timescale 1ns/1ps

`ifndef PIPELINE_REG_SV
`define PIPELINE_REG_SV

module pipeline_reg #(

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
    // Internal State
    // =========================================================================

    logic                   valid_q;

    logic [DATA_WIDTH-1:0]  data_q;


    // =========================================================================
    // Handshake Signals
    // =========================================================================

    logic input_fire;
    logic output_fire;


    // =========================================================================
    // Ready Logic
    // =========================================================================
    //
    // Upstream may proceed when:
    //  - pipeline register is empty
    //  - OR downstream is consuming current entry
    //
    // This safely supports simultaneous dequeue + enqueue replacement.
    //
    // =========================================================================

    assign in_ready =
        !valid_q || out_ready;


    // =========================================================================
    // Output Assignment
    // =========================================================================

    assign out_valid =
        valid_q;

    assign out_data =
        data_q;


    // =========================================================================
    // Handshake Detection
    // =========================================================================

    assign input_fire =
        in_valid && in_ready;

    assign output_fire =
        out_valid && out_ready;


    // =========================================================================
    // Sequential Logic
    // =========================================================================

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            valid_q <= 1'b0;
            data_q  <= '0;

        end

        else begin

            // -----------------------------------------------------------------
            // Load / Replace Entry
            // -----------------------------------------------------------------
            //
            // Supports:
            //  - empty-stage insertion
            //  - simultaneous dequeue + enqueue replacement
            //
            // When downstream accepts current transaction and upstream
            // presents another valid transaction in same cycle,
            // ownership transfers atomically with no bubble.
            //
            // -----------------------------------------------------------------

            if (input_fire) begin

                valid_q <= 1'b1;
                data_q  <= in_data;

            end

            // -----------------------------------------------------------------
            // Drain Existing Entry
            // -----------------------------------------------------------------

            else if (output_fire) begin

                valid_q <= 1'b0;

            end

        end

    end


    // =========================================================================
    // Local Safety Assertions
    // =========================================================================

`ifndef SYNTHESIS

    // -------------------------------------------------------------------------
    // Output Must Remain Stable During Continuous Stall
    // -------------------------------------------------------------------------

    property p_output_stable_when_stalled;

        @(posedge clk)
        disable iff (!rst_n)

        (out_valid && !out_ready &&
         $past(out_valid && !out_ready))
        |-> $stable(out_data);

    endproperty

    assert property (p_output_stable_when_stalled)
    else begin

        $error("pipeline_reg: output changed during stall");

    end


    // -------------------------------------------------------------------------
    // Valid Output Requires Stored Entry
    // -------------------------------------------------------------------------

    property p_valid_requires_storage;

        @(posedge clk)
        disable iff (!rst_n)

        out_valid |-> valid_q;

    endproperty

    assert property (p_valid_requires_storage)
    else begin

        $error("pipeline_reg: invalid output state detected");

    end


    // -------------------------------------------------------------------------
    // No Unknown Output When Valid
    // -------------------------------------------------------------------------

    property p_no_x_when_valid;

        @(posedge clk)
        disable iff (!rst_n)

        out_valid |-> !$isunknown(out_data);

    endproperty

    assert property (p_no_x_when_valid)
    else begin

        $error("pipeline_reg: unknown output detected");

    end

`endif


endmodule : pipeline_reg

`endif

