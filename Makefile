#   make sim   TB=router           build and run tb/tb_router.sv (default: noc)
#   make waves TB=router           same, then open the waveform
#   make test                      run every testbench
#   make lint                      strict lint (one module: TOP=router)
#   make clean                     remove build output

VERILATOR ?= verilator
VIEWER    ?= surfer
TB        ?= fifo
TOP       ?= fifo

PKG  := rtl/noc_pkg.sv
RTL  := $(PKG) $(filter-out $(PKG),$(wildcard rtl/*.sv))
TBS  := $(patsubst tb/tb_%.sv,%,$(wildcard tb/tb_*.sv))

VFLAGS := --binary --timing --timescale 1ns/1ps --assert --trace-fst --trace-structs -j 0

.DEFAULT_GOAL := sim
.DELETE_ON_ERROR:
.PHONY: sim waves test lint clean
.SECONDARY:

sim: build/$(TB)/sim
	./$<

wave_gen: build/$(TB)/sim
	-./$<

waves: wave_gen
	$(VIEWER) build/$(TB).fst

test: $(TBS:%=build/%/sim)
	@fail=0; for t in $(TBS); do ./build/$$t/sim || fail=1; done; exit $$fail

build/%/sim: tb/tb_%.sv $(RTL) Makefile
	@mkdir -p $(@D)
	$(VERILATOR) $(VFLAGS) --top-module tb_$* --Mdir $(@D) -o sim $(RTL) $<
	@touch $@

lint:
	$(VERILATOR) --lint-only -Wall -Wno-fatal --top-module $(TOP) $(RTL)

clean:
	rm -rf build
