#!/usr/bin/env bash

set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"

echo -e "\033[0;34m[INFO]\033[0m Starting RTL lint flow..."

# ============================================================================
# sync_fifo
# ============================================================================
echo -e "\033[0;36m[LINT]\033[0m sync_fifo"
verilator \
    --lint-only \
    --sv \
    --timing \
    --assert \
    -Wall \
    "${ROOT_DIR}/rtl/common/fifo/sync_fifo.sv"


# ============================================================================
# rr_arbiter
# ============================================================================
echo -e "\033[0;36m[LINT]\033[0m rr_arbiter"
verilator \
    --lint-only \
    --sv \
    --timing \
    --assert \
    -Wall \
    "${ROOT_DIR}/rtl/common/arbiter/rr_arbiter.sv"


# ============================================================================
# skid_buffer
# ============================================================================
echo -e "\033[0;36m[LINT]\033[0m skid_buffer"
verilator \
    --lint-only \
    --sv \
    --timing \
    --assert \
    -Wall \
    "${ROOT_DIR}/rtl/common/buffer/skid_buffer.sv"


# ============================================================================
# sram_sp
# ============================================================================
echo -e "\033[0;36m[LINT]\033[0m sram_sp"
verilator \
    --lint-only \
    --sv \
    --timing \
    --assert \
    -Wall \
    "${ROOT_DIR}/rtl/common/ram/sram_sp.sv"

# ============================================================================
# l1d_tag_array
# ============================================================================
echo -e "\033[0;36m[LINT]\033[0m l1d_tag_array"
verilator \
    --lint-only \
    --sv \
    --timing \
    --assert \
    -Wall \
    "${ROOT_DIR}/rtl/pkg/mem_subsys_pkg.sv" \
    "${ROOT_DIR}/rtl/pkg/cache_defs_pkg.sv" \
    "${ROOT_DIR}/rtl/common/ram/sram_sp.sv" \
    "${ROOT_DIR}/rtl/l1d_cache/l1d_tag_array.sv"


echo -e "\033[0;32m[PASS]\033[0m RTL lint completed successfully"