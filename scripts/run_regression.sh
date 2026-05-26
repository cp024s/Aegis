#!/usr/bin/env bash

set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"

echo -e "\033[0;34m[INFO]\033[0m Starting full primitive regression flow..."


# ============================================================================
# FIFO
# ============================================================================

echo -e "\033[0;36m[REGRESS]\033[0m sync_fifo"

"${ROOT_DIR}/scripts/run_fifo_tb.sh"


# ============================================================================
# RR Arbiter
# ============================================================================

echo -e "\033[0;36m[REGRESS]\033[0m rr_arbiter"

"${ROOT_DIR}/scripts/run_rr_arbiter_tb.sh"


# ============================================================================
# Skid Buffer
# ============================================================================

echo -e "\033[0;36m[REGRESS]\033[0m skid_buffer"

"${ROOT_DIR}/scripts/run_skid_buffer_tb.sh"


# ============================================================================
# Pipeline Register
# ============================================================================

echo -e "\033[0;36m[REGRESS]\033[0m pipeline_reg"

"${ROOT_DIR}/scripts/run_pipeline_reg_tb.sh"


echo -e "\033[0;32m[PASS]\033[0m Full primitive regression PASSED"