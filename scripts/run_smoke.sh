#!/usr/bin/env bash

set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BUILD_DIR="${ROOT_DIR}/build"
SIM_DIR="${BUILD_DIR}/sim"
LOG_DIR="${BUILD_DIR}/logs"
WAVE_DIR="${BUILD_DIR}/waves"

mkdir -p "${SIM_DIR}"
mkdir -p "${LOG_DIR}"
mkdir -p "${WAVE_DIR}"

SIMV="${SIM_DIR}/top_tb.out"
LOG_FILE="${LOG_DIR}/smoke.log"

echo "[INFO] Compiling smoke test..."

iverilog \
    -g2012 \
    -Wall \
    -o "${SIMV}" \
    \
    "${ROOT_DIR}/rtl/pkg/mem_subsys_pkg.sv" \
    "${ROOT_DIR}/rtl/pkg/cache_defs_pkg.sv" \
    "${ROOT_DIR}/rtl/pkg/axi_pkg.sv" \
    "${ROOT_DIR}/rtl/pkg/coherency_pkg.sv" \
    \
    "${ROOT_DIR}/rtl/common/fifo/sync_fifo.sv" \
    \
    "${ROOT_DIR}/dv/tb/clock_reset_gen.sv" \
    "${ROOT_DIR}/dv/tb/top_tb.sv"

echo "[INFO] Running smoke simulation..."

vvp "${SIMV}" | tee "${LOG_FILE}"

echo "[INFO] Smoke regression completed successfully."