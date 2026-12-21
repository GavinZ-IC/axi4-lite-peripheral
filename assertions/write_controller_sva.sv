module write_controller_sva (
    input logic ACLK,
    input logic ARESETn,

    // AW
    input logic [31:0] AWADDR,
    input logic        AWVALID,
    input logic        AWREADY,

    // W
    input logic [31:0] WDATA,
    input logic [3:0]  WSTRB,
    input logic        WVALID,
    input logic        WREADY,

    // B
    input logic [1:0] BRESP,
    input logic       BVALID,
    input logic       BREADY
);

    // AW Address Stability
    property p_aw_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (AWVALID && !AWREADY)
        |=> (AWVALID && $stable(AWADDR));
    endproperty

    A_AW_STABLE: assert property (p_aw_stable)
        else $error("AWADDR changed before handshake");

    // W Data Stability
    property p_w_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (WVALID && !WREADY)
        |=> (WVALID && $stable({WDATA, WSTRB}));
    endproperty

    A_W_STABLE: assert property (p_w_stable)
        else $error("WDATA/WSTRB changed before handshake");

    //BVALID Stability
    property p_bvalid_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (BVALID && !BREADY)
        |=> BVALID;
    endproperty

    A_BVALID_STABLE: assert property (p_bvalid_stable)
        else $error("BVALID dropped before handshake");

    // BRESP Stability
    property p_bresp_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (BVALID && !BREADY)
        |=> $stable(BRESP);
    endproperty

    A_BRESP_STABLE: assert property (p_bresp_stable)
        else $error("BRESP changed before handshake");
    


endmodule
