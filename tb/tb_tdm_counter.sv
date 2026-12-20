`timescale 1ns/1ps

import noc_pkg::*;

module tb_tdm_counter;

    logic clk;

    logic rst_n_i;
    slot_t slot_o;

    tdm_counter dut (
        .clk_i(clk),
        .rst_n_i(rst_n_i),
        .slot_o(slot_o)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/tdm_counter.fst");
        $dumpvars(0, tb_tdm_counter);

        rst_n_i = 0;
        repeat (10) @(posedge clk);
        rst_n_i = 1;

        // Der laves en test på 3 cycles
        repeat (30) @(posedge clk);

        // Der sættes en reset ind efter hver cycle
        rst_n_i = 0;
        repeat (3) @(posedge clk);
        rst_n_i = 1;

        repeat (15) @(posedge clk);
        $finish;
    end

endmodule : tb_tdm_counter
    
