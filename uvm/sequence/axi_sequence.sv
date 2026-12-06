`ifndef AXI_SEQUENCE_SV
`define AXI_SEQUENCE_SV

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "C:/Users/Lenovo/Documents/QuestaSim_AXI4_UVM/axi_seq_item.sv"


    class axi_sequence extends uvm_sequence #(axi_seq_item);

        `uvm_object_utils(axi_sequence)

        function new(string name = "axi_sequence");
            super.new(name);
        endfunction

    endclass

    class sequence_rand extends axi_sequence;

        `uvm_object_utils(sequence_rand)

        function new(string name = "sequence_rand");
            super.new(name);
        endfunction

        task body();
            axi_seq_item transaction;
            #400;
            repeat(200) begin
                `uvm_info("SEQUENCE RAND START","", UVM_HIGH)
                transaction = axi_seq_item::type_id::create("transaction");
                start_item(transaction);
                if(!(transaction.randomize() with { reset == 1'b0;
                                            write_en == 1;
                                            read_en  == 1;
                                            WRITE_BURST_LEN inside {[1:16]};
                                            WRITE_BURST_LEN == READ_BURST_LEN; 
                                            WRITE_ADDR == READ_ADDR;
                                            WRITE_ADDR[1:0] == 2'b00;
                                            })) `uvm_fatal("RAND", "Randomization Failed for Sequence_rand");
                finish_item(transaction);
            end
        endtask

    endclass


    //verification of incremental burst with equal length of write and read transaction 
    class sequence_1 extends axi_sequence;

        `uvm_object_utils(sequence_1)

        function new(string name = "sequence_1");
            super.new(name);
        endfunction

        task body();

            axi_seq_item transaction;
            repeat(1) begin
                `uvm_info("SEQUENCE 1 START","", UVM_HIGH)
                transaction = axi_seq_item::type_id::create("transaction");
                start_item(transaction);
                if(!(transaction.randomize() with { reset == 1'b1; write_en == 0; read_en == 0;})) `uvm_fatal("SEQ1", "Randomization Failed for Sequence_1");
                finish_item(transaction);
            end
            #400;
            repeat(50) begin
                transaction = axi_seq_item::type_id::create("transaction");
                start_item(transaction);
                if(!(transaction.randomize() with { reset == 1'b0;
                                             write_en == 1;
                                             read_en  == 1;
                                             WRITE_BURST_LEN == 9;
                                             WRITE_BURST_LEN == READ_BURST_LEN; 
                                             WRITE_ADDR == READ_ADDR;
                                             WRITE_ADDR[1:0] == 2'b00;
                                             WRITE_ADDR < 32'd3000;
                                            })) `uvm_fatal("SEQ1","Randomization Failed for Sequence_1");
                finish_item(transaction);
                `uvm_info("SEQUENCE 1 ENDED","", UVM_HIGH)
            end
        endtask

    endclass



    //verification of incremental burst with different length of write and read transaction 
    class sequence_2 extends axi_sequence;
        
        `uvm_object_utils(sequence_2)

        function new(string name = "sequence_2");
            super.new(name);
        endfunction

        task body();

            axi_seq_item transaction;
            repeat(1) begin
                `uvm_info("SEQUENCE 2 STARTED", "", UVM_HIGH)
                transaction = axi_seq_item::type_id::create("transaction");
                start_item(transaction);
                if(!(transaction.randomize() with {reset == 1; write_en == 0; read_en == 0;})) `uvm_fatal("SEQ2","Randomization Failed for Sequence_2");
                finish_item(transaction);
            end
            #400;
            repeat(25) begin
                transaction = axi_seq_item::type_id::create("transaction");
                start_item(transaction);
                if(!(transaction.randomize() with { reset == 1'b0;
                                             write_en == 1;
                                             read_en  == 1;
                                             WRITE_BURST_LEN == 9;
                                             READ_BURST_LEN == 5;
                                             WRITE_ADDR == READ_ADDR;
                                             WRITE_ADDR[1:0] == 2'b00;
                                             WRITE_ADDR < 32'd3000;
                                            })) `uvm_fatal("SEQ2","Randomization Failed for Sequence_2");
                finish_item(transaction);
                `uvm_info("SEQUENCE 2 ENDED", "", UVM_HIGH)
            end

        endtask

    endclass



    //verification of incremental burst with un_aligned addess 
    class sequence_3 extends axi_sequence;
        
        `uvm_object_utils(sequence_3)

        function new(string name = "sequence_3");
            super.new(name);
        endfunction

        task body();
            axi_seq_item transaction;
            repeat(1) begin
                `uvm_info("SEQUENCE 3 STARTED", "", UVM_HIGH)
                transaction = axi_seq_item::type_id::create("transaction");
                start_item(transaction);
                if(!(transaction.randomize() with {reset == 1; write_en == 0; read_en == 0;})) `uvm_fatal("SEQ3","Randomization Failed for Sequence_3");
                finish_item(transaction);
            end
            #400;
            repeat(1) begin
                transaction = axi_seq_item::type_id::create("transaction");
                start_item(transaction);
                if(!(transaction.randomize() with { reset == 1'b0;
                                             write_en == 1;
                                             read_en  == 1; 
                                             WRITE_ADDR == 122;
                                             READ_ADDR  == 120;
                                             WRITE_BURST_LEN == 9;
                                             WRITE_BURST_LEN == READ_BURST_LEN; 
                                            })) `uvm_fatal("SEQ3","Randomization Failed for Sequence_3");
                finish_item(transaction);
                `uvm_info("SEQUENCE 3 ENDED", "", UVM_HIGH)
            end
        endtask

    endclass

`endif
