`timescale 1ps/1ps

module tb_fifo;

    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic rst_n_i;
    localparam int WIDTH = 32;
    localparam int DEPTH = 8;

    // Skrivesiden
    logic [WIDTH-1:0] wdata_i;
    logic             wr_en_i;
    logic             full_o;
    logic             almost_full;
    logic             wr_err;
    logic [DEPTH-1:0] wr_count;

    // Læsesiden
    logic             rd_en_i;
    logic [WIDTH-1:0] rdata_o;
    logic             empty_o;
    logic             rd_err;
    logic [DEPTH-1:0] rd_count;
    logic             almost_empty;

    fifo #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst_n_i(rst_n_i),
        .wdata_i(wdata_i),
        .wr_en_i(wr_en_i),
        .full_o(full_o),
        .almost_full(almost_full),
        .wr_err(wr_err),
        .wr_count(wr_count),
        .rd_en_i(rd_en_i),
        .rdata_o(rdata_o),
        .empty_o(empty_o),
        .rd_err(rd_err),
        .rd_count(rd_count),
        .almost_empty(almost_empty)
    );

    initial begin
        rst_n_i = 1;
        repeat (10) @(posedge clk);
        rst_n_i = 0;
        
        // We write data to the FIFO
        for (int i = 0; i < 5; i++) begin
            @(posedge clk);
            wdata_i = i;
            wr_en_i = 1;
        end

        @(posedge clk);
        wr_en_i = 0;

        // We read data from the FIFO
        for (int i = 0; i < 5; i++) begin
            @(posedge clk);
            rd_en_i = 1;
        end
        @(posedge clk);
        rd_en_i = 0;

        for (int i = 0; i < 9; i++) begin
            @(posedge clk);
            wdata_i = i;
            wr_en_i = 1;
        end
        @(posedge clk);
        wr_en_i = 0;

        for (int i = 0; i < 9; i++) begin
            @(posedge clk);   
            rd_en_i = 1;
        end
        @(posedge clk);
        rd_en_i = 0;
    end

endmodule : tb_fifo

