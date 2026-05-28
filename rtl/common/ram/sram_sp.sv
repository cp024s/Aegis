`timescale 1ns/1ps

`ifndef SRAM_SP_SV
`define SRAM_SP_SV

module sram_sp #(

    parameter int unsigned DATA_WIDTH      = 64,
    parameter int unsigned DEPTH           = 256,

    // =========================================================================
    // Output Registering
    // =========================================================================
    // REGISTER_OUTPUT = 0
    //   -> 1-cycle synchronous read latency
    //
    // REGISTER_OUTPUT = 1
    //   -> 2-cycle synchronous read latency
    // =========================================================================

    parameter bit REGISTER_OUTPUT          = 1'b0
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
    // Read Response Interface
    // =========================================================================
    output logic                            rsp_valid,
    output logic [DATA_WIDTH-1:0]           rsp_rdata
);
    // =========================================================================
    // Local Parameters
    // =========================================================================

    // =========================================================================
    // Storage Array
    // =========================================================================
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // =========================================================================
    // Internal Pipeline State
    // =========================================================================
    logic                  read_valid_q;
    logic [DATA_WIDTH-1:0] read_data_q;

    // =========================================================================
    // Internal Variables
    // =========================================================================
    integer byte_idx;


    // =========================================================================
    // SRAM Access Logic
    // =========================================================================
    // READ_FIRST semantics:
    // If read and write target same address in same cycle,
    // read returns OLD DATA.
    // =========================================================================

    always_ff @(posedge clk) begin
        // ---------------------------------------------------------------------
        // Read Path
        // ---------------------------------------------------------------------
        if (req_valid && !req_write) begin
            read_valid_q <= 1'b1;
            // READ_FIRST behavior:
            // capture OLD contents before write updates memory
            read_data_q <= mem[req_addr];
        end

        else begin
            read_valid_q <= 1'b0;
        end

        // ---------------------------------------------------------------------
        // Write Path
        // ---------------------------------------------------------------------
        if (req_valid && req_write) begin
            for (byte_idx = 0; byte_idx < (DATA_WIDTH / 8); byte_idx++) begin

                if (req_wstrb[byte_idx]) begin

                    mem[req_addr][(byte_idx * 8) +: 8] <= req_wdata[(byte_idx * 8) +: 8];
                end
            end
        end
    end


    // =========================================================================
    // Optional Output Register
    // =========================================================================

    generate

        if (REGISTER_OUTPUT) begin : gen_registered_output

            logic                  rsp_valid_q;
            logic [DATA_WIDTH-1:0] rsp_rdata_q;

            assign rsp_valid = rsp_valid_q;
            assign rsp_rdata = rsp_rdata_q;

            always_ff @(posedge clk) begin

                rsp_valid_q <= read_valid_q;
                rsp_rdata_q <= read_data_q;
            end
        end

        else begin : gen_unregistered_output

            assign rsp_valid = read_valid_q;
            assign rsp_rdata = read_data_q;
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
        (req_valid && req_write) |-> !$isunknown(req_addr);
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
        (req_valid && !req_write) |-> !$isunknown(req_addr);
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
        (req_valid && req_write) |-> !$isunknown(req_wstrb);
    endproperty

    assert property (p_known_wstrb)
    else begin
        $error("sram_sp: unknown write strobe detected");
    end

    // -------------------------------------------------------------------------
    // Response Data Must Be Known When Valid
    // -------------------------------------------------------------------------
    property p_rsp_known_when_valid;
        @(posedge clk)
        rsp_valid |-> !$isunknown(rsp_rdata);
    endproperty

    assert property (p_rsp_known_when_valid)
    else begin
        $error("sram_sp: unknown response data detected");
    end

`endif

endmodule : sram_sp

`endif
