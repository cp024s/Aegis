`ifndef SNOOP_IF_SV
`define SNOOP_IF_SV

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
    // Coherency controller owns:
    //  - snoop_req_valid
    //  - request payload
    //
    // Cache agent owns:
    //  - snoop_req_ready
    //
    // =========================================================================

    logic                    snoop_req_valid;
    logic                    snoop_req_ready;

    logic [ID_WIDTH-1:0]    snoop_req_id;

    snoop_req_e             snoop_req_type;

    logic [ADDR_WIDTH-1:0]  snoop_req_addr;

    logic                   snoop_req_retryable;

    logic                   snoop_req_ordered;

    logic                   snoop_req_invalidate;


    // =========================================================================
    // Snoop Response Channel
    // =========================================================================
    //
    // Cache agent owns:
    //  - snoop_rsp_valid
    //  - response payload
    //
    // Coherency controller owns:
    //  - snoop_rsp_ready
    //
    // =========================================================================

    logic                    snoop_rsp_valid;
    logic                    snoop_rsp_ready;

    logic [ID_WIDTH-1:0]    snoop_rsp_id;

    snoop_rsp_e             snoop_rsp_type;

    logic                   snoop_rsp_hit;

    logic                   snoop_rsp_dirty;

    logic                   snoop_rsp_retry;

    logic                   snoop_rsp_forward;

    logic                   snoop_rsp_error;


    // =========================================================================
    // Ownership Visibility Hooks
    // =========================================================================
    //
    // Debug/performance visibility only.
    //
    // NOT transport semantics.
    //
    // =========================================================================

    logic                   ownership_transfer;

    logic                   invalidate_seen;

    logic                   invalidate_complete;

    logic                   retry_pending;


    // =========================================================================
    // Controller Modport
    // =========================================================================

    modport controller (

        input  clk,
        input  rst_n,

        // ---------------------------------------------------------------------
        // Snoop Request Channel
        // ---------------------------------------------------------------------

        output snoop_req_valid,
        input  snoop_req_ready,

        output snoop_req_id,
        output snoop_req_type,
        output snoop_req_addr,

        output snoop_req_retryable,
        output snoop_req_ordered,
        output snoop_req_invalidate,

        // ---------------------------------------------------------------------
        // Snoop Response Channel
        // ---------------------------------------------------------------------

        input  snoop_rsp_valid,
        output snoop_rsp_ready,

        input  snoop_rsp_id,
        input  snoop_rsp_type,

        input  snoop_rsp_hit,
        input  snoop_rsp_dirty,
        input  snoop_rsp_retry,
        input  snoop_rsp_forward,
        input  snoop_rsp_error,

        // ---------------------------------------------------------------------
        // Ownership Visibility
        // ---------------------------------------------------------------------

        input  ownership_transfer,
        input  invalidate_seen,
        input  invalidate_complete,
        input  retry_pending

    );


    // =========================================================================
    // Cache Agent Modport
    // =========================================================================

    modport agent (

        input  clk,
        input  rst_n,

        // ---------------------------------------------------------------------
        // Snoop Request Channel
        // ---------------------------------------------------------------------

        input  snoop_req_valid,
        output snoop_req_ready,

        input  snoop_req_id,
        input  snoop_req_type,
        input  snoop_req_addr,

        input  snoop_req_retryable,
        input  snoop_req_ordered,
        input  snoop_req_invalidate,

        // ---------------------------------------------------------------------
        // Snoop Response Channel
        // ---------------------------------------------------------------------

        output snoop_rsp_valid,
        input  snoop_rsp_ready,

        output snoop_rsp_id,
        output snoop_rsp_type,

        output snoop_rsp_hit,
        output snoop_rsp_dirty,
        output snoop_rsp_retry,
        output snoop_rsp_forward,
        output snoop_rsp_error,

        // ---------------------------------------------------------------------
        // Ownership Visibility
        // ---------------------------------------------------------------------

        output ownership_transfer,
        output invalidate_seen,
        output invalidate_complete,
        output retry_pending

    );


    // =========================================================================
    // Monitor Modport
    // =========================================================================

    modport monitor (

        input clk,
        input rst_n,

        input snoop_req_valid,
        input snoop_req_ready,

        input snoop_req_id,
        input snoop_req_type,
        input snoop_req_addr,

        input snoop_req_retryable,
        input snoop_req_ordered,
        input snoop_req_invalidate,

        input snoop_rsp_valid,
        input snoop_rsp_ready,

        input snoop_rsp_id,
        input snoop_rsp_type,

        input snoop_rsp_hit,
        input snoop_rsp_dirty,
        input snoop_rsp_retry,
        input snoop_rsp_forward,
        input snoop_rsp_error,

        input ownership_transfer,
        input invalidate_seen,
        input invalidate_complete,
        input retry_pending

    );


    // =========================================================================
    // Handshake Helper Functions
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
            snoop_req_invalidate;

    endfunction


    function automatic logic snoop_requires_retry();

        snoop_requires_retry =
            snoop_rsp_retry;

    endfunction


endinterface : snoop_if

`endif
