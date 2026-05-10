// ============================================================
// Base Sequence
// ============================================================
class axi4lite_base_seq extends uvm_sequence #(axi4lite_seq_item);
    `uvm_object_utils(axi4lite_base_seq)
    function new(string name="axi4lite_base_seq"); super.new(name); endfunction
endclass

// ============================================================
// Directed Write Sequence: write to all 4 registers
// ============================================================
class axi4lite_write_seq extends axi4lite_base_seq;
    `uvm_object_utils(axi4lite_write_seq)
    function new(string name="axi4lite_write_seq"); super.new(name); endfunction

    task body();
        axi4lite_seq_item item;
        logic [31:0] addrs[4] = '{32'h00, 32'h04, 32'h08, 32'h0C};
        logic [31:0] datas[4] = '{32'hDEAD_BEEF, 32'hCAFE_BABE, 32'h1234_5678, 32'hA5A5_A5A5};

        foreach (addrs[i]) begin
            item = axi4lite_seq_item::type_id::create("wr_item");
            start_item(item);
            item.txn_type = axi4lite_seq_item::WRITE;
            item.addr     = addrs[i];
            item.data     = datas[i];
            item.strb     = 4'hF;
            finish_item(item);
        end
    endtask
endclass

// ============================================================
// Directed Read Sequence: read from all 4 registers
// ============================================================
class axi4lite_read_seq extends axi4lite_base_seq;
    `uvm_object_utils(axi4lite_read_seq)
    function new(string name="axi4lite_read_seq"); super.new(name); endfunction

    task body();
        axi4lite_seq_item item;
        logic [31:0] addrs[4] = '{32'h00, 32'h04, 32'h08, 32'h0C};

        foreach (addrs[i]) begin
            item = axi4lite_seq_item::type_id::create("rd_item");
            start_item(item);
            item.txn_type = axi4lite_seq_item::READ;
            item.addr     = addrs[i];
            finish_item(item);
        end
    endtask
endclass

// ============================================================
// Constrained Random Sequence
// ============================================================
class axi4lite_rand_seq extends axi4lite_base_seq;
    `uvm_object_utils(axi4lite_rand_seq)
    int unsigned num_txns = 20;
    function new(string name="axi4lite_rand_seq"); super.new(name); endfunction

    task body();
        axi4lite_seq_item item;
        repeat (num_txns) begin
            item = axi4lite_seq_item::type_id::create("rand_item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ============================================================
// Write-then-Read back sequence (corner case)
// ============================================================
class axi4lite_wr_rd_seq extends axi4lite_base_seq;
    `uvm_object_utils(axi4lite_wr_rd_seq)
    function new(string name="axi4lite_wr_rd_seq"); super.new(name); endfunction

    task body();
        axi4lite_seq_item item;
        // Write all-zeros (reset check)
        item = axi4lite_seq_item::type_id::create("wr0");
        start_item(item);
        item.txn_type = axi4lite_seq_item::WRITE;
        item.addr = 32'h00; item.data = 32'h0; item.strb = 4'hF;
        finish_item(item);
        // Read back
        item = axi4lite_seq_item::type_id::create("rd0");
        start_item(item);
        item.txn_type = axi4lite_seq_item::READ;
        item.addr = 32'h00;
        finish_item(item);
        // Write all-ones
        item = axi4lite_seq_item::type_id::create("wr1");
        start_item(item);
        item.txn_type = axi4lite_seq_item::WRITE;
        item.addr = 32'h0C; item.data = 32'hFFFF_FFFF; item.strb = 4'hF;
        finish_item(item);
        // Read back
        item = axi4lite_seq_item::type_id::create("rd1");
        start_item(item);
        item.txn_type = axi4lite_seq_item::READ;
        item.addr = 32'h0C;
        finish_item(item);
    endtask
endclass
