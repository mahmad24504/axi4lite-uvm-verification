// AXI4-Lite Functional Coverage Collector
class axi4lite_coverage extends uvm_subscriber #(axi4lite_seq_item);
    `uvm_component_utils(axi4lite_coverage)

    axi4lite_seq_item item;

    covergroup axi4lite_cg;
        // Transaction type coverage
        cp_txn_type: coverpoint item.txn_type {
            bins write_txn = {axi4lite_seq_item::WRITE};
            bins read_txn  = {axi4lite_seq_item::READ};
        }
        // Address coverage - all 4 registers
        cp_addr: coverpoint item.addr {
            bins reg0 = {32'h00};
            bins reg1 = {32'h04};
            bins reg2 = {32'h08};
            bins reg3 = {32'h0C};
        }
        // Response coverage
        cp_resp: coverpoint item.resp {
            bins okay   = {2'b00};
            bins slverr = {2'b10};
        }
        // Data corner cases
        cp_data: coverpoint item.data {
            bins zero     = {32'h0};
            bins all_ones = {32'hFFFF_FFFF};
            bins others   = default;
        }
        // Cross: type x address
        cx_type_addr: cross cp_txn_type, cp_addr;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        axi4lite_cg = new();
    endfunction

    function void write(axi4lite_seq_item t);
        item = t;
        axi4lite_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf("Functional Coverage: %.2f%%", axi4lite_cg.get_coverage()), UVM_NONE)
    endfunction

endclass
