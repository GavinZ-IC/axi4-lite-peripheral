`timescale 1ns/1ps

module tb_sva_aw_negative;

    logic ACLK;
    logic ARESETn;

    logic [31:0] AWADDR;
    logic AWVALID;
    logic AWREADY;

    logic [31:0] WDATA;
    logic [3:0]  WSTRB;
    logic WVALID;
    logic WREADY;

    logic [1:0] BRESP;
    logic BVALID;
    logic BREADY;

    logic        unused_wr_en;
    logic [31:0] unused_wr_addr;
    logic [31:0] unused_wr_data;
    logic [3:0]  unused_wr_strb;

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
        
        .wr_en(unused_wr_en),
        .wr_addr(unused_wr_addr),
        .wr_data(unused_wr_data),
        .wr_strb(unused_wr_strb),
        .wr_resp(2'b00)
    );

    // SVA Checker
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

    // Clock
    initial ACLK = 0;
    always #5 ACLK <= ~ACLK;

    initial begin

        AWADDR  = 0;
        AWVALID = 0;

        WDATA   = 0;
        WSTRB   = 0;
        WVALID  = 0;

        BREADY  = 0;

        ARESETn = 0;

        repeat(2) @(negedge ACLK);
        ARESETn = 1;

        @(negedge ACLK);
        AWADDR  = 32'h10;
        AWVALID = 1;

        // Handshake completes and aw_pending=1, thus AW_READY=0
        @(negedge ACLK);
        AWVALID = 0;

        // Send another address, AW_READY=0, thus handshake will not happen
        @(negedge ACLK);
        AWADDR  = 32'h20;
        AWVALID = 1;

        // Intentionally violate AXI protocol
        @(negedge ACLK);
        AWADDR = 32'h30;

        repeat(3) @(negedge ACLK);

        $display("ERROR: Assertion failed to detect violation!");
        $finish;

    end

endmodule
