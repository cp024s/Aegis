`ifndef AEGIS_CACHE_RSP_IF_SV
`define AEGIS_CACHE_RSP_IF_SV

interface cache_rsp_if #(

    parameter int unsigned ADDR_WIDTH = 64,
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

    logic                rsp_valid;
    logic                rsp_ready;

    cache_rsp_t          rsp;


    // =========================================================================
    // Response Classification Visibility
    // =========================================================================
    //
    // Debug/performance observability only.
    //
    // These are intentionally NOT transport semantics.
    //
    // =========================================================================

    logic                hit;
    logic                miss;
    logic                replay;
    logic                fault;


    // =========================================================================
    // Pipeline Visibility Hooks
    // =========================================================================
    //
    // Optional observability signals.
    //
    // These help:
    //  - waveform debugging
    //  - performance analysis
    //  - verification instrumentation
    //
    // =========================================================================

    logic                response_stall;

    logic                response_killed;

    logic                response_poisoned;


    // =========================================================================
    // Requester Modport
    // =========================================================================

    modport requester (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Response Channel
        // -------------------------------------------------------------

        input  rsp_valid,
        output rsp_ready,

        input  rsp,

        // -------------------------------------------------------------
        // Response Classification
        // -------------------------------------------------------------

        input  hit,
        input  miss,
        input  replay,
        input  fault,

        // -------------------------------------------------------------
        // Pipeline Visibility
        // -------------------------------------------------------------

        input  response_stall,
        input  response_killed,
        input  response_poisoned

    );


    // =========================================================================
    // Cache Modport
    // =========================================================================

    modport cache (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Response Channel
        // -------------------------------------------------------------

        output rsp_valid,
        input  rsp_ready,

        output rsp,

        // -------------------------------------------------------------
        // Response Classification
        // -------------------------------------------------------------

        output hit,
        output miss,
        output replay,
        output fault,

        // -------------------------------------------------------------
        // Pipeline Visibility
        // -------------------------------------------------------------

        output response_stall,
        output response_killed,
        output response_poisoned

    );


    // =========================================================================
    // Monitor Modport
    // =========================================================================

    modport monitor (

        input clk,
        input rst_n,

        input rsp_valid,
        input rsp_ready,
        input rsp,

        input hit,
        input miss,
        input replay,
        input fault,

        input response_stall,
        input response_killed,
        input response_poisoned

    );


    // =========================================================================
    // Helper Functions
    // =========================================================================

    function automatic logic rsp_handshake();

        rsp_handshake = rsp_valid && rsp_ready;

    endfunction


    function automatic logic rsp_is_hit();

        rsp_is_hit = rsp.hit;

    endfunction


    function automatic logic rsp_requires_replay();

        rsp_requires_replay = rsp.replay_required;

    endfunction


endinterface : cache_rsp_if

`endif