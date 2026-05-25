`ifndef AXI_PKG_SV
`define AXI_PKG_SV

package axi_pkg;

    import mem_subsys_pkg::*;


    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // Generic AXI transport architecture definition package.
    //
    // Design Rules:
    //  - No fixed-width typedefs
    //  - No cache assumptions
    //  - No coherency assumptions
    //  - No implementation policy assumptions
    //
    // This package defines:
    //  - AXI transaction semantics
    //  - burst semantics
    //  - response semantics
    //  - arbitration metadata
    //  - transport helper utilities
    //
    // =========================================================================


    // =========================================================================
    // AXI Burst Type Encoding
    // =========================================================================

    typedef enum logic [1:0] {

        AXI_BURST_FIXED = 2'b00,
        AXI_BURST_INCR  = 2'b01,
        AXI_BURST_WRAP  = 2'b10

    } axi_burst_e;


    // =========================================================================
    // AXI Response Encoding
    // =========================================================================

    typedef enum logic [1:0] {

        AXI_RESP_OKAY   = 2'b00,
        AXI_RESP_EXOKAY = 2'b01,
        AXI_RESP_SLVERR = 2'b10,
        AXI_RESP_DECERR = 2'b11

    } axi_resp_e;


    // =========================================================================
    // AXI Channel Direction Encoding
    // =========================================================================

    typedef enum logic [2:0] {

        AXI_CH_AW,
        AXI_CH_W,
        AXI_CH_B,
        AXI_CH_AR,
        AXI_CH_R

    } axi_channel_e;


    // =========================================================================
    // AXI Transaction Type
    // =========================================================================

    typedef enum logic [1:0] {

        AXI_TXN_READ,
        AXI_TXN_WRITE,
        AXI_TXN_ATOMIC,
        AXI_TXN_EXCLUSIVE

    } axi_txn_type_e;


    // =========================================================================
    // AXI Arbitration Policy
    // =========================================================================

    typedef enum logic [1:0] {

        AXI_ARB_FIXED_PRIORITY,
        AXI_ARB_ROUND_ROBIN,
        AXI_ARB_QOS,
        AXI_ARB_AGE_BASED

    } axi_arb_policy_e;


    // =========================================================================
    // AXI Transaction Status
    // =========================================================================

    typedef enum logic [2:0] {

        AXI_TXN_IDLE,
        AXI_TXN_ISSUED,
        AXI_TXN_WAIT_RESP,
        AXI_TXN_COMPLETE,
        AXI_TXN_RETRY,
        AXI_TXN_ERROR,
        AXI_TXN_TIMEOUT,
        AXI_TXN_KILLED

    } axi_txn_status_e;


    // =========================================================================
    // AXI Burst Metadata
    // =========================================================================

    typedef struct packed {

        logic wrap;

        logic incrementing;

        logic fixed;

    } axi_burst_attr_t;


    // =========================================================================
    // AXI Transaction Metadata
    // =========================================================================

    typedef struct packed {

        logic issued;

        logic completed;

        logic error;

        logic timeout;

        logic killed;

    } axi_txn_meta_t;


    // =========================================================================
    // AXI Outstanding Entry Metadata
    // =========================================================================

    typedef struct packed {

        logic allocated;

        logic response_pending;

        logic final_beat_seen;

        logic reorder_blocked;

    } axi_outstanding_status_t;


    // =========================================================================
    // AXI Arbitration Request Metadata
    // =========================================================================

    typedef struct packed {

        logic valid;

        logic urgent;

        logic blocked;

    } axi_arb_req_meta_t;


    // =========================================================================
    // AXI Arbitration Response Metadata
    // =========================================================================

    typedef struct packed {

        logic granted;

        logic stalled;

        logic masked;

    } axi_arb_rsp_meta_t;


    // =========================================================================
    // AXI Utility Functions
    // =========================================================================

    // -------------------------------------------------------------------------
    // AXI Bytes Per Beat
    // -------------------------------------------------------------------------

    function automatic int unsigned axi_bytes_per_beat (

        input int unsigned size

    );

        begin

            axi_bytes_per_beat =
                (1 << size);

        end

    endfunction


    // -------------------------------------------------------------------------
    // AXI Burst Length In Beats
    // -------------------------------------------------------------------------

    function automatic int unsigned axi_burst_beats (

        input int unsigned len

    );

        begin

            axi_burst_beats =
                len + 1;

        end

    endfunction


    // -------------------------------------------------------------------------
    // AXI Burst Transfer Bytes
    // -------------------------------------------------------------------------

    function automatic int unsigned axi_total_burst_bytes (

        input int unsigned size,
        input int unsigned len

    );

        begin

            axi_total_burst_bytes =
                axi_bytes_per_beat(size) *
                axi_burst_beats(len);

        end

    endfunction


    // -------------------------------------------------------------------------
    // AXI Alignment Check
    // -------------------------------------------------------------------------

    function automatic logic axi_addr_aligned (

        input longint unsigned addr,
        input int unsigned      size

    );

        begin

            axi_addr_aligned =
                ((addr % axi_bytes_per_beat(size)) == 0);

        end

    endfunction


    // -------------------------------------------------------------------------
    // AXI Burst Legality Check
    // -------------------------------------------------------------------------

    function automatic logic axi_burst_len_legal (

        input int unsigned len

    );

        begin

            axi_burst_len_legal =
                (len < 256);

        end

    endfunction


endpackage : axi_pkg

`endif