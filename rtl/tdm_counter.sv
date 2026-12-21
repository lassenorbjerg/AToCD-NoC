`timescale 1ns / 1ps

import noc_pkg::*;

// tilføjet så der er 4 bit på hver side i if  logikken.
localparam slot_t MAX_SLOT = slot_t'(SCHEDULE_SLOTS - 1);

module tdm_counter(
    input   logic clk_i,
    input   logic rst_n_i,
    output  slot_t  slot_o    // slot_t = logic [3:0] fra noc_pkg
    );
    
    always_ff @(posedge clk_i or negedge rst_n_i) begin : counter_register
        if (!rst_n_i) begin
            slot_o <= '0;
        end else if (slot_o == MAX_SLOT) begin
            slot_o <= '0;
        end else begin
            slot_o <= slot_o + 1'b1;
        end
    end : counter_register
            
endmodule
