.PHONY: smoke clean

ROOT_DIR := $(shell pwd)

smoke:
	@chmod +x scripts/run_smoke.sh
	@./scripts/run_smoke.sh

clean:
	rm -rf build/sim/*
	rm -rf build/logs/*
	rm -rf build/waves/*