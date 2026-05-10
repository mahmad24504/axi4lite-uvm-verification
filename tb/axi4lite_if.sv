// AXI4-Lite Interface
interface axi4lite_if #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32
)(input logic ACLK, input logic ARESETn);

    // Write Address
    logic [ADDR_WIDTH-1:0]   AWADDR;
    logic                    AWVALID;
    logic                    AWREADY;
    // Write Data
    logic [DATA_WIDTH-1:0]   WDATA;
    logic [DATA_WIDTH/8-1:0] WSTRB;
    logic                    WVALID;
    logic                    WREADY;
    // Write Response
    logic [1:0]              BRESP;
    logic                    BVALID;
    logic                    BREADY;
    // Read Address
    logic [ADDR_WIDTH-1:0]   ARADDR;
    logic                    ARVALID;
    logic                    ARREADY;
    // Read Data
    logic [DATA_WIDTH-1:0]   RDATA;
    logic [1:0]              RRESP;
    logic                    RVALID;
    logic                    RREADY;

    // Master clocking block
    clocking master_cb @(posedge ACLK);
        default input #1 output #1;
        output AWADDR, AWVALID, WDATA, WSTRB, WVALID, BREADY;
        output ARADDR, ARVALID, RREADY;
        input  AWREADY, WREADY, BRESP, BVALID;
        input  ARREADY, RDATA, RRESP, RVALID;
    endclocking

    // --- SVA Assertions ---
    // AWVALID must not deassert before AWREADY
    property p_awvalid_stable;
        @(posedge ACLK) disable iff (!ARESETn)
        (AWVALID && !AWREADY) |=> AWVALID;
    endproperty
    assert property (p_awvalid_stable)
        else $error("AXI4-Lite VIOLATION: AWVALID deasserted before AWREADY");

    // WVALID must not deassert before WREADY
    property p_wvalid_stable;
        @(posedge ACLK) disable iff (!ARESETn)
        (WVALID && !WREADY) |=> WVALID;
    endproperty
    assert property (p_wvalid_stable)
        else $error("AXI4-Lite VIOLATION: WVALID deasserted before WREADY");

    // ARVALID must not deassert before ARREADY
    property p_arvalid_stable;
        @(posedge ACLK) disable iff (!ARESETn)
        (ARVALID && !ARREADY) |=> ARVALID;
    endproperty
    assert property (p_arvalid_stable)
        else $error("AXI4-Lite VIOLATION: ARVALID deasserted before ARREADY");

    // RRESP must be OKAY (2'b00) on valid read
    property p_rresp_okay;
        @(posedge ACLK) disable iff (!ARESETn)
        (RVALID && RREADY) |-> (RRESP == 2'b00);
    endproperty
    assert property (p_rresp_okay)
        else $error("AXI4-Lite: Non-OKAY read response detected");

    // BRESP must be OKAY on valid write response
    property p_bresp_okay;
        @(posedge ACLK) disable iff (!ARESETn)
        (BVALID && BREADY) |-> (BRESP == 2'b00);
    endproperty
    assert property (p_bresp_okay)
        else $error("AXI4-Lite: Non-OKAY write response detected");

endinterface
