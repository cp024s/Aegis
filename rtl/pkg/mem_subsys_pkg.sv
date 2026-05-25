`ifndef MEM_SUBSYS_PKG_SV
`define MEM_SUBSYS_PKG_SV

package mem_subsys_pkg;

    // =========================================================================
    // Architectural Constants
    // =========================================================================

    localparam int BYTE_WIDTH = 8;


    // =========================================================================
    // Generic Request Type Encoding
    // =========================================================================

    typedef enum logic [1:0] {

        REQ_TYPE_LOAD      = 2'd0,
        REQ_TYPE_STORE     = 2'd1,
        REQ_TYPE_PREFETCH  = 2'd2,
        REQ_TYPE_ATOMIC    = 2'd3

    } req_type_e;


    // =========================================================================
    // Generic Transaction Status
    // =========================================================================

    typedef enum logic [2:0] {

        TXN_STATUS_IDLE      = 3'd0,
        TXN_STATUS_ALLOCATED = 3'd1,
        TXN_STATUS_PENDING   = 3'd2,
        TXN_STATUS_REPLAY    = 3'd3,
        TXN_STATUS_COMPLETE  = 3'd4,
        TXN_STATUS_ERROR     = 3'd5

    } txn_status_e;


    // =========================================================================
    // Replay Cause Encoding
    // =========================================================================

    typedef enum logic [2:0] {

        REPLAY_CAUSE_NONE                = 3'd0,
        REPLAY_CAUSE_DEPENDENCY          = 3'd1,
        REPLAY_CAUSE_BANK_CONFLICT       = 3'd2,
        REPLAY_CAUSE_RESOURCE_STALL      = 3'd3,
        REPLAY_CAUSE_MSHR_FULL           = 3'd4,
        REPLAY_CAUSE_COHERENCY_CONFLICT  = 3'd5,
        REPLAY_CAUSE_FORWARDING_CONFLICT = 3'd6,
        REPLAY_CAUSE_UNKNOWN             = 3'd7

    } replay_cause_e;


    // =========================================================================
    // Generic Pipeline State Encoding
    // =========================================================================

    typedef enum logic [1:0] {

        PIPE_STATE_IDLE   = 2'd0,
        PIPE_STATE_VALID  = 2'd1,
        PIPE_STATE_STALL  = 2'd2,
        PIPE_STATE_REPLAY = 2'd3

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

    function automatic integer clog2_ceil (

        input integer value

    );

        integer tmp;

        begin

            tmp = value - 1;

            for (clog2_ceil = 0;
                 tmp > 0;
                 clog2_ceil = clog2_ceil + 1) begin

                tmp = tmp >> 1;

            end

        end

    endfunction


    function automatic integer max2 (

        input integer a,
        input integer b

    );

        begin

            max2 = (a > b) ? a : b;

        end

    endfunction


    function automatic integer min2 (

        input integer a,
        input integer b

    );

        begin

            min2 = (a < b) ? a : b;

        end

    endfunction


    function automatic logic is_pow2 (

        input integer value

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
