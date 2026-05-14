`ifndef AEGIS_AXI_PKG_SV
`define AEGIS_AXI_PKG_SV

package axi_pkg;

    import mem_subsys_pkg::*;


    // =========================================================================
    // Package Overview
    // =========================================================================
    //
    // This package defines AXI4 protocol-level architectural structures used
    // throughout the Aegis subsystem.
    //
    // Design Rules:
    //  - Allowed dependency:
    //      * mem_subsys_pkg
    //
    //  - Forbidden dependencies:
    //      * cache_defs_pkg
    //      * coherency_pkg
    //
    // =========================================================================


    // =========================================================================
    // AXI Global Parameters
    // =========================================================================

    parameter int unsigned AXI_ADDR_WIDTH  = AEGIS_ADDR_WIDTH;
    parameter int unsigned AXI_DATA_WIDTH  = AEGIS_DATA_WIDTH;
    parameter int unsigned AXI_ID_WIDTH    = AEGIS_ID_WIDTH;

    parameter int unsigned AXI_STRB_WIDTH  =
        AXI_DATA_WIDTH / 8;

    parameter int unsigned AXI_LEN_WIDTH   = 8;
    parameter int unsigned AXI_SIZE_WIDTH  = 3;

    parameter int unsigned AXI_MAX_BURST_LEN = 16;


    // =========================================================================
    // AXI Basic Typedefs
    // =========================================================================

    typedef logic [AXI_ADDR_WIDTH-1:0] axi_addr_t;
    typedef logic [AXI_DATA_WIDTH-1:0] axi_data_t;
    typedef logic [AXI_STRB_WIDTH-1:0] axi_strb_t;
    typedef logic [AXI_ID_WIDTH-1:0]   axi_id_t;

    typedef logic [AXI_LEN_WIDTH-1:0]  axi_len_t;
    typedef logic [AXI_SIZE_WIDTH-1:0] axi_size_t;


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
    // AXI Cache Attribute Encoding
    // =========================================================================

    typedef enum logic [3:0] {
        AXI_CACHE_DEVICE_NONBUF = 4'b0000,
        AXI_CACHE_DEVICE_BUF    = 4'b0001,
        AXI_CACHE_NORMAL_NONCACHE_NONBUF = 4'b0010,
        AXI_CACHE_NORMAL_CACHE_BUF       = 4'b1111
    } axi_cache_attr_e;


    // =========================================================================
    // AXI Protection Encoding
    // =========================================================================

    typedef struct packed {

        logic privileged;
        logic non_secure;
        logic instruction_access;

    } axi_prot_t;


    // =========================================================================
    // AXI QoS Encoding
    // =========================================================================

    typedef logic [3:0] axi_qos_t;


    // =========================================================================
    // AXI Write Address Channel
    // =========================================================================

    typedef struct packed {

        axi_id_t         id;

        axi_addr_t       addr;

        axi_len_t        len;

        axi_size_t       size;

        axi_burst_e      burst;

        logic            lock;

        axi_cache_attr_e cache;

        axi_prot_t       prot;

        axi_qos_t        qos;

        logic            valid;

    } axi_aw_chan_t;


    // =========================================================================
    // AXI Write Data Channel
    // =========================================================================

    typedef struct packed {

        axi_data_t       data;

        axi_strb_t       strb;

        logic            last;

        logic            valid;

    } axi_w_chan_t;


    // =========================================================================
    // AXI Write Response Channel
    // =========================================================================

    typedef struct packed {

        axi_id_t         id;

        axi_resp_e       resp;

        logic            valid;

    } axi_b_chan_t;


    // =========================================================================
    // AXI Read Address Channel
    // =========================================================================

    typedef struct packed {

        axi_id_t         id;

        axi_addr_t       addr;

        axi_len_t        len;

        axi_size_t       size;

        axi_burst_e      burst;

        logic            lock;

        axi_cache_attr_e cache;

        axi_prot_t       prot;

        axi_qos_t        qos;

        logic            valid;

    } axi_ar_chan_t;


    // =========================================================================
    // AXI Read Data Channel
    // =========================================================================

    typedef struct packed {

        axi_id_t         id;

        axi_data_t       data;

        axi_resp_e       resp;

        logic            last;

        logic            valid;

    } axi_r_chan_t;


    // =========================================================================
    // AXI Transaction Metadata
    // =========================================================================

    typedef struct packed {

        logic            allocated;

        axi_id_t         id;

        axi_addr_t       base_addr;

        axi_len_t        burst_len;

        axi_size_t       burst_size;

        axi_burst_e      burst_type;

        logic            write;

        logic            completed;

        logic            error;

    } axi_txn_meta_t;


    // =========================================================================
    // AXI Outstanding Tracker Entry
    // =========================================================================

    typedef struct packed {

        logic            valid;

        axi_id_t         id;

        logic            is_write;

        logic            response_pending;

        logic            last_seen;

    } axi_outstanding_entry_t;


    // =========================================================================
    // AXI Arbitration Request
    // =========================================================================

    typedef struct packed {

        logic            valid;

        axi_qos_t        qos;

        axi_id_t         id;

    } axi_arb_req_t;


    // =========================================================================
    // AXI Arbitration Grant
    // =========================================================================

    typedef struct packed {

        logic            granted;

        logic [7:0]      grant_idx;

    } axi_arb_rsp_t;


    // =========================================================================
    // AXI Utility Functions
    // =========================================================================

    function automatic int unsigned axi_num_bytes (
        input axi_size_t size
    );

        begin
            axi_num_bytes = (1 << size);
        end

    endfunction


    // =========================================================================
    // AXI Burst Address Advance
    // =========================================================================

    function automatic axi_addr_t axi_next_addr (
        input axi_addr_t  addr,
        input axi_size_t  size
    );

        begin
            axi_next_addr =
                addr + axi_num_bytes(size);
        end

    endfunction


    // =========================================================================
    // AXI Burst Alignment Check
    // =========================================================================

    function automatic logic axi_addr_aligned (
        input axi_addr_t  addr,
        input axi_size_t  size
    );

        begin
            axi_addr_aligned =
                ((addr % axi_num_bytes(size)) == 0);
        end

    endfunction


    // =========================================================================
    // AXI Burst Legality Check
    // =========================================================================

    function automatic logic axi_burst_len_legal (
        input axi_len_t len
    );

        begin
            axi_burst_len_legal =
                (len < AXI_MAX_BURST_LEN);
        end

    endfunction


endpackage : axi_pkg

`endif