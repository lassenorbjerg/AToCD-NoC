`timescale 1ns/1ps

module router
    import noc_pkg::*;
(
    input  logic  clk,
    input  logic  rst,
    input  packet_t in  [PORTS],
    output packet_t out [PORTS]
);

    slot_t slot;
    port_e sel  [PORTS];
    packet_t xbar [PORTS];

    tdm_counter  u_counter  (
        .clk_i(clk),
        .rst_n_i(~rst),
        .slot_o(slot)
    );
    schedule_table u_schedule (.slot, .sel);

    always_comb begin
        for (int o = 0; o < PORTS; o++) begin
            case (sel[o])
                PORT_L:  xbar[o] = in[PORT_L];
                PORT_N:  xbar[o] = in[PORT_N];
                PORT_E:  xbar[o] = in[PORT_E];
                PORT_S:  xbar[o] = in[PORT_S];
                PORT_W:  xbar[o] = in[PORT_W];
                PORT_NONE: xbar[o] = '0;
                default: xbar[o] = '0;
            endcase
        end
    end

    always_ff @(posedge clk) begin
        for (int o = 0; o < PORTS; o++)
            out[o] <= rst ? '0 : xbar[o];
    end

endmodule
