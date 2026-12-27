// Top level
`timescale 1ns/1ps

// 0 1 2
// 3 4 5
// 6 7 8

module noc
    import noc_pkg::*;
    (
        input logic clk,
        input logic rst,

        input logic tx_valid [NODES],
        output logic tx_ready [NODES],
        input fifo_entry_t tx [NODES],

        output logic rx_valid [NODES],
        input logic rx_ready [NODES],
        output fifo_entry_t rx [NODES]
    );

    packet_t router_in [NODES][PORTS];
    packet_t router_out [NODES][PORTS];

    slot_t slot;
    tdm_counter tdm_counter (
        .clk_i  (clk),
        .rst_n_i(~rst),
        .slot_o (slot)
    );

    for (genvar x = 0; x < WIDTH; x++) begin : width
        for (genvar y = 0; y < LENGTH; y++) begin : length
            localparam int node_num = x * WIDTH + y;

            localparam int north_router = ((x + WIDTH - 1) % WIDTH) * WIDTH + y;
            localparam int south_router = ((x + 1) % WIDTH) * WIDTH + y;
            localparam int east_router = x * WIDTH + (y + 1) % WIDTH;
            localparam int west_router = x * WIDTH + (y + WIDTH - 1) % WIDTH;

            assign router_in[node_num][PORT_N] = router_out[north_router][PORT_S];
            assign router_in[node_num][PORT_S] = router_out[south_router][PORT_N];
            assign router_in[node_num][PORT_W] = router_out[west_router][PORT_E];
            assign router_in[node_num][PORT_E] = router_out[east_router][PORT_W];

            router router (
                .clk(clk),
                .rst(rst),
                .in (router_in[node_num]),
                .out(router_out[node_num])
            );

            network_interface network_interface (
                .clk        (clk),
                .rst        (rst),
                .tx_valid   (tx_valid[node_num]),
                .tx_ready   (tx_ready[node_num]),
                .tx         (tx[node_num]),
                .rx_valid   (rx_valid[node_num]),
                .rx_ready   (rx_ready[node_num]),
                .rx         (rx[node_num]),
                .to_router  (router_in[node_num][PORT_L]),
                .from_router(router_out[node_num][PORT_L])
            );

        end
    end

endmodule
