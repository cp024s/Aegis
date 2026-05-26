`timescale 1ns/1ps

`ifndef RR_ARBITER_SV
`define RR_ARBITER_SV

module rr_arbiter #(

    parameter int unsigned NUM_REQS = 4

)(

    input  logic                            clk,
    input  logic                            rst_n,

    // =========================================================================
    // Request Interface
    // =========================================================================

    input  logic [NUM_REQS-1:0]             req,

    // =========================================================================
    // Grant Control
    // =========================================================================

    input  logic                            grant_accept,

    // =========================================================================
    // Arbitration Result
    // =========================================================================

    output logic [NUM_REQS-1:0]             grant,
    output logic                            grant_valid,
    output logic [$clog2(NUM_REQS)-1:0]     grant_idx

);

    // =========================================================================
    // Local Parameters
    // =========================================================================

    localparam int unsigned IDX_WIDTH = (NUM_REQS > 1) ? $clog2(NUM_REQS) : 1;


    // =========================================================================
    // Rotation State
    // =========================================================================

    logic [IDX_WIDTH-1:0] rr_ptr_q;
    logic [IDX_WIDTH-1:0] rr_ptr_n;


    // =========================================================================
    // Combinational Arbitration
    // =========================================================================

    logic [NUM_REQS-1:0] grant_next;
    logic                grant_found;
    logic [IDX_WIDTH-1:0] grant_idx_next;
    logic [IDX_WIDTH:0] candidate_sum;
    logic [IDX_WIDTH-1:0] candidate;

    integer i;


    always_comb begin

        grant_next     = '0;
        grant_found    = 1'b0;
        grant_idx_next = '0;

        // ---------------------------------------------------------------------
        // Rotating Priority Search
        // ---------------------------------------------------------------------

        for (i = 0; i < NUM_REQS; i++) begin
            candidate_sum = {1'b0, rr_ptr_q} + (IDX_WIDTH+1)'(i);

            if (candidate_sum >= (IDX_WIDTH+1)'(NUM_REQS)) begin
                candidate = candidate_sum[IDX_WIDTH-1:0] - IDX_WIDTH'(NUM_REQS);
            end

            else begin

                candidate = candidate_sum[IDX_WIDTH-1:0];
            end


            if (!grant_found && req[candidate]) begin

                grant_next[candidate] = 1'b1;
                grant_found           = 1'b1;
                grant_idx_next        = candidate;
            end
        end
    end


    // =========================================================================
    // Output Assignment
    // =========================================================================
    assign grant       = grant_next;
    assign grant_valid = grant_found;
    assign grant_idx   = grant_idx_next;


    // =========================================================================
    // Next Rotation Pointer
    // =========================================================================
    always_comb begin

        rr_ptr_n = rr_ptr_q;

        if (grant_accept && grant_found) begin

            if (grant_idx_next == IDX_WIDTH'(NUM_REQS - 1)) begin
                rr_ptr_n = '0;
            end
            else begin
                rr_ptr_n = grant_idx_next + 1'b1;
            end
        end
    end


    // =========================================================================
    // Sequential State
    // =========================================================================

    always_ff @(posedge clk) begin

        if (!rst_n) begin

            rr_ptr_q <= '0;
        end

        else begin

            rr_ptr_q <= rr_ptr_n;
        end
    end


    // =========================================================================
    // Local Safety Assertions
    // =========================================================================

`ifndef SYNTHESIS

    // -------------------------------------------------------------------------
    // Grant Must Be Onehot
    // -------------------------------------------------------------------------

    property p_grant_onehot;

        @(posedge clk)
        disable iff (!rst_n)

        $onehot0(grant);
    endproperty

    assert property (p_grant_onehot)
    else begin
        $error("rr_arbiter: multiple grants detected");
    end


    // -------------------------------------------------------------------------
    // Valid Grant Requires Request
    // -------------------------------------------------------------------------

    property p_grant_requires_request;

        @(posedge clk)
        disable iff (!rst_n)

        grant_valid |-> req[grant_idx];
    endproperty

    assert property (p_grant_requires_request)
    else begin
        $error("rr_arbiter: grant issued without request");
    end


    // -------------------------------------------------------------------------
    // Grant Index Must Match Grant Vector
    // -------------------------------------------------------------------------

    property p_grant_index_matches;

        @(posedge clk)
        disable iff (!rst_n)

        grant_valid |-> grant[grant_idx];
    endproperty

    assert property (p_grant_index_matches)
    else begin
        $error("rr_arbiter: grant index mismatch detected");
    end

`endif


endmodule : rr_arbiter

`endif

