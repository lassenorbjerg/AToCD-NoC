`timescale 1ns/1ps

module tb_fifo;

    logic clk;

    logic rst_n_i;
    localparam int WIDTH = 32;
    localparam int DEPTH = 8;

    // Skrivesiden
    logic [WIDTH-1:0] wdata_i;
    logic             wr_en_i;
    logic             full_o;

    // Læsesiden
    logic             rd_en_i;
    logic [WIDTH-1:0] rdata_o;
    logic             empty_o;

    fifo #(
        .DATA_WIDTH(WIDTH),
        .FIFO_DEPTH(DEPTH)
    ) dut (
        .clk_i(clk),
        .rst_n_i(rst_n_i),

        .wr_data_i(wdata_i),
        .write_i(wr_en_i),

        .read_i(rd_en_i),
        .rd_data_o(rdata_o),

        .full_o(full_o),
        .empty_o(empty_o)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/fifo.fst");
        $dumpvars(0, tb_fifo);

        wdata_i = '0;
        wr_en_i = 0;
        rd_en_i = 0;
        rst_n_i = 0;
        repeat (10) @(posedge clk);
        rst_n_i = 1;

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

        repeat (5) @(posedge clk);
        $finish;
    end

endmodule : tb_fifo

