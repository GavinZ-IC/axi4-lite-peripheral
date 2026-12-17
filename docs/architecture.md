# AXI4-Lite Peripheral Controller Architecture

## 1. Architecture Overview

The design consists of three major RTL modules:

- `axi_lite_slave.sv`: AXI4-Lite protocol control.
- `register_bank.sv`: Memory-mapped register implementation.
- `peripheral_top.sv`: Top-level module connecting the interface and register bank.

The read and write paths operate independently while sharing the register bank.

## 2. Write Controller

The write controller handles AW, W and B channels.

### Internal Registers

| Register | Width | Function |
|---|---:|---|
| aw_addr_reg | 32 | Write address buffer |
| aw_pending | 1 | Indicates an accepted write address |
| w_data_reg | 32 | Write data buffer |
| w_strb_reg | 4 | Write byte strobe buffer |
| w_pending | 1 | Indicates accepted write data |

The write operation is committed only after both address and data have been accepted.

AW and W handshakes are independent.

### Write Response

After a write is committed, BVALID is asserted.

BVALID and BRESP remain stable until BREADY completes the response handshake.

Each accepted write transaction must be committed exactly once.

## 3. Read Controller

The read controller handles AR and R channels.

When an AR handshake occurs:

1. Capture the read address.
2. Decode the register address.
3. Capture read data and response.
4. Assert RVALID.

RVALID, RDATA and RRESP remain stable until RREADY completes the response handshake.

## 4. Register Bank

The register bank contains:

| Address | Register | Access |
|---|---|---|
| 0x00 | CTRL | RW |
| 0x04 | STATUS | RO |
| 0x08 | IRQ_EN | RW |
| 0x0C | IRQ_STATUS | RW1C |
| 0x10 | SCRATCH | RW |

The register bank implements address decoding, byte strobes, register updates and interrupt logic.

## 5. Interrupt Logic

The interrupt output is:

IRQ = IRQ_STATUS[0] & IRQ_EN[0]

Hardware event setting has priority over software W1C clearing.

The external event input is assumed to be synchronous to ACLK.

## 6. Concurrency

The design supports:

- One outstanding write transaction.
- One outstanding read transaction.
- Concurrent read and write operations.

Simultaneous read and write access to the same register follows read-first semantics.

## 7. Reset

ARESETn is active low.

Reset assertion is asynchronous and deassertion is assumed to be synchronized to ACLK.

All internal transaction states and response VALID signals are cleared during reset.

## 8. Verification Strategy

The architecture will be verified using:

- Directed functional tests.
- Independent AW/W arrival tests.
- Backpressure tests.
- Byte strobe tests.
- Invalid address tests.
- Read/write concurrency tests.
- SystemVerilog Assertions.
- Functional coverage.