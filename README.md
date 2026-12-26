# AXI4-Lite Peripheral Controller

## 1. Project Overview

Design and functional verification of an AXI4-Lite Slave Peripheral using SystemVerilog.

The project focuses on modular RTL design, AXI4-Lite protocol implementation, and assertion-based verification.

## 2. Project Objectives

- Implement AXI4-Lite read and write channels.
- Support independent AW and W channel handshakes.
- Implement memory-mapped registers.
- Support byte-level write operations using WSTRB.
- Implement AXI read and write response handling.
- Support transaction backpressure.
- Develop self-checking SystemVerilog testbenches.
- Verify protocol behavior using SystemVerilog Assertions (SVA).
- Perform RTL linting and functional verification.

## 3. Project Status

### Completed Modules

- [x] AXI4-Lite Write Controller
- [x] AXI4-Lite Read Controller
- [ ] Register Bank
- [ ] Peripheral Top-Level Integration

### Write Controller

Implemented features:

- Independent AW and W channel handshakes.
- Independent address and data buffering.
- Write transaction commit logic.
- B channel response generation.
- B channel backpressure handling.
- Single outstanding write transaction support.

#### Functional Verification

| Test ID | Test Scenario | Result |
|---|---|---|
| TC01 | AW arrives before W | PASS |
| TC02 | W arrives before AW | PASS |
| TC03 | Simultaneous AW/W handshakes | PASS |
| TC04 | B channel backpressure | PASS |
| TC05 | Consecutive write transactions | PASS |

#### Assertion-Based Verification

Implemented four protocol assertions:

- AW address stability.
- W data and strobe stability.
- BVALID stability.
- BRESP stability.

#### Negative Testing

Three intentional protocol violations were injected and successfully detected:

- AWADDR instability.
- WDATA/WSTRB instability.
- BRESP instability.

**Verification Summary:**
- Functional tests: 5/5 PASS.
- Observed write commits: 6.
- SVA properties: 4.
- Negative tests: 3/3 detected.
- Verilator lint: PASS.

### Read Controller

Implemented features:

- AR channel handshake.
- Read address interface to Register Bank.
- Read data and response buffering.
- R channel response generation.
- R channel backpressure handling.
- Single outstanding read transaction support.
- Asynchronous active-low reset.

#### Functional Verification

| Test ID | Test Scenario | Result |
|---|---|---|
| RTC01 | Normal read | PASS |
| RTC02 | R channel backpressure | PASS |
| RTC03 | Consecutive read transactions | PASS |
| RTC04 | AR channel backpressure | PASS |
| RTC05 | Read data stability | PASS |
| RTC06 | Invalid address response | PASS |
| RTC07 | Reset during pending response | PASS |

#### Assertion-Based Verification

Implemented four protocol assertions:

- AR address stability.
- RVALID stability.
- RDATA stability.
- RRESP stability.

#### Negative Testing

Four intentional protocol violations were successfully detected:

- ARADDR instability.
- RDATA instability.
- RRESP instability.
- RVALID withdrawn before handshake.

**Verification Summary:**
- Functional tests: 7/7 PASS.
- SVA properties: 4.
- Negative tests: 4/4 detected.
- Verilator lint and assertion simulation: PASS.

### Remaining Tasks

- [ ] Implement memory-mapped Register Bank.
- [ ] Implement byte write enable using WSTRB.
- [ ] Implement Read-Only and Read/Write registers.
- [ ] Implement Write-One-to-Clear (RW1C) interrupt status register.
- [ ] Implement interrupt generation logic.
- [ ] Integrate Read Controller and Write Controller.
- [ ] Complete peripheral-level verification.
- [ ] Add functional coverage.
- [ ] Generate final verification report.

## 4. Register Map

The planned peripheral register map is:

| Address | Register | Access | Reset Value |
|---|---|---|---|
| 0x00 | CTRL | RW | 0x00000000 |
| 0x04 | STATUS | RO | 0x00000000 |
| 0x08 | IRQ_EN | RW | 0x00000000 |
| 0x0C | IRQ_STATUS | RW1C | 0x00000000 |
| 0x10 | SCRATCH | RW | 0x00000000 |

## 5. Verification Methodology

The project uses a combination of:

- Directed functional testing.
- Self-checking SystemVerilog testbenches.
- SystemVerilog tasks and transaction-level BFM.
- Assertion-Based Verification (ABV).
- Negative testing and protocol fault injection.
- RTL linting.
- Waveform inspection.

## 6. Development Environment

| Component | Tool |
|---|---|
| Operating System | Windows + WSL2 |
| Linux Distribution | Ubuntu 24.04 |
| Code Editor | Visual Studio Code |
| RTL Language | Verilog / SystemVerilog |
| Functional Simulation | Icarus Verilog |
| Lint and SVA Simulation | Verilator |
| Logic Synthesis | Yosys |
| Waveform Viewer | GTKWave |
| Version Control | Git / GitHub |

## 7. Repository Structure

```text
axi4-lite-peripheral/
│
├── rtl/
│   ├── write_controller.sv
│   ├── read_controller.sv
│   ├── register_bank.sv
│   └── peripheral_top.sv
│
├── tb/
│   ├── tb_write_controller.sv
│   ├── tb_read_controller.sv
│   └── negative_tests/
│
├── assertions/
│   ├── write_controller_sva.sv
│   └── read_controller_sva.sv
│
├── coverage/
│
├── docs/
│   ├── specification.md
│   ├── architecture.md
│   ├── development_log.md
│   ├── verification_report.md
│   └── read_controller_verification_report.md
│
├── scripts/
│   ├── run_write_test.sh
│   ├── run_sva_test.sh
│   └── run_read_sva_test.sh
│
├── results/
│
├── .gitignore
└── README.md
```

## 8. How to Run

### Write Controller Functional Tests

```bash
./scripts/run_write_test.sh
```

### Write Controller Assertion Tests

```bash
./scripts/run_sva_test.sh
```

### Read Controller Assertion Tests

```bash
./scripts/run_read_sva_test.sh
```

Required tools: Icarus Verilog and Verilator.

## 9. Author

Gavin