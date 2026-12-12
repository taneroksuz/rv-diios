# RV-DIIOS (RISC-V Dual-Issue In-Order Superscalar)

A 6-stage dual-issue in-order superscalar RV32IMCB processor with a small SoC for simulation and FPGA boards.

## Specification

### Architecture
- RV32IMCB (Zba, Zbb, Zbs), Zicsr, Zifencei, machine mode
- Fast multiplication unit
- Slow division unit
- Branch target cache with bimodal branch predictor
### Memory
- Harvard bus architecture
- Instruction and data tightly integrated memories (ITIM, DTIM)
### Peripheral
- UART, 115200 baud, 8 data bits, no parity, 1 stop bit
- CLINT with `mtime` and `mtimecmp`
- SPI

## Repository layout

```
rv-diios/
├── Makefile              entry point for every task, run `make` for help
├── README.md
├── benchmark/            submodule cpu-benchmark: ISA tests, benchmarks, FreeRTOS test
├── rtl/                  synthesizable SystemVerilog
│   ├── files.f           source list in compile order, shared by all tools
│   ├── configure.sv      configuration for simulation (memory map, sizes, options)
│   ├── pkg/              packages: constants, functions, wires
│   ├── core/             the processor, top module cpu.sv
│   └── soc/              system around it, top module soc.sv: bus, ITIM, DTIM, ROM, CLINT, UART, SPI, bridge
├── tb/
│   ├── testbench.sv      simulation top: clock, reset, tohost check, traces
│   └── ram.sv            external memory model, loaded from ram.dat
├── sw/                   startup and linker files used to build the programs
│   ├── startup.S         start-up of bare-metal programs
│   ├── crt.S             start-up of FreeRTOS programs
│   ├── linker.ld         memory layout of the programs
│   └── rom.S, rom.ld     boot loader in the on-chip ROM
├── sim/
│   ├── run.sh            simulation driver for Verilator, Questa/ModelSim and xsim
│   └── xsim.tcl          waveform settings of xsim
├── fpga/
│   ├── run.sh, run.ps1   synthesize and program from Linux bash or Windows PowerShell
│   ├── upload.sh, upload.ps1   send a program to the boot loader from Linux bash or Windows PowerShell
│   ├── rtl_files.tcl     reads rtl/files.f for the FPGA tools
│   ├── quartus/          Terasic DE23-Lite (Altera Agilex 3, A3CZ135BB18AE7S)
│   │   ├── rtl/          top, SDRAM controller, board configure.sv and tim.sv
│   │   ├── constraints/  pins.tcl, top.sdc
│   │   ├── ip/           PLL
│   │   └── synthesis.tcl
│   └── vivado/           Digilent Nexys 4 DDR (AMD Artix-7, xc7a100tcsg324-1)
│       ├── rtl/          top, DDR2 controller, board configure.sv and tim.sv
│       ├── constraints/  top.xdc, ddr2.xdc
│       ├── ip/           PLL
│       └── synthesis.tcl, program.tcl
├── scripts/
│   ├── install-*.sh      installers of the RISC-V toolchain, Verilator and verible
│   ├── format.sh         verible formatting of all SystemVerilog files
│   ├── bin2dat.py        memory image for the simulation (ram.dat)
│   ├── bin2coe.py, bin2hex.py, bin2mif.py   memory images for FPGA tools
│   ├── rom2sv.py         converts build/bin/rom.bin into the case table of rtl/soc/rom.sv
│   └── compare.py        compares two register or memory trace files
└── build/                everything generated (ignored by git)
    ├── riscv/, dump/     compiled programs and their disassembly
    ├── bin/rom.bin       boot loader image
    ├── sim/<tool>/       simulator work directory and per-program output
    ├── fpga/<tool>/      FPGA project, IP output, logs, top.bit and top.sof
    └── upload/           flat binaries sent to the boot loader
```

## Quick start

```console
git clone --recurse-submodules https://github.com/taneroksuz/rv-diios.git
cd rv-diios
make tools            # once: RISC-V GCC, Verilator, verible (needs sudo)
make verilator        # compile the programs and simulate CoreMark
```

`make` without a target prints all targets and the current settings.

## Make targets

| Target      | Action                                                                     |
|-------------|----------------------------------------------------------------------------|
| `programs`  | compile ISA tests, benchmarks, FreeRTOS test and boot loader into `build/` |
| `verilator` | compile the programs if needed, then simulate `PROGRAM` with Verilator     |
| `vsim`      | the same with Questa/ModelSim                                              |
| `xsim`      | the same with the Vivado simulator                                         |
| `format`    | format all SystemVerilog files with verible                                |
| `tools`     | install the RISC-V toolchain, Verilator and verible                        |
| `clean`     | remove `build/`                                                            |

| Variable    | Default                     | Meaning                                                      |
|-------------|-----------------------------|--------------------------------------------------------------|
| `PROGRAM`   | `coremark`                  | name prefix of the programs to simulate                      |
| `MAXTIME`   | `10000000`                  | simulation limit in clock cycles                             |
| `DUMP`      | `0`                         | `1` writes waveforms and register, CSR and memory traces     |
| `ARCH`      | `rv32imcb_zicsr_zifencei`   | `-march` of the programs, selects the ISA tests too          |
| `ABI`       | `ilp32`                     | `-mabi` of the programs                                      |
| `RISCV`     | `riscv-none-elf-`           | toolchain prefix                                             |
| `BENCHMARK` | `benchmark`                 | cpu-benchmark checkout used to build the programs            |

Tool commands can be overridden too, e.g. `make verilator VERILATOR=/opt/verilator/bin/verilator`.

## Simulation

```console
make verilator                     # CoreMark
make verilator PROGRAM=dhrystone
make verilator PROGRAM=kernel      # all integer kernels
make verilator PROGRAM=rv32ui      # all base ISA tests
make verilator PROGRAM=            # every program
make verilator PROGRAM=sort DUMP=1 MAXTIME=1000000
```

`PROGRAM` selects every file in `build/riscv/` whose name starts with it; the
boot loader `rom` is only simulated when it is named. The model is built once,
then each program is loaded into the memory model and runs until it writes to
`tohost` or `MAXTIME` cycles have passed. A program passes when it writes `1`
(the riscv-tests convention, see `benchmark/README.md`). The run ends with a
summary and fails when a program failed:

```
=== summary: 12 passed, 0 failed, 30 seconds
```

Console output, the memory image and, with `DUMP=1`, the waveform
(`.fst`, `.wlf` or `.wdb`) and the register (`.reg`), CSR (`.csr`) and memory
(`.mem`) traces are written to `build/sim/<tool>/output/`. Waveforms of
Verilator need `liblz4-dev`, which `make tools` installs.

The programs are listed in `benchmark/README.md`: ISA tests `rv32*`, integer
kernels `kernel-*`, `coremark`, `dhrystone` and `freertos`.

## FPGA

| Board                | FPGA                            | Tool              | External memory |
|----------------------|---------------------------------|-------------------|-----------------|
| Digilent Nexys 4 DDR | AMD Artix-7 xc7a100tcsg324-1    | Vivado            | DDR2            |
| Terasic DE23-Lite    | Altera Agilex 3 A3CZ135BB18AE7S | Quartus Prime Pro | SDRAM           |

The FPGA scripts are run directly instead of through the Makefile, so they work
the same way from the repository root in Linux bash and in Windows PowerShell
(in fact from any directory). Everything they generate goes to `build/`.

Synthesize, implement and program the board, or only program the existing
bitstream without `--synthesis` / `-Synthesis`:

```console
fpga/run.sh vivado --synthesis                 # Linux bash
fpga/run.sh quartus --synthesis
.\fpga\run.ps1 vivado -Synthesis               # Windows PowerShell
.\fpga\run.ps1 quartus -Synthesis
```

The projects, IP output, logs, `top.bit` and `top.sof` are written to
`build/fpga/<tool>/`, or to `FPGA_BUILD` when it is set. Quartus and Vivado
cannot keep their projects on a network drive, so when `run.ps1` runs from the
WSL share (`\\wsl.localhost\...` or a drive letter mapped to it) it builds in
`%LOCALAPPDATA%\<project>\fpga\<tool>\` and prints that directory. The vendor
tools must be on `PATH`; `VIVADO`, `QUARTUS` and `JTAGCONFIG` override the
commands and `VIVADO_HW_TARGET` selects the Vivado hardware target.

The FPGA flows read the same `rtl/files.f`. A file in `fpga/<tool>/rtl/` with
the same name as an RTL file replaces it for that board; this is how the
board-specific `configure.sv` (clock, memory sizes) and `tim.sv` (vendor RAM)
are selected.

After programming, the boot loader in the ROM waits for a program on the UART
(115200 baud, 8N1). Compile the programs first with `make programs` (on
Windows e.g. in WSL), then send one:

```console
fpga/upload.sh --program coremark --serial /dev/ttyUSB0      # Linux bash
.\fpga\upload.ps1 -Program coremark -Serial COM3             # Windows PowerShell
```

Both scripts convert `build/riscv/<program>.riscv` into the same flat binary as
`objcopy -O binary`, so they need neither the RISC-V toolchain nor Python. They
send the first `--sram-size` / `-SramSize` bytes (default `0x80000`) with a
progress bar and then print what the board answers until it has been silent for
`--timeout` / `-Timeout` seconds (default 120). Without a valid port they list
the available ones.

If PowerShell refuses to run scripts, start them with
`powershell -ExecutionPolicy Bypass -File fpga\run.ps1 vivado`.

## Memory map

| Region | Base         | Description                      |
|--------|--------------|----------------------------------|
| ROM    | `0x00000000` | boot loader                      |
| SPI    | `0x00100000` | SPI controller                   |
| UART   | `0x01000000` | data (write transmits, read returns the received byte), `+0x04` receive interrupt flag |
| CLINT  | `0x02000000` | `mtimecmp` at `+0x4000`, `mtime` at `+0xBFF8` |
| ITIM   | `0x10000000` | instruction memory of the running program |
| DTIM   | `0x20000000` | data memory of the running program |
| RAM    | `0x80000000` | external memory, programs are loaded here |
| tohost | `0x90000000` | end of simulation (testbench only) |

Sizes and the clock frequencies are set in `rtl/configure.sv` and in the
`fpga/<tool>/rtl/configure.sv` of each board.

## Results

Measured with `make verilator` (rv32imcb_zicsr_zifencei, GCC 15.2, default flags of
cpu-benchmark, 10 iterations):

| Benchmark | Result |
|-----------|--------|
| CoreMark  | 5.453 CoreMark/MHz |
| Dhrystone | 2.230 DMIPS/MHz |

## FPGA resources

Utilization after place and route with `fpga/<tool>/synthesis.tcl` (CPU at
25 MHz). "Whole design" includes the SoC (bus, CLINT, UART, SPI, ROM, TIM) and
the external memory controller; "CPU" is the core alone (`soc_comp/cpu_comp`).

Digilent Nexys 4 DDR (xc7a100tcsg324-1), Vivado 2026.1, worst setup slack 0.977 ns:

| Resource | Whole design | CPU | Device |
|----------|-------------:|----:|-------:|
| LUTs | 15,788 | 14,226 | 63,400 |
| LUTs as memory | 480 | 480 | 19,000 |
| Registers (FFs) | 6,666 | 4,956 | 126,800 |
| Block RAM (36 Kb tiles) | 67 | 3 | 135 |
| DSP48E1 | 4 | 4 | 240 |

Terasic DE23-Lite (A3CZ135BB18AE7S), Quartus Prime Pro 26.3, worst setup slack 1.865 ns:

| Resource | Whole design | CPU | Device |
|----------|-------------:|----:|-------:|
| ALMs | 10,161 | 8,427 | 45,800 |
| ALUTs | 15,200 | 12,780 | – |
| Registers | 8,718 | 7,373 | – |
| M20K blocks | 134 | 6 | 353 |
| Block memory bits | 2,158,592 | 61,440 | 7,229,440 |
| DSP blocks | 2 | 2 | 184 |
