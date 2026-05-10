// AXI4-Lite Slave - 4 x 32-bit register file
module axi4lite_slave #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32
)(
    input  logic                    ACLK,
    input  logic                    ARESETn,
    // Write Address
    input  logic [ADDR_WIDTH-1:0]   AWADDR,
    input  logic                    AWVALID,
    output logic                    AWREADY,
    // Write Data
    input  logic [DATA_WIDTH-1:0]   WDATA,
    input  logic [DATA_WIDTH/8-1:0] WSTRB,
    input  logic                    WVALID,
    output logic                    WREADY,
    // Write Response
    output logic [1:0]              BRESP,
    output logic                    BVALID,
    input  logic                    BREADY,
    // Read Address
    input  logic [ADDR_WIDTH-1:0]   ARADDR,
    input  logic                    ARVALID,
    output logic                    ARREADY,
    // Read Data
    output logic [DATA_WIDTH-1:0]   RDATA,
    output logic [1:0]              RRESP,
    output logic                    RVALID,
    input  logic                    RREADY
);

    // 4 registers: addr 0x00, 0x04, 0x08, 0x0C
    logic [DATA_WIDTH-1:0] regs [0:3];

    logic [ADDR_WIDTH-1:0] wr_addr;
    logic                  wr_addr_valid;

    // --- Write Address ---
    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            AWREADY      <= 1'b0;
            wr_addr      <= '0;
            wr_addr_valid<= 1'b0;
        end else begin
            if (AWVALID && !wr_addr_valid) begin
                AWREADY       <= 1'b1;
                wr_addr       <= AWADDR;
                wr_addr_valid <= 1'b1;
            end else
                AWREADY <= 1'b0;
        end
    end

    // --- Write Data + Response ---
    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            WREADY <= 1'b0;
            BVALID <= 1'b0;
            BRESP  <= 2'b00;
            for (int i=0;i<4;i++) regs[i] <= '0;
        end else begin
            WREADY <= 1'b0;
            if (WVALID && wr_addr_valid) begin
                WREADY <= 1'b1;
                case (wr_addr[3:2])
                    2'd0: regs[0] <= WDATA;
                    2'd1: regs[1] <= WDATA;
                    2'd2: regs[2] <= WDATA;
                    2'd3: regs[3] <= WDATA;
                endcase
                BVALID       <= 1'b1;
                BRESP        <= 2'b00; // OKAY
            end
            if (BVALID && BREADY) begin
                BVALID        <= 1'b0;
                // clear addr latch after response
            end
        end
    end

    // Clear wr_addr_valid after write data accepted
    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
        end else if (WVALID && wr_addr_valid && WREADY)
            wr_addr_valid <= 1'b0;
    end

    // --- Read ---
    always_ff @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            ARREADY <= 1'b0;
            RVALID  <= 1'b0;
            RDATA   <= '0;
            RRESP   <= 2'b00;
        end else begin
            ARREADY <= 1'b0;
            if (ARVALID && !RVALID) begin
                ARREADY <= 1'b1;
                RVALID  <= 1'b1;
                RRESP   <= 2'b00;
                case (ARADDR[3:2])
                    2'd0: RDATA <= regs[0];
                    2'd1: RDATA <= regs[1];
                    2'd2: RDATA <= regs[2];
                    2'd3: RDATA <= regs[3];
                    default: RDATA <= '0;
                endcase
            end
            if (RVALID && RREADY)
                RVALID <= 1'b0;
        end
    end

endmodule
