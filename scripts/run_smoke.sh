#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BUILD_DIR="${ROOT_DIR}/build"

SIM_DIR="${BUILD_DIR}/sim"
LOG_DIR="${BUILD_DIR}/logs"
WAVE_DIR="${BUILD_DIR}/waves"

mkdir -p "${SIM_DIR}"
mkdir -p "${LOG_DIR}"
mkdir -p "${WAVE_DIR}"

LOG_FILE="${LOG_DIR}/smoke.log"

echo "[INFO] Starting Verilator smoke build..."

verilator \
  --binary \
  --sv \
  --trace \
  --timing \
  --assert \
  -Wall \
  -Wno-fatal \
  -Wno-TIMESCALEMOD \
  -Mdir "${SIM_DIR}" \
  --top-module top_tb \
  "${ROOT_DIR}/rtl/pkg/mem_subsys_pkg.sv" \
  "${ROOT_DIR}/rtl/pkg/cache_defs_pkg.sv" \
  "${ROOT_DIR}/rtl/pkg/axi_pkg.sv" \
  "${ROOT_DIR}/rtl/pkg/coherency_pkg.sv" \
  "${ROOT_DIR}/rtl/common/fifo/sync_fifo.sv" \
  "${ROOT_DIR}/rtl/common/buffer/skid_buffer.sv" \
  "${ROOT_DIR}/rtl/common/arbiter/rr_arbiter.sv" \
  "${ROOT_DIR}/rtl/common/pipeline/pipeline_reg.sv" \
  "${ROOT_DIR}/rtl/common/ram/sram_sp.sv" \
  "${ROOT_DIR}/dv/tb/clock_reset_gen.sv" \
  "${ROOT_DIR}/dv/tb/top_tb.sv" \
  2>&1 | tee "${LOG_FILE}"

echo "[INFO] Running simulation..."

"${SIM_DIR}/Vtop_tb"

echo "[INFO] Smoke regression completed successfully."
