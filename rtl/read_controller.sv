`timescale 1ns/1ps

module read_controller (
    input logic ACLK,
    input logic ARESETn,

    // Read Address Channel
    input  logic [31:0] ARADDR,
    input  logic        ARVALID,
    output logic        ARREADY,

    // Read Data Channel
    output logic [31:0] RDATA,
    output logic [1:0]  RRESP,
    output logic        RVALID,
    input  logic        RREADY,

    // Register Bank Interface
    output logic [31:0] rd_addr,
    input  logic [31:0] rd_data,
    input  logic [1:0]  rd_resp
);

    // Internal Registers
    logic [31:0] rdata_reg;
    logic [1:0]  rresp_reg;
    logic        rvalid_reg;

    // ARREADY logic
    assign ARREADY = !rvalid_reg;

    // Read Address handshake
    logic ar_hs;

    assign ar_hs = ARVALID && ARREADY;

    // Register Bank Address
    assign rd_addr = ARADDR;

    //Sequential logic
    always_ff @(posedge ACLK or negedge ARESETn) begin

        if (!ARESETn) begin
            rdata_reg  <= 32'b0;
            rresp_reg  <= 2'b0;
            rvalid_reg <= 1'b0;
        end

        else begin

            // Read Response Handshake
            if (RVALID && RREADY) begin
                rvalid_reg <= 1'b0;
            end

            // Read Address Handshake
            if (ar_hs) begin
                rdata_reg <= rd_data;
                rresp_reg <= rd_resp;
                rvalid_reg <= 1'b1;
            end
            //The Register Bank prepares the output in real time through combinational logic;
            //the handshake only determines whether the output data is valid.

        end

    end
    // AXI Read output
    assign RDATA  = rdata_reg;
    assign RRESP  = rresp_reg;
    assign RVALID = rvalid_reg;

endmodule
