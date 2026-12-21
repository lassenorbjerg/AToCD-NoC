`timescale 1ns/1ps

module tb_router;
    import noc_pkg::*;

    logic  clk = 0, rst = 1;
    packet_t in [PORTS], out [PORTS];

    always #5 clk = ~clk;

    router dut (.clk, .rst, .in, .out);

    task next_slot;
        @(posedge clk);
        #1;
    endtask

    initial begin
        $dumpfile("build/router.fst");
        $dumpvars;
        in[PORT_L] = '{valid: 1, data: 10};
        in[PORT_N] = '{valid: 1, data: 20};
        in[PORT_E] = '{valid: 1, data: 30};
        in[PORT_S] = '{valid: 1, data: 40};
        in[PORT_W] = '{valid: 1, data: 50};

        // Reset: nothing comes out.
        next_slot();
        assert (!out[PORT_E].valid) else $fatal(1, "FAIL in reset");
        rst = 0;

        next_slot();  // slot 0
        assert (out[PORT_E] == in[PORT_L]) else $fatal(1, "FAIL in slot 0, output E");
        assert (!out[PORT_N].valid)        else $fatal(1, "FAIL in slot 0, N is not idle");

        next_slot();  // slot 1
        assert (out[PORT_S] == in[PORT_W]) else $fatal(1, "FAIL in slot 1, output S");
        assert (out[PORT_W] == in[PORT_L]) else $fatal(1, "FAIL in slot 1, output W");

        next_slot();  // slot 2
        assert (out[PORT_L] == in[PORT_N]) else $fatal(1, "FAIL in slot 2, output L");
        assert (out[PORT_N] == in[PORT_E]) else $fatal(1, "FAIL in slot 2, output N");

        next_slot();  // slot 3
        assert (out[PORT_L] == in[PORT_S]) else $fatal(1, "FAIL in slot 3, output L");

        // One full round after slot 0, the schedule starts over.
        repeat (SCHEDULE_SLOTS - 3) next_slot();
        assert (out[PORT_E] == in[PORT_L]) else $fatal(1, "FAIL in slot 0, second round");

        $display("PASS router");
        $finish;
    end
endmodule

