# AXI4-Lite Read Controller Verification Report

## 1. Verification Overview

### 1.1 Objective

This report documents the design and functional verification of the AXI4-Lite Read Controller implemented using SystemVerilog.

The verification focuses on:

- AR channel handshake.
- Read address acceptance and buffering.
- Read data and response generation.
- R channel handshake.
- Read response backpressure.
- Read data stability.
- Reset behavior.
- AXI4-Lite protocol compliance.

### 1.2 Verification Environment

| Component | Tool |
|---|---|
| Operating System | Ubuntu 24.04 (WSL2) |
| RTL Language | SystemVerilog |
| Functional Simulation | Icarus Verilog |
| Assertion-Based Simulation | Verilator |
| Waveform Inspection | GTKWave |
| Code Editor | Visual Studio Code |

### 1.3 DUT Configuration

| Parameter | Configuration |
|---|---|
| Address Width | 32 bits |
| Data Width | 32 bits |
| Outstanding Read Transactions | 1 |
| Clock | ACLK |
| Reset | Active-low asynchronous reset |
| Read Interface | AXI4-Lite AR/R channels |
| Register Bank Interface | Combinational read data |

---

## 2. RTL Architecture

### 2.1 Functional Description

The Read Controller manages the AXI4-Lite read address and read response channels.

It consists of the following main components:

- AR channel handshake logic.
- Read response buffer.
- R channel response control.
- Register Bank read interface.

The controller accepts a read address when the response buffer is available. Upon an AR handshake, the read data and response from the Register Bank are captured into internal registers.

### 2.2 Internal Registers

| Register | Width | Function |
|---|---:|---|
| `rdata_reg` | 32 bits | Stores read response data |
| `rresp_reg` | 2 bits | Stores read response status |
| `rvalid_reg` | 1 bit | Indicates a valid read response |

### 2.3 Handshake Logic

The AR handshake condition is:

```systemverilog
ar_hs = ARVALID && ARREADY;
```

The response buffer availability is controlled by:

```systemverilog
assign ARREADY = !rvalid_reg;
```

The read response handshake is:

```systemverilog
RVALID && RREADY
```

The controller supports one outstanding read transaction. A new read address is accepted only when the previous response has been consumed.

### 2.4 Read Data Buffering

When an AR handshake occurs, the controller captures:

```systemverilog
rdata_reg  <= rd_data;
rresp_reg  <= rd_resp;
rvalid_reg <= 1'b1;
```

The AXI read outputs are driven by the internal response registers:

```systemverilog
assign RDATA  = rdata_reg;
assign RRESP  = rresp_reg;
assign RVALID = rvalid_reg;
```

This ensures that the read response remains stable even if the Register Bank output changes while the Master is applying backpressure.

---

## 3. Functional Verification

### 3.1 Testbench Architecture

A self-checking SystemVerilog Testbench was developed.

The Testbench includes:

- DUT instantiation.
- Clock and reset generation.
- Mock Register Bank using combinational logic.
- AXI Master BFM implemented with SystemVerilog tasks.
- Read response checking.
- Backpressure checking.
- Expected data and response comparison.

The following tasks were implemented:

| Task | Function |
|---|---|
| `send_ar()` | Sends a read address and waits for AR handshake |
| `receive_r()` | Receives and checks read response |
| `axi_read()` | Combines address transmission and response reception |

The Mock Register Bank provides the following address mapping:

| Address | Read Data | Response |
|---|---|---|
| 0x00 | 0x12345678 | OKAY |
| 0x04 | 0xAABBCCDD | OKAY |
| Other addresses | 0x00000000 | SLVERR |

### 3.2 Directed Test Cases

Seven directed test cases were implemented.

| Test ID | Test Scenario | Verification Objective | Result |
|---|---|---|---|
| RTC01 | Normal Read | Verify basic read transaction | PASS |
| RTC02 | R Channel Backpressure | Verify response stability when RREADY is low | PASS |
| RTC03 | Consecutive Read Transactions | Verify successive read transactions | PASS |
| RTC04 | AR Channel Backpressure | Verify that new addresses are blocked while a response is pending | PASS |
| RTC05 | Read Data Stability | Verify that buffered RDATA is unaffected by changes in Register Bank output | PASS |
| RTC06 | Invalid Address | Verify propagation of SLVERR response | PASS |
| RTC07 | Reset During Pending Response | Verify asynchronous reset during an outstanding read response | PASS |

### 3.3 Detailed Test Results

#### RTC01: Normal Read

A read transaction was initiated using address 0x00.

Expected result:

- RVALID asserted after AR handshake.
- RDATA = 0x12345678.
- RRESP = OKAY.

Result: PASS.

#### RTC02: R Channel Backpressure

The Master delayed RREADY for five clock cycles.

Expected result:

- RVALID remains asserted.
- RDATA remains stable.
- RRESP remains stable.

Result: PASS.

#### RTC03: Consecutive Read Transactions

Two read transactions were performed sequentially:

- Address 0x00 returned 0x12345678.
- Address 0x04 returned 0xAABBCCDD.

Expected result:

The response buffer is released after each response handshake, allowing the next transaction to proceed.

Result: PASS.

#### RTC04: AR Channel Backpressure

A second read request was issued while the previous read response was pending.

Expected result:

- ARREADY remains low.
- ARVALID remains asserted.
- ARADDR remains stable.
- The previous RVALID and RDATA remain unchanged.
- The pending address is accepted after the previous response handshake.

Result: PASS.

#### RTC05: Read Data Stability

After capturing the read response from address 0x00, the Register Bank output was intentionally changed by modifying ARADDR to 0x04 while ARVALID remained low.

Expected result:

- Mock Register Bank output changes to 0xAABBCCDD.
- AXI RDATA remains 0x12345678.
- RVALID and RRESP remain stable during backpressure.

Result: PASS.

#### RTC06: Invalid Address

The Master accessed an unmapped address, 0x00000100.

Expected result:

- RDATA = 0x00000000.
- RRESP = SLVERR.

Result: PASS.

Note: Invalid address decoding was provided by the Mock Register Bank. Integration-level address decoding will be verified again after Register Bank implementation.

#### RTC07: Reset During Pending Response

A read response was generated while RREADY remained low. ARESETn was then asserted asynchronously.

Expected result:

- RVALID is cleared.
- RDATA is reset to zero.
- RRESP is reset to OKAY.
- ARREADY returns high.

Result: PASS.

---

## 4. Assertion-Based Verification

### 4.1 Overview

Four concurrent SystemVerilog Assertions were implemented to check AXI4-Lite read channel protocol behavior.

The assertions were simulated using Verilator with timing and assertion support enabled.

### 4.2 Implemented Assertions

| Assertion | Description | Result |
|---|---|---|
| A_AR_STABLE | ARVALID and ARADDR remain stable while the address channel is stalled | PASS |
| A_RVALID_STABLE | RVALID remains asserted until the response handshake | PASS |
| A_RDATA_STABLE | RDATA remains stable during response backpressure | PASS |
| A_RRESP_STABLE | RRESP remains stable during response backpressure | PASS |

### 4.3 Assertion Properties

#### AR Address Stability

```systemverilog
property p_ar_stable;
    @(posedge ACLK)
    disable iff (!ARESETn)
    (ARVALID && !ARREADY)
    |=> (ARVALID && $stable(ARADDR));
endproperty
```

Checks that the Master does not withdraw or modify a pending read address before the handshake.

#### RVALID Stability

```systemverilog
property p_rvalid_stable;
    @(posedge ACLK)
    disable iff (!ARESETn)
    (RVALID && !RREADY)
    |=> RVALID;
endproperty
```

Checks that the Slave keeps the read response valid until accepted.

#### RDATA Stability

```systemverilog
property p_rdata_stable;
    @(posedge ACLK)
    disable iff (!ARESETn)
    (RVALID && !RREADY)
    |=> $stable(RDATA);
endproperty
```

Checks that read response data does not change during backpressure.

#### RRESP Stability

```systemverilog
property p_rresp_stable;
    @(posedge ACLK)
    disable iff (!ARESETn)
    (RVALID && !RREADY)
    |=> $stable(RRESP);
endproperty
```

Checks that the response status remains stable until the handshake completes.

---

## 5. Negative Testing

### 5.1 Objective

Negative testing was performed to verify that the implemented assertions can detect intentional AXI4-Lite protocol violations.

Four independent negative Testbenches were created.

### 5.2 Negative Test Results

| Test ID | Injected Protocol Violation | Expected Assertion | Result |
|---|---|---|---|
| NRTC01 | ARADDR changes while ARVALID=1 and ARREADY=0 | A_AR_STABLE | DETECTED |
| NRTC02 | RDATA changes while RVALID=1 and RREADY=0 | A_RDATA_STABLE | DETECTED |
| NRTC03 | RRESP changes while RVALID=1 and RREADY=0 | A_RRESP_STABLE | DETECTED |
| NRTC04 | RVALID is withdrawn while RREADY=0 | A_RVALID_STABLE | DETECTED |

All four intentionally injected violations were detected by their corresponding assertions.

The assertion failures and simulation termination were expected outcomes of these negative tests.

### 5.3 Negative Testing Summary

- Total negative tests: 4.
- Successfully detected violations: 4.
- Undetected violations: 0.

---

## 6. Simulation and Static Analysis

### 6.1 Simulation Tools

| Tool | Purpose | Result |
|---|---|---|
| Icarus Verilog | Functional simulation | PASS |
| Verilator | Assertion-based simulation | PASS |
| Verilator Lint | Static RTL and Testbench checking | PASS |
| GTKWave | Waveform inspection | Used for waveform analysis |

### 6.2 Regression Summary

| Verification Category | Total | Result |
|---|---:|---|
| Directed Functional Tests | 7 | 7 PASS |
| Assertion Properties | 4 | Implemented and exercised |
| Negative Tests | 4 | 4 DETECTED |

---

## 7. Design Constraints and Limitations

The current implementation has the following architectural constraints:

1. Supports one outstanding read transaction.
2. Uses a single read response buffer.
3. Does not support multiple outstanding read transactions.
4. Assumes a combinational Register Bank read interface.
5. Does not include synchronous memory read latency handling.

The ARREADY logic is:

```systemverilog
assign ARREADY = !rvalid_reg;
```

This is an implementation choice for the single-entry response buffer architecture, rather than a mandatory AXI4-Lite protocol requirement.

If the design is extended to support multiple outstanding transactions, a deeper response buffer or FIFO-based architecture will be required.

---

## 8. Conclusion

The AXI4-Lite Read Controller completed its initial RTL functional verification and assertion-based verification.

All seven directed functional tests passed.

Four protocol assertions were implemented, and all four corresponding negative tests successfully detected their intentionally injected violations.

The Read Controller is ready for integration with the Write Controller and Register Bank, subject to further system-level verification.

## 9. Future Work

- Integrate the Read Controller with the Register Bank.
- Verify register address decoding at the peripheral level.
- Perform read/write concurrency testing.
- Complete top-level AXI4-Lite peripheral integration.
- Extend functional coverage.
- Perform full-system regression testing.