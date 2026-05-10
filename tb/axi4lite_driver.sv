// AXI4-Lite UVM Driver
class axi4lite_driver extends uvm_driver #(axi4lite_seq_item);
    `uvm_component_utils(axi4lite_driver)

    virtual axi4lite_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(virtual axi4lite_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "No virtual interface found in config_db")
    endfunction

    task run_phase(uvm_phase phase);
        axi4lite_seq_item req;
        // Initialize outputs
        vif.AWVALID <= 0; vif.WVALID <= 0; vif.BREADY <= 0;
        vif.ARVALID <= 0; vif.RREADY <= 0;
        vif.AWADDR  <= 0; vif.WDATA  <= 0; vif.WSTRB  <= 0; vif.ARADDR <= 0;
        @(posedge vif.ARESETn); // wait for reset de-assert
        @(posedge vif.ACLK);

        forever begin
            seq_item_port.get_next_item(req);
            if (req.txn_type == axi4lite_seq_item::WRITE)
                do_write(req);
            else
                do_read(req);
            seq_item_port.item_done();
        end
    endtask

    task do_write(axi4lite_seq_item req);
        // Drive Write Address and Write Data simultaneously
        @(posedge vif.ACLK);
        vif.AWADDR  <= req.addr;
        vif.AWVALID <= 1'b1;
        vif.WDATA   <= req.data;
        vif.WSTRB   <= req.strb;
        vif.WVALID  <= 1'b1;
        // Wait for both handshakes
        fork
            begin
                @(posedge vif.ACLK iff vif.AWREADY);
                vif.AWVALID <= 1'b0;
            end
            begin
                @(posedge vif.ACLK iff vif.WREADY);
                vif.WVALID  <= 1'b0;
                vif.WDATA   <= '0;
            end
        join
        // Wait for write response
        vif.BREADY <= 1'b1;
        @(posedge vif.ACLK iff vif.BVALID);
        req.resp = vif.BRESP;
        @(posedge vif.ACLK);
        vif.BREADY <= 1'b0;
    endtask

    task do_read(axi4lite_seq_item req);
        @(posedge vif.ACLK);
        vif.ARADDR  <= req.addr;
        vif.ARVALID <= 1'b1;
        @(posedge vif.ACLK iff vif.ARREADY);
        vif.ARVALID <= 1'b0;
        // Wait for read data
        vif.RREADY  <= 1'b1;
        @(posedge vif.ACLK iff vif.RVALID);
        req.rdata = vif.RDATA;
        req.resp  = vif.RRESP;
        @(posedge vif.ACLK);
        vif.RREADY <= 1'b0;
    endtask

endclass
