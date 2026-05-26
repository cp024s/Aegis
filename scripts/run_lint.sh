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
# pipeline_reg
# ============================================================================

echo -e "\033[0;36m[LINT]\033[0m pipeline_reg"

verilator \
    --lint-only \
    --sv \
    --timing \
    --assert \
    -Wall \
    "${ROOT_DIR}/rtl/common/pipeline/pipeline_reg.sv"


echo -e "\033[0;32m[PASS]\033[0m RTL lint completed successfully"