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

    logic                    skid_valid_q;

    logic [DATA_WIDTH-1:0]   skid_data_q;


    // =========================================================================
    // Internal Handshake Signals
    // =========================================================================

    logic input_fire;
    logic output_fire;


    // =========================================================================
    // Ready Logic
    // =========================================================================
    //
    // Upstream may proceed when:
    //  - skid register is empty
    //  - OR downstream is consuming current output
    //
    // This safely breaks combinational ready chains.
    //
    // =========================================================================

    assign in_ready =
        !skid_valid_q || out_ready;


    // =========================================================================
    // Output Path
    // =========================================================================

    assign out_valid =
        skid_valid_q ? 1'b1 : in_valid;

    assign out_data =
        skid_valid_q ? skid_data_q : in_data;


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

            skid_valid_q <= 1'b0;
            skid_data_q  <= '0;

        end

        else begin

            // -----------------------------------------------------------------
            // Capture Skidded Transaction
            // -----------------------------------------------------------------
            //
            // Store incoming transfer if:
            //  - upstream successfully transfers
            //  - downstream cannot consume
            //
            // -----------------------------------------------------------------

            if (input_fire && !output_fire) begin

                skid_valid_q <= 1'b1;
                skid_data_q  <= in_data;

            end

            // -----------------------------------------------------------------
            // Release Buffered Transaction
            // -----------------------------------------------------------------

            else if (output_fire) begin

                skid_valid_q <= 1'b0;

            end

        end

    end


    // =========================================================================
    // Local Safety Assertions
    // =========================================================================

`ifndef SYNTHESIS

    // -------------------------------------------------------------------------
    // Buffered Output Must Remain Stable Under Stall
    // -------------------------------------------------------------------------

    property p_stable_when_stalled;

        @(posedge clk)
        disable iff (!rst_n)

        (out_valid && !out_ready)
        |=> (out_valid &&
             $stable(out_data));

    endproperty

    assert property (p_stable_when_stalled)
    else begin
        $error("skid_buffer: output changed during stall");
    end


    // -------------------------------------------------------------------------
    // Buffered State Requires Valid Output
    // -------------------------------------------------------------------------

    property p_buffered_state_visible;

        @(posedge clk)
        disable iff (!rst_n)

        skid_valid_q |-> out_valid;

    endproperty

    assert property (p_buffered_state_visible)
    else begin
        $error("skid_buffer: hidden buffered transaction detected");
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
        $error("skid_buffer: unknown output detected");
    end

`endif


endmodule : skid_buffer

`endif
