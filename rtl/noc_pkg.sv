// Shared parameters and types.
`timescale 1ns/1ps

package noc_pkg;

    parameter int WIDTH   = 3;
    parameter int LENGTH = 3;
    parameter int NODES = WIDTH * LENGTH;
    parameter int SCHEDULE_SLOTS = 10;
    parameter int PORTS = 5;
    parameter int DATA_W = 32;
    parameter int FIFO_WIDTH = 36;
    parameter int TX_DEPTH = 8;
    parameter int RX_DEPTH = 8;

    typedef logic [$clog2(SCHEDULE_SLOTS)-1:0] slot_t;

    typedef enum logic [2:0] {
        PORT_L, PORT_N, PORT_E, PORT_S, PORT_W,
        PORT_NONE
    } port_e;

    typedef struct packed {
        logic              valid;
        logic [DATA_W-1:0] data;
    } packet_t;

    typedef struct packed {
        slot_t             slot;
        logic [DATA_W-1:0] data;
    } fifo_entry_t;

endpackage
