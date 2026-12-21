
# AXI4-Lite Peripheral Controller

## Project Overview

Design and functional verification of an
AXI4-Lite Slave Peripheral using SystemVerilog.

## Project Objectives

- Implement AXI4-Lite read and write channels.
- Support independent AW and W handshakes.
- Implement memory-mapped registers.
- Support byte strobes (WSTRB).
- Implement read and write responses.
- Verify protocol behavior using SystemVerilog.

## Current Progress

### Completed
- Development environment setup.
- Basic SystemVerilog counter design and simulation.
- AXI4-Lite specification.
- Initial architecture design.
- AXI4-Lite Write Controller RTL.
- Basic Write Controller verification.

### Write Controller Verification

| Test | Description | Result |
|---|---|---|
| TC01 | AW before W | PASS |
| TC02 | W before AW | PASS |
| TC03 | Simultaneous AW/W | PASS |
| TC04 | B channel backpressure | PASS |
| TC05 | Consecutive writes | PASS |

### Completed Modules

- [x] AXI4-Lite Write Controller
- [ ] AXI4-Lite Read Controller
- [ ] Register Bank
- [ ] Peripheral Top-Level Integration

### Write Controller Verification

- [x] Independent AW/W handshake
- [x] AW-before-W test
- [x] W-before-AW test
- [x] Simultaneous AW/W test
- [x] B-channel backpressure test
- [x] Consecutive write transactions
- [x] SystemVerilog Assertions
- [x] Assertion negative testing

### Verification Results

- Functional tests: 5/5 PASS
- Observed write commits: 6
- Assertion properties: 4
- Negative tests: 3/3 PASS
- Verilator Lint: PASS

See [Verification Report](docs/verification_report.md)
for detailed results.

### In Progress
- SystemVerilog Assertions.
- Additional protocol verification.
- Read Controller.
- Register Bank.
- Full peripheral integration.
- Functional coverage.

## Development Environment

- Ubuntu 24.04 (WSL2)
- Visual Studio Code
- Verilator
- Icarus Verilog
- Yosys
- GTKWave
- Git

## Directory Structure

- `rtl/`: RTL source code
- `tb/`: Testbench
- `assertions/`: SystemVerilog Assertions
- `coverage/`: Functional coverage
- `docs/`: Design and verification documents
- `scripts/`: Simulation scripts

## Author

Gavin
