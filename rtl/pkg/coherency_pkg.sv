`ifndef COHERENCY_PKG_SV
`define COHERENCY_PKG_SV

package coherency_pkg;

    import mem_subsys_pkg::*;


    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // Generic coherency architecture definition package.
    //
    // Design Rules:
    //  - No fixed-width typedefs
    //  - No transport assumptions
    //  - No cache geometry assumptions
    //  - No implementation policy assumptions
    //
    // This package defines:
    //  - coherency state semantics
    //  - snoop semantics
    //  - invalidation semantics
    //  - ownership semantics
    //  - retry behavior classes
    //
    // =========================================================================


    // =========================================================================
    // MESI State Encoding
    // =========================================================================

    typedef enum logic [1:0] {

        MESI_INVALID,
        MESI_SHARED,
        MESI_EXCLUSIVE,
        MESI_MODIFIED

    } mesi_state_e;


    // =========================================================================
    // Coherency Transaction Encoding
    // =========================================================================

    typedef enum logic [3:0] {

        COH_TXN_READ_SHARED,
        COH_TXN_READ_EXCLUSIVE,
        COH_TXN_UPGRADE,
        COH_TXN_INVALIDATE,
        COH_TXN_DOWNGRADE,
        COH_TXN_WRITEBACK,
        COH_TXN_FORWARD,
        COH_TXN_RETRY,
        COH_TXN_FLUSH,
        COH_TXN_ACK

    } coherency_txn_e;


    // =========================================================================
    // Snoop Request Encoding
    // =========================================================================

    typedef enum logic [2:0] {

        SNOOP_REQ_NONE,
        SNOOP_REQ_READ,
        SNOOP_REQ_READ_EXCL,
        SNOOP_REQ_INVALIDATE,
        SNOOP_REQ_DOWNGRADE,
        SNOOP_REQ_WRITEBACK,
        SNOOP_REQ_FLUSH,
        SNOOP_REQ_RETRY

    } snoop_req_e;


    // =========================================================================
    // Snoop Response Encoding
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
    // Ownership Status Metadata
    // =========================================================================

    typedef struct packed {

        logic valid;

        logic exclusive_owner;

        logic shared_copy_present;

        logic dirty_owner_present;

    } ownership_status_t;


    // =========================================================================
    // Invalidation Metadata
    // =========================================================================

    typedef struct packed {

        logic invalidate_issued;

        logic invalidate_ack_pending;

        logic invalidate_complete;

        logic invalidate_retry;

    } invalidation_status_t;


    // =========================================================================
    // Snoop Status Metadata
    // =========================================================================

    typedef struct packed {

        logic snoop_pending;

        logic snoop_hit;

        logic snoop_dirty;

        logic snoop_retry;

    } snoop_status_t;


    // =========================================================================
    // Coherency Retry Metadata
    // =========================================================================

    typedef struct packed {

        logic retry_required;

        logic ownership_blocked;

        logic invalidation_pending;

        logic forward_progress_blocked;

    } coherency_retry_status_t;


    // =========================================================================
    // Coherency Transaction Metadata
    // =========================================================================

    typedef struct packed {

        logic speculative;

        logic retryable;

        logic ordered;

        logic ownership_transfer;

    } coherency_txn_meta_t;


    // =========================================================================
    // MESI Utility Functions
    // =========================================================================

    // -------------------------------------------------------------------------
    // Valid State Check
    // -------------------------------------------------------------------------

    function automatic logic mesi_is_valid (

        input mesi_state_e state

    );

        begin

            mesi_is_valid =
                (state != MESI_INVALID);

        end

    endfunction


    // -------------------------------------------------------------------------
    // Dirty State Check
    // -------------------------------------------------------------------------

    function automatic logic mesi_is_dirty (

        input mesi_state_e state

    );

        begin

            mesi_is_dirty =
                (state == MESI_MODIFIED);

        end

    endfunction


    // -------------------------------------------------------------------------
    // Readable State Check
    // -------------------------------------------------------------------------

    function automatic logic mesi_is_readable (

        input mesi_state_e state

    );

        begin

            mesi_is_readable =
                (state != MESI_INVALID);

        end

    endfunction


    // -------------------------------------------------------------------------
    // Writable State Check
    // -------------------------------------------------------------------------

    function automatic logic mesi_is_writable (

        input mesi_state_e state

    );

        begin

            mesi_is_writable =
                ((state == MESI_EXCLUSIVE) ||
                 (state == MESI_MODIFIED));

        end

    endfunction


    // -------------------------------------------------------------------------
    // Exclusive Ownership Check
    // -------------------------------------------------------------------------

    function automatic logic mesi_is_exclusive (

        input mesi_state_e state

    );

        begin

            mesi_is_exclusive =
                ((state == MESI_EXCLUSIVE) ||
                 (state == MESI_MODIFIED));

        end

    endfunction


    // -------------------------------------------------------------------------
    // Legal State Transition Check
    // -------------------------------------------------------------------------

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

                default: begin

                    mesi_transition_legal = 1'b1;

                end

            endcase

        end

    endfunction


endpackage : coherency_pkg

`endif
