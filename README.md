# AXI4-Lite UVM Verification Environment

![Language](https://img.shields.io/badge/Language-SystemVerilog-blue)
![Methodology](https://img.shields.io/badge/Methodology-UVM-orange)
![Simulator](https://img.shields.io/badge/Simulator-QuestaSim_10.7c-green)
![Coverage](https://img.shields.io/badge/Functional_Coverage-100%25-brightgreen)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

A production-quality **UVM-based verification environment** for an AXI4-Lite slave peripheral. The testbench includes a layered UVM architecture with a driver, monitor, scoreboard, functional coverage collector, and five SVA protocol assertions — targeting 100% functional coverage across all register access patterns.

---

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Repository Structure](#repository-structure)
- [DUT Specification](#dut-specification)
- [Testbench Components](#testbench-components)
- [Test Plan](#test-plan)
- [SVA Assertions](#sva-assertions)
- [Coverage Model](#coverage-model)
- [How to Run](#how-to-run)
- [Expected Results](#expected-results)
- [Requirements](#requirements)

---

## Overview

| Property | Value |
|---|---|
| Protocol | AXI4-Lite (ARM AMBA 4) |
| DUT | 4-register AXI4-Lite slave |
| Methodology | UVM 1.2 |
| Simulator | QuestaSim 10.7c (Mentor / Siemens EDA) |
| Coverage | 100% functional coverage (directed test) |
| Assertions | 5 SVA protocol checkers |
| Tests | Directed · Random · Corner-Case |

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        axi4lite_env                             │
│                                                                 │
│   ┌──────────────────────────────┐   ┌───────────────────────┐ │
│   │       axi4lite_agent         │   │  axi4lite_scoreboard  │ │
│   │                              │   │  axi4lite_coverage    │ │
│   │  ┌──────────┐ ┌───────────┐  │   └───────────────────────┘ │
│   │  │  Driver  │ │  Monitor  │  │                             │
│   │  └──────────┘ └───────────┘  │                             │
│   │  ┌──────────────────────┐    │                             │
│   │  │    Sequencer         │    │                             │
│   │  └──────────────────────┘    │                             │
│   └──────────────────────────────┘                             │
└──────────────┬──────────────────────────────────────────────────┘
               │ Virtual Interface (axi4lite_if)
        ┌──────▼──────┐
        │  axi4lite   │  ← DUT (axi4lite_slave.sv)
        │   slave     │     4 × 32-bit registers
        └─────────────┘
```

---

## Repository Structure

```
axi4lite-uvm-verification/
├── rtl/
│   └── axi4lite_slave.sv        ← DUT: 4-register AXI4-Lite slave with SVA
├── tb/
│   ├── axi4lite_if.sv           ← Interface + clocking blocks + SVA assertions
│   ├── axi4lite_seq_item.sv     ← UVM sequence item (transaction object)
│   ├── axi4lite_sequences.sv    ← Write / Read / Random / Corner-case sequences
│   ├── axi4lite_driver.sv       ← UVM driver (BFM for AXI4-Lite master)
│   ├── axi4lite_monitor.sv      ← UVM monitor (passive AXI4-Lite observer)
│   ├── axi4lite_scoreboard.sv   ← Self-checking scoreboard (write model + read check)
│   ├── axi4lite_coverage.sv     ← Functional coverage collector (covergroups)
│   ├── axi4lite_agent.sv        ← UVM agent (active, instantiates driver+monitor)
│   ├── axi4lite_env.sv          ← UVM environment (agent + scoreboard + coverage)
│   ├── axi4lite_tests.sv        ← Test classes (directed, random, corner)
│   └── tb_top.sv                ← Top-level module: DUT + IF + UVM root
└── sim/
    └── run_sim.tcl              ← QuestaSim automation script
```

---

## DUT Specification

The **AXI4-Lite slave** (`rtl/axi4lite_slave.sv`) implements:

| Feature | Detail |
|---|---|
| Registers | 4 × 32-bit read/write registers at offsets `0x0`, `0x4`, `0x8`, `0xC` |
| Write channels | AW + W channels with independent VALID/READY handshakes |
| Write response | B channel, BRESP always `2'b00` (OKAY) |
| Read channel | AR channel with VALID/READY handshake |
| Read data | R channel, RRESP always `2'b00` (OKAY) |
| Byte strobes | Full 4-bit WSTRB support (byte-enable writes) |
| Reset | Synchronous active-low `aresetn` |

---

## Testbench Components

### `axi4lite_seq_item` — Transaction
Holds all AXI4-Lite channel signals for one complete write or read transaction. Includes constraints for valid address ranges and randomisation weights.

### `axi4lite_sequences` — Stimulus Library
| Sequence | Description |
|---|---|
| `axi4lite_write_seq` | Directed writes to all 4 registers |
| `axi4lite_read_seq` | Directed reads from all 4 registers |
| `axi4lite_wr_rd_seq` | Combined write-then-read (default directed test) |
| `axi4lite_rand_seq` | 20 fully randomised write/read transactions |
| `axi4lite_corner_seq` | Corner-case values: `0x00000000`, `0xFFFFFFFF`, walking-ones |

### `axi4lite_driver` — Bus Functional Model
Drives the AXI4-Lite master channels cycle-accurately, respecting VALID/READY handshake protocol for all five channels (AW, W, B, AR, R).

### `axi4lite_monitor` — Passive Observer
Samples completed AXI4-Lite transactions on both write and read paths, reconstructs full transaction objects, and broadcasts them to the scoreboard and coverage collector via TLM analysis ports.

### `axi4lite_scoreboard` — Self-Checker
Maintains a golden reference register model. Checks every read against the last written value. Prints a pass/fail summary at end of simulation.

### `axi4lite_coverage` — Functional Coverage
Implements covergroups tracking:
- Access type (READ / WRITE) × all 4 register addresses
- Byte strobe patterns (`4'b1111`, `4'b0001`, `4'b0011`, `4'b0111`)
- Sequential write-then-read to the same address
- Corner-case data values (`0x0`, `0xFFFFFFFF`)

---

## Test Plan

| Test | Class | Stimulus | Pass Criteria |
|---|---|---|---|
| Directed | `axi4lite_dir_test` | Write + read all 4 regs with known data | SB PASS=8, FAIL=0, COV=100% |
| Random | `axi4lite_rand_test` | 20 random write/read transactions | SB FAIL=0, no UVM_ERROR |
| Corner | `axi4lite_corner_test` | All-zeros, all-ones, walking bits | SB FAIL=0, no assertion failures |

---

## SVA Assertions

Five concurrent SystemVerilog assertions are embedded in the interface (`tb/axi4lite_if.sv`):

| Assertion | Channel | Rule |
|---|---|---|
| `p_awvalid_stable` | AW | `AWVALID` must stay asserted until `AWREADY` |
| `p_wvalid_stable` | W | `WVALID` must stay asserted until `WREADY` |
| `p_arvalid_stable` | AR | `ARVALID` must stay asserted until `ARREADY` |
| `p_bresp_okay` | B | `BRESP` must always be `2'b00` |
| `p_rresp_okay` | R | `RRESP` must always be `2'b00` |

Any violation prints a `$error` to the transcript and is visible in the assertion debug window.

---

## How to Run

### Prerequisites
- **QuestaSim 10.7c** (or compatible ModelSim/Questa version with `mtiUvm` library)
- UVM 1.2 library compiled (shipped with QuestaSim as `mtiUvm`)

### Quick Start

Open QuestaSim and in the TCL console:

```tcl
cd <repo_root>/sim
```

**Directed write-read test (recommended first run):**
```tcl
do run_sim.tcl axi4lite_dir_test
```

**Constrained-random test:**
```tcl
do run_sim.tcl axi4lite_rand_test
```

**Corner-case test:**
```tcl
do run_sim.tcl axi4lite_corner_test
```

### Manual Step-by-Step

```tcl
cd <repo_root>/sim

vlib work
vmap work work

vlog -sv +incdir+../tb ../rtl/axi4lite_slave.sv
vlog -sv +incdir+../tb -L mtiUvm ../tb/tb_top.sv

vsim -L mtiUvm -assertdebug -coverage \
     +UVM_TESTNAME=axi4lite_dir_test \
     +UVM_VERBOSITY=UVM_LOW \
     work.tb_top

add wave /tb_top/dut_if/*
run -all
```

---

## Expected Results

### Directed Test Transcript (abridged)

```
# UVM_INFO @ 0: [TEST] Starting Directed Write-Read Test
# UVM_INFO [MON] WRITE captured: ADDR=0x00 DATA=0xdeadbeef STRB=0xf RESP=00
# UVM_INFO [SB]  WRITE PASS: reg[0]=0xdeadbeef BRESP=OKAY
# UVM_INFO [MON] WRITE captured: ADDR=0x04 DATA=0xcafebabe STRB=0xf RESP=00
# UVM_INFO [SB]  WRITE PASS: reg[1]=0xcafebabe BRESP=OKAY
# UVM_INFO [MON] WRITE captured: ADDR=0x08 DATA=0x12345678 STRB=0xf RESP=00
# UVM_INFO [SB]  WRITE PASS: reg[2]=0x12345678 BRESP=OKAY
# UVM_INFO [MON] WRITE captured: ADDR=0x0c DATA=0xa5a5a5a5 STRB=0xf RESP=00
# UVM_INFO [SB]  WRITE PASS: reg[3]=0xa5a5a5a5 BRESP=OKAY
# UVM_INFO [MON] READ  captured: ADDR=0x00 DATA=0xdeadbeef RESP=00
# UVM_INFO [SB]  READ  PASS: reg[0] exp=0xdeadbeef got=0xdeadbeef
# UVM_INFO [MON] READ  captured: ADDR=0x04 DATA=0xcafebabe RESP=00
# UVM_INFO [SB]  READ  PASS: reg[1] exp=0xcafebabe got=0xcafebabe
# ...
#
# ========================================
#   SCOREBOARD SUMMARY
#   PASS: 8  FAIL: 0
# ========================================
# UVM_INFO [SB]  TEST PASSED
# UVM_INFO [COV] Functional Coverage: 100.00%
# $finish
```

### Quick-Check Table

| Metric | Expected |
|---|---|
| `BRESP` on all writes | `2'b00` (OKAY) |
| `RRESP` on all reads | `2'b00` (OKAY) |
| Read data vs written data | Exact match |
| Scoreboard PASS count (directed) | 8 |
| Scoreboard FAIL count | 0 |
| Functional coverage | 100% (directed), ≥ 85% (random) |
| SVA assertion violations | 0 |
| `UVM_ERROR` / `UVM_FATAL` | 0 |

---

## Requirements

| Tool | Version |
|---|---|
| QuestaSim / ModelSim | 10.7c or later |
| UVM library | 1.2 (`mtiUvm`) |
| SystemVerilog | IEEE 1800-2012 |

---

## License

This project is released under the [MIT License](LICENSE).

---

*Built as a reference UVM verification environment for the AXI4-Lite AMBA protocol.*
