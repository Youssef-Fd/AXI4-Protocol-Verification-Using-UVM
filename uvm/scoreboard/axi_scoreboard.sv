`ifndef AXI_SCOREBOARD_SV
  `define AXI_SCOREBOARD_SV

    `include "C:/Users/Lenovo/Documents/QuestaSim_AXI4_UVM/axi_seq_item.sv"

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class axi_scoreboard extends uvm_scoreboard;

        `uvm_component_utils(axi_scoreboard)
        uvm_tlm_analysis_fifo #(axi_seq_item) item_collected_export;

        axi_seq_item trans;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            item_collected_export = new("item_collected_export", this);
        endfunction

        bit [31:0] mem_model [bit [31:0]];

        task run_phase(uvm_phase phase);
            bit [31:0] idx;
            forever begin
                item_collected_export.get(trans);
                if(trans.is_write) begin
                    for(int j=0; j<trans.wq.size(); j++) begin
                        mem_model[(trans.AWADDR >> 2)+j] = trans.wq[j];
                    end
                end
                else begin
                    for(int i=0; i<trans.rq.size(); i++) begin
                        idx = (trans.ARADDR >> 2)+i;
                        if(!mem_model.exists(idx)) begin
                            `uvm_info("SB_SKIP", $sformatf("word %0d never written", idx), UVM_LOW)
                        end
                        else if(mem_model[idx] === trans.rq[i]) begin
                            `uvm_info("**** SCOREBOARD PASS ****", "", UVM_NONE);
                        end
                        else begin
                           `uvm_error("DATA CHECK", $sformatf("word %0d: wrote %h, read %h", idx, mem_model[idx], trans.rq[i]))
                        end
                    end
                end
            end
        endtask

    endclass

`endif
