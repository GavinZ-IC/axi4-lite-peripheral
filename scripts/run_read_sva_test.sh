#!/bin/bash

set -e

cd "$(dirname "$0")/.."

echo "Compiling Read Controller with Assertions..."

verilator --binary --timing --assert --trace -Wall \
-Wno-SYNCASYNCNET \
-DENABLE_SVA \
rtl/read_controller.sv \
assertions/read_controller_sva.sv \
tb/tb_read_controller.sv \
--top-module tb_read_controller

echo "Running Read Controller Assertions..."

./obj_dir/Vtb_read_controller

echo "Read Controller Assertion Test Completed."