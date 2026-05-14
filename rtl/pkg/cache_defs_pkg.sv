`ifndef AEGIS_CACHE_DEFS_PKG_SV
`define AEGIS_CACHE_DEFS_PKG_SV

package cache_defs_pkg;

    import mem_subsys_pkg::*;


    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // This package defines cache-specific architectural structures and
    // parameters used throughout the Aegis cache hierarchy.
    //
    // Design Rules:
    //  - Allowed dependency:
    //      * mem_subsys_pkg
    //
    //  - Forbidden dependencies:
    //      * axi_pkg
    //      * coherency_pkg
    //
    // =========================================================================


    // =========================================================================
    // Global Cache Geometry Parameters
    // =========================================================================

    parameter int unsigned L1I_NUM_SETS        = 64;
    parameter int unsigned L1I_NUM_WAYS        = 4;

    parameter int unsigned L1D_NUM_SETS        = 64;
    parameter int unsigned L1D_NUM_WAYS        = 4;

    parameter int unsigned CACHELINE_BYTES     =
        AEGIS_CACHELINE_BYTES;

    parameter int unsigned CACHELINE_BITS      =
        CACHELINE_BYTES * 8;

    parameter int unsigned CACHE_OFFSET_WIDTH  =
        clog2_ceil(CACHELINE_BYTES);

    parameter int unsigned L1I_INDEX_WIDTH     =
        clog2_ceil(L1I_NUM_SETS);

    parameter int unsigned L1D_INDEX_WIDTH     =
        clog2_ceil(L1D_NUM_SETS);

    parameter int unsigned L1I_TAG_WIDTH =
        AEGIS_ADDR_WIDTH -
        L1I_INDEX_WIDTH -
        CACHE_OFFSET_WIDTH;

    parameter int unsigned L1D_TAG_WIDTH =
        AEGIS_ADDR_WIDTH -
        L1D_INDEX_WIDTH -
        CACHE_OFFSET_WIDTH;


    // =========================================================================
    // Cache Address Decomposition Types
    // =========================================================================

    typedef logic [CACHE_OFFSET_WIDTH-1:0] cache_offset_t;

    typedef logic [L1I_INDEX_WIDTH-1:0]    l1i_index_t;
    typedef logic [L1D_INDEX_WIDTH-1:0]    l1d_index_t;

    typedef logic [L1I_TAG_WIDTH-1:0]      l1i_tag_t;
    typedef logic [L1D_TAG_WIDTH-1:0]      l1d_tag_t;


    // =========================================================================
    // Cache Operation Encoding
    // =========================================================================

    typedef enum logic [2:0] {
        CACHE_OP_LOAD,
        CACHE_OP_STORE,
        CACHE_OP_EVICT,
        CACHE_OP_REFILL,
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
        CACHE_ACCESS_FAULT,
        CACHE_ACCESS_COHERENCY_RETRY,
        CACHE_ACCESS_UNKNOWN
    } cache_access_result_e;


    // =========================================================================
    // Cache Replacement Policy Encoding
    // =========================================================================

    typedef enum logic [1:0] {
        REPL_POLICY_LRU,
        REPL_POLICY_PLRU,
        REPL_POLICY_RANDOM,
        REPL_POLICY_FIFO
    } replacement_policy_e;


    // =========================================================================
    // Cacheline State Metadata
    // =========================================================================

    typedef struct packed {

        logic valid;

        logic dirty;

        logic prefetched;

        logic parity_error;

    } cacheline_state_t;


    // =========================================================================
    // L1I Tag Entry
    // =========================================================================

    typedef struct packed {

        logic               valid;

        l1i_tag_t           tag;

    } l1i_tag_entry_t;


    // =========================================================================
    // L1D Tag Entry
    // =========================================================================

    typedef struct packed {

        logic               valid;

        logic               dirty;

        l1d_tag_t           tag;

    } l1d_tag_entry_t;


    // =========================================================================
    // Cacheline Payload
    // =========================================================================

    typedef struct packed {

        logic [CACHELINE_BITS-1:0] data;

    } cacheline_data_t;


    // =========================================================================
    // Cache Request Structure
    // =========================================================================

    typedef struct packed {

        txn_id_t               txn_id;

        cache_op_e             op;

        addr_t                 addr;

        data_t                 data;

        byte_en_t              byte_en;

        logic                  speculative;

        logic                  replay;

    } cache_req_t;


    // =========================================================================
    // Cache Response Structure
    // =========================================================================

    typedef struct packed {

        txn_id_t               txn_id;

        cache_access_result_e  result;

        data_t                 data;

        logic                  hit;

        logic                  replay_required;

    } cache_rsp_t;


    // =========================================================================
    // MSHR Allocation Metadata
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        txn_id_t               txn_id;

        addr_t                 miss_addr;

        logic                  merged;

        logic                  refill_pending;

        logic                  writeback_pending;

    } mshr_alloc_info_t;


    // =========================================================================
    // Replay Queue Metadata
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        txn_id_t               txn_id;

        replay_cause_e         replay_cause;

        addr_t                 blocked_addr;

    } replay_entry_t;


    // =========================================================================
    // Address Helper Functions
    // =========================================================================

    function automatic l1d_index_t get_l1d_index (
        input addr_t addr
    );

        begin
            get_l1d_index =
                addr[
                    CACHE_OFFSET_WIDTH + L1D_INDEX_WIDTH - 1 :
                    CACHE_OFFSET_WIDTH
                ];
        end

    endfunction


    function automatic l1d_tag_t get_l1d_tag (
        input addr_t addr
    );

        begin
            get_l1d_tag =
                addr[
                    AEGIS_ADDR_WIDTH - 1 :
                    CACHE_OFFSET_WIDTH + L1D_INDEX_WIDTH
                ];
        end

    endfunction


    function automatic l1i_index_t get_l1i_index (
        input addr_t addr
    );

        begin
            get_l1i_index =
                addr[
                    CACHE_OFFSET_WIDTH + L1I_INDEX_WIDTH - 1 :
                    CACHE_OFFSET_WIDTH
                ];
        end

    endfunction


    function automatic l1i_tag_t get_l1i_tag (
        input addr_t addr
    );

        begin
            get_l1i_tag =
                addr[
                    AEGIS_ADDR_WIDTH - 1 :
                    CACHE_OFFSET_WIDTH + L1I_INDEX_WIDTH
                ];
        end

    endfunction


    // =========================================================================
    // Cacheline Address Helper
    // =========================================================================

    function automatic addr_t get_cacheline_base_addr (
        input addr_t addr
    );

        begin
            get_cacheline_base_addr = {
                addr[AEGIS_ADDR_WIDTH-1:CACHE_OFFSET_WIDTH],
                {CACHE_OFFSET_WIDTH{1'b0}}
            };
        end

    endfunction


endpackage : cache_defs_pkg

`endif