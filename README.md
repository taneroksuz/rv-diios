# RV-DIIOS (RISC-V Dual-Issue In-Order Superscalar)

A 6-stage dual-issue in-order superscalar RV32IMCB processor with a small SoC for simulation and FPGA boards.

## Highlights

| Core | Pipeline | ISA | CoreMark/MHz | DMIPS/MHz | CPU LUTs (Artix-7) |
|------|----------|-----|-------------:|----------:|-------------------:|
| [rv-siios](https://github.com/taneroksuz/rv-siios) | 2-stage, single-issue, in-order | RV32IMC | 3.709 | 1.513 | 2,878 |
| **rv-diios** | 6-stage, dual-issue, in-order | RV32IMCB | **5.453** | **2.230** | 9,479 |
| [rv-qiooos](https://github.com/taneroksuz/rv-qiooos) | 8-stage, quad-issue, out-of-order | RV32IMCB | 6.384 | 2.373 | 45,092 |

- Runs on Digilent Nexys 4 DDR (Artix-7) and Terasic DE23-Lite (Agilex 3), with SoC, Wishbone bus, CLIC, debug module (JTAG, OpenOCD, GDB) and FreeRTOS
- Verified with riscv-tests, CoreMark, Dhrystone and FreeRTOS in Verilator; details in [Results](#results) and [FPGA resources](#fpga-resources)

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
- Wishbone B4 (pipelined) system bus, CPU, DMA controller and debug module as masters
- CLIC interrupt controller: 8 sources, 8 levels, preemption, threshold
- CLINT with `mtime` and `mtimecmp`
- 2 UARTs (115200 baud default, 8N1): UART0 loads programs, UART1 is the console
- SPI master (modes 0-3), I2C master, 32-bit GPIO, 4-channel PWM
- Watchdog timer, single-channel DMA controller
- RISC-V debug module (Debug Specification 1.0) with a JTAG port for OpenOCD and GDB

## Pipeline

```text
  +--------------------------------------------------------------------------------------+
  | next PC: trap -> mtvec, mret -> mepc, mispredicted branch/jump -> correct address,   |
  |          fence -> next instruction, predicted taken -> BTB target, otherwise PC + 8  |
  +--------------------------------------------------------------------------------------+
    |
    | 2 x 32-bit instruction read (PC, PC + 4) on 2 instruction ports
    v
+=========================================== STAGE 1: FETCH ===========================================+
| +---------------------------------------+    +-------------------------------------------------+     |
| | instruction buffer                    |    | BTAC: BTB (512 entries) + bimodal BHT (1024 x   |     |
| | 16-bit parcels, aligns compressed and |--->| 2-bit counters), looked up with the PCs leaving |     |
| | 32-bit instructions, up to 2 a cycle  |    | the buffer; predicted taken redirects next PC   |     |
| +---------------------------------------+    +-------------------------------------------------+     |
|     | instruction 0, instruction 1                                                                   |
+======================================================================================================+
    |
    v
+========================================== STAGE 2: DECODE ===========================================+
| +---------------------------------------------+  +---------------------------------------------+     |
| | lane 0: base decoder (32-bit instructions)  |  | lane 1: base decoder (32-bit instructions)  |     |
| |         + compressed decoder (16-bit)       |  |         + compressed decoder (16-bit)       |     |
| +---------------------------------------------+  +---------------------------------------------+     |
+======================================================================================================+
    |
    v
+=========================================== STAGE 3: ISSUE ===========================================+
| +----------------------------------------------------------------------------------------------+     |
| | hazard queue (2 x 4 entries) pairs the instructions; it issues only one when lane 1 reads    |     |
| | the result of lane 0, or for fence, mret, wfi, CSR access, a load + store pair, two          |     |
| | multiplications, two divisions or debug single step                                          |     |
| +----------------------------------------------------------------------------------------------+     |
|                                                |                                                     |
|                                                v                                                     |
| +----------------------------------------------------------------------------------------------+     |
| | register file read (4 ports) + CSR read + forwarding from execute and memory (both lanes)    |     |
| | BTAC prediction attached; stall on load-use (load in execute) or CSR write in flight         |     |
| +----------------------------------------------------------------------------------------------+     |
+======================================================================================================+
    |
    v
+========================================== STAGE 4: EXECUTE ==========================================+
| +-------------------------------------+  +-------------------------------------+                     |
| | lane 0: ALU (base, Zba, Zbs, Zbb    |  | lane 1: ALU (base, Zba, Zbs, Zbb    |                     |
| |         logic/min/max/rotate,       |  |         logic/min/max/rotate,       |                     |
| |         branch compare)             |  |         branch compare)             |                     |
| |         bit ALU (clz, ctz, cpop,    |  |         bit ALU (clz, ctz, cpop,    |                     |
| |         orc.b, rev8, sext, zext.h)  |  |         orc.b, rev8, sext, zext.h)  |                     |
| |         AGU                         |  |         AGU                         |                     |
| +-------------------------------------+  +-------------------------------------+                     |
| +-------------------------------------------------------------------------------+                    |
| | shared: multiplier (single cycle), divider (iterative, stalls), CSR ALU       |                    |
| +-------------------------------------------------------------------------------+                    |
| branch/jump resolution -> BTAC update; misprediction redirects next PC and flushes decode and issue  |
|                                                                                                      |
|     | results                                         | load/store requests on 2 data ports          |
+======================================================================================================+
    |                                                 |
    v                                                 v
+========================================== STAGE 5: MEMORY ===========================================+
| +----------------------------------+  +----------------------------------------------------------+   |
| | LSU 0, LSU 1: load data align,   |->| register file write (2 ports), forwarding to issue,      |   |
| | extend; wait for the data ports  |  | CSR write, exceptions, interrupts -> trap / mret,        |   |
| +----------------------------------+  | fence -> refetch next instruction                        |   |
|                                       +----------------------------------------------------------+   |
+======================================================================================================+
    |
    v
+========================================= STAGE 6: WRITEBACK =========================================+
| final pipeline register                                                                              |
+======================================================================================================+
```

- Branches and jumps are predicted in fetch and resolved in execute. A misprediction restarts fetch
  at the correct address and flushes decode and issue.
- The results of execute and memory are forwarded to issue for both lanes. An instruction that
  needs the data of a load in execute waits in issue until the load reaches memory.
- The register file and the CSRs are written at the end of the memory stage; writeback only holds
  the last pipeline register.

## Repository layout

```
rv-diios/
├── Makefile              entry point for every task, run `make` for help
├── README.md
├── benchmark/            submodule cpu-benchmark: ISA tests, benchmarks, FreeRTOS test
├── rtl/                  synthesizable SystemVerilog
│   ├── files.f           source list in compile order, shared by all tools
│   ├── configure.sv      configuration for simulation (memory map, sizes, options)
│   ├── pkg/              packages: constants, functions, wires, wishbone, memory_map
│   ├── core/             the processor, top module cpu.sv
│   └── soc/              system around it, top module soc.sv: Wishbone bus, ITIM, DTIM, ROM, CLIC, CLINT, peripherals
├── tb/
│   ├── testbench.sv      simulation top: clock, reset, tohost check, traces
│   └── ram.sv            external memory model, loaded from ram.dat
├── sw/                   startup and linker files used to build the programs
│   ├── startup.S         start-up of bare-metal programs
│   ├── crt.S             start-up of FreeRTOS programs
│   ├── linker.ld         memory layout of the programs
│   └── rom.S, rom.ld     boot program of the on-chip ROM
├── sim/
│   ├── run.sh            simulation driver for Verilator, Questa/ModelSim and xsim
│   └── xsim.tcl          waveform settings of xsim
├── fpga/
│   ├── run.sh, run.ps1   synthesize and program from Linux bash or Windows PowerShell
│   ├── upload.sh, upload.ps1   send a program to the boot loader from Linux bash or Windows PowerShell
│   ├── rtl_files.tcl     reads rtl/files.f for the FPGA tools
│   ├── openocd.cfg       OpenOCD target configuration of the JTAG port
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
│   ├── rom2sv.py         writes rtl/soc/rom.sv from build/bin/rom.bin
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

After programming, the boot program in the ROM waits for a program on UART0
(115200 baud, 8N1). Compile the programs first with `make programs` (on
Windows e.g. in WSL), then send one; `--console` / `-Console` names the serial
port of UART1, whose output is printed:

```console
fpga/upload.sh --program coremark --serial /dev/ttyUSB0 --console /dev/ttyUSB1   # Linux bash
.\fpga\upload.ps1 -Program coremark -Serial COM3 -Console COM4                 # Windows PowerShell
```

Both scripts convert the segments of `build/riscv/<program>.riscv` that lie in
the RAM into the same flat binary as `objcopy -O binary`, so they need neither
the RISC-V toolchain nor Python. They send its length (32 bits, little endian)
and then the binary, at most `--sram-size` / `-SramSize` bytes (default
`0x80000`), with a progress bar. With a console port they then print the
console until it has been silent for `--timeout` / `-Timeout` seconds
(default 120). Without a valid port they list the available ones.

If PowerShell refuses to run scripts, start them with
`powershell -ExecutionPolicy Bypass -File fpga\run.ps1 vivado`.

## Memory map

| Region | Base         | Size   | Description                      |
|--------|--------------|--------|----------------------------------|
| ROM    | `0x00000000` | 4 KiB  | boot program                     |
| CLINT  | `0x02000000` | 64 KiB | `msip` at `+0x0`, `mtimecmp` at `+0x4000`, `mtime` at `+0xBFF8` |
| CLIC   | `0x02010000` | 64 KiB | interrupt controller             |
| UART0  | `0x03000000` | 4 KiB  | boot UART, loads programs        |
| UART1  | `0x03001000` | 4 KiB  | console UART                     |
| SPI    | `0x03002000` | 4 KiB  | SPI master                       |
| I2C    | `0x03003000` | 4 KiB  | I2C master                       |
| GPIO   | `0x03004000` | 4 KiB  | 32-bit general purpose I/O       |
| PWM    | `0x03005000` | 4 KiB  | 4-channel PWM                    |
| WDT    | `0x03006000` | 4 KiB  | watchdog timer                   |
| DMA    | `0x03007000` | 4 KiB  | DMA controller                   |
| ITIM   | `0x10000000` | 1 MiB  | instruction memory of the running program, not on the bus |
| DTIM   | `0x20000000` | 1 MiB  | data memory of the running program, not on the bus |
| RAM    | `0x80000000` | 1 MiB  | external memory, programs are loaded here |
| tohost | `0x90000000` |        | end of simulation (testbench only) |
| DEBUG  | `0xFFFFF800` | 2 KiB  | debug module, executed by the hart in debug mode |

The map is defined once in `rtl/pkg/memory_map.sv`. An access to an unmapped
address ends with a Wishbone error; the core does not raise an access fault for
it, a load returns 0.
Sizes and the clock frequencies are set in `rtl/configure.sv` and in the
`fpga/<tool>/rtl/configure.sv` of each board.

## System bus

The SoC bus is Wishbone B4 in pipelined mode (`rtl/pkg/wishbone.sv`): `cyc`,
`stb`, `we`, `sel`, `adr`, `dat` from the master, `ack`, `err`, `stall`, `dat`
from the slave. `wb_master.sv` registers the core's memory requests and drives
them as Wishbone cycles one clock later, `wb_arbiter.sv` shares the bus between the core, the DMA controller and
the system bus access of the debug module (round robin per transfer), and `wb_decoder.sv` selects the slave from the
memory map. Each master has at most one transfer outstanding; every slave
accepts a request at once (`stall` is 0) and acknowledges it one or more cycles
later, except the board memory: its clock-domain crossing (`cdc.sv`) holds
`stall` while a transfer is outstanding. The crossing, the DDR2 controller and
the SDRAM controller all use the Wishbone interface. Registers are 32 bits wide at word addresses.

The DMA controller reaches the RAM and the peripherals but not ITIM and DTIM,
which belong to the core.

## Interrupts

The CLINT drives the timer and software interrupts of the core (`mtip`,
`msip`). All peripheral interrupts go to the CLIC, which drives the external
interrupt (`meip`) for the highest pending, enabled source whose level is above
both the level of the interrupt being handled and the threshold. A handler
reads `CLAIM`, which returns the source and raises the current level to the
level of that source, and writes the source back to `CLAIM` when it is done.
With `mstatus.MIE` set again after the claim, a source with a higher level
preempts the handler.

| Source | Peripheral | Source | Peripheral |
|--------|------------|--------|------------|
| 0      | UART0      | 4      | GPIO       |
| 1      | UART1      | 5      | DMA        |
| 2      | SPI        | 6      | WDT        |
| 3      | I2C        | 7      | PWM        |

| CLIC offset | Register | Description |
|-------------|----------|-------------|
| `0x0000` | `CFG`     | read only, bits 4:1 number of level bits (3) |
| `0x0004` | `INFO`    | read only, number of sources (8) |
| `0x0008` | `THRESH`  | interrupt level threshold (bits 7:0) |
| `0x000C` | `CLAIM`   | read: claim the next source (`-1` if none); write: complete the source |
| `0x0010` | `LEVEL`   | read only, current interrupt level, 0 when no interrupt is handled |
| `0x1000 + 4n` | `INT[n]` | byte 0 bit 0 pending, byte 1 bit 0 enable, byte 2 bit 1 edge triggered, byte 2 bit 2 active low or falling edge, byte 3 bits 7:5 level |

Levels are 8-bit values whose unimplemented low bits read as 1, so level field
0 is the 8-bit level `0x1F`. Equal levels are ordered by the source number,
higher first. Level-triggered sources follow their input; edge-triggered
sources stay pending until they are claimed or the pending bit is written 0.

## Peripheral registers

Offsets are relative to the base of the peripheral. "W1C" bits are cleared by
writing 1.

| UART | Register | Description |
|------|----------|-------------|
| `0x0` | `DATA`   | read: received byte, clears "received"; write: transmit a byte, the write waits while the transmit buffer is full |
| `0x4` | `STATUS` | bit 0 received (W1C), bit 1 overrun (W1C), bit 2 transmit buffer free, bit 3 transmitting |
| `0x8` | `CTRL`   | bit 0 receive interrupt enable, bit 1 transmit-free interrupt enable |
| `0xC` | `DIV`    | clock cycles per bit, reset value `CPU_FREQ / BAUDRATE` |

| SPI | Register | Description |
|-----|----------|-------------|
| `0x0` | `DATA`   | read: last received byte; write: start a full-duplex transfer of a byte, waits while a transfer runs |
| `0x4` | `STATUS` | bit 0 busy, bit 1 done (W1C) |
| `0x8` | `CTRL`   | bit 0 slave select active, bit 1 CPOL, bit 2 CPHA, bit 3 interrupt enable |
| `0xC` | `DIV`    | clock cycles per half SCLK period, reset value `CPU_FREQ / (2 * PER_FREQ)` |

| I2C | Register | Description |
|-----|----------|-------------|
| `0x00` | `DATA`   | read: last received byte; write: byte for the next write command |
| `0x04` | `CMD`    | write: bit 0 start, bit 1 stop, bit 2 write, bit 3 read, bit 4 NACK after the read; executed in this order |
| `0x08` | `STATUS` | bit 0 busy, bit 1 NACK received, bit 2 done (W1C) |
| `0x0C` | `CTRL`   | bit 0 interrupt enable |
| `0x10` | `DIV`    | clock cycles per quarter SCL period, reset value `CPU_FREQ / (4 * I2C_FREQ)` |

The I2C master drives SCL and SDA open drain and waits while a slave
stretches the clock.

| GPIO | Register | Description |
|------|----------|-------------|
| `0x00` | `IN`      | synchronized input pins |
| `0x04` | `OUT`     | output values |
| `0x08` | `OE`      | output enables |
| `0x0C` | `IE`      | interrupt enables |
| `0x10` | `EDGE`    | 0 rising, 1 falling edge sets the pending bit |
| `0x14` | `PENDING` | edge seen (W1C) |
| `0x18` | `SET`     | write: set output bits |
| `0x1C` | `CLEAR`   | write: clear output bits |

| PWM | Register | Description |
|-----|----------|-------------|
| `0x00` | `CTRL`    | bit 0 enable, bit 1 interrupt enable |
| `0x04` | `PERIOD`  | period in clock cycles minus 1 |
| `0x08` | `STATUS`  | bit 0 period end (W1C) |
| `0x0C` | `COUNT`   | read only, counter |
| `0x10 + 4n` | `DUTY[n]` | clock cycles output `n` is high in each period, taken over at the period end |

| WDT | Register | Description |
|-----|----------|-------------|
| `0x00` | `CTRL`    | bit 0 enable, bit 1 reset at the second timeout |
| `0x04` | `TIMEOUT` | clock cycles until a timeout, reset value `CPU_FREQ` |
| `0x08` | `KICK`    | write `0x5A5A5A5A` to restart the counter and clear the timeout |
| `0x0C` | `COUNT`   | read only, remaining cycles |
| `0x10` | `STATUS`  | bit 0 timeout (W1C, interrupt), bit 1 last reset by the watchdog (W1C), bit 2 boot strap |

The first timeout raises the interrupt and restarts the counter. A second
timeout without a kick resets the core and all peripherals (not the external
memory controller) when bit 1 of `CTRL` is set.

| DMA | Register | Description |
|-----|----------|-------------|
| `0x00` | `SRC`    | source address |
| `0x04` | `DST`    | destination address |
| `0x08` | `COUNT`  | number of transfers |
| `0x0C` | `CTRL`   | bit 0 start (reads 1 while busy, write 0 stops), bits 2:1 size (byte, half, word), bit 3 increment source, bit 4 increment destination, bit 5 interrupt enable, bits 7:6 request (none, UART1 received, UART1 transmit free, SPI idle) |
| `0x10` | `STATUS` | bit 0 busy, bit 1 done (W1C), bit 2 bus error (W1C) |

`SRC`, `DST` and `COUNT` can only be written while the channel is stopped. With
a request selected, each transfer waits until the request is active.

## Boot

The ROM holds one boot program, `sw/rom.S`, for simulation and hardware.
`scripts/rom2sv.py` writes `rtl/soc/rom.sv` from `build/bin/rom.bin` after
`make programs`. The program clears the registers and reads the watchdog
status:

- After a watchdog reset or with the boot strap set (the `boot` input of the
  SoC, set by the testbench whose memory model already holds the program), it
  jumps to the RAM at `0x80000000`.
- Otherwise it loads a program over UART0: the length as a 32-bit
  little-endian number and then the bytes, which it writes to the RAM from
  `0x80000000`. Every received byte is a UART0 interrupt through the CLIC,
  claimed and completed by the trap handler of the ROM. After the last byte it
  disables the interrupts again, sets `mtvec` and the registers it used back
  to 0, executes `fence.i` and jumps to the program.

## Debug

The SoC has a RISC-V debug module (`rtl/soc/dm.sv`, Debug Specification 1.0)
behind a JTAG test access port (`rtl/soc/dtm.sv`: instruction register of 5
bits, IDCODE `0x00010001`, `dtmcs` and `dmi`). The debugger can halt, resume
and single-step the hart, read and write the integer registers and the CSRs
with abstract commands, run a 4-word program buffer (memory through the core)
and access memory over the system bus (8, 16 and 32 bits). There are no hardware
triggers; GDB sets software breakpoints (`ebreak`, which enters debug mode
because OpenOCD sets `dcsr.ebreakm`). `ndmreset` resets the SoC except the
debug module and the JTAG port; a halt request held during the reset halts the
hart right after it (`monitor reset halt`), and so does `resethaltreq` until
the debugger clears it.

The core has a debug mode with `dcsr`, `dpc`, `dscratch0`, `dscratch1` and
`dret`. In debug mode it executes the code of the debug module at
`0xFFFFF800`, at the top of the address space, so that this code reaches the
debug module relative to `x0` and only saves `s0` in `dscratch0`; abstract CSR
accesses keep `s0` in `dscratch1`. Interrupts
are disabled in debug mode and while single-stepping.

The TAP samples TCK, TMS and TDI with the CPU clock, so TCK must stay below
`CPU_FREQ / 8` (3 MHz at 25 MHz); `fpga/openocd.cfg` sets 1 MHz. Connect a JTAG
adapter to the pins in [Board connections](#board-connections), start OpenOCD
with the interface file of the adapter and `fpga/openocd.cfg`, then GDB, which
loads the program into the RAM and starts it:

```console
openocd -f interface/ftdi/<adapter>.cfg -f fpga/openocd.cfg
riscv-none-elf-gdb build/riscv/coremark.riscv -ex "target extended-remote :3333" -ex "monitor reset halt" -ex load -ex continue
```

System bus access reaches what the DMA controller reaches; OpenOCD reads and
writes ITIM and DTIM through the program buffer, its default.

## Board connections

| Signal | Nexys 4 DDR | DE23-Lite |
|--------|-------------|-----------|
| UART0 (boot) | USB-UART | USB-UART |
| UART1 (console) | Pmod JA: 1 TX, 2 RX | GPIO header: `GPIO_D[0]` TX, `[1]` RX |
| SPI | Pmod JA: 3 SS, 4 MOSI, 7 MISO, 8 SCLK | GPIO header: `GPIO_D[2]` SS, `[3]` MOSI, `[4]` MISO, `[5]` SCLK |
| I2C | Pmod JA: 9 SCL, 10 SDA | GPIO header: `GPIO_D[6]` SCL, `[7]` SDA |
| GPIO 0-15 | Pmod JB 1-4, 7-10 (0-7), JC 1-4, 7-10 (8-15) | GPIO header: `GPIO_D[8]` to `GPIO_D[23]` |
| PWM 0-3 | Pmod JD 1-4 | GPIO header: `GPIO_D[24]` to `GPIO_D[27]` |
| JTAG (debug) | Pmod JD: 7 TCK, 8 TMS, 9 TDI, 10 TDO | GPIO header: `GPIO_D[28]` TCK, `[29]` TMS, `[30]` TDI, `[31]` TDO |

The peripherals use only the general-purpose Pmod and GPIO header pins, in the
order of their addresses in the memory map. I2C SCL and SDA are open drain
with the weak internal pull-ups of the FPGA; add external pull-ups (for
example 4.7 kΩ to 3.3 V) for faster buses or longer wires.

The top-level ports in `fpga/<tool>/rtl/top.sv` and the constraint files use
the port names of the SoC (`uart1_tx`, `spi_sclk`, `i2c_scl`, `gpio[0]`,
`pwm_o[0]`, `jtag_tck`, ...) and of the memory controller (`ddr2_*`,
`sdram_*`); the constraint files hold only the pins the design uses. `reset` is
`CPU_RESETN` on the Nexys 4 DDR and `KEY[0]` on the DE23-Lite, `ddr2_complete`
(LED16 blue) lights when the DDR2 memory is calibrated.

GPIO 16-31 have no pins on either board. A GPIO pin is driven when its bit in
`OE` is set and otherwise is an input. The switches, buttons and other LEDs are
not used.

On the DE23-Lite, UART1 needs a 3.3 V USB-UART adapter on the GPIO header
(`GPIO_D[0]` is the FPGA's TX).

## Results

Measured with `make verilator` (rv32imcb_zicsr_zifencei, GCC 15.2, default flags of
cpu-benchmark, 10 iterations):

| Benchmark | Result |
|-----------|--------|
| CoreMark  | 5.453 CoreMark/MHz |
| Dhrystone | 2.230 DMIPS/MHz |

## FPGA resources

Utilization after place and route with `fpga/<tool>/synthesis.tcl` (CPU at
25 MHz). "Whole design" includes the SoC (bus, CLIC, CLINT, peripherals, debug module, ROM, TIM) and
the external memory controller; "CPU" is the core alone (`soc_comp/cpu_comp`).

Digilent Nexys 4 DDR (xc7a100tcsg324-1), Vivado 2026.1, worst setup slack 1.816 ns:

| Resource | Whole design | CPU | Device |
|----------|-------------:|----:|-------:|
| LUTs | 12,697 | 9,479 | 63,400 |
| LUTs as memory | 654 | 654 | 19,000 |
| Registers (FFs) | 7,660 | 4,165 | 126,800 |
| Block RAM (36 Kb tiles) | 67.5 | 3 | 135 |
| DSP48E1 | 4 | 4 | 240 |

Terasic DE23-Lite (A3CZ135BB18AE7S), Quartus Prime Pro 26.3, worst setup slack 4.739 ns:

| Resource | Whole design | CPU | Device |
|----------|-------------:|----:|-------:|
| ALMs | 10,639 | 7,410 | 45,800 |
| ALUTs | 16,560 | 11,732 | – |
| Registers | 9,733 | 6,620 | – |
| M20K blocks | 141 | 13 | 353 |
| Block memory bits | 2,159,628 | 62,476 | 7,229,440 |
| DSP blocks | 2 | 2 | 184 |
