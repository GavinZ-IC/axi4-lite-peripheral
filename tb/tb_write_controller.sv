`timescale 1ns/1ps

module tb_write_controller;

    logic ACLK;
    logic ARESETn;

    // AW Channel
    logic [31:0] AWADDR;
    logic AWVALID;
    logic AWREADY;

    // W Channel
    logic [31:0] WDATA;
    logic [3:0]  WSTRB;
    logic        WVALID;
    logic        WREADY;

    // B Channel
    logic [1:0] BRESP;
    logic       BVALID;
    logic       BREADY;

    // Register Bank Interface
    logic        wr_en;
    logic [31:0] wr_addr;
    logic [31:0] wr_data;
    logic [3:0]  wr_strb;
    logic [1:0]  wr_resp;

    // DUT
    write_controller dut (
        .ACLK(ACLK),
        .ARESETn(ARESETn),

        .AWADDR(AWADDR),
        .AWVALID(AWVALID),
        .AWREADY(AWREADY),

        .WDATA(WDATA),
        .WSTRB(WSTRB),
        .WVALID(WVALID),
        .WREADY(WREADY),

        .BRESP(BRESP),
        .BVALID(BVALID),
        .BREADY(BREADY),

        .wr_en(wr_en),
        .wr_addr(wr_addr),
        .wr_data(wr_data),
        .wr_strb(wr_strb),
        .wr_resp(wr_resp)
    );

    // Clock: 10ns period
    initial ACLK = 0;
    always #5 ACLK <= ~ACLK;

    // Monitor
    integer write_count = 0;
    logic [31:0] expected_addr;
    logic [31:0] expected_data;
    logic [3:0]  expected_strb;

    always @(posedge ACLK) begin
        if (ARESETn && wr_en) begin
            write_count <= write_count + 1;

            $display(
                "[Write] Time=%0t ADDR=%h DATA=%h STRB=%b",
                $time, wr_addr, wr_data, wr_strb
            );

            if (wr_addr !== expected_addr)
                $fatal(1, "ERROR: Incorrect write address");

            if (wr_data !== expected_data)
                $fatal(1, "ERROR: Incorrect write data");

            if (wr_strb !== expected_strb)
                $fatal(1, "ERROR: Incorrect write strobe");
        end
    end

    // Task
        // AW
        task automatic send_aw(
            input logic [31:0] addr,
            input integer delay_cycles
        );
        begin
            repeat(delay_cycles) @(negedge ACLK);

            AWADDR  = addr;
            AWVALID = 1'b1;

            do begin
                @(posedge ACLK);
            end while (!(AWVALID && AWREADY));

            @(negedge ACLK);
            AWVALID = 1'b0;
        end
        endtask

        // W
        task automatic send_w(
            input logic [31:0] data,
            input logic [3:0] strb,
            input integer delay_cycles
        );
        begin
            repeat(delay_cycles) @(negedge ACLK);

            WDATA  = data;
            WSTRB  = strb;
            WVALID = 1'b1;

            do begin
                @(posedge ACLK);
            end while (!(WVALID && WREADY));

            @(negedge ACLK);
                WVALID = 1'b0;
        end
        endtask

        // B
        task automatic receive_b(
            input integer ready_delay,
            input logic [1:0] expected_resp
        );
            logic [1:0] saved_resp;
            integer saved_write_count;
        begin
            wait(BVALID === 1'b1);

            saved_resp = BRESP;
            saved_write_count = write_count;

            repeat(ready_delay) begin
                @(negedge ACLK);

                if (BVALID !== 1'b1)
                    $fatal(1, "ERROR: BVALID dropped before handshake");

                if (BRESP !== saved_resp)
                    $fatal(1, "ERROR: BRESP changed during backpressure");

                if (write_count != saved_write_count)
                    $fatal(1, "ERROR: Duplicate write during backpressure");
            end
                
            if (BRESP !== expected_resp)
                $fatal(1, "ERROR: Unexpected BRESP");

            BREADY = 1'b1;

            do begin
                @(posedge ACLK);
            end while (!(BVALID && BREADY));

            @(negedge ACLK);
            BREADY = 1'b0;
        end
        endtask

    // SVA Checker
    `ifdef ENABLE_SVA //Only when ENABLE_SVA is defined will this part of the code be compiled

    write_controller_sva sva_checker (
        .ACLK(ACLK),
        .ARESETn(ARESETn),

        .AWADDR(AWADDR),
        .AWVALID(AWVALID),
        .AWREADY(AWREADY),

        .WDATA(WDATA),
        .WSTRB(WSTRB),
        .WVALID(WVALID),
        .WREADY(WREADY),

        .BRESP(BRESP),
        .BVALID(BVALID),
        .BREADY(BREADY)
    );

    `endif

    // Test sequence
    initial begin

        $dumpfile("write_controller.vcd");
        $dumpvars(0, tb_write_controller);

        AWADDR  = 0;
        AWVALID = 0;

        WDATA   = 0;
        WSTRB   = 0;
        WVALID  = 0;

        BREADY  = 0;
        wr_resp = 2'b00;

        ARESETn = 0;

        repeat (2) @(negedge ACLK);
        ARESETn = 1;

        $display("Starting Write Controller Test");

        // TC01: AW arrives before WDATA

        $display("\nTC01: AW before W");

        expected_addr = 32'h10;
        expected_data = 32'h12345678;
        expected_strb = 4'b1111;

        fork
            send_aw(32'h10, 0);
            send_w(32'h12345678, 4'b1111, 3);
        join

        receive_b(2, 2'b00);

        repeat(2) @(negedge ACLK);

        if (write_count != 1)
            $fatal(1, "TC01 FAIL: Expected 1 write, got %0d",
                write_count);

        $display("TC01 PASS");

        // TC02: W arrives before AW

        $display("\nTC02: W before AW");

        expected_addr = 32'h00000020;
        expected_data = 32'hAABBCCDD;
        expected_strb = 4'b1111;

        fork
            send_aw(32'h00000020, 3);
            send_w(32'hAABBCCDD, 4'b1111, 0);
        join

        receive_b(2, 2'b00);

        repeat(2) @(negedge ACLK);

        if (write_count != 2)
            $fatal(1,
                "TC02 FAIL: Expected 2 writes, got %0d",
                write_count
            );

        $display("TC02 PASS");

        // TC03: AW and W arrive simultaneously

        $display("\nTC03: AW and W simultaneous");

        expected_addr = 32'h00000030;
        expected_data = 32'hDEADBEEF;
        expected_strb = 4'b1111;

        fork
            send_aw(32'h00000030, 0);
            send_w(32'hDEADBEEF, 4'b1111, 0);
        join

        receive_b(2, 2'b00);

        repeat(2) @(negedge ACLK);

        if (write_count != 3)
            $fatal(1,
                "TC03 FAIL: Expected 3 writes, got %0d",
                write_count
            );

        $display("TC03 PASS");

        // TC04: B Channel Backpressure
        $display("\nTC04: B Channel Backpressure");

        expected_addr = 32'h00000040;
        expected_data = 32'hCAFEBABE;
        expected_strb = 4'b1111;

        fork
            send_aw(32'h00000040, 0);
            send_w(32'hCAFEBABE, 4'b1111, 0);
        join

        // Delay BREADY for 5 clock cycles
        receive_b(5, 2'b00);

        repeat(2) @(negedge ACLK);

        if (write_count != 4)
            $fatal(1,
                "TC04 FAIL: Expected 4 writes, got %0d",
                write_count
            );

        $display("TC04 PASS");

        // TC05: Consecutive Write Transactions
        $display("\nTC05: Consecutive Write Transactions");

        // First transaction
        expected_addr = 32'h00000050;
        expected_data = 32'h11111111;
        expected_strb = 4'b1111;

        fork
            send_aw(32'h00000050, 0);
            send_w(32'h11111111, 4'b1111, 0);
        join

        receive_b(0, 2'b00);

        // Second transaction
        expected_addr = 32'h00000054;
        expected_data = 32'h22222222;
        expected_strb = 4'b1111;

        fork
            send_aw(32'h00000054, 0);
            send_w(32'h22222222, 4'b1111, 0);
        join

        receive_b(0, 2'b00);

        repeat(2) @(negedge ACLK);

        if (write_count != 6)
            $fatal(1,
                "TC05 FAIL: Expected 6 writes, got %0d",
                write_count
            );

        $display("TC05 PASS");

        // Wait and finish
        repeat (3) @(negedge ACLK);

        $display("Total writes = %0d", write_count);

        $finish;
    end

endmodule
