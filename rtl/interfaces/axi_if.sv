`ifndef AEGIS_AXI_IF_SV
`define AEGIS_AXI_IF_SV

interface axi_if #(

    parameter int unsigned AXI_ADDR_WIDTH = 64,
    parameter int unsigned AXI_DATA_WIDTH = 64,
    parameter int unsigned AXI_ID_WIDTH   = 8

)(

    input logic clk,
    input logic rst_n

);

    import axi_pkg::*;


    // =========================================================================
    // Local Parameters
    // =========================================================================

    localparam int unsigned AXI_STRB_WIDTH =
        AXI_DATA_WIDTH / 8;


    // =========================================================================
    // Write Address Channel (AW)
    // =========================================================================

    logic                    aw_valid;
    logic                    aw_ready;

    axi_id_t                 aw_id;
    axi_addr_t               aw_addr;
    axi_len_t                aw_len;
    axi_size_t               aw_size;
    axi_burst_e              aw_burst;

    logic                    aw_lock;
    axi_cache_attr_e         aw_cache;
    axi_prot_t               aw_prot;
    axi_qos_t                aw_qos;


    // =========================================================================
    // Write Data Channel (W)
    // =========================================================================

    logic                    w_valid;
    logic                    w_ready;

    axi_data_t               w_data;
    axi_strb_t               w_strb;

    logic                    w_last;


    // =========================================================================
    // Write Response Channel (B)
    // =========================================================================

    logic                    b_valid;
    logic                    b_ready;

    axi_id_t                 b_id;
    axi_resp_e               b_resp;


    // =========================================================================
    // Read Address Channel (AR)
    // =========================================================================

    logic                    ar_valid;
    logic                    ar_ready;

    axi_id_t                 ar_id;
    axi_addr_t               ar_addr;
    axi_len_t                ar_len;
    axi_size_t               ar_size;
    axi_burst_e              ar_burst;

    logic                    ar_lock;
    axi_cache_attr_e         ar_cache;
    axi_prot_t               ar_prot;
    axi_qos_t                ar_qos;


    // =========================================================================
    // Read Data Channel (R)
    // =========================================================================

    logic                    r_valid;
    logic                    r_ready;

    axi_id_t                 r_id;
    axi_data_t               r_data;
    axi_resp_e               r_resp;

    logic                    r_last;


    // =========================================================================
    // Master Modport
    // =========================================================================
    //
    // Master owns:
    //  - AW/AR/W valid + payload
    //  - B/R ready
    //
    // =========================================================================

    modport master (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Write Address
        // -------------------------------------------------------------

        output aw_valid,
        input  aw_ready,

        output aw_id,
        output aw_addr,
        output aw_len,
        output aw_size,
        output aw_burst,
        output aw_lock,
        output aw_cache,
        output aw_prot,
        output aw_qos,

        // -------------------------------------------------------------
        // Write Data
        // -------------------------------------------------------------

        output w_valid,
        input  w_ready,

        output w_data,
        output w_strb,
        output w_last,

        // -------------------------------------------------------------
        // Write Response
        // -------------------------------------------------------------

        input  b_valid,
        output b_ready,

        input  b_id,
        input  b_resp,

        // -------------------------------------------------------------
        // Read Address
        // -------------------------------------------------------------

        output ar_valid,
        input  ar_ready,

        output ar_id,
        output ar_addr,
        output ar_len,
        output ar_size,
        output ar_burst,
        output ar_lock,
        output ar_cache,
        output ar_prot,
        output ar_qos,

        // -------------------------------------------------------------
        // Read Data
        // -------------------------------------------------------------

        input  r_valid,
        output r_ready,

        input  r_id,
        input  r_data,
        input  r_resp,
        input  r_last

    );


    // =========================================================================
    // Slave Modport
    // =========================================================================
    //
    // Slave owns:
    //  - AW/AR/W ready
    //  - B/R valid + payload
    //
    // =========================================================================

    modport slave (

        input  clk,
        input  rst_n,

        // -------------------------------------------------------------
        // Write Address
        // -------------------------------------------------------------

        input  aw_valid,
        output aw_ready,

        input  aw_id,
        input  aw_addr,
        input  aw_len,
        input  aw_size,
        input  aw_burst,
        input  aw_lock,
        input  aw_cache,
        input  aw_prot,
        input  aw_qos,

        // -------------------------------------------------------------
        // Write Data
        // -------------------------------------------------------------

        input  w_valid,
        output w_ready,

        input  w_data,
        input  w_strb,
        input  w_last,

        // -------------------------------------------------------------
        // Write Response
        // -------------------------------------------------------------

        output b_valid,
        input  b_ready,

        output b_id,
        output b_resp,

        // -------------------------------------------------------------
        // Read Address
        // -------------------------------------------------------------

        input  ar_valid,
        output ar_ready,

        input  ar_id,
        input  ar_addr,
        input  ar_len,
        input  ar_size,
        input  ar_burst,
        input  ar_lock,
        input  ar_cache,
        input  ar_prot,
        input  ar_qos,

        // -------------------------------------------------------------
        // Read Data
        // -------------------------------------------------------------

        output r_valid,
        input  r_ready,

        output r_id,
        output r_data,
        output r_resp,
        output r_last

    );


    // =========================================================================
    // Monitor Modport
    // =========================================================================
    //
    // Passive observation interface for:
    //  - assertions
    //  - scoreboards
    //  - monitors
    //  - protocol checkers
    //
    // =========================================================================

    modport monitor (

        input clk,
        input rst_n,

        input aw_valid,
        input aw_ready,
        input aw_id,
        input aw_addr,
        input aw_len,
        input aw_size,
        input aw_burst,
        input aw_lock,
        input aw_cache,
        input aw_prot,
        input aw_qos,

        input w_valid,
        input w_ready,
        input w_data,
        input w_strb,
        input w_last,

        input b_valid,
        input b_ready,
        input b_id,
        input b_resp,

        input ar_valid,
        input ar_ready,
        input ar_id,
        input ar_addr,
        input ar_len,
        input ar_size,
        input ar_burst,
        input ar_lock,
        input ar_cache,
        input ar_prot,
        input ar_qos,

        input r_valid,
        input r_ready,
        input r_id,
        input r_data,
        input r_resp,
        input r_last

    );


    // =========================================================================
    // Protocol Helper Functions
    // =========================================================================

    function automatic logic aw_handshake();

        aw_handshake = aw_valid && aw_ready;

    endfunction


    function automatic logic w_handshake();

        w_handshake = w_valid && w_ready;

    endfunction


    function automatic logic b_handshake();

        b_handshake = b_valid && b_ready;

    endfunction


    function automatic logic ar_handshake();

        ar_handshake = ar_valid && ar_ready;

    endfunction


    function automatic logic r_handshake();

        r_handshake = r_valid && r_ready;

    endfunction


endinterface : axi_if

`endif