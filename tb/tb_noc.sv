// Top level

`timescale 1ns/1ps
module tb_noc;
    import noc_pkg::*;

    logic clk = 0, rst = 1;
    logic tx_valid[NODES], tx_ready[NODES], rx_valid[NODES], rx_ready[NODES];
    fifo_entry_t tx[NODES], rx[NODES];

    always #5 clk = ~clk;

    noc noc (
        .clk     (clk),
        .rst     (rst),
        .tx_valid(tx_valid),
        .tx_ready(tx_ready),
        .tx      (tx),
        .rx_valid(rx_valid),
        .rx_ready(rx_ready),
        .rx      (rx)
    );

    task next_slot;
        @(posedge clk);
        #1;
    endtask

    initial begin
        $dumpfile("build/noc.fst");
        $dumpvars;

        // reset
        for (int n = 0; n < NODES; n++) begin
            tx_valid[n] = 0;
            rx_ready[n] = 0;
            tx[n] = '0;
        end
        next_slot();

        // slot 1
        rst = 0;

        // node 0 -> node 4
        tx_valid[0] = 1; tx[0] = '{slot: 0, data: 10};

        // node 4 -> node 0
        tx_valid[4] = 1; tx[4] = '{slot: 1, data: 20};

        // node 8 -> node 2
        tx_valid[8] = 1; tx[8] = '{slot: 7, data: 30};

        // slot 2
        next_slot();
        for (int n = 0; n < NODES; n++) begin
            tx_valid[n] = 0;
            // tx[n] = '0;
        end

        // two rounds should be enough
        repeat (2 * SCHEDULE_SLOTS) next_slot();

        // Assert
        assert(rx_valid[4]) else $fatal(1, "FAIL: Nothing arrived at node 4");
        assert(rx[4].data == 10) else $fatal(1, "FAIL: Wrong data arrived at node 4");
        assert(rx[4].slot == 3) else $fatal(1, "FAIL: Wrong slot for data arrived at node 4");

        assert(rx_valid[0]) else $fatal(1, "FAIL: Nothing arrived at node 0");
        assert(rx[0].data == 20) else $fatal(1, "FAIL: Wrong data arrived at node 0");
        assert(rx[0].slot == 4) else $fatal(1, "FAIL: Wrong slot for data arrived at node 0");

        assert(rx_valid[2]) else $fatal(1, "FAIL: Nothing arrived at node 2");
        assert(rx[2].data == 30) else $fatal(1, "FAIL: Wrong data arrived at node 2");
        assert(rx[2].slot == 9) else $fatal(1, "FAIL: Wrong slot for data arrived at node 2");

        $finish;
    end

endmodule

