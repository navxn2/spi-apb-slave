# APB-Interfaced SPI Master Core (Verilog RTL)

A synthesizable **SPI master IP core with an AMBA APB slave interface**, designed in Verilog and taken through the complete front-end ASIC flow: RTL design, self-checking verification, code/functional coverage, lint, and logic synthesis with timing closure at **100 MHz**.

![RTL](https://img.shields.io/badge/RTL-Verilog-blue) ![Sim](https://img.shields.io/badge/tests-5%2F5%20passing-brightgreen) ![Timing](https://img.shields.io/badge/timing-100%20MHz%20met-brightgreen) ![Lint](https://img.shields.io/badge/SpyGlass-0%20errors%20%7C%200%20warnings-brightgreen)

A processor on an APB bus writes a byte into a register; the core serialises it over MOSI, samples MISO at the same time, generates SCLK and the slave-select line itself, and hands the received byte back through the same register, with interrupt and status flags.

![Results summary](docs/images/results_summary.png)

## Highlights

| | |
|---|---|
| **Interface** | APB slave (3-bit address, 8-bit data, PREADY / PSLVERR), interrupt output |
| **SPI** | Master mode, all 4 modes (CPOL/CPHA), MSB-first or LSB-first, 8-bit frames |
| **Baud rate** | `SCLK = PCLK / ((SPPR+1) * 2^(SPR+1))`, 64 settings, divisor 2 to 2048 |
| **Power modes** | Run, Wait and Stop modes controlled by SPE / SPISWAI |
| **Verification** | 5 self-checking testbenches, all passing (`make test`) |
| **Synthesis** | Synopsys Design Compiler, 100 MHz, **WNS +0.03 ns**, 0 violating paths |
| **Lint** | SpyGlass: 0 errors, 0 warnings (2 infos) |
| **Size** | 677 cells (576 combinational, 101 sequential) |

## Architecture

```mermaid
flowchart LR
    CPU["APB Master (CPU)"] -- "PSEL / PENABLE / PWRITE / PADDR / PWDATA" --> APB
    subgraph CORE["spi_top"]
        APB["u_apb: spi_apb_slave<br/>registers, APB FSM,<br/>mode FSM, flags, IRQ"]
        BAUD["u_baud: spi_baud_generator<br/>SCLK + sample/drive strobes"]
        SS["u_ss: spi_slave_select<br/>ss timing, tip, receive_data"]
        SH["u_shift: shift_reg<br/>parallel/serial, LSB/MSB first"]
        APB -- "cpol, cpha, sppr, spr,<br/>spi_mode, spiswai" --> BAUD
        APB -- "send_data, mosi_data,<br/>lsbfe" --> SH
        APB -- "mstr, spi_mode, send_data" --> SS
        BAUD -- "BaudRateDivisor" --> SS
        BAUD -- "rx/tx sample strobes" --> SH
        SS -- "ss, tip, receive_data" --> APB
        SS -- "ss, receive_data" --> SH
        SH -- "received byte" --> APB
    end
    CPU <-- "PRDATA / PREADY / PSLVERR / IRQ" --> APB
    BAUD -- sclk --> SLAVE["SPI Slave"]
    SS -- ss --> SLAVE
    SH -- mosi --> SLAVE
    SLAVE -- miso --> SH
```

The Vivado-elaborated schematic of the real design is in [`docs/images/vivado_elaborated_schematic.png`](docs/images/vivado_elaborated_schematic.png).

| Module | File | Role |
|---|---|---|
| `spi_top` | `rtl/spi_top.v` | Structural top, wires the four blocks |
| `spi_apb_slave` | `rtl/spi_apb_slave.v` | APB 3-state FSM, control/baud/status/data registers, run-wait-stop mode FSM, MODF detection, interrupt logic |
| `spi_baud_generator` | `rtl/spi_baud_generator.v` | Divides PCLK into SCLK (with CPOL), generates the MISO-sample and MOSI-drive strobes for the chosen CPOL/CPHA |
| `spi_slave_select` | `rtl/spi_slave_select.v` | Holds `ss` low for exactly 8 x divisor PCLK cycles, drives `tip` and the `receive_data` pulse |
| `shift_reg` | `rtl/shift_reg.v` | Parallel-to-serial (MOSI) and serial-to-parallel (MISO), LSB-first or MSB-first, CPHA-dependent first-bit handling |

## Register map

| Addr | Register | Access | Reset | Fields |
|---|---|---|---|---|
| 0x0 | `SPI_CR_1` | RW | `0x04` | `[7]` SPIE, `[6]` SPE, `[5]` SPTIE, `[4]` MSTR, `[3]` CPOL, `[2]` CPHA, `[1]` SSOE, `[0]` LSBFE |
| 0x1 | `SPI_CR_2` | RW | `0x00` | `[4]` MODFEN, `[3]` BIDIROE, `[1]` SPISWAI, `[0]` SPC0 (unused bits masked, write mask `0x1B`) |
| 0x2 | `SPI_BR` | RW | `0x00` | `[6:4]` SPPR, `[2:0]` SPR (write mask `0x77`) |
| 0x3 | `SPI_SR` | RO | `0x20` | `[7]` SPIF, `[5]` SPTEF, `[4]` MODF |
| 0x5 | `SPI_DR` | RW | `0x00` | Write = transmit byte, read = last received byte |

## How a transfer works

1. Software configures `SPI_CR_1` (SPE, MSTR, CPOL, CPHA, LSBFE) and `SPI_BR` (baud divisor).
2. Software writes a byte to `SPI_DR`. The APB slave latches it and raises `send_data` once the core is idle.
3. `spi_slave_select` pulls `ss` low and keeps it low for 8 bit-times. `tip` (transfer in progress) is the inverse of `ss`.
4. `spi_baud_generator` toggles SCLK and issues one-clock strobes marking where MOSI changes and where MISO is sampled, depending on CPOL/CPHA.
5. `shift_reg` shifts the byte out on MOSI and shifts the slave's byte in from MISO.
6. When `ss` returns high, `receive_data` pulses, the received byte is written into `SPI_DR`, SPIF is set, and the interrupt fires if enabled.

## Waveforms

Generated from the simulation of `tb/spi_top_tb.v` (regenerate with `make wave` and `python3 sim/plot_waveforms.py build/spi_top.vcd docs/waveforms`).

**APB write to the data register starts a byte on the SPI bus**
![APB write to SPI byte](docs/waveforms/01_apb_write_to_spi_byte.png)

**The four SPI modes (CPOL / CPHA)**
![SPI modes](docs/waveforms/02_spi_modes_cpol_cpha.png)

**Programmable baud rate**
![Baud divisors](docs/waveforms/03_baud_rate_divisors.png)

## Run it yourself

Needs only [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`sudo apt install iverilog`).

```bash
git clone https://github.com/navxn2/spi-apb-slave.git
cd spi-apb-slave
make test        # compiles and runs all 5 testbenches, prints PASS / FAIL
make wave        # writes build/spi_top.vcd for GTKWave / Vivado / Questa
```

Expected output:

```
PASS: Shift Register
PASS: Baud Generator
PASS: Slave Select
PASS: APB Slave
PASS: SPI top, all tests
```

The same testbenches were run in Vivado (waveform configs in `vivado/`) and QuestaSim (coverage). The saved regression log is in [`reports/simulation/`](reports/simulation/iverilog_regression.log).

## Verification

All testbenches are self-checking (they print `PASS`/`FAIL` and count errors).

| Testbench | What it checks |
|---|---|
| `shift_reg_tb` | 4 SPI modes x 2 bit orders: MOSI bit order and timing, MISO capture, CPHA first-bit handling |
| `spi_baud_generator_tb` | **All 64** SPPR/SPR combinations, 4 modes at several divisors, SCLK idle level, every MISO-sample and MOSI-drive strobe, wait mode, stop mode |
| `spi_slave_select_tb` | `ss` low for exactly 8 x divisor cycles, `tip`, `receive_data` pulse, wait / stop / non-master gating |
| `spi_apb_slave_tb` | APB handshake, register read/write, reset values and write masks, interrupts, MODF, run / wait / stop transitions |
| `spi_top_tb` | Full chip with an APB master model and an SPI slave model: 4 modes x 2 bit orders x 3 baud rates = 24 transfers, each checking the byte received by the slave **and** by the master, SCLK edge count, `ss` duration, idle level, plus a **MOSI-never-changes-on-the-sampling-edge** timing check |

### Coverage (QuestaSim)

Collected from the full-chip run, per module:

| Module | Statements | Branches | Conditions | FSM states / transitions | Toggles |
|---|---|---|---|---|---|
| `spi_baud_generator` | 100% | 100% | 100% | n/a | 31.9% |
| `spi_slave_select` | 100% | 100% | 100% | n/a | 36.2% |
| `shift_reg` | 100% | 100% | 80% | n/a | 79.9% |
| `spi_apb_slave` | 96.4% | 87.5% | 50% | 100% / 80% | 62.6% |

Overall (all instances, filtered view): **80.18%**. Full report: [`reports/coverage/coverage_report.txt`](reports/coverage/coverage_report.txt) and the browsable HTML in [`reports/coverage/html/`](reports/coverage/html/index.html) (download and open `index.html`).

Toggle coverage is the weakest metric because the testbench uses a handful of data values, so wide counters and unused register bits never flip every bit.

## Synthesis (Synopsys Design Compiler X-2025.06)

Script: [`scripts/run_dc.tcl`](scripts/run_dc.tcl). Constraints: 10 ns clock (100 MHz), 2 ns input and output delays, `compile_ultra`.

| Metric | Result |
|---|---|
| Clock | 100 MHz (10 ns) |
| Critical path | 9.79 ns, **slack +0.03 ns (MET)**, 26 levels of logic |
| Critical path location | `SPI_BR` register to `spi_slave_select` counter (baud divisor feeding the 8 x divisor comparison) |
| Setup / hold violations | 0 / 0 |
| Design-rule violations | 0 (max transition, max capacitance) |
| Cell count | 677 (576 combinational, 101 sequential) |
| Cell area | 28,189.9 (library units) |
| Dynamic power | 29.8 uW (switching power only) |

The netlist, SDC and DDC database are in [`results/`](results/); area, timing, power and QoR reports are in [`reports/synthesis/`](reports/synthesis/).

Note: synthesis used a generic teaching technology library (`core_typ.db`, shipped with the Synopsys tutorial), so area is in library units and the library has no leakage or internal-power data. Treat the numbers as relative figures for this design, not as numbers for a specific silicon process.

To reproduce (needs a Design Compiler licence):

```bash
mkdir -p synth/reports synth/results && cp rtl/*.v synth/ && cd synth
# edit the library path in ../scripts/run_dc.tcl, then
dc_shell -f ../scripts/run_dc.tcl
```

## Lint (SpyGlass X-2025.06)

`lint_rtl` goal on `spi_top` with the RTL-handoff methodology: **0 fatals, 0 errors, 0 warnings, 2 infos**. Log: [`reports/lint/spyglass_lint.log`](reports/lint/spyglass_lint.log). File list for the tool: [`scripts/spi.prj`](scripts/spi.prj).

## Design notes

Things worth knowing if you read the code:

- The core is **master only**. It is an APB *slave* peripheral that acts as an SPI *master*, and generates `ss` itself.
- `PSLVERR` follows the specification: it is asserted during an APB access phase when **no transfer is in progress** (`tip` low).
- `SPIF` is set when `SPI_DR != 0` and `SPTEF` when `SPI_DR == 0`, as the specification defines them, so a received byte of `0x00` does not raise SPIF.
- Word length is fixed at 8 bits and `ss` is held low for the whole byte (8 x divisor PCLK cycles).
- Baud divisor ranges from 2 (`SPPR=0`, `SPR=0`) to 2048 (`SPPR=7`, `SPR=7`).

## Repository layout

```
spi-apb-slave/
├── rtl/                  Verilog design (5 files)
├── tb/                   Self-checking testbenches (5 files)
├── sim/                  VCD dump helper and waveform plotting script
├── scripts/              Design Compiler script, SpyGlass file list
├── results/              Synthesised netlist, SDC, DDC
├── reports/
│   ├── synthesis/        area / timing / power / QoR / compile log
│   ├── coverage/         QuestaSim coverage text report + HTML
│   ├── lint/             SpyGlass log
│   └── simulation/       open-source simulator regression log
├── docs/
│   ├── ARCHITECTURE.md   Theory and detailed block descriptions
│   ├── images/           Vivado schematic
│   └── waveforms/        Waveform figures
├── vivado/               Vivado waveform configurations (.wcfg)
├── Makefile              make test / make wave
└── README.md
```

## Tools

Vivado (simulation, elaborated schematic), QuestaSim 2024.1 (coverage), Synopsys Design Compiler X-2025.06 (synthesis), Synopsys SpyGlass X-2025.06 (lint), Icarus Verilog 12 (open-source regression), Verilog-2001.

## Acknowledgements

Specification and block partitioning follow the APB-SPI lab specification from Maven Silicon. The RTL, testbenches and reports in this repository are my own work.

## Author

**S Navin Kumar** · GitHub [@navxn2](https://github.com/navxn2) · navxn.2@gmail.com
