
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
- Set up the RTL development environment.
- Implemented an 8-bit synchronous counter.
- Created a self-checking SystemVerilog testbench.
- Passed basic simulation using Icarus Verilog.
- Inspected simulation waveforms using GTKWave.

### In Progress
- AXI4-Lite specification.
- Peripheral architecture.
- RTL implementation and verification.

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
