# Development Log

## 2026-12-10: Development Environment Migration

### Environment
- Windows + WSL2
- Ubuntu 24.04
- Visual Studio Code

### Tools
- Verilator
- Icarus Verilog
- Yosys
- GTKWave
- Git

### Completed
- Configured WSL development environment.
- Recreated the project directory.
- Restored the 8-bit counter RTL.
- Restored the SystemVerilog testbench.
- Reproduced the counter simulation.

### Verification
- Counter reset verified.
- Counter enable verified.
- Counter increment verified.
- Counter hold behavior verified.

### Next Steps
- Create GitHub repository.
- Define AXI4-Lite specification.
- Design peripheral architecture.

## 2026-12-20: AXI4-Lite Write Controller Development

### RTL Implementation

- Defined AXI4-Lite write channel interfaces.
- Implemented independent AW and W address/data buffers.
- Implemented independent AWREADY and WREADY logic.
- Implemented write transaction commit logic.
- Implemented B channel response handling.
- Supported one outstanding write transaction.

### Verification Environment

- Created a SystemVerilog Testbench.
- Implemented AXI Master BFM using SystemVerilog tasks.
- Implemented write transaction monitoring.
- Added self-checking address, data and strobe comparisons.

### Verification Results

| Test ID | Test Scenario | Result |
|---|---|---|
| TC01 | AW before W | PASS |
| TC02 | W before AW | PASS |
| TC03 | AW/W simultaneous | PASS |
| TC04 | BREADY backpressure | PASS |
| TC05 | Consecutive write transactions | PASS |

Total observed write commits: 6.

### Static Analysis

- Icarus Verilog compilation: PASS
- Verilator lint: PASS

### Known Limitations

- Protocol assertions have not yet been implemented.
- Additional boundary-condition testing is required.
- Register Bank integration is pending.

### Next Steps

- RTL code review.
- SystemVerilog Assertions.
- Additional protocol-level verification.
- Read Controller implementation.

## 2026-12-21: Write Controller Verification

### Completed

- Completed initial Write Controller RTL.
- Implemented independent AW/W buffering.
- Implemented write commit logic.
- Implemented B-channel response handling.
- Created SystemVerilog Master BFM.
- Implemented self-checking transaction monitor.

### Functional Verification

- TC01: AW before W - PASS
- TC02: W before AW - PASS
- TC03: Simultaneous AW/W - PASS
- TC04: BREADY backpressure - PASS
- TC05: Consecutive writes - PASS

### Assertion-Based Verification

- AW address stability assertion.
- W data/strobe stability assertion.
- BVALID stability assertion.
- BRESP stability assertion.

### Negative Testing

- AWADDR protocol violation detected.
- WDATA/WSTRB protocol violation detected.
- BRESP protocol violation detected.

### Next Steps

- Complete remaining protocol assertions.
- Add reset and boundary-condition verification.
- Implement AXI4-Lite Read Controller.