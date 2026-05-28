`timescale 1ns/1ps

`ifndef L1D_TAG_ARRAY_SV
`define L1D_TAG_ARRAY_SV

module l1d_tag_array (
    // =========================================================================
    // Clock
    // =========================================================================
    input logic clk,

    // =========================================================================
    // Lookup Interface
    // =========================================================================
    input  logic                             lookup_valid,
    input  cache_defs_pkg::l1d_set_t         lookup_set,
    output logic                             lookup_rsp_valid,
    output cache_defs_pkg::cache_tag_entry_t lookup_entries [cache_defs_pkg::L1D_NUM_WAYS],

    // =========================================================================
    // Metadata Update Interface
    // =========================================================================
    input  logic                             write_valid,
    input  cache_defs_pkg::l1d_set_t         write_set,
    input  cache_defs_pkg::l1d_way_t         write_way,
    input  cache_defs_pkg::cache_tag_entry_t write_entry
);

    // =========================================================================
    // Local Parameters
    // =========================================================================
    localparam int unsigned TAG_ENTRY_WIDTH = $bits(cache_defs_pkg::cache_tag_entry_t);

    // =========================================================================
    // Internal SRAM Signals
    // =========================================================================
    logic                       way_rsp_valid [cache_defs_pkg::L1D_NUM_WAYS];
    logic [TAG_ENTRY_WIDTH-1:0] way_rsp_data [cache_defs_pkg::L1D_NUM_WAYS];
    logic [TAG_ENTRY_WIDTH-1:0] write_entry_packed;

    // =========================================================================
    // Packed Metadata Conversion
    // =========================================================================
    assign write_entry_packed = TAG_ENTRY_WIDTH'(write_entry);

    // =========================================================================
    // Lookup Response Ownership
    // =========================================================================
    assign lookup_rsp_valid = way_rsp_valid[0];

    // =========================================================================
    // Response Consistency Check
    // =========================================================================

`ifndef SYNTHESIS

    always_comb begin

        for (int i = 1; i < cache_defs_pkg::L1D_NUM_WAYS; i++) begin
            assert ( way_rsp_valid[i] == way_rsp_valid[0])
            else begin
                $error( "l1d_tag_array: inconsistent way response valid");
            end
        end
    end

`endif


    // =========================================================================
    // Per-Way Tag SRAMs
    // =========================================================================
    genvar way;

    generate
        for (way = 0; way < cache_defs_pkg::L1D_NUM_WAYS; way++ ) begin : gen_tag_way
            sram_sp #(
                .DATA_WIDTH      (TAG_ENTRY_WIDTH),
                .DEPTH           (cache_defs_pkg::L1D_NUM_SETS),
                .REGISTER_OUTPUT (1'b0)
            ) u_tag_ram (
                .clk ( clk ),
                // -------------------------------------------------------------
                // Request Interface
                // -------------------------------------------------------------
                .req_valid ( lookup_valid || ( write_valid &&(write_way == cache_defs_pkg::l1d_way_t'(way)))),
                .req_write ( write_valid  && ( write_way == cache_defs_pkg::l1d_way_t'(way))),
                .req_addr  (( write_valid  && (write_way == cache_defs_pkg::l1d_way_t'(way))) ? write_set : lookup_set ),
                .req_wdata ( write_entry_packed),
                .req_wstrb ( {(TAG_ENTRY_WIDTH/8){1'b1}}),

                // -------------------------------------------------------------
                // Response Interface
                // -------------------------------------------------------------
                .rsp_valid ( way_rsp_valid[way]),
                .rsp_rdata ( way_rsp_data[way])
            );

            // -------------------------------------------------------------
            // Metadata Unpacking
            // -------------------------------------------------------------
            assign lookup_entries[way] = cache_defs_pkg::cache_tag_entry_t'( way_rsp_data[way]);
        end
    endgenerate


    // =========================================================================
    // Local Safety Assertions
    // =========================================================================
`ifndef SYNTHESIS

    // -------------------------------------------------------------------------
    // Lookup Set Must Be Known
    // -------------------------------------------------------------------------
    property p_lookup_set_known;
        @(posedge clk)
        lookup_valid |-> !$isunknown(lookup_set);
    endproperty

    assert property (p_lookup_set_known)
    else begin
        $error( "l1d_tag_array: unknown lookup set detected");
    end

    // -------------------------------------------------------------------------
    // Write Set Must Be Known
    // -------------------------------------------------------------------------
    property p_write_set_known;
        @(posedge clk)
        write_valid |-> !$isunknown(write_set);
    endproperty

    assert property (p_write_set_known)
    else begin
        $error( "l1d_tag_array: unknown write set detected");
    end

    // -------------------------------------------------------------------------
    // Write Way Must Be Known
    // -------------------------------------------------------------------------
    property p_write_way_known;
        @(posedge clk)
        write_valid |-> !$isunknown(write_way);
    endproperty

    assert property (p_write_way_known)
    else begin
        $error( "l1d_tag_array: unknown write way detected");
    end
`endif

endmodule : l1d_tag_array

`endif

