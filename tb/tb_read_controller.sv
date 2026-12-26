`timescale 1ns/1ps

module tb_read_controller;

    logic ACLK;
    logic ARESETn;

    // AR channel
    logic [31:0] ARADDR;
    logic        ARVALID;
    logic        ARREADY;

    // R channel
    logic [31:0] RDATA;
    logic [1:0]  RRESP;
    logic        RVALID;
    logic        RREADY;

    // Register bank interface
    logic [31:0] rd_addr;
    logic [31:0] rd_data;
    logic [1:0]  rd_resp;

    // DUT
    read_controller dut (
        .ACLK(ACLK),
        .ARESETn(ARESETn),

        .ARADDR(ARADDR),
        .ARVALID(ARVALID),
        .ARREADY(ARREADY),

        .RDATA(RDATA),
        .RRESP(RRESP),
        .RVALID(RVALID),
        .RREADY(RREADY),

        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rd_resp(rd_resp)
    );

     // Clock: 10ns period
     initial ACLK = 0;
     always #5 ACLK <= ~ACLK;

     // Mock register bank
     always_comb begin
        case(rd_addr)
            32'h00000000: begin
                rd_data = 32'h12345678;
                rd_resp = 2'b00;
            end

            32'h00000004: begin
                rd_data = 32'hAABBCCDD;
                rd_resp = 2'b00;
            end

            default: begin
                rd_data = 32'h00000000;
                rd_resp = 2'b10;
            end
        endcase
    end

    // Tasks
    // Send read address
    task automatic send_ar(
        input logic [31:0] addr,
        input integer delay_cycles
    );
    begin
        // Wait before sending Address
        repeat(delay_cycles)@(negedge ACLK);

        // Drive AR signals
        ARADDR  = addr;
        ARVALID = 1'b1;

        // Wait for AR handshake
        do begin
            @(posedge ACLK);
        end while (!(ARVALID && ARREADY));

        // Deassert ARVALID after handshake
        @(negedge ACLK);
        ARVALID = 1'b0;
    end
    endtask

    task automatic receive_r(
        input integer        ready_delay,
        input logic   [31:0] expected_data,
        input logic   [1:0]  expected_resp
    );
        logic [31:0] saved_data;
        logic [1:0]  saved_resp;

    begin
        // Wait for RVALID
        wait(RVALID ===1'b1);

        saved_data = RDATA;
        saved_resp = RRESP;

        // Apply backpressure
        repeat(ready_delay) begin
            @(negedge ACLK);

            if (RVALID !== 1'b1)
                $fatal(1, "ERROR: RVALID dropped before handshake");

            if (RDATA !== saved_data)
                $fatal(1, "ERROR: RDATA changed during backpressure");

            if (RRESP !== saved_resp)
                $fatal(1, "ERROR: RRESP changed during backpressure");
        end

        //Check expected values
        if (RDATA !== expected_data)
            $fatal(1, "ERROR: Incorrect RDATA, got %h expected %h", RDATA, expected_data);

        if (RRESP !== expected_resp)
            $fatal(1, "ERROR: Incorrect RRESP");

        // Accept response
        RREADY = 1'b1;

        do begin
            @(posedge ACLK);
        end while (!(RVALID && RREADY));

        @(negedge ACLK);
        RREADY = 1'b0;

    end
    endtask

    task automatic axi_read(
        input logic [31:0] addr,
        input logic [31:0] expected_data,
        input logic [1:0]  expected_resp,
        input integer      ready_delay
    );
    begin
        fork
            send_ar(addr, 0);
            receive_r(ready_delay, expected_data, expected_resp);
        join
    end
    endtask

    // Sva Checker
    `ifdef ENABLE_SVA

    read_controller_sva sva_checker (
        .ACLK(ACLK),
        .ARESETn(ARESETn),

        .ARADDR(ARADDR),
        .ARVALID(ARVALID),
        .ARREADY(ARREADY),

        .RDATA(RDATA),
        .RRESP(RRESP),
        .RVALID(RVALID),
        .RREADY(RREADY)
    );

    `endif

    // Test sequence
    initial begin
        $dumpfile("read_controller.vcd");
        $dumpvars(0, tb_read_controller);

        ARADDR  = 0;
        ARVALID = 0;
        RREADY  = 0;

        ARESETn = 0;

        repeat(2) @(negedge ACLK);
        ARESETn = 1;

        // Test
        // RTC01: Normal Read

        $display("\nRTC01: Normal Read");

        axi_read(
            32'h00000000,
            32'h12345678,
            2'b00,
            0
        );

        $display("RTC01 PASS");

        // RTC02:  R Channel Backpressure"

        $display("\nRTC02: R Channel Backpressure");

        axi_read(
            32'h00000004,
            32'hAABBCCDD,
            2'b00,
            5
        );

        $display("RTC02 PASS");

        // RTC03: Consecutive Read Transactions

        $display("\nRTC03: Consecutive Read Tansactions");

        // First read Transaction
        axi_read(
            32'h00000000,
            32'h12345678,
            2'b00,
            0
        );

        if (ARREADY !== 1'b1)
            $fatal(1, "RTC03 FAIL: ARREADY not released after response");

        if (RVALID !== 1'b0)
            $fatal(1, "RTC03 FAIL: RVALID not cleared after handshake");

        // Second read transaction
        axi_read(
            32'h00000004,
            32'hAABBCCDD,
            2'b00,
            0
        );

        $display("RTC03 PASS");

        // RTC04: AR Channel Backpressure

        $display("\nRTC04: AR Channel Backpressure");

        // First transaction
        send_ar(32'h00000000,0);

        wait(RVALID === 1'b1);

        if (RDATA !== 32'h12345678)
            $fatal(1, "RTC04 FAIL: Incorrect first RDATA");

        // Second transaction: request while buffer is occupied
        @(negedge ACLK);

        ARADDR  = 32'h00000004;
        ARVALID = 1'b1;

        // Check backpressure behavior
        repeat(3) begin
            @(posedge ACLK);
            #1;

            if (ARREADY !== 1'b0)
                $fatal(1, "RTC04 FAIL: ARREADY should remain low");

            if (ARVALID !== 1'b1)
                $fatal(1, "RTC04 FAIL: ARVALID was withdrawn");

            if (ARADDR !== 32'h00000004)
                $fatal(1, "RTC04 FAIL: ARADDR changed");

            if (RVALID !== 1'b1)
                $fatal(1, "RTC04 FAIL: First RVALID dropped");

            if (RDATA !== 32'h12345678)
                $fatal(1, "RTC04 FAIL: First RDATA changed");
        end

        // Accept the first response
        @(negedge ACLK);
        RREADY = 1'b1;

        @(posedge ACLK);

        // Deassert RREADY, keep second address request
        @(negedge ACLK);
        RREADY  = 1'b0;

        // Wait for second address handshake
        do begin
            @(posedge ACLK);
        end while (!(ARVALID && ARREADY));

        // Deassert ARVALID after handshake
        @(negedge ACLK);
        ARVALID = 1'b0;

        // Receive second response
        receive_r(0, 32'hAABBCCDD, 2'b00);

        $display("RTC04 PASS");

        // RTC05: Read Data Stability
        $display("\nRTC05: Read Data Stability");

        send_ar(32'h00000000, 0);

        wait(RVALID === 1'b1);

        if (RDATA !== 32'h12345678)
            $fatal(1, "RTC05 FAIL: Initial RDATA incorrect");

        @(negedge ACLK);
        ARADDR = 32'h00000004;

        #1;

        if (rd_data !== 32'hAABBCCDD)
            $fatal(1, "RTC05 FAIL: RDATA changed unexpectedly");

        repeat (5) begin
            @(negedge ACLK);

            if (RVALID !== 1'b1)
                $fatal(1, "RTC05 FAIL: RVALID dropped");

            if (RDATA !== 32'h12345678)
            $fatal(1, "RTC05 FAIL: RDATA changed during backpressure");

            if (RRESP !== 2'b00)
                $fatal(1, "RTC05 FAIL: RRESP changed during backpressure");
        end

        RREADY = 1'b1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 1'b0;

        $display("RTC05 PASS");

        // RTC06: Invalid Address

        $display("\nRTC06: Inalid Address");

        axi_read(
            32'h00000100,
            32'h00000000,
            2'b10,
            2
        );

        $display("RTC06 PASS");

        // RTC07: Reset During Pending Response

        $display("\nRTC07: Reset During Pending Response");

        // Issue a read request
        send_ar(32'h00000000, 0);

        wait(RVALID === 1'b1);

        if (RDATA !== 32'h12345678)
            $fatal(1, "RTC07 FAIL: Initial RDATA incorrect");

         RREADY = 1'b0;

        // Assert reset asynchronously
        #2;
        ARESETn = 1'b0;

        #1;

        // Check asynchronous reset
        if (RVALID !== 1'b0)
            $fatal(1, "RTC07 FAIL: RVALID not cleard");
        if (RDATA !== 32'h00000000)
            $fatal(1, "RTC07 FAIL: RDATA not reset");

        if (RRESP !== 2'b00)
            $fatal(1, "RTC07 FAIL: RRESP not reset");

        if (ARREADY !== 1'b1)
            $fatal(1, "RTC07 FAIL: ARREADY not restored");

        // Release reset
        @(negedge ACLK);
        ARESETn = 1'b1;

        $display("RTC07 PASS");

        @(negedge ACLK);
        ARVALID = 1'b0;

        RREADY  = 1'b1;

        @(posedge ACLK);

        @(negedge ACLK);
        RREADY = 1'b0;

        repeat(2) @(negedge ACLK);

        $finish;
    end

endmodule
