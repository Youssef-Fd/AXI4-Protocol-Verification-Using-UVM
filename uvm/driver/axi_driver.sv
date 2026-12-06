`ifndef AXI_DRIVER_SV
  `define AXI_DRIVER_SV

    `include "C:/Users/Lenovo/Documents/QuestaSim_AXI4_UVM/axi_if.sv"
    `include "C:/Users/Lenovo/Documents/QuestaSim_AXI4_UVM/axi_seq_item.sv"


    `define DRIV_IF vif.driver_cb

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class axi_driver extends uvm_driver #(axi_seq_item);
    
        `uvm_component_utils(axi_driver)
        virtual axi_if vif;

        axi_seq_item req;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if(!uvm_config_db#(virtual axi_if)::get(this, "", "vif", vif)) begin
                `uvm_fatal("NO_VIF", {"Virtual interface must be set for:", get_full_name(), ".vif"});
            end
        endfunction

        virtual task run_phase(uvm_phase phase);

            wait (vif.reset === 1'b0);
            forever begin
                req = axi_seq_item::type_id::create("req");
                seq_item_port.get_next_item(req);
                //`uvm_info("SEQ", $sformatf("sending burst: addr=0x%0h len=%0d", req.ADDR, req.WRITE_BURST_LEN), UVM_LOW)
                drive(req);
                seq_item_port.item_done();
            end

        endtask

        virtual task drive(axi_seq_item req);

            @(`DRIV_IF);

            `DRIV_IF.WRITE_ADDR       <= req.WRITE_ADDR;
            `DRIV_IF.WRITE_BURST_LEN  <= req.WRITE_BURST_LEN;
            `DRIV_IF.write_en         <= req.write_en;
            if(req.write_en) begin
                repeat(2) @(`DRIV_IF);
                `DRIV_IF.write_en <= 0;
                while (!`DRIV_IF.done_writing) @(`DRIV_IF);
            end

            `DRIV_IF.READ_ADDR       <= req.READ_ADDR;
            `DRIV_IF.READ_BURST_LEN  <= req.READ_BURST_LEN;
            `DRIV_IF.read_en         <= req.read_en;
            if(req.read_en) begin
                repeat(2) @(`DRIV_IF);
                `DRIV_IF.read_en <= 0;
                while (!`DRIV_IF.done_reading) @(`DRIV_IF);
            end

        endtask

    endclass

`endif
