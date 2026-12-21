`timescale 1ns/1ps

module tb_schedule_table;
    import noc_pkg::*;

    slot_t slot;
    port_e sel [PORTS];

    schedule_table dut (.slot, .sel);

    initial begin
        $dumpfile("build/schedule_table.fst");
        $dumpvars;
        // Slot 0: the word leaves its own node, going east.
        slot = 0;
        #1;
        assert (sel[PORT_E] == PORT_L) else $fatal(1, "FAIL in slot 0");

        // Slot 1: it came in from the west and turns south.
        slot = 1;
        #1;
        assert (sel[PORT_S] == PORT_W) else $fatal(1, "FAIL in slot 1");

        // Slot 2: it came in from the north and is delivered.
        slot = 2;
        #1;
        assert (sel[PORT_L] == PORT_N) else $fatal(1, "FAIL in slot 2");
        $finish;
    end
endmodule
