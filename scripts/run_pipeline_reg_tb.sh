#!/usr/bin/env bash

set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"

SIM_DIR="${ROOT_DIR}/build/sim/pipeline_reg_tb"

mkdir -p "${SIM_DIR}"
mkdir -p "${ROOT_DIR}/build/waves"

echo -e "\033[0;34m[INFO]\033[0m Starting pipeline register verification build..."

rm -rf "${SIM_DIR:?}"/*

verilator \
    --binary \
    --sv \
    --timing \
    --assert \
    -Wall \
    -Wno-fatal \
    -top-module pipeline_reg_tb \
    -Mdir "${SIM_DIR}" \
    "${ROOT_DIR}/rtl/common/pipeline/pipeline_reg.sv" \
    "${ROOT_DIR}/dv/tb/clock_reset_gen.sv" \
    "${ROOT_DIR}/dv/tb/pipeline_reg_tb.sv"

echo -e "\033[0;34m[INFO]\033[0m Running pipeline register verification..."

"${SIM_DIR}/Vpipeline_reg_tb"

echo -e "\033[0;32m[PASS]\033[0m Pipeline register verification completed"

