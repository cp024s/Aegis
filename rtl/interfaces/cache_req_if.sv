`ifndef AEGIS_CACHE_REQ_IF_SV
`define AEGIS_CACHE_REQ_IF_SV

interface cache_req_if #(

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
    // Request Channel
    // =========================================================================
    //
    // Source owns:
    //  - req_valid
    //  - request payload
    //
    // Sink owns:
    //  - req_ready
    //
    // =========================================================================

    logic                req_valid;
    logic                req_ready;

    cache_req_t          req;


    // =========================================================================
    // Replay Feedback
    // =========================================================================
    //
    // Cache-owned replay indication back toward requester.
    //
    // This is intentionally lightweight:
    // replay semantics remain architectural, not transport-level.
    //
    // =========================================================================

    logic                replay_valid;

    txn_id_t             replay_txn_id;

    replay_cause_e       replay_cause;


    // =========================================================================
    // Stall Indication
    // =========================================================================
    //
    // Optional visibility/debug infrastructure.
    //
    // These are NOT handshake signals.
    //
    // =========================================================================

    logic                structural_stall;
    logic                dependency_stall;
    logic                resource_stall;


    // =========================================================================
    // Requester Modport
    // =========================================================================

    modport requester (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Request Channel
        // -------------------------------------------------------------

        output req_valid,
        input  req_ready,

        output req,

        // -------------------------------------------------------------
        // Replay Feedback
        // -------------------------------------------------------------

        input  replay_valid,
        input  replay_txn_id,
        input  replay_cause,

        // -------------------------------------------------------------
        // Stall Visibility
        // -------------------------------------------------------------

        input  structural_stall,
        input  dependency_stall,
        input  resource_stall

    );


    // =========================================================================
    // Cache Modport
    // =========================================================================

    modport cache (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Request Channel
        // -------------------------------------------------------------

        input  req_valid,
        output req_ready,

        input  req,

        // -------------------------------------------------------------
        // Replay Feedback
        // -------------------------------------------------------------

        output replay_valid,
        output replay_txn_id,
        output replay_cause,

        // -------------------------------------------------------------
        // Stall Visibility
        // -------------------------------------------------------------

        output structural_stall,
        output dependency_stall,
        output resource_stall

    );


    // =========================================================================
    // Monitor Modport
    // =========================================================================

    modport monitor (

        input clk,
        input rst_n,

        input req_valid,
        input req_ready,
        input req,

        input replay_valid,
        input replay_txn_id,
        input replay_cause,

        input structural_stall,
        input dependency_stall,
        input resource_stall

    );


    // =========================================================================
    // Helper Functions
    // =========================================================================

    function automatic logic req_handshake();

        req_handshake = req_valid && req_ready;

    endfunction


    function automatic logic replay_active();

        replay_active = replay_valid;

    endfunction


endinterface : cache_req_if

`endif