`timescale 1ns/1ps
module write_controller(
    //Global
    input  logic        ACLK,
    input  logic        ARESETn,

    //Communicate with Master
    //- Write Address Channel
    input  logic [31:0] AWADDR,
    input  logic        AWVALID,
    output logic        AWREADY,
    
    //-Write Data Channel
    input  logic [31:0] WDATA,
    input  logic [3:0]  WSTRB,
    input  logic        WVALID,
    output logic        WREADY,

    //-Write Response Channel
    output logic [1:0]  BRESP,
    output logic        BVALID,
    input  logic        BREADY,

    //Communicate with Register Bank
    //-Register Bank Interface
    output logic        wr_en,
    output logic [31:0] wr_addr,
    output logic [31:0] wr_data,
    output logic [3:0]  wr_strb,
    input  logic [1:0]  wr_resp
);

    //Interal Registers
    //-Address Buffer
    logic [31:0] aw_addr_reg;
    logic        aw_pending;

    //-Data Buffer
    logic [31:0] w_data_reg;
    logic [3:0]  w_strb_reg;
    logic        w_pending;

    //-Response Registers
    logic [1:0] bresp_reg;
    logic       bvalid_reg;

    //Handshake signals
    logic       aw_hs;
    logic       w_hs;
    logic       b_hs;

    assign aw_hs = AWVALID && AWREADY;
    assign w_hs  = WVALID  && WREADY;
    assign b_hs  = BVALID  && BREADY; 

    assign AWREADY = !aw_pending && !bvalid_reg;
    assign WREADY  = !w_pending  && !bvalid_reg;

    //Write Commit Signal
    logic       write_commit;
    assign write_commit =
        !bvalid_reg  &&
        (aw_pending || aw_hs) &&
        (w_pending  || w_hs);

    assign wr_addr = aw_pending ? aw_addr_reg : AWADDR;
    assign wr_data = w_pending  ? w_data_reg  : WDATA;
    assign wr_strb = w_pending  ? w_strb_reg  : WSTRB;
    assign wr_en   = write_commit;

    //Sequential logic
    always_ff @(posedge ACLK or negedge ARESETn) begin
        //-Reset
        if (!ARESETn) begin
            aw_addr_reg <= 32'b0;
            aw_pending  <= 1'b0;

            w_data_reg  <= 32'b0;
            w_strb_reg  <= 4'b0;
            w_pending   <= 1'b0;

            bresp_reg   <= 2'b00;
            bvalid_reg  <= 1'b0;
        end
        else begin

        //-Write response Handshake
        if (b_hs) begin
            bvalid_reg <= 1'b0;
        end

        //-Write transaction Commit
        if (write_commit) begin
            aw_pending <= 1'b0;
            w_pending  <= 1'b0;

            bresp_reg  <= wr_resp;
            bvalid_reg <= 1'b1;
        end
            else begin

                //-Capture write address
                if (aw_hs) begin
                    aw_addr_reg <= AWADDR;
                    aw_pending  <= 1'b1;
                end

                //-Capture write data
                if (w_hs) begin
                    w_data_reg <= WDATA;
                    w_strb_reg  <= WSTRB;
                    w_pending  <= 1'b1;
                end
        
            end
        end
    end

    assign BVALID = bvalid_reg;
    assign BRESP  = bresp_reg;

endmodule
