export BASEDIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

# programs
export BENCHMARK ?= $(BASEDIR)/benchmark
export RISCV     ?= riscv-none-elf-
export ARCH      ?= rv32imcb_zicsr_zifencei
export ABI       ?= ilp32
export PROGRAM   ?= coremark

# simulation
export MAXTIME   ?= 10000000
export DUMP      ?= 0

# fpga
export SYNTHESIS ?= 0

# serial upload
export SERIAL    ?= /dev/ttyUSB0
export SRAM_SIZE ?= 0x80000

# tool commands
export PYTHON     ?= python3
export VERILATOR  ?= verilator
export VLIB       ?= vlib
export VLOG       ?= vlog
export VSIM       ?= vsim
export XVLOG      ?= xvlog
export XELAB      ?= xelab
export XSIM       ?= xsim
export QUARTUS    ?= quartus
export JTAGCONFIG ?= jtagconfig
export VIVADO     ?= vivado
export VERIBLE    ?= verible

BUILD := $(BASEDIR)/build

.DEFAULT_GOAL := help
.PHONY: help programs verilator vsim xsim quartus vivado upload format tools clean

help:
	@echo "usage: make <target> [VARIABLE=value ...]"
	@echo
	@echo "targets:"
	@echo "  programs    compile ISA tests and benchmarks into build/riscv and build/dump"
	@echo "  verilator   simulate PROGRAM with Verilator (also vsim, xsim)"
	@echo "  quartus     program the Altera board, synthesize first with SYNTHESIS=1"
	@echo "  vivado      program the Xilinx board, synthesize first with SYNTHESIS=1"
	@echo "  upload      send PROGRAM over SERIAL to the boot loader of the board"
	@echo "  format      format all SystemVerilog sources with verible"
	@echo "  tools       install the RISC-V toolchain, Verilator and verible (sudo)"
	@echo "  clean       remove build/"
	@echo
	@echo "variables:"
	@echo "  PROGRAM=$(PROGRAM)  prefix of the programs to simulate, e.g. rv32ui, kernel, dhrystone"
	@echo "  MAXTIME=$(MAXTIME)  simulation limit in clock cycles"
	@echo "  DUMP=$(DUMP)  1 writes waveforms and register, CSR and memory traces"
	@echo "  ARCH=$(ARCH)  ABI=$(ABI)  RISCV=$(RISCV)  BENCHMARK=$(BENCHMARK)"
	@echo "  SYNTHESIS=$(SYNTHESIS)  SERIAL=$(SERIAL)  SRAM_SIZE=$(SRAM_SIZE)"

programs:
	$(MAKE) -C $(BENCHMARK) LD_DIR=$(BASEDIR)/sw OUT_DIR=$(BUILD)

verilator vsim xsim: programs
	$(BASEDIR)/sim/run.sh $@

quartus vivado:
	$(BASEDIR)/fpga/$@/run.sh

upload: programs
	@mkdir -p $(BUILD)/upload
	$(RISCV)objcopy -O binary $(BUILD)/riscv/$(PROGRAM).riscv $(BUILD)/upload/$(PROGRAM).bin
	$(PYTHON) $(BASEDIR)/scripts/transfer.py $(SERIAL) $(BUILD)/upload/$(PROGRAM).bin $(SRAM_SIZE)

format:
	$(BASEDIR)/scripts/format.sh

tools:
	$(BASEDIR)/scripts/install-riscv.sh
	$(BASEDIR)/scripts/install-verible.sh
	$(BASEDIR)/scripts/install-verilator.sh

clean:
	rm -rf $(BUILD)
