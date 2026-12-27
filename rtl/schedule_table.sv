// Where the schedule comes from:
//   https://www.jopdesign.com/doc/nocshd.pdf#nameddest=subsection.4.3
// |     | 0   | 1   | 2   | 3   | 4   | 5   | 6   | 7   | 8     | 9     |
// | --- | --- | --- | --- | --- | --- | --- | --- | --- | ----- | ----- |
// | L   |     |     | N   | S   | S   | N   | S   | W   | N     | **E** |
// | N   |     |     | E   | W   |     | L   |     |     |       |       |
// | E   | L   |     | L   |     |     |     | L   |     |       |       |
// | S   |     | W   |     |     | E   |     |     | L   |       |       |
// | W   |     | L   |     | L   |     |     |     |     | **L** |       |

`timescale 1ns/1ps

import noc_pkg::*;

module schedule_table
(
    input  slot_t slot,
    output port_e sel [PORTS]
);

    localparam port_e L = PORT_L, N = PORT_N, E = PORT_E, S = PORT_S, W = PORT_W;

    always_comb begin
        // An output is idle unless a route below uses it.
        sel = '{default: PORT_NONE};

        // Diagonal neighbours: two hops

        // es: east, then south
        if (slot == 0) sel[E] = L;
        if (slot == 1) sel[S] = W;
        if (slot == 2) sel[L] = N;

        // wn: west, then north
        if (slot == 1) sel[W] = L;
        if (slot == 2) sel[N] = E;
        if (slot == 3) sel[L] = S;

        // en: east, then north
        if (slot == 2) sel[E] = L;
        if (slot == 3) sel[N] = W;
        if (slot == 4) sel[L] = S;

        // ws: west, then south
        if (slot == 3) sel[W] = L;
        if (slot == 4) sel[S] = E;
        if (slot == 5) sel[L] = N;

        // Direct neighbours: one hop

        // n: north
        if (slot == 5) sel[N] = L;
        if (slot == 6) sel[L] = S;

        // e: east
        if (slot == 6) sel[E] = L;
        if (slot == 7) sel[L] = W;

        // s: south
        if (slot == 7) sel[S] = L;
        if (slot == 8) sel[L] = N;

        // w: west
        if (slot == 8) sel[W] = L;
        if (slot == 9) sel[L] = E;
    end

endmodule
