#!/usr/bin/env bash

set -euo pipefail

BLUE='\033[0;34m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BUILD_DIR="${ROOT_DIR}/build"

SIM_DIR="${BUILD_DIR}/sim/skid_buffer_tb"
LOG_DIR="${BUILD_DIR}/logs"

mkdir -p "${SIM_DIR}"
mkdir -p "${LOG_DIR}"

LOG_FILE="${LOG_DIR}/skid_buffer_tb.log"

echo -e "${BLUE}[INFO]${NC} Starting skid buffer verification build..."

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
  --top-module skid_buffer_tb \
  "${ROOT_DIR}/rtl/pkg/mem_subsys_pkg.sv" \
  "${ROOT_DIR}/rtl/common/buffer/skid_buffer.sv" \
  "${ROOT_DIR}/dv/tb/clock_reset_gen.sv" \
  "${ROOT_DIR}/dv/tb/skid_buffer_tb.sv" \
  2>&1 | tee "${LOG_FILE}"

echo -e "${BLUE}[INFO]${NC} Running skid buffer verification..."

"${SIM_DIR}/Vskid_buffer_tb"

echo -e "${GREEN}[INFO]${NC} Skid buffer regression completed successfully."