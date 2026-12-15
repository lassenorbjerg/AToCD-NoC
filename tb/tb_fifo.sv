`timescale 1ns/1ps

module tb_fifo;

    logic clk_i;
    logic reset;
    logic [31:0] wdata_i;
    logic wr_en_i;
    logic full_o;
    logic rd_en_i;
    logic [31:0] rdata_o;
    logic empty_o;

    fifo #(
        .WIDTH(32),
        .DEPTH(8)
    ) dut (
        .clk_i(clk_i),
        .rst_n_i(reset),
        .wdata_i(wdata_i),
        .wr_en_i(wr_en_i),
        .full_o(full_o),
        .rd_en_i(rd_en_i),
        .rdata_o(rdata_o),
        .empty_o(empty_o)
    );

    initial begin
        reset = 1;
        #180 reset = 0;
        @(posedge clk_i);
        
        // We write data to the FIFO
        for (int i = 0; i < 5; i++) begin
            @(posedge clk_i);
            wdata_i = i;
            wr_en_i = 1;
        end

        @(posedge clk_i);
        wr_en_i = 0;

        // We read data from the FIFO
        for (int i = 0; i < 5; i++) begin
            @(posedge clk_i);
            rd_en_i = 1;
        end
        @(posedge clk_i);
        rd_en_i = 0;

        for (int i = 0; i < 9; i++) begin
            @(posedge clk_i);
            wdata_i = i;
            wr_en_i = 1;
        end
        @(posedge clk_i);
        wr_en_i = 0;

        for (int i = 0; i < 9; i++) begin
            @(posedge clk_i);   
            rd_en_i = 1;
        end
        @(posedge clk_i);
        rd_en_i = 0;
    end

endmodule : tb_fifo

