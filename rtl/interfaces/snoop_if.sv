`ifndef AEGIS_SNOOP_IF_SV
`define AEGIS_SNOOP_IF_SV

interface snoop_if #(

    parameter int unsigned ADDR_WIDTH = 64,
    parameter int unsigned ID_WIDTH   = 8

)(

    input logic clk,
    input logic rst_n

);

    import mem_subsys_pkg::*;
    import coherency_pkg::*;


    // =========================================================================
    // Snoop Request Channel
    // =========================================================================
    //
    // Snoop controller owns:
    //  - snoop_req_valid
    //  - snoop request payload
    //
    // Cache agent owns:
    //  - snoop_req_ready
    //
    // =========================================================================

    logic                snoop_req_valid;
    logic                snoop_req_ready;

    snoop_req_t          snoop_req;


    // =========================================================================
    // Snoop Response Channel
    // =========================================================================
    //
    // Cache agent owns:
    //  - snoop_rsp_valid
    //  - snoop response payload
    //
    // Snoop controller owns:
    //  - snoop_rsp_ready
    //
    // =========================================================================

    logic                snoop_rsp_valid;
    logic                snoop_rsp_ready;

    snoop_rsp_t          snoop_rsp;


    // =========================================================================
    // Invalidation Visibility
    // =========================================================================
    //
    // Observability hooks only.
    //
    // These are NOT transport semantics.
    //
    // =========================================================================

    logic                invalidate_seen;

    logic                invalidate_acknowledged;

    logic                ownership_transfer;

    logic                coherency_retry;


    // =========================================================================
    // Snoop Controller Modport
    // =========================================================================

    modport controller (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Snoop Request Channel
        // -------------------------------------------------------------

        output snoop_req_valid,
        input  snoop_req_ready,

        output snoop_req,

        // -------------------------------------------------------------
        // Snoop Response Channel
        // -------------------------------------------------------------

        input  snoop_rsp_valid,
        output snoop_rsp_ready,

        input  snoop_rsp,

        // -------------------------------------------------------------
        // Visibility Hooks
        // -------------------------------------------------------------

        input  invalidate_seen,
        input  invalidate_acknowledged,
        input  ownership_transfer,
        input  coherency_retry

    );


    // =========================================================================
    // Cache Agent Modport
    // =========================================================================

    modport agent (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Snoop Request Channel
        // -------------------------------------------------------------

        input  snoop_req_valid,
        output snoop_req_ready,

        input  snoop_req,

        // -------------------------------------------------------------
        // Snoop Response Channel
        // -------------------------------------------------------------

        output snoop_rsp_valid,
        input  snoop_rsp_ready,

        output snoop_rsp,

        // -------------------------------------------------------------
        // Visibility Hooks
        // -------------------------------------------------------------

        output invalidate_seen,
        output invalidate_acknowledged,
        output ownership_transfer,
        output coherency_retry

    );


    // =========================================================================
    // Monitor Modport
    // =========================================================================

    modport monitor (

        input clk,
        input rst_n,

        input snoop_req_valid,
        input snoop_req_ready,
        input snoop_req,

        input snoop_rsp_valid,
        input snoop_rsp_ready,
        input snoop_rsp,

        input invalidate_seen,
        input invalidate_acknowledged,
        input ownership_transfer,
        input coherency_retry

    );


    // =========================================================================
    // Helper Functions
    // =========================================================================

    function automatic logic snoop_req_handshake();

        snoop_req_handshake =
            snoop_req_valid && snoop_req_ready;

    endfunction


    function automatic logic snoop_rsp_handshake();

        snoop_rsp_handshake =
            snoop_rsp_valid && snoop_rsp_ready;

    endfunction


    function automatic logic snoop_is_invalidate();

        snoop_is_invalidate =
            (snoop_req.req_type == SNOOP_REQ_INVALIDATE);

    endfunction


    function automatic logic snoop_is_read_excl();

        snoop_is_read_excl =
            (snoop_req.req_type == SNOOP_REQ_READ_EXCL);

    endfunction


endinterface : snoop_if

`endif