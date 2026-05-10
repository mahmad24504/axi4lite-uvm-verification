// AXI4-Lite UVM Top-Level Testbench
`timescale 1ns/1ps

// UVM package must be imported BEFORE any class definitions
import uvm_pkg::*;
`include "uvm_macros.svh"

// Include all UVM components (order matters)
`include "axi4lite_if.sv"
`include "axi4lite_seq_item.sv"
`include "axi4lite_sequences.sv"
`include "axi4lite_driver.sv"
`include "axi4lite_monitor.sv"
`include "axi4lite_scoreboard.sv"
`include "axi4lite_coverage.sv"
`include "axi4lite_agent.sv"
`include "axi4lite_env.sv"
`include "axi4lite_tests.sv"

module tb_top;

    // Clock and Reset
    logic ACLK    = 0;
    logic ARESETn = 0;

    always #5 ACLK = ~ACLK;   // 100 MHz

    // Interface instantiation
    axi4lite_if dut_if(.ACLK(ACLK), .ARESETn(ARESETn));

    // DUT instantiation
    axi4lite_slave dut(
        .ACLK    (ACLK),
        .ARESETn (ARESETn),
        .AWADDR  (dut_if.AWADDR),
        .AWVALID (dut_if.AWVALID),
        .AWREADY (dut_if.AWREADY),
        .WDATA   (dut_if.WDATA),
        .WSTRB   (dut_if.WSTRB),
        .WVALID  (dut_if.WVALID),
        .WREADY  (dut_if.WREADY),
        .BRESP   (dut_if.BRESP),
        .BVALID  (dut_if.BVALID),
        .BREADY  (dut_if.BREADY),
        .ARADDR  (dut_if.ARADDR),
        .ARVALID (dut_if.ARVALID),
        .ARREADY (dut_if.ARREADY),
        .RDATA   (dut_if.RDATA),
        .RRESP   (dut_if.RRESP),
        .RVALID  (dut_if.RVALID),
        .RREADY  (dut_if.RREADY)
    );

    // Apply reset
    initial begin
        ARESETn = 0;
        repeat(5) @(posedge ACLK);
        ARESETn = 1;
    end

    // Pass interface to UVM config_db
    initial begin
        uvm_config_db #(virtual axi4lite_if)::set(null, "uvm_test_top.*", "vif", dut_if);
        run_test();  // test name via +UVM_TESTNAME
    end

    // Waveform dump
    initial begin
        $dumpfile("axi4lite_waves.vcd");
        $dumpvars(0, tb_top);
    end

    // Timeout watchdog
    initial begin
        #500000;
        `uvm_fatal("TIMEOUT", "Simulation timeout!")
    end

endmodule
