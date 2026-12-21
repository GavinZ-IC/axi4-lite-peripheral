#!/bin/bash

set -e

cd "$(dirname "$0")/.."

echo "Compiling Write Controller..."

iverilog -g2012 -Wall \
-o simv \
rtl/write_controller.sv \
tb/tb_write_controller.sv

echo "Running simulation..."

vvp simv

echo "Write Controller Test Completed."