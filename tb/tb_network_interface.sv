`timescale 1ns/1ps
module tb_network_interface;
    import noc_pkg::*;

    logic clk = 0, rst = 1;
    logic tx_valid = 0, tx_ready, rx_valid, rx_ready = 1;
    fifo_entry_t tx = '0, rx;
    packet_t to_router, from_router = '0;

    always #5 clk = ~clk;

    network_interface network_interface (
        .clk        (clk),
        .rst        (rst),
        .tx_valid   (tx_valid),
        .tx_ready   (tx_ready),
        .tx         (tx),
        .rx_valid   (rx_valid),
        .rx_ready   (rx_ready),
        .rx         (rx),
        .to_router  (to_router),
        .from_router(from_router)
    );

    task next_slot;
        @(posedge clk);
        #1;
    endtask

    initial begin
        $dumpfile("build/network_interface.fst");
        $dumpvars;

        next_slot();
        rst = 0;

        // Send the first word
        assert(tx_ready) else $fatal(1, "FAIL in slot 0, no room for transmisson");
        tx_valid = 1;
        tx = '{slot: 3, data: 10};

        // slot 1
        next_slot();
        tx_valid = 0;
        assert(!to_router.valid) else $fatal(1, "FAIL in slot 1, packet should not be sent yet");

        // slot 2
        next_slot();
        assert(!to_router.valid) else $fatal(1, "FAIL in slot 2, packet should not be sent yet");

        // slot 3
        next_slot();
        assert(to_router.valid) else $fatal(1, "FAIL in slot 3, nothing sent");
        assert(to_router.data == 10) else $fatal(1, "FAIL in slot 3, wrong data");

        // slot 4
        next_slot();
        assert(!to_router.valid) else $fatal(1, "FAIL in slot 4, sent twice");

        // Router responds
        from_router = '{valid: 1, data: 20};

        // slot 5
        next_slot();
        from_router = '0;
        assert(rx_valid) else $fatal(1, "FAIL in slot 5, nothing was received");
        assert(rx.data == 20) else $fatal(1, "FAIL in slot 5, the wrong data");
        assert(rx.slot == 4) else $fatal(1, "FAIL in slot 5, wrong arrival slot");
        rx_ready = 1;

        // slot 6
        next_slot();
        assert (!rx_valid) else $fatal(1, "FAIL in slot 6, the data is still present");

        $finish;
    end

endmodule

