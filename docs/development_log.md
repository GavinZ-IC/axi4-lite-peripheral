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

## 2026-12-26: AXI4-Lite Read Controller Development

### 1. RTL Implementation

- Implemented AXI4-Lite AR channel handshake.
- Implemented read response buffering.
- Implemented R channel response generation.
- Implemented RDATA and RRESP buffering.
- Implemented R channel backpressure handling.
- Implemented asynchronous active-low reset.
- Supported one outstanding read transaction.

### 2. Functional Verification

Implemented a self-checking SystemVerilog Testbench using AXI Master BFM tasks.

| Test ID | Test Scenario | Result |
|---|---|---|
| RTC01 | Normal Read | PASS |
| RTC02 | R Channel Backpressure | PASS |
| RTC03 | Consecutive Read Transactions | PASS |
| RTC04 | AR Channel Backpressure | PASS |
| RTC05 | Read Data Stability | PASS |
| RTC06 | Invalid Address | PASS |
| RTC07 | Reset During Pending Response | PASS |

Functional verification result: 7/7 PASS.

### 3. Assertion-Based Verification

Implemented four concurrent SystemVerilog Assertions:

- A_AR_STABLE: AR address stability.
- A_RVALID_STABLE: RVALID stability.
- A_RDATA_STABLE: RDATA stability.
- A_RRESP_STABLE: RRESP stability.

Assertions were simulated using Verilator.

### 4. Negative Testing

Four independent negative tests were implemented.

| Test ID | Injected Violation | Detection |
|---|---|---|
| NRTC01 | ARADDR instability | A_AR_STABLE |
| NRTC02 | RDATA instability | A_RDATA_STABLE |
| NRTC03 | RRESP instability | A_RRESP_STABLE |
| NRTC04 | RVALID withdrawn before handshake | A_RVALID_STABLE |

All four intentional protocol violations were detected successfully.

### 5. Tools and Automation

- Icarus Verilog for functional simulation.
- Verilator for lint and assertion-based simulation.
- GTKWave for waveform analysis.
- Created automated Read Controller verification script.

### 6. Verification Summary

- Functional tests: 7/7 PASS.
- SVA properties: 4 implemented.
- Negative tests: 4/4 detected.
- Verilator lint: PASS.
- Verilator assertion simulation: PASS.

### 7. Known Limitations

- Supports only one outstanding read transaction.
- Uses a combinational Register Bank read interface.
- Synchronous memory read latency is not supported.
- Full peripheral integration has not yet been completed.

### 8. Next Steps

- Complete Register Bank implementation.
- Integrate Read and Write Controllers.
- Perform system-level read/write concurrency verification.
- Implement functional coverage.