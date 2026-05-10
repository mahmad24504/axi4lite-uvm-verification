// AXI4-Lite UVM Scoreboard
class axi4lite_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(axi4lite_scoreboard)

    uvm_analysis_imp #(axi4lite_seq_item, axi4lite_scoreboard) analysis_export;

    // Shadow register model
    logic [31:0] shadow_regs [0:3];

    int unsigned pass_cnt = 0;
    int unsigned fail_cnt = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        analysis_export = new("analysis_export", this);
        foreach (shadow_regs[i]) shadow_regs[i] = 32'h0;
    endfunction

    function void write(axi4lite_seq_item item);
        int idx;
        idx = item.addr[3:2];  // address to register index

        if (item.txn_type == axi4lite_seq_item::WRITE) begin
            // Update shadow register
            shadow_regs[idx] = item.data;
            if (item.resp == 2'b00) begin
                `uvm_info("SB", $sformatf("WRITE PASS: reg[%0d]=0x%0h BRESP=OKAY", idx, item.data), UVM_LOW)
                pass_cnt++;
            end else begin
                `uvm_error("SB", $sformatf("WRITE FAIL: BRESP=0x%0b (expected OKAY)", item.resp))
                fail_cnt++;
            end
        end else begin
            // Check read data against shadow
            if (item.rdata === shadow_regs[idx] && item.resp == 2'b00) begin
                `uvm_info("SB", $sformatf("READ  PASS: reg[%0d] exp=0x%0h got=0x%0h", idx, shadow_regs[idx], item.rdata), UVM_LOW)
                pass_cnt++;
            end else begin
                `uvm_error("SB", $sformatf("READ  FAIL: reg[%0d] exp=0x%0h got=0x%0h RRESP=0x%0b",
                    idx, shadow_regs[idx], item.rdata, item.resp))
                fail_cnt++;
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("\n========================================\n  SCOREBOARD SUMMARY\n  PASS: %0d  FAIL: %0d\n========================================",
            pass_cnt, fail_cnt), UVM_NONE)
        if (fail_cnt > 0)
            `uvm_error("SB", "TEST FAILED - Check errors above")
        else
            `uvm_info("SB", "TEST PASSED", UVM_NONE)
    endfunction

endclass
