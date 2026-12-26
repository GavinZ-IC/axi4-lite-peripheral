
`timescale 1ns/1ps

module tb_read_sva_rresp_negative;

    logic ACLK;
    logic ARESETn;

    logic [31:0] ARADDR;
    logic ARVALID;
    logic ARREADY;

    logic [31:0] RDATA;
    logic [1:0] RRESP;
    logic RVALID;
    logic RREADY;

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

        repeat(2) @(negedge ACLK);
        ARESETn = 1;

        // Start response
        @(negedge ACLK);
        RVALID = 1;
        RRESP  = 2'b00;

        // Intentionally violate protocol
        @(negedge ACLK);
        RRESP = 2'b10;

        repeat(3) @(negedge ACLK);

        $display("ERROR: A_RRESP_STABLE failed to detect violation!");
        $finish;

    end

endmodule
