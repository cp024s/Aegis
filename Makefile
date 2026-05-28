# ============================================================================
# Project Root
# ============================================================================
ROOT_DIR := $(shell pwd)

# ============================================================================
# Default Target
# ============================================================================
.DEFAULT_GOAL := help

# ============================================================================
# Help
# ============================================================================
.PHONY: help
help:
	@echo ""
	@echo "Available targets:"
	@echo ""
	@echo "  make clean             - Clean up build artifacts"
	@echo "  make lint              - Run RTL lint flow"
	@echo "  make smoke             - Run primitive smoke regressions"
	@echo "  make synth             - Run Yosys synthesis sanity checks"
	@echo "  make fifo_tb           - Run FIFO testbench"
	@echo "  make rr_arbiter_tb     - Run RR arbiter testbench"
	@echo "  make skid_buffer_tb    - Run skid buffer testbench"
	@echo "  make pipeline_reg_tb   - Run pipeline register testbench"
	@echo "  make sram_sp_tb        - Run single-port SRAM testbench"
	@echo "  make regress           - Run full regression suite"
	@echo ""

# ============================================================================
# Lint Flow
# ============================================================================
.PHONY: lint
lint:
	@chmod +x scripts/run_lint.sh
	@./scripts/run_lint.sh

# ============================================================================
# Full Regression
# ============================================================================
.PHONY: regress
regress:
	@chmod +x scripts/run_regression.sh
	@./scripts/run_regression.sh

# ============================================================================
# Smoke Regression
# ============================================================================
.PHONY: smoke
smoke:
	@chmod +x scripts/run_fifo_tb.sh
	@chmod +x scripts/run_rr_arbiter_tb.sh
	@chmod +x scripts/run_skid_buffer_tb.sh
	@chmod +x scripts/run_pipeline_reg_tb.sh

	@./scripts/run_fifo_tb.sh
	@./scripts/run_rr_arbiter_tb.sh
	@./scripts/run_skid_buffer_tb.sh
	@./scripts/run_pipeline_reg_tb.sh


# ============================================================================
# Synthesis Sanity
# ============================================================================
.PHONY: synth
synth:
	@chmod +x scripts/run_synth_check.sh
	@./scripts/run_synth_check.sh

# ============================================================================
# Individual Primitive TBs
# ============================================================================
.PHONY: fifo_tb
fifo_tb:
	@chmod +x scripts/run_fifo_tb.sh
	@./scripts/run_fifo_tb.sh

.PHONY: rr_arbiter_tb
rr_arbiter_tb:
	@chmod +x scripts/run_rr_arbiter_tb.sh
	@./scripts/run_rr_arbiter_tb.sh

.PHONY: skid_buffer_tb
skid_buffer_tb:
	@chmod +x scripts/run_skid_buffer_tb.sh
	@./scripts/run_skid_buffer_tb.sh

.PHONY: pipeline_reg_tb
pipeline_reg_tb:
	@chmod +x scripts/run_pipeline_reg_tb.sh
	@./scripts/run_pipeline_reg_tb.sh

.PHONY: sram_sp_tb
sram_sp_tb:
	@chmod +x scripts/run_sram_sp_tb.sh
	@./scripts/run_sram_sp_tb.sh

# ============================================================================
# Clean
# ============================================================================
.PHONY: clean
clean:
	@echo "Cleaning up build artifacts..."
	@rm -rf build/coverage/*
	@rm -rf build/logs/*
	@rm -rf build/sim/*
	@rm -rf build/waves/*
	@rm -rf *.log
	@rm -rf *.out