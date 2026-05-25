`ifndef AXI_IF_SV
`define AXI_IF_SV

interface axi_if #(

    parameter int unsigned ADDR_WIDTH = 64,
    parameter int unsigned DATA_WIDTH = 64,
    parameter int unsigned ID_WIDTH   = 8,
    parameter int unsigned USER_WIDTH = 1

)(

    input logic clk,
    input logic rst_n

);

    import axi_pkg::*;


    // =========================================================================
    // Local Parameters
    // =========================================================================

    localparam int unsigned STRB_WIDTH =
        DATA_WIDTH / BYTE_WIDTH;


    // =========================================================================
    // AXI Write Address Channel
    // =========================================================================

    logic                   aw_valid;
    logic                   aw_ready;

    logic [ID_WIDTH-1:0]   aw_id;

    logic [ADDR_WIDTH-1:0] aw_addr;

    logic [7:0]            aw_len;
    logic [2:0]            aw_size;

    axi_burst_e            aw_burst;

    logic                  aw_lock;
    logic [3:0]            aw_cache;
    logic [2:0]            aw_prot;
    logic [3:0]            aw_qos;

    logic [USER_WIDTH-1:0] aw_user;


    // =========================================================================
    // AXI Write Data Channel
    // =========================================================================

    logic                    w_valid;
    logic                    w_ready;

    logic [DATA_WIDTH-1:0]  w_data;

    logic [STRB_WIDTH-1:0]  w_strb;

    logic                   w_last;

    logic [USER_WIDTH-1:0] w_user;


    // =========================================================================
    // AXI Write Response Channel
    // =========================================================================

    logic                   b_valid;
    logic                   b_ready;

    logic [ID_WIDTH-1:0]   b_id;

    axi_resp_e             b_resp;

    logic [USER_WIDTH-1:0] b_user;


    // =========================================================================
    // AXI Read Address Channel
    // =========================================================================

    logic                   ar_valid;
    logic                   ar_ready;

    logic [ID_WIDTH-1:0]   ar_id;

    logic [ADDR_WIDTH-1:0] ar_addr;

    logic [7:0]            ar_len;
    logic [2:0]            ar_size;

    axi_burst_e            ar_burst;

    logic                  ar_lock;
    logic [3:0]            ar_cache;
    logic [2:0]            ar_prot;
    logic [3:0]            ar_qos;

    logic [USER_WIDTH-1:0] ar_user;


    // =========================================================================
    // AXI Read Data Channel
    // =========================================================================

    logic                    r_valid;
    logic                    r_ready;

    logic [ID_WIDTH-1:0]    r_id;

    logic [DATA_WIDTH-1:0]  r_data;

    axi_resp_e              r_resp;

    logic                   r_last;

    logic [USER_WIDTH-1:0] r_user;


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

        // ---------------------------------------------------------------------
        // Write Address Channel
        // ---------------------------------------------------------------------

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
        output aw_user,

        // ---------------------------------------------------------------------
        // Write Data Channel
        // ---------------------------------------------------------------------

        output w_valid,
        input  w_ready,

        output w_data,
        output w_strb,
        output w_last,
        output w_user,

        // ---------------------------------------------------------------------
        // Write Response Channel
        // ---------------------------------------------------------------------

        input  b_valid,
        output b_ready,

        input  b_id,
        input  b_resp,
        input  b_user,

        // ---------------------------------------------------------------------
        // Read Address Channel
        // ---------------------------------------------------------------------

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
        output ar_user,

        // ---------------------------------------------------------------------
        // Read Data Channel
        // ---------------------------------------------------------------------

        input  r_valid,
        output r_ready,

        input  r_id,
        input  r_data,
        input  r_resp,
        input  r_last,
        input  r_user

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

        // ---------------------------------------------------------------------
        // Write Address Channel
        // ---------------------------------------------------------------------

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
        input  aw_user,

        // ---------------------------------------------------------------------
        // Write Data Channel
        // ---------------------------------------------------------------------

        input  w_valid,
        output w_ready,

        input  w_data,
        input  w_strb,
        input  w_last,
        input  w_user,

        // ---------------------------------------------------------------------
        // Write Response Channel
        // ---------------------------------------------------------------------

        output b_valid,
        input  b_ready,

        output b_id,
        output b_resp,
        output b_user,

        // ---------------------------------------------------------------------
        // Read Address Channel
        // ---------------------------------------------------------------------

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
        input  ar_user,

        // ---------------------------------------------------------------------
        // Read Data Channel
        // ---------------------------------------------------------------------

        output r_valid,
        input  r_ready,

        output r_id,
        output r_data,
        output r_resp,
        output r_last,
        output r_user

    );


    // =========================================================================
    // Monitor Modport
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
        input aw_user,

        input w_valid,
        input w_ready,
        input w_data,
        input w_strb,
        input w_last,
        input w_user,

        input b_valid,
        input b_ready,
        input b_id,
        input b_resp,
        input b_user,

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
        input ar_user,

        input r_valid,
        input r_ready,
        input r_id,
        input r_data,
        input r_resp,
        input r_last,
        input r_user

    );


    // =========================================================================
    // Handshake Helper Functions
    // =========================================================================

    function automatic logic aw_handshake();

        aw_handshake =
            aw_valid && aw_ready;

    endfunction


    function automatic logic w_handshake();

        w_handshake =
            w_valid && w_ready;

    endfunction


    function automatic logic b_handshake();

        b_handshake =
            b_valid && b_ready;

    endfunction


    function automatic logic ar_handshake();

        ar_handshake =
            ar_valid && ar_ready;

    endfunction


    function automatic logic r_handshake();

        r_handshake =
            r_valid && r_ready;

    endfunction


endinterface : axi_if

`endif
