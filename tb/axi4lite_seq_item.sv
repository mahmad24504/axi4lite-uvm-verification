// AXI4-Lite UVM Sequence Item
class axi4lite_seq_item extends uvm_sequence_item;
    `uvm_object_utils(axi4lite_seq_item)

    // Transaction type
    typedef enum logic {WRITE=1'b0, READ=1'b1} txn_type_e;

    rand txn_type_e           txn_type;
    rand logic [31:0]         addr;
    rand logic [31:0]         data;
    rand logic [3:0]          strb;

    // Constrain address to valid register offsets: 0x00, 0x04, 0x08, 0x0C
    constraint c_addr { addr inside {32'h00, 32'h04, 32'h08, 32'h0C}; }
    constraint c_strb { strb == 4'hF; }

    // Response (not randomized – filled by monitor)
    logic [1:0]  resp;
    logic [31:0] rdata;

    function new(string name = "axi4lite_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("%s ADDR=0x%0h DATA=0x%0h STRB=0x%0h RESP=%0b",
            txn_type.name(), addr, data, strb, resp);
    endfunction

    function void do_copy(uvm_object rhs);
        axi4lite_seq_item rhs_;
        super.do_copy(rhs);
        $cast(rhs_, rhs);
        txn_type = rhs_.txn_type;
        addr     = rhs_.addr;
        data     = rhs_.data;
        strb     = rhs_.strb;
        resp     = rhs_.resp;
        rdata    = rhs_.rdata;
    endfunction

    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        axi4lite_seq_item rhs_;
        $cast(rhs_, rhs);
        return (super.do_compare(rhs, comparer) &&
                txn_type == rhs_.txn_type &&
                addr     == rhs_.addr     &&
                data     == rhs_.data);
    endfunction

endclass
