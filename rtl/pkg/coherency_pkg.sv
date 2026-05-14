`ifndef AEGIS_COHERENCY_PKG_SV
`define AEGIS_COHERENCY_PKG_SV

package coherency_pkg;

    import mem_subsys_pkg::*;
    import cache_defs_pkg::*;


    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // This package defines MESI-lite coherency protocol structures and
    // ownership semantics used throughout the Aegis subsystem.
    //
    // Design Philosophy:
    //  - Lightweight MESI-style coherency
    //  - Verification-friendly semantics
    //  - Explicit ownership rules
    //  - No speculative protocol complexity
    //
    // Allowed Dependencies:
    //  - mem_subsys_pkg
    //  - cache_defs_pkg
    //
    // Forbidden Dependencies:
    //  - axi_pkg
    //
    // =========================================================================


    // =========================================================================
    // Coherency Global Parameters
    // =========================================================================

    parameter int unsigned COHERENCY_MAX_AGENTS = 4;

    parameter int unsigned COHERENCY_AGENT_ID_WIDTH =
        clog2_ceil(COHERENCY_MAX_AGENTS);


    // =========================================================================
    // Coherency Agent Identifier
    // =========================================================================

    typedef logic
        [COHERENCY_AGENT_ID_WIDTH-1:0] coherency_agent_id_t;


    // =========================================================================
    // MESI Cacheline States
    // =========================================================================
    //
    // MESI-lite implementation:
    //
    // M = Modified
    // E = Exclusive
    // S = Shared
    // I = Invalid
    //
    // =========================================================================

    typedef enum logic [1:0] {
        MESI_INVALID   = 2'b00,
        MESI_SHARED    = 2'b01,
        MESI_EXCLUSIVE = 2'b10,
        MESI_MODIFIED  = 2'b11
    } mesi_state_e;


    // =========================================================================
    // Coherency Transaction Types
    // =========================================================================

    typedef enum logic [3:0] {

        COH_TXN_READ_SHARED,
        COH_TXN_READ_EXCLUSIVE,
        COH_TXN_UPGRADE,
        COH_TXN_INVALIDATE,
        COH_TXN_WRITEBACK,
        COH_TXN_EVICT,
        COH_TXN_SNOOP_RESP,
        COH_TXN_FORWARD,
        COH_TXN_RETRY,
        COH_TXN_ACK

    } coherency_txn_e;


    // =========================================================================
    // Snoop Request Type
    // =========================================================================

    typedef enum logic [2:0] {

        SNOOP_REQ_NONE,
        SNOOP_REQ_READ,
        SNOOP_REQ_READ_EXCL,
        SNOOP_REQ_INVALIDATE,
        SNOOP_REQ_WRITEBACK,
        SNOOP_REQ_DOWNGRADE,
        SNOOP_REQ_RETRY,
        SNOOP_REQ_FLUSH

    } snoop_req_e;


    // =========================================================================
    // Snoop Response Type
    // =========================================================================

    typedef enum logic [2:0] {

        SNOOP_RSP_NONE,
        SNOOP_RSP_ACK,
        SNOOP_RSP_RETRY,
        SNOOP_RSP_SHARED_HIT,
        SNOOP_RSP_MODIFIED_HIT,
        SNOOP_RSP_DATA_FORWARD,
        SNOOP_RSP_INVALIDATED,
        SNOOP_RSP_ERROR

    } snoop_rsp_e;


    // =========================================================================
    // Coherency Permission Encoding
    // =========================================================================

    typedef struct packed {

        logic read;

        logic write;

        logic allocate;

        logic invalidate;

    } coherency_perm_t;


    // =========================================================================
    // Cacheline Ownership Metadata
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        coherency_agent_id_t   owner;

        logic                  shared;

        logic                  dirty;

    } ownership_info_t;


    // =========================================================================
    // Coherency Request Structure
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        txn_id_t               txn_id;

        coherency_agent_id_t   src_agent;

        coherency_txn_e        txn_type;

        addr_t                 addr;

        mesi_state_e           requested_state;

    } coherency_req_t;


    // =========================================================================
    // Coherency Response Structure
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        txn_id_t               txn_id;

        coherency_agent_id_t   rsp_agent;

        snoop_rsp_e            rsp_type;

        mesi_state_e           final_state;

        logic                  retry;

        logic                  data_transfer;

    } coherency_rsp_t;


    // =========================================================================
    // Snoop Request Structure
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        coherency_agent_id_t   requester;

        snoop_req_e            req_type;

        addr_t                 addr;

    } snoop_req_t;


    // =========================================================================
    // Snoop Response Structure
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        coherency_agent_id_t   responder;

        snoop_rsp_e            rsp_type;

        logic                  hit;

        logic                  dirty;

    } snoop_rsp_t;


    // =========================================================================
    // Invalidation Metadata
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        coherency_agent_id_t   target_agent;

        addr_t                 addr;

        logic                  acked;

    } invalidation_entry_t;


    // =========================================================================
    // Coherency Retry Metadata
    // =========================================================================

    typedef struct packed {

        logic                  valid;

        txn_id_t               txn_id;

        addr_t                 blocked_addr;

        logic                  waiting_for_ownership;

    } coherency_retry_t;


    // =========================================================================
    // MESI State Utility Functions
    // =========================================================================

    function automatic logic mesi_is_valid (
        input mesi_state_e state
    );

        begin
            mesi_is_valid =
                (state != MESI_INVALID);
        end

    endfunction


    function automatic logic mesi_is_dirty (
        input mesi_state_e state
    );

        begin
            mesi_is_dirty =
                (state == MESI_MODIFIED);
        end

    endfunction


    function automatic logic mesi_is_readable (
        input mesi_state_e state
    );

        begin
            mesi_is_readable =
                (state != MESI_INVALID);
        end

    endfunction


    function automatic logic mesi_is_writable (
        input mesi_state_e state
    );

        begin
            mesi_is_writable =
                ((state == MESI_EXCLUSIVE) ||
                 (state == MESI_MODIFIED));
        end

    endfunction


    // =========================================================================
    // Legal State Transition Check
    // =========================================================================
    //
    // Conservative legality checker.
    // More advanced policy validation belongs in assertions/protocol monitors.
    //
    // =========================================================================

    function automatic logic mesi_transition_legal (
        input mesi_state_e from_state,
        input mesi_state_e to_state
    );

        begin

            case (from_state)

                MESI_INVALID: begin
                    mesi_transition_legal =
                        (to_state != MESI_MODIFIED);
                end

                MESI_SHARED: begin
                    mesi_transition_legal = 1'b1;
                end

                MESI_EXCLUSIVE: begin
                    mesi_transition_legal = 1'b1;
                end

                MESI_MODIFIED: begin
                    mesi_transition_legal = 1'b1;
                end

                default: begin
                    mesi_transition_legal = 1'b0;
                end

            endcase

        end

    endfunction


endpackage : coherency_pkg

`endif