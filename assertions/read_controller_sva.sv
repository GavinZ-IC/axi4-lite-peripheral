`timescale 1ns/1ps
module read_controller_sva (
    input logic ACLK,
    input logic ARESETn,

    // AR Channel
    input logic [31:0] ARADDR,
    input logic        ARVALID,
    input logic        ARREADY,

    // R Channel
    input logic [31:0] RDATA,
    input logic [1:0]  RRESP,
    input logic        RVALID,
    input logic        RREADY
);

    // AR Address Stability
    property p_ar_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (ARVALID && !ARREADY)
        |=> (ARVALID && $stable(ARADDR));
    endproperty

    A_AR_STABLE: assert property (p_ar_stable)
        else $error("ARADDR changed before handshake");

    // RVALID Stability
    property p_rvalid_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (RVALID && !RREADY)
        |=> RVALID;
    endproperty

    A_RVALID_STABLE: assert property (p_rvalid_stable)
        else $error("RVALID dropped before handshake");

     // RDATA Stability
    property p_rdata_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (RVALID && !RREADY)
        |=> $stable(RDATA);
    endproperty

    A_RDATA_STABLE: assert property (p_rdata_stable)
        else $error("RDATA changed before handshake");


    // RRESP Stability
    property p_rresp_stable;
        @(posedge ACLK)
        disable iff (!ARESETn)
        (RVALID && !RREADY)
        |=> $stable(RRESP);
    endproperty

    A_RRESP_STABLE: assert property (p_rresp_stable)
        else $error("RRESP changed before handshake");

endmodule
