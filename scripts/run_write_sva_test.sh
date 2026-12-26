#!/bin/bash

set -e

cd "$(dirname "$0")/.."

echo "Compiling Write Controller with Assertions..."

verilator --binary --timing --assert --trace -Wall \
-Wno-SYNCASYNCNET \
-DENABLE_SVA \
rtl/write_controller.sv \
assertions/write_controller_sva.sv \
tb/tb_write_controller.sv \
--top-module tb_write_controller

echo "Running Assertion-based simulation..."

./obj_dir/Vtb_write_controller

echo "Assertion Test Completed."