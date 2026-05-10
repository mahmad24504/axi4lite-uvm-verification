// ============================================================
// Base Test
// ============================================================
class axi4lite_base_test extends uvm_test;
    `uvm_component_utils(axi4lite_base_test)

    axi4lite_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = axi4lite_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        #10; // small delay after reset
        phase.drop_objection(this);
    endtask
endclass

// ============================================================
// Directed Write-Read Test (runs ALL sequences for 100% coverage)
// ============================================================
class axi4lite_dir_test extends axi4lite_base_test;
    `uvm_component_utils(axi4lite_dir_test)

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    task run_phase(uvm_phase phase);
        axi4lite_write_seq  wr_seq;
        axi4lite_read_seq   rd_seq;
        axi4lite_rand_seq   rnd_seq;
        axi4lite_wr_rd_seq  cc_seq;
        phase.raise_objection(this);
        `uvm_info("TEST", "=== Phase 1: Directed Write ===", UVM_NONE)
        wr_seq = axi4lite_write_seq::type_id::create("wr_seq");
        wr_seq.start(env.agent.seqr);
        `uvm_info("TEST", "=== Phase 2: Directed Read ===", UVM_NONE)
        rd_seq = axi4lite_read_seq::type_id::create("rd_seq");
        rd_seq.start(env.agent.seqr);
        `uvm_info("TEST", "=== Phase 3: Random (20 txns) ===", UVM_NONE)
        rnd_seq = axi4lite_rand_seq::type_id::create("rnd_seq");
        rnd_seq.num_txns = 20;
        rnd_seq.start(env.agent.seqr);
        `uvm_info("TEST", "=== Phase 4: Corner Cases ===", UVM_NONE)
        cc_seq = axi4lite_wr_rd_seq::type_id::create("cc_seq");
        cc_seq.start(env.agent.seqr);
        #50;
        phase.drop_objection(this);
    endtask
endclass

// ============================================================
// Random Test
// ============================================================
class axi4lite_rand_test extends axi4lite_base_test;
    `uvm_component_utils(axi4lite_rand_test)

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    task run_phase(uvm_phase phase);
        axi4lite_rand_seq   rnd_seq;
        phase.raise_objection(this);
        `uvm_info("TEST", "Starting Constrained Random Test", UVM_NONE)
        rnd_seq = axi4lite_rand_seq::type_id::create("rnd_seq");
        rnd_seq.num_txns = 20;
        rnd_seq.start(env.agent.seqr);
        #50;
        phase.drop_objection(this);
    endtask
endclass

// ============================================================
// Corner Case Test
// ============================================================
class axi4lite_corner_test extends axi4lite_base_test;
    `uvm_component_utils(axi4lite_corner_test)

    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    task run_phase(uvm_phase phase);
        axi4lite_wr_rd_seq  cc_seq;
        phase.raise_objection(this);
        `uvm_info("TEST", "Starting Corner Case Test", UVM_NONE)
        cc_seq = axi4lite_wr_rd_seq::type_id::create("cc_seq");
        cc_seq.start(env.agent.seqr);
        #50;
        phase.drop_objection(this);
    endtask
endclass
