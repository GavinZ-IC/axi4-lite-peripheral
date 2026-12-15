# AXI4-Lite Peripheral Controller Specification

## 1. Project Overview

Design and functional verification of an
AXI4-Lite Slave Peripheral using SystemVerilog.

## 2. Interface Configuration

| Parameter | Value |
|---|---|
| Protocol | AXI4-Lite |
| Address Width | 32 bits |
| Data Width | 32 bits |
| Clock | ACLK |
| Reset | Active-low ARESETn |
| Outstanding Write | 1 |
| Outstanding Read | 1 |
| Burst | Not supported |
| Byte Strobe | Supported |

Read and write transactions can proceed independently.

## 3. Register Map

| Address | Register | Access | Reset Value |
|---|---|---|---|
| 0x00 | CTRL | RW | 0x00000000 |
| 0x04 | STATUS | RO | 0x00000000 |
| 0x08 | IRQ_EN | RW | 0x00000000 |
| 0x0C | IRQ_STATUS | RW1C | 0x00000000 |
| 0x10 | SCRATCH | RW | 0x00000000 |

## 4. Register Functions

- CTRL[0]: Peripheral Enable.
- STATUS[0]: Synchronized external event status.
- STATUS[1]: Interrupt output status.
- IRQ_EN[0]: Interrupt Enable.
- IRQ_STATUS[0]: Sticky Interrupt Status.
- SCRATCH[31:0]: Read/Write Scratch Register.

Interrupt output:

IRQ = IRQ_STATUS[0] & IRQ_EN[0]

Hardware event setting has priority over
software W1C clearing when simultaneous.

## 5. Write Behavior

- AW and W channels are independent.
- Write address and data must both be accepted
  before committing a write.
- Legal RW addresses return OKAY.
- RO writes return SLVERR.
- Invalid or unaligned addresses return SLVERR.
- WSTRB controls byte-level write enables.
- WSTRB = 0 is a valid no-op write.

## 6. Read Behavior

- Legal addresses return the corresponding register.
- Invalid or unaligned addresses return zero and SLVERR.
- Read response data must remain stable while RVALID
  is asserted and RREADY is low.

## 7. Response Backpressure

- BVALID and BRESP remain stable until BREADY
  completes the response handshake.
- RVALID, RDATA and RRESP remain stable until
  RREADY completes the response handshake.

## 8. Concurrency

- One outstanding read transaction is supported.
- One outstanding write transaction is supported.
- Read and write transactions may proceed concurrently.
- Simultaneous read and write to the same register
  uses read-first semantics.

## 9. Reset Behavior

- ARESETn is active low.
- Reset assertion is asynchronous.
- Reset deassertion is synchronized to ACLK.
- All registers and pending transaction states are reset.
- All response VALID signals are cleared during reset.

## 10. Verification Scope

- Directed functional testing.
- Independent AW/W channel testing.
- Backpressure testing.
- Byte strobe testing.
- Invalid address testing.
- Read/write concurrency testing.
- SystemVerilog Assertions.
- Functional coverage.