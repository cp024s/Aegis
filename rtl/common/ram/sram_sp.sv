`timescale 1ns/1ps

`ifndef SRAM_SP_SV
`define SRAM_SP_SV

module sram_sp #(

    parameter int unsigned DATA_WIDTH = 64,
    parameter int unsigned DEPTH      = 256,

    parameter bit REGISTER_OUTPUT     = 1'b1

)(

    input  logic                            clk,

    // =========================================================================
    // Request Interface
    // =========================================================================

    input  logic                            req_valid,

    input  logic                            req_write,

    input  logic [$clog2(DEPTH)-1:0]        req_addr,

    input  logic [DATA_WIDTH-1:0]           req_wdata,

    input  logic [(DATA_WIDTH/8)-1:0]       req_wstrb,

    // =========================================================================
    // Read Response
    // =========================================================================

    output logic [DATA_WIDTH-1:0]           rsp_rdata

);

    // =========================================================================
    // Storage Array
    // =========================================================================

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];


    // =========================================================================
    // Internal Read Datapath
    // =========================================================================

    logic [DATA_WIDTH-1:0] read_data;


    // =========================================================================
    // Byte Write Logic
    // =========================================================================

    integer byte_idx;

    always_ff @(posedge clk) begin

        if (req_valid && req_write) begin

            for (byte_idx = 0;
                 byte_idx < (DATA_WIDTH / 8);
                 byte_idx++) begin

                if (req_wstrb[byte_idx]) begin

                    mem[req_addr]
                        [(byte_idx * 8) +: 8]
                        <= req_wdata[(byte_idx * 8) +: 8];

                end

            end

        end

    end


    // =========================================================================
    // Read Datapath
    // =========================================================================
    //
    // Synchronous read behavior.
    //
    // Read/write same-address behavior is implementation-defined and should
    // be architecturally avoided by higher-level control logic.
    //
    // =========================================================================

    always_ff @(posedge clk) begin

        if (req_valid && !req_write) begin

            read_data <= mem[req_addr];

        end

    end


    // =========================================================================
    // Optional Output Register
    // =========================================================================

    generate

        if (REGISTER_OUTPUT) begin : gen_registered_output

            logic [DATA_WIDTH-1:0] rsp_rdata_q;

            assign rsp_rdata =
                rsp_rdata_q;

            always_ff @(posedge clk) begin

                rsp_rdata_q <= read_data;

            end

        end

        else begin : gen_unregistered_output

            assign rsp_rdata =
                read_data;

        end

    endgenerate


    // =========================================================================
    // Local Safety Assertions
    // =========================================================================

`ifndef SYNTHESIS

    // -------------------------------------------------------------------------
    // Valid Write Requires Known Address
    // -------------------------------------------------------------------------

    property p_known_write_addr;

        @(posedge clk)

        (req_valid && req_write)
        |-> !$isunknown(req_addr);

    endproperty

    assert property (p_known_write_addr)
    else begin
        $error("sram_sp: unknown write address detected");
    end


    // -------------------------------------------------------------------------
    // Valid Read Requires Known Address
    // -------------------------------------------------------------------------

    property p_known_read_addr;

        @(posedge clk)

        (req_valid && !req_write)
        |-> !$isunknown(req_addr);

    endproperty

    assert property (p_known_read_addr)
    else begin
        $error("sram_sp: unknown read address detected");
    end


    // -------------------------------------------------------------------------
    // Write Strobes Must Be Known
    // -------------------------------------------------------------------------

    property p_known_wstrb;

        @(posedge clk)

        (req_valid && req_write)
        |-> !$isunknown(req_wstrb);

    endproperty

    assert property (p_known_wstrb)
    else begin
        $error("sram_sp: unknown write strobe detected");
    end

`endif


endmodule : sram_sp

`endif
