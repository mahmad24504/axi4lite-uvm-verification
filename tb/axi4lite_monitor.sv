// AXI4-Lite UVM Monitor
class axi4lite_monitor extends uvm_monitor;
    `uvm_component_utils(axi4lite_monitor)

    virtual axi4lite_if vif;
    uvm_analysis_port #(axi4lite_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db #(virtual axi4lite_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "No virtual interface found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        @(posedge vif.ARESETn);
        forever begin
            fork
                monitor_write();
                monitor_read();
            join_any
            disable fork;
        end
    endtask

    task monitor_write();
        axi4lite_seq_item item;
        // Wait for write address handshake
        @(posedge vif.ACLK iff (vif.AWVALID && vif.AWREADY));
        item = axi4lite_seq_item::type_id::create("mon_wr");
        item.txn_type = axi4lite_seq_item::WRITE;
        item.addr     = vif.AWADDR;
        // Wait for write data handshake
        @(posedge vif.ACLK iff (vif.WVALID && vif.WREADY));
        item.data = vif.WDATA;
        item.strb = vif.WSTRB;
        // Wait for write response
        @(posedge vif.ACLK iff (vif.BVALID && vif.BREADY));
        item.resp = vif.BRESP;
        `uvm_info("MON", $sformatf("WRITE captured: %s", item.convert2string()), UVM_MEDIUM)
        ap.write(item);
    endtask

    task monitor_read();
        axi4lite_seq_item item;
        // Wait for read address handshake
        @(posedge vif.ACLK iff (vif.ARVALID && vif.ARREADY));
        item = axi4lite_seq_item::type_id::create("mon_rd");
        item.txn_type = axi4lite_seq_item::READ;
        item.addr     = vif.ARADDR;
        // Wait for read data handshake
        @(posedge vif.ACLK iff (vif.RVALID && vif.RREADY));
        item.rdata = vif.RDATA;
        item.resp  = vif.RRESP;
        `uvm_info("MON", $sformatf("READ  captured: %s", item.convert2string()), UVM_MEDIUM)
        ap.write(item);
    endtask

endclass
