#!/usr/bin/env bash

set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"

echo -e "\033[0;34m[INFO]\033[0m Starting Yosys synthesis sanity flow..."


# ============================================================================
# sync_fifo
# ============================================================================
echo -e "\033[0;36m[SYNTH]\033[0m sync_fifo"
yosys -p "
    read_verilog -sv ${ROOT_DIR}/rtl/common/fifo/sync_fifo.sv;
    hierarchy -check -top sync_fifo;
    proc;
    opt;
    check;
"


# ============================================================================
# rr_arbiter
# ============================================================================
echo -e "\033[0;36m[SYNTH]\033[0m rr_arbiter"
yosys -p "
    read_verilog -sv ${ROOT_DIR}/rtl/common/arbiter/rr_arbiter.sv;
    hierarchy -check -top rr_arbiter;
    proc;
    opt;
    check;
"


# ============================================================================
# skid_buffer
# ============================================================================
echo -e "\033[0;36m[SYNTH]\033[0m skid_buffer"
yosys -p "
    read_verilog -sv ${ROOT_DIR}/rtl/common/buffer/skid_buffer.sv;
    hierarchy -check -top skid_buffer;
    proc;
    opt;
    check;
"


# ============================================================================
# pipeline_reg
# ============================================================================
echo -e "\033[0;36m[SYNTH]\033[0m pipeline_reg"
yosys -p "
    read_verilog -sv ${ROOT_DIR}/rtl/common/pipeline/pipeline_reg.sv;
    hierarchy -check -top pipeline_reg;
    proc;
    opt;
    check;
"

# ============================================================================
# sram_sp
# ============================================================================
echo -e "\033[0;36m[SYNTH]\033[0m sram_sp"
yosys -p "
    read_verilog -sv ${ROOT_DIR}/rtl/common/ram/sram_sp.sv;
    hierarchy -check -top sram_sp;
    proc;
    opt;
    check;
"

# ============================================================================
# Full Regression ECHO
# ============================================================================
echo -e "\033[0;32m[PASS]\033[0m Yosys synthesis sanity completed"