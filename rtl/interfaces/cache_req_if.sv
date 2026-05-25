`ifndef CACHE_REQ_IF_SV
`define CACHE_REQ_IF_SV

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
    // Requester owns:
    //  - req_valid
    //  - request payload
    //
    // Cache owns:
    //  - req_ready
    //
    // =========================================================================

    logic                    req_valid;
    logic                    req_ready;

    logic [ID_WIDTH-1:0]    req_id;

    cache_op_e              req_op;

    logic [ADDR_WIDTH-1:0]  req_addr;

    logic [DATA_WIDTH-1:0]  req_data;

    logic [(DATA_WIDTH/8)-1:0] req_byte_en;

    logic                   req_cacheable;

    logic                   req_speculative;

    logic                   req_replay;

    logic                   req_ordered;


    // =========================================================================
    // Replay Visibility Channel
    // =========================================================================
    //
    // Cache-owned replay visibility.
    //
    // These are NOT transport signals.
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

    logic                   structural_stall;

    logic                   dependency_stall;

    logic                   resource_stall;


    // =========================================================================
    // Requester Modport
    // =========================================================================

    modport requester (

        input  clk,
        input  rst_n,

        // ---------------------------------------------------------------------
        // Request Channel
        // ---------------------------------------------------------------------

        output req_valid,
        input  req_ready,

        output req_id,
        output req_op,
        output req_addr,
        output req_data,
        output req_byte_en,

        output req_cacheable,
        output req_speculative,
        output req_replay,
        output req_ordered,

        // ---------------------------------------------------------------------
        // Replay Visibility
        // ---------------------------------------------------------------------

        input  replay_valid,
        input  replay_id,
        input  replay_cause,

        // ---------------------------------------------------------------------
        // Pipeline Visibility
        // ---------------------------------------------------------------------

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

        // ---------------------------------------------------------------------
        // Request Channel
        // ---------------------------------------------------------------------

        input  req_valid,
        output req_ready,

        input  req_id,
        input  req_op,
        input  req_addr,
        input  req_data,
        input  req_byte_en,

        input  req_cacheable,
        input  req_speculative,
        input  req_replay,
        input  req_ordered,

        // ---------------------------------------------------------------------
        // Replay Visibility
        // ---------------------------------------------------------------------

        output replay_valid,
        output replay_id,
        output replay_cause,

        // ---------------------------------------------------------------------
        // Pipeline Visibility
        // ---------------------------------------------------------------------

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

        input req_id,
        input req_op,
        input req_addr,
        input req_data,
        input req_byte_en,

        input req_cacheable,
        input req_speculative,
        input req_replay,
        input req_ordered,

        input replay_valid,
        input replay_id,
        input replay_cause,

        input structural_stall,
        input dependency_stall,
        input resource_stall

    );


    // =========================================================================
    // Handshake Helper Functions
    // =========================================================================

    function automatic logic req_handshake();

        req_handshake =
            req_valid && req_ready;

    endfunction


    function automatic logic req_is_store();

        req_is_store =
            (req_op == CACHE_OP_STORE);

    endfunction


    function automatic logic req_is_load();

        req_is_load =
            (req_op == CACHE_OP_LOAD);

    endfunction


    function automatic logic replay_active();

        replay_active =
            replay_valid;

    endfunction


endinterface : cache_req_if

`endif
