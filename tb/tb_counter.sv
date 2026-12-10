`timescale 1ns/1ps

module tb_counter;

logic clk;
logic rst_n;
logic en;

logic [7:0] count;

// DUT instantiation
counter #(
.WIDTH(8)
) dut (
.clk   (clk),
.rst_n (rst_n),
.en    (en),
.count (count)
);

// Clock generation: 10ns period
initial clk = 0;
always #5 clk = ~clk;

initial begin

$dumpfile("counter.vcd");
$dumpvars(0, tb_counter);

rst_n = 1;
en    = 0;

// Apply reset
#2;
rst_n = 0;

@(negedge clk);
rst_n = 1;

// Count for 5 clock cycles
en = 1;

repeat (5) begin
@(posedge clk);
#1;
$display("Time=%0t count=%0d",
$time, count);
end

// Disable counting
@(negedge clk);
en = 0;

repeat (3) @(posedge clk);

#1;
if (count !== 8'd5)
$fatal(1, "FAIL: Expected count=5, got %0d",
count);

$display("PASS: Counter verification successful!");

$finish;
end

endmodule