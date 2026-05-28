`timescale 1ns/1ps

`ifndef CACHE_DEFS_PKG_SV
`define CACHE_DEFS_PKG_SV

package cache_defs_pkg;

    import mem_subsys_pkg::*;


    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // Canonical cache architecture definition package.
    //
    // This package owns:
    //  - cache geometry
    //  - cache semantic enums
    //  - cache metadata structures
    //  - cache utility functions
    //  - canonical cache typedefs
    //
    // Design Rules:
    //
    //  - No hardcoded geometry in RTL modules
    //  - No duplicated cache width derivations
    //  - No protocol-specific assumptions
    //  - No transport-layer assumptions
    //
    // =========================================================================

    /* verilator lint_off UNUSEDPARAM */

    // Global Cache Geometry
    localparam int unsigned CACHE_ADDR_WIDTH = 64;

    // L1D Cache Geometry
    localparam int unsigned L1D_NUM_SETS   = 64;
    localparam int unsigned L1D_NUM_WAYS   = 4;
    localparam int unsigned L1D_LINE_BYTES = 64;

    // Cache Utility Functions

    // -------------------------------------------------------------------------
    // Cacheline Offset Width
    // -------------------------------------------------------------------------
    function automatic int unsigned cacheline_offset_width ( input int unsigned cacheline_bytes );
        begin
            cacheline_offset_width = clog2_ceil(cacheline_bytes);
        end
    endfunction

    // -------------------------------------------------------------------------
    // Cache Index Width
    // -------------------------------------------------------------------------
    function automatic int unsigned cache_index_width (input int unsigned num_sets);
        begin
            cache_index_width = clog2_ceil(num_sets);
        end
    endfunction

    // -------------------------------------------------------------------------
    // Cache Tag Width
    // -------------------------------------------------------------------------
    function automatic int unsigned cache_tag_width (

        input int unsigned addr_width,
        input int unsigned num_sets,
        input int unsigned cacheline_bytes
    );

        begin
            cache_tag_width = addr_width - cache_index_width(num_sets) - cacheline_offset_width(cacheline_bytes);
        end
    endfunction

    // =========================================================================
    // Derived L1D Geometry
    // =========================================================================
    localparam int unsigned L1D_OFFSET_WIDTH = cacheline_offset_width(L1D_LINE_BYTES);
    localparam int unsigned L1D_INDEX_WIDTH  = cache_index_width(L1D_NUM_SETS);
    localparam int unsigned L1D_TAG_WIDTH    = cache_tag_width(CACHE_ADDR_WIDTH, L1D_NUM_SETS, L1D_LINE_BYTES );
    localparam int unsigned L1D_LINE_WIDTH   = L1D_LINE_BYTES * BYTE_WIDTH;
    localparam int unsigned L1D_WAY_WIDTH    = clog2_ceil(L1D_NUM_WAYS);

    /* verilator lint_on UNUSEDPARAM */

    // =========================================================================
    // Canonical Cache Typedefs
    // =========================================================================

    typedef logic [CACHE_ADDR_WIDTH-1:0]    cache_addr_t;
    typedef logic [L1D_TAG_WIDTH-1:0]       l1d_tag_t;
    typedef logic [L1D_INDEX_WIDTH-1:0]     l1d_set_t;
    typedef logic [L1D_WAY_WIDTH-1:0]       l1d_way_t;
    typedef logic [L1D_LINE_WIDTH-1:0]      l1d_cacheline_t;

    // =========================================================================
    // Cache Tag Entry
    // =========================================================================
    // Canonical cache metadata storage abstraction.
    // Used by:
    //  - tag arrays
    //  - lookup pipelines
    //  - refill engines
    //  - replay systems
    // =========================================================================

    typedef struct packed {
        logic      valid;
        logic      dirty;
        l1d_tag_t  tag;
    } cache_tag_entry_t;

    // =========================================================================
    // Cache Operation Encoding
    // =========================================================================

    typedef enum logic [2:0] {

        CACHE_OP_LOAD,
        CACHE_OP_STORE,
        CACHE_OP_REFILL,
        CACHE_OP_WRITEBACK,
        CACHE_OP_INVALIDATE,
        CACHE_OP_FLUSH,
        CACHE_OP_PREFETCH,
        CACHE_OP_ATOMIC

    } cache_op_e;


    // =========================================================================
    // Cache Access Result Encoding
    // =========================================================================

    typedef enum logic [2:0] {
        CACHE_ACCESS_HIT,
        CACHE_ACCESS_MISS,
        CACHE_ACCESS_REPLAY,
        CACHE_ACCESS_STALL,
        CACHE_ACCESS_BLOCKED,
        CACHE_ACCESS_RETRY,
        CACHE_ACCESS_FAULT,
        CACHE_ACCESS_UNKNOWN
    } cache_access_result_e;


    // =========================================================================
    // Cache Pipeline Stage Encoding
    // =========================================================================

    typedef enum logic [2:0] {
        CACHE_PIPE_IDLE,
        CACHE_PIPE_TAG_LOOKUP,
        CACHE_PIPE_DATA_ACCESS,
        CACHE_PIPE_MISS_HANDLE,
        CACHE_PIPE_REFILL,
        CACHE_PIPE_REPLAY,
        CACHE_PIPE_RESPOND,
        CACHE_PIPE_STALL
    } cache_pipe_stage_e;


    // =========================================================================
    // Replacement Policy Encoding
    // =========================================================================

    typedef enum logic [1:0] {
        REPL_POLICY_LRU,
        REPL_POLICY_PLRU,
        REPL_POLICY_RANDOM,
        REPL_POLICY_FIFO
    } replacement_policy_e;


    // =========================================================================
    // Cache Replay Metadata
    // =========================================================================

    typedef struct packed {
        logic           replay_required;
        replay_cause_e  replay_cause;
        logic           dependency_blocked;
        logic           resource_blocked;
    } cache_replay_info_t;


    // =========================================================================
    // Cache Miss Metadata
    // =========================================================================

    typedef struct packed {
        logic miss_detected;
        logic refill_pending;
        logic merged_miss;
        logic writeback_required;
    } cache_miss_info_t;


    // =========================================================================
    // Generic Cache Request Metadata
    // =========================================================================

    typedef struct packed {
        cache_op_e op;
        logic speculative;
        logic replay;
        logic cacheable;
    } cache_req_meta_t;


    // =========================================================================
    // Generic Cache Response Metadata
    // =========================================================================

    typedef struct packed {
        cache_access_result_e result;
        logic hit;
        logic replay_required;
        logic poisoned;
    } cache_rsp_meta_t;


    // =========================================================================
    // MSHR Allocation Metadata
    // =========================================================================

    typedef struct packed {
        logic allocated;
        logic merged;
        logic refill_pending;
        logic replay_pending;
    } mshr_status_t;


endpackage : cache_defs_pkg

`endif

