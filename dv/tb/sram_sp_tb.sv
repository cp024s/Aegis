`timescale 1ns/1ps

`ifndef SRAM_SP_TB_SV
`define SRAM_SP_TB_SV

module sram_sp_tb;
    // =========================================================================
    // Parameters
    // =========================================================================
    localparam int unsigned DATA_WIDTH = 64;
    localparam int unsigned DEPTH      = 64;
    localparam bit REGISTER_OUTPUT     = 1'b0;

    // =========================================================================
    // Clock / Reset
    // =========================================================================
    logic clk;
    logic rst_n;

    // =========================================================================
    // DUT Interface
    // =========================================================================
    logic                            req_valid;
    logic                            req_write;
    logic [$clog2(DEPTH)-1:0]        req_addr;

    logic [DATA_WIDTH-1:0]           req_wdata;
    logic [(DATA_WIDTH/8)-1:0]       req_wstrb;

    logic                            rsp_valid;
    logic [DATA_WIDTH-1:0]           rsp_rdata;


    // =========================================================================
    // DUT
    // =========================================================================
    sram_sp #(

        .DATA_WIDTH      (DATA_WIDTH),
        .DEPTH           (DEPTH),
        .REGISTER_OUTPUT (REGISTER_OUTPUT)

    ) u_sram_sp (

        .clk        (clk),

        .req_valid  (req_valid),
        .req_write  (req_write),

        .req_addr   (req_addr),

        .req_wdata  (req_wdata),
        .req_wstrb  (req_wstrb),

        .rsp_valid  (rsp_valid),
        .rsp_rdata  (rsp_rdata)
    );

    // =========================================================================
    // Clock / Reset Generator
    // =========================================================================
    clock_reset_gen #(

        .CLK_PERIOD   (10ns),
        .RESET_CYCLES (10)
    ) u_clock_reset_gen (

        .clk   (clk),
        .rst_n (rst_n)
    );

    // =========================================================================
    // Helpers
    // =========================================================================
    task automatic do_write(
        input logic [$clog2(DEPTH)-1:0] addr,
        input logic [DATA_WIDTH-1:0]    data,
        input logic [(DATA_WIDTH/8)-1:0] strb
    );

        begin

            @(posedge clk);

            req_valid <= 1'b1;
            req_write <= 1'b1;

            req_addr  <= addr;
            req_wdata <= data;
            req_wstrb <= strb;

            @(posedge clk);

            req_valid <= 1'b0;
            req_write <= 1'b0;
        end
    endtask


    task automatic do_read(

        input  logic [$clog2(DEPTH)-1:0] addr,
        output logic [DATA_WIDTH-1:0]    data
    );

        begin
            @(posedge clk);

            req_valid <= 1'b1;
            req_write <= 1'b0;

            req_addr  <= addr;

            @(posedge clk);

            req_valid <= 1'b0;

            if (REGISTER_OUTPUT)
                @(posedge clk);

            assert (rsp_valid)
            else begin

                $error("[ERROR] rsp_valid not asserted");
                $fatal;
            end

            data = rsp_rdata;
        end
    endtask


    // =========================================================================
    // Main Test Sequence
    // =========================================================================
    logic [DATA_WIDTH-1:0] readback_data;

    initial begin

        req_valid = 1'b0;
        req_write = 1'b0;

        req_addr  = '0;
        req_wdata = '0;
        req_wstrb = '0;

        wait(rst_n);

        $display("\033[0;36m[TB]\033[0m Starting SRAM verification...");


        // ---------------------------------------------------------------------
        // TEST1: Full Write + Readback
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST1: full write/read");

        do_write(
            6'h04,
            64'h1122_3344_5566_7788,
            8'hFF
        );

        do_read(
            6'h04,
            readback_data
        );

        assert (readback_data == 64'h1122_3344_5566_7788)
        else begin

            $error("[ERROR] full readback mismatch");
            $fatal;
        end

        $display("\033[0;32m[PASS]\033[0m TEST1 passed");

        // ---------------------------------------------------------------------
        // TEST2: Byte Write Strobes
        // ---------------------------------------------------------------------
        $display("\033[0;34m[INFO]\033[0m TEST2: byte strobes");

        do_write(
            6'h04,
            64'hAAAA_BBBB_CCCC_DDDD,
            8'b0000_1111
        );

        do_read(
            6'h04,
            readback_data
        );

        assert (
            readback_data ==
            64'h1122_3344_CCCC_DDDD
        )
        else begin

            $error("[ERROR] byte strobe behavior incorrect");
            $fatal;
        end

        $display("\033[0;32m[PASS]\033[0m TEST2 passed");

        // ---------------------------------------------------------------------
        // TEST3: READ_FIRST Semantics
        // ---------------------------------------------------------------------
        $display("\033[0;34m[INFO]\033[0m TEST3: READ_FIRST behavior");

        @(posedge clk);

        req_valid <= 1'b1;
        req_write <= 1'b0;

        req_addr  <= 6'h04;

        @(posedge clk);

        req_valid <= 1'b1;
        req_write <= 1'b1;

        req_addr  <= 6'h04;
        req_wdata <= 64'hDEAD_BEEF_DEAD_BEEF;
        req_wstrb <= 8'hFF;

        assert (rsp_valid)
        else begin

            $error("[ERROR] rsp_valid missing");
            $fatal;
        end

        assert (
            rsp_rdata ==
            64'h1122_3344_CCCC_DDDD
        )
        else begin

            $error("[ERROR] READ_FIRST semantics violated");
            $fatal;
        end

        @(posedge clk);

        req_valid <= 1'b0;
        req_write <= 1'b0;

        do_read(
            6'h04,
            readback_data
        );

        assert (
            readback_data ==
            64'hDEAD_BEEF_DEAD_BEEF
        )
        else begin

            $error("[ERROR] updated write data missing");
            $fatal;
        end

        $display("\033[0;32m[PASS]\033[0m TEST3 passed");

        // ---------------------------------------------------------------------
        // TEST4: Back-to-Back Writes
        // ---------------------------------------------------------------------

        $display("\033[0;34m[INFO]\033[0m TEST4: back-to-back writes");

        for (int i = 0; i < 16; i++) begin
            do_write(
                i[5:0],
                64'h1000_0000 + i,
                8'hFF
            );
        end

        for (int i = 0; i < 16; i++) begin
            do_read(
                i[5:0],
                readback_data
            );

            assert (
                readback_data ==
                (64'h1000_0000 + i)
            )
            else begin

                $error("[ERROR] back-to-back data mismatch");
                $fatal;
            end
        end

        $display("\033[0;32m[PASS]\033[0m TEST4 passed");


        // ---------------------------------------------------------------------
        // Finish
        // ---------------------------------------------------------------------

        $display("\033[0;32m[PASS]\033[0m SRAM verification PASSED");
        $finish;
    end

    // =========================================================================
    // Timeout Protection
    // =========================================================================
    initial begin

        #2ms;
        $error("\033[0;31m[ERROR]\033[0m SRAM TB timeout");
        $fatal;
    end

    // =========================================================================
    // Wave Dump
    // =========================================================================
    initial begin
        $dumpfile("build/waves/sram_sp_tb.vcd");
        $dumpvars(0, sram_sp_tb);
    end


endmodule : sram_sp_tb

`endif

