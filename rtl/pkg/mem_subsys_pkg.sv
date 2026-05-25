`ifndef MEM_SUBSYS_PKG_SV
`define MEM_SUBSYS_PKG_SV

package mem_subsys_pkg;

    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // Root architectural package for reusable subsystem-wide definitions.
    //
    // Design Rules:
    //  - No fixed-width typedefs
    //  - No protocol dependencies
    //  - No cache-specific assumptions
    //  - No coherency-specific assumptions
    //  - No transport-layer assumptions
    //
    // This package intentionally contains:
    //  - enums
    //  - generic metadata semantics
    //  - utility/helper functions
    //  - architectural constants
    //
    // Width ownership belongs to:
    //  - interfaces
    //  - modules
    //  - local typedef specialization
    //
    // =========================================================================


    // =========================================================================
    // Architectural Constants
    // =========================================================================

    localparam int unsigned BYTE_WIDTH = 8;


    // =========================================================================
    // Generic Request Type Encoding
    // =========================================================================

    typedef enum logic [1:0] {

        REQ_TYPE_LOAD,
        REQ_TYPE_STORE,
        REQ_TYPE_PREFETCH,
        REQ_TYPE_ATOMIC

    } req_type_e;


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
    // Replay Cause Encoding
    // =========================================================================

    typedef enum logic [2:0] {

        REPLAY_CAUSE_NONE,
        REPLAY_CAUSE_DEPENDENCY,
        REPLAY_CAUSE_BANK_CONFLICT,
        REPLAY_CAUSE_RESOURCE_STALL,
        REPLAY_CAUSE_MSHR_FULL,
        REPLAY_CAUSE_COHERENCY_CONFLICT,
        REPLAY_CAUSE_FORWARDING_CONFLICT,
        REPLAY_CAUSE_UNKNOWN

    } replay_cause_e;


    // =========================================================================
    // Generic Pipeline State Encoding
    // =========================================================================

    typedef enum logic [1:0] {

        PIPE_STATE_IDLE,
        PIPE_STATE_VALID,
        PIPE_STATE_STALL,
        PIPE_STATE_REPLAY

    } pipe_state_e;


    // =========================================================================
    // Generic Queue Status Encoding
    // =========================================================================

    typedef struct packed {

        logic full;
        logic empty;

        logic almost_full;
        logic almost_empty;

    } queue_status_t;


    // =========================================================================
    // Generic Performance Counter Metadata
    // =========================================================================

    typedef struct packed {

        logic overflow;
        logic saturation;

    } perf_counter_status_t;


    // =========================================================================
    // Utility Functions
    // =========================================================================

    // -------------------------------------------------------------------------
    // Ceiling Log2
    // -------------------------------------------------------------------------

    function automatic int unsigned clog2_ceil (

        input int unsigned value

    );

        int unsigned tmp;

        begin

            tmp = value - 1;

            for (clog2_ceil = 0;
                 tmp > 0;
                 clog2_ceil++) begin

                tmp >>= 1;

            end

        end

    endfunction


    // -------------------------------------------------------------------------
    // Maximum Helper
    // -------------------------------------------------------------------------

    function automatic int unsigned max2 (

        input int unsigned a,
        input int unsigned b

    );

        begin

            max2 = (a > b) ? a : b;

        end

    endfunction


    // -------------------------------------------------------------------------
    // Minimum Helper
    // -------------------------------------------------------------------------

    function automatic int unsigned min2 (

        input int unsigned a,
        input int unsigned b

    );

        begin

            min2 = (a < b) ? a : b;

        end

    endfunction


    // -------------------------------------------------------------------------
    // Power-Of-Two Check
    // -------------------------------------------------------------------------

    function automatic logic is_pow2 (

        input int unsigned value

    );

        begin

            if (value == 0) begin
                is_pow2 = 1'b0;
            end
            else begin
                is_pow2 =
                    ((value & (value - 1)) == 0);
            end

        end

    endfunction


endpackage : mem_subsys_pkg

`endif