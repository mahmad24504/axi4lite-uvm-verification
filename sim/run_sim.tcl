# ============================================================
# QuestaSim TCL Script - AXI4-Lite UVM Verification
# Usage: In QuestaSim TCL console, type:
#   do run_sim.tcl <testname>
# Example:
#   do run_sim.tcl axi4lite_dir_test
# ============================================================

# Get test name from argument, default to directed test
if {[llength $argv] > 0} {
    set TEST_NAME [lindex $argv 0]
} else {
    set TEST_NAME "axi4lite_dir_test"
}

# ---- Setup ----
set RTL_DIR  "../rtl"
set TB_DIR   "../tb"

# Create and map work library
vlib work
vmap work work

# ---- Compile ----
# Compile RTL
vlog -sv +incdir+$TB_DIR \
     $RTL_DIR/axi4lite_slave.sv

# Compile Testbench top (includes all UVM files via `include)
vlog -sv +incdir+$TB_DIR \
     -L mtiUvm \
     $TB_DIR/tb_top.sv

# ---- Simulate ----
vsim -L mtiUvm \
     -classdebug \
     -assertdebug \
     -coverage \
     +UVM_TESTNAME=$TEST_NAME \
     +UVM_VERBOSITY=UVM_LOW \
     work.tb_top

# ---- Waveform Setup ----
add wave -divider "CLOCK/RESET"
add wave /tb_top/ACLK
add wave /tb_top/ARESETn

add wave -divider "WRITE ADDRESS"
add wave /tb_top/dut_if/AWADDR
add wave /tb_top/dut_if/AWVALID
add wave /tb_top/dut_if/AWREADY

add wave -divider "WRITE DATA"
add wave /tb_top/dut_if/WDATA
add wave /tb_top/dut_if/WSTRB
add wave /tb_top/dut_if/WVALID
add wave /tb_top/dut_if/WREADY

add wave -divider "WRITE RESPONSE"
add wave /tb_top/dut_if/BRESP
add wave /tb_top/dut_if/BVALID
add wave /tb_top/dut_if/BREADY

add wave -divider "READ ADDRESS"
add wave /tb_top/dut_if/ARADDR
add wave /tb_top/dut_if/ARVALID
add wave /tb_top/dut_if/ARREADY

add wave -divider "READ DATA"
add wave /tb_top/dut_if/RDATA
add wave /tb_top/dut_if/RRESP
add wave /tb_top/dut_if/RVALID
add wave /tb_top/dut_if/RREADY

# ---- Run ----
run -all

# ---- Coverage Report ----
coverage report -assert -detail

echo "========================================"
echo "  Simulation Complete: $TEST_NAME"
echo "========================================"
