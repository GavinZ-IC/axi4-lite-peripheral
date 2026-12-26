
`timescale 1ns/1ps

module tb_read_sva_rvalid_negative;

    logic ACLK;
    logic ARESETn;

    logic [31:0] ARADDR;
    logic ARVALID;
    logic ARREADY;

    logic [31:0] RDATA;
    logic [1:0] RRESP;
    logic RVALID;
    logic RREADY;

    // SVA Checker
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

    // Clock
    initial ACLK = 0;
    always #5 ACLK <= ~ACLK;

    initial begin

        ARESETn = 0;

        ARADDR  = 0;
        ARVALID = 0;
        ARREADY = 1;

        RDATA  = 32'h12345678;
        RRESP  = 2'b00;
        RVALID = 0;
        RREADY = 0;

        // Release reset
        repeat(2) @(negedge ACLK);
        ARESETn = 1;

        // Assert RVALID
        @(negedge ACLK);
        RVALID = 1;

        // Intentionally violate AXI protocol
        @(negedge ACLK);
        RVALID = 0;

        // Allow Assertion to detect violation
        repeat(3) @(negedge ACLK);

        $display("ERROR: A_RVALID_STABLE failed to detect violation!");
        $finish;

    end

endmodule
