`ifndef AEGIS_MEM_SUBSYS_PKG_SV
`define AEGIS_MEM_SUBSYS_PKG_SV

package mem_subsys_pkg;

    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // This package provides globally shared architectural definitions used
    // throughout the Aegis memory subsystem.
    //
    // Design Rules:
    //  - Keep this package dependency-free.
    //  - Do NOT import cache/coherency/AXI packages here.
    //  - Only place universally reusable definitions in this package.
    //  - Avoid feature-specific policy definitions.
    //
    // =========================================================================


    // =========================================================================
    // Global Architectural Parameters
    // =========================================================================

    parameter int unsigned AEGIS_ADDR_WIDTH        = 64;
    parameter int unsigned AEGIS_DATA_WIDTH        = 64;
    parameter int unsigned AEGIS_ID_WIDTH          = 8;
    parameter int unsigned AEGIS_BYTE_OFFSET_WIDTH = 3;

    parameter int unsigned AEGIS_CACHELINE_BYTES   = 64;
    parameter int unsigned AEGIS_CACHELINE_BITS    =
        AEGIS_CACHELINE_BYTES * 8;

    parameter int unsigned AEGIS_MAX_OUTSTANDING_TXNS = 16;

    parameter int unsigned AEGIS_MSHR_DEPTH        = 16;
    parameter int unsigned AEGIS_STORE_BUF_DEPTH   = 16;
    parameter int unsigned AEGIS_LOADQ_DEPTH       = 16;

    parameter int unsigned AEGIS_REFILL_FIFO_DEPTH = 8;
    parameter int unsigned AEGIS_WB_FIFO_DEPTH     = 8;


    // =========================================================================
    // Global Utility Typedefs
    // =========================================================================

    typedef logic [AEGIS_ADDR_WIDTH-1:0] addr_t;
    typedef logic [AEGIS_DATA_WIDTH-1:0] data_t;
    typedef logic [AEGIS_ID_WIDTH-1:0]   txn_id_t;

    typedef logic [(AEGIS_DATA_WIDTH/8)-1:0] byte_en_t;


    // =========================================================================
    // Generic Transaction Status
    // =========================================================================

    typedef enum logic [2:0] {
        TXN_STATUS_IDLE,
        TXN_STATUS_ALLOCATED,
        TXN_STATUS_PENDING,
        TXN_STATUS_REPLAY,
        TXN_STATUS_COMPLETE,
        TXN_STATUS_ERROR
    } txn_status_e;


    // =========================================================================
    // Generic Request Type
    // =========================================================================

    typedef enum logic [1:0] {
        REQ_TYPE_LOAD,
        REQ_TYPE_STORE,
        REQ_TYPE_PREFETCH,
        REQ_TYPE_ATOMIC
    } req_type_e;


    // =========================================================================
    // Generic Pipeline State
    // =========================================================================

    typedef enum logic [1:0] {
        PIPE_STAGE_IDLE,
        PIPE_STAGE_VALID,
        PIPE_STAGE_STALL,
        PIPE_STAGE_REPLAY
    } pipe_stage_e;


    // =========================================================================
    // Generic Subsystem Request Metadata
    // =========================================================================
    //
    // This metadata structure intentionally excludes protocol-specific
    // information. AXI/cache/coherency details belong in their own packages.
    //
    // =========================================================================

    typedef struct packed {

        txn_id_t   txn_id;

        req_type_e req_type;

        addr_t     addr;

        byte_en_t  byte_en;

        logic      speculative;

        logic      replay;

    } mem_req_meta_t;


    // =========================================================================
    // Generic Subsystem Response Metadata
    // =========================================================================

    typedef struct packed {

        txn_id_t     txn_id;

        txn_status_e status;

        logic        poisoned;

    } mem_rsp_meta_t;


    // =========================================================================
    // Replay Cause Encoding
    // =========================================================================

    typedef enum logic [2:0] {
        REPLAY_CAUSE_NONE,
        REPLAY_CAUSE_DEPENDENCY,
        REPLAY_CAUSE_BANK_CONFLICT,
        REPLAY_CAUSE_MSHR_FULL,
        REPLAY_CAUSE_FORWARDING_BLOCK,
        REPLAY_CAUSE_COHERENCY_CONFLICT,
        REPLAY_CAUSE_RESOURCE_STALL,
        REPLAY_CAUSE_UNKNOWN
    } replay_cause_e;


    // =========================================================================
    // Generic Queue Status
    // =========================================================================

    typedef struct packed {

        logic full;

        logic empty;

        logic almost_full;

        logic almost_empty;

    } queue_status_t;


    // =========================================================================
    // Common Utility Functions
    // =========================================================================

    function automatic int unsigned clog2_ceil (
        input int unsigned value
    );

        int unsigned tmp;

        begin
            tmp = value - 1;

            for (clog2_ceil = 0; tmp > 0; clog2_ceil++) begin
                tmp >>= 1;
            end
        end

    endfunction


    // =========================================================================
    // Address Alignment Helpers
    // =========================================================================

    function automatic logic is_aligned (
        input addr_t        addr,
        input int unsigned  alignment_bytes
    );

        begin
            is_aligned =
                ((addr % alignment_bytes) == 0);
        end

    endfunction


    // =========================================================================
    // Cacheline Address Helper
    // =========================================================================

    function automatic addr_t cacheline_addr (
        input addr_t addr
    );

        begin
            cacheline_addr = {
                addr[AEGIS_ADDR_WIDTH-1:AEGIS_BYTE_OFFSET_WIDTH],
                {AEGIS_BYTE_OFFSET_WIDTH{1'b0}}
            };
        end

    endfunction


endpackage : mem_subsys_pkg

`endif