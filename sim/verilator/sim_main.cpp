#include <verilated.h>
#include <verilated_vcd_c.h>

#include "Vtop_tb.h"

int main(int argc, char** argv) {

    Verilated::commandArgs(argc, argv);

    Vtop_tb* dut = new Vtop_tb;

    Verilated::traceEverOn(true);

    VerilatedVcdC* tfp = new VerilatedVcdC;

    dut->trace(tfp, 99);

    tfp->open("build/waves/top_tb.vcd");

    while (!Verilated::gotFinish()) {

        dut->eval();

        tfp->dump(Verilated::time());

        Verilated::timeInc(1);

    }

    tfp->close();

    delete dut;

    return 0;

}