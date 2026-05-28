#!/usr/bin/env bash

set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"

SIM_DIR="${ROOT_DIR}/build/sim/sram_sp_tb"

mkdir -p "${SIM_DIR}"
mkdir -p "${ROOT_DIR}/build/waves"

echo -e "\033[0;34m[INFO]\033[0m Starting SRAM verification build..."

rm -rf "${SIM_DIR:?}"/*

verilator \
    --binary \
    --sv \
    --timing \
    --assert \
    -Wall \
    -Wno-fatal \
    -top-module sram_sp_tb \
    -Mdir "${SIM_DIR}" \
    "${ROOT_DIR}/rtl/common/ram/sram_sp.sv" \
    "${ROOT_DIR}/dv/tb/clock_reset_gen.sv" \
    "${ROOT_DIR}/dv/tb/sram_sp_tb.sv"

echo -e "\033[0;34m[INFO]\033[0m Running SRAM verification..."

"${SIM_DIR}/Vsram_sp_tb"

echo -e "\033[0;32m[PASS]\033[0m SRAM verification completed"