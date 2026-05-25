`ifndef CACHE_RSP_IF_SV
`define CACHE_RSP_IF_SV

interface cache_rsp_if #(

    parameter int unsigned DATA_WIDTH = 64,
    parameter int unsigned ID_WIDTH   = 8

)(

    input logic clk,
    input logic rst_n

);

    import mem_subsys_pkg::*;
    import cache_defs_pkg::*;


    // =========================================================================
    // Response Channel
    // =========================================================================
    //
    // Cache owns:
    //  - rsp_valid
    //  - response payload
    //
    // Requester owns:
    //  - rsp_ready
    //
    // =========================================================================

    logic                    rsp_valid;
    logic                    rsp_ready;

    logic [ID_WIDTH-1:0]    rsp_id;

    cache_access_result_e   rsp_result;

    logic [DATA_WIDTH-1:0]  rsp_data;

    logic                   rsp_hit;

    logic                   rsp_replay_required;

    logic                   rsp_fault;

    logic                   rsp_poisoned;

    logic                   rsp_ordered;


    // =========================================================================
    // Replay Visibility
    // =========================================================================
    //
    // Replay behavior visibility only.
    //
    // NOT transport semantics.
    //
    // =========================================================================

    logic                   replay_valid;

    logic [ID_WIDTH-1:0]   replay_id;

    replay_cause_e         replay_cause;


    // =========================================================================
    // Pipeline Visibility Hooks
    // =========================================================================
    //
    // Debug/performance observability only.
    //
    // =========================================================================

    logic                   response_stall;

    logic                   response_killed;

    logic                   response_blocked;


    // =========================================================================
    // Requester Modport
    // =========================================================================

    modport requester (

        input  clk,
        input  rst_n,

        // ---------------------------------------------------------------------
        // Response Channel
        // ---------------------------------------------------------------------

        input  rsp_valid,
        output rsp_ready,

        input  rsp_id,
        input  rsp_result,
        input  rsp_data,

        input  rsp_hit,
        input  rsp_replay_required,
        input  rsp_fault,
        input  rsp_poisoned,
        input  rsp_ordered,

        // ---------------------------------------------------------------------
        // Replay Visibility
        // ---------------------------------------------------------------------

        input  replay_valid,
        input  replay_id,
        input  replay_cause,

        // ---------------------------------------------------------------------
        // Pipeline Visibility
        // ---------------------------------------------------------------------

        input  response_stall,
        input  response_killed,
        input  response_blocked

    );


    // =========================================================================
    // Cache Modport
    // =========================================================================

    modport cache (

        input  clk,
        input  rst_n,

        // ---------------------------------------------------------------------
        // Response Channel
        // ---------------------------------------------------------------------

        output rsp_valid,
        input  rsp_ready,

        output rsp_id,
        output rsp_result,
        output rsp_data,

        output rsp_hit,
        output rsp_replay_required,
        output rsp_fault,
        output rsp_poisoned,
        output rsp_ordered,

        // ---------------------------------------------------------------------
        // Replay Visibility
        // ---------------------------------------------------------------------

        output replay_valid,
        output replay_id,
        output replay_cause,

        // ---------------------------------------------------------------------
        // Pipeline Visibility
        // ---------------------------------------------------------------------

        output response_stall,
        output response_killed,
        output response_blocked

    );


    // =========================================================================
    // Monitor Modport
    // =========================================================================

    modport monitor (

        input clk,
        input rst_n,

        input rsp_valid,
        input rsp_ready,

        input rsp_id,
        input rsp_result,
        input rsp_data,

        input rsp_hit,
        input rsp_replay_required,
        input rsp_fault,
        input rsp_poisoned,
        input rsp_ordered,

        input replay_valid,
        input replay_id,
        input replay_cause,

        input response_stall,
        input response_killed,
        input response_blocked

    );


    // =========================================================================
    // Handshake Helper Functions
    // =========================================================================

    function automatic logic rsp_handshake();

        rsp_handshake =
            rsp_valid && rsp_ready;

    endfunction


    function automatic logic rsp_is_hit();

        rsp_is_hit =
            rsp_hit;

    endfunction


    function automatic logic rsp_requires_replay();

        rsp_requires_replay =
            rsp_replay_required;

    endfunction


    function automatic logic rsp_has_fault();

        rsp_has_fault =
            rsp_fault;

    endfunction


endinterface : cache_rsp_if

`endif
