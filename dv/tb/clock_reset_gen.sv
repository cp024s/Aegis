`timescale 1ns/1ps

`ifndef CLOCK_RESET_GEN_SV
`define CLOCK_RESET_GEN_SV

module clock_reset_gen #(

    parameter time CLK_PERIOD = 10ns,

    parameter int unsigned RESET_CYCLES = 10

)(

    output logic clk,
    output logic rst_n

);

    // =========================================================================
    // Clock Generation
    // =========================================================================

    initial begin

        clk = 1'b0;

        forever begin
            #(CLK_PERIOD/2);
            clk = ~clk;
        end

    end


    // =========================================================================
    // Reset Generation
    // =========================================================================

    initial begin

        rst_n = 1'b0;

        repeat (RESET_CYCLES) begin
            @(posedge clk);
        end

        rst_n = 1'b1;

    end

endmodule : clock_reset_gen

`endif
