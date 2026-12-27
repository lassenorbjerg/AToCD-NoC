`timescale 1ns/1ps

module network_interface
    import noc_pkg::*;
(
    input  logic  clk,
    input  logic  rst,

    // FROM Core
    input logic tx_valid,
    output logic tx_ready,
    input fifo_entry_t tx,

    // TO Core
    output logic rx_valid,
    input logic rx_ready,
    output fifo_entry_t rx,

    // FROM/TO Router
    output packet_t to_router,
    input packet_t from_router
);
    logic tx_empty, rx_empty;
    logic tx_full, rx_full;

    slot_t slot;
    tdm_counter tdm_counter (
        .clk_i  (clk),
        .rst_n_i(~rst),
        .slot_o (slot)
    );

    logic can_send;
    fifo_entry_t tx_fifo_entry;

    assign can_send = !tx_empty && (tx_fifo_entry.slot == slot);
    assign to_router.data = tx_fifo_entry.data;
    assign to_router.valid = can_send;

    assign tx_ready = ~tx_full;

    fifo #(
        .DATA_WIDTH(FIFO_WIDTH),
        .FIFO_DEPTH(TX_DEPTH /* default TX_DEPTH */)
     ) tx_fifo (
        .clk_i    (clk),
        .rst_n_i  (~rst),
        .wr_data_i(tx),
        .write_i  (tx_valid),
        .read_i   (can_send),
        .rd_data_o(tx_fifo_entry),
        .full_o   (tx_full),
        .empty_o  (tx_empty)
    );

    fifo_entry_t received;
    assign received.data = from_router.data;
    assign received.slot = slot;

    assign rx_valid = !rx_empty;

    fifo #(
        .DATA_WIDTH(FIFO_WIDTH),
        .FIFO_DEPTH(RX_DEPTH /* default TX_DEPTH */)
     ) rx_fifo (
        .clk_i    (clk),
        .rst_n_i  (~rst),
        .wr_data_i(received),
        .write_i  (from_router.valid && !rx_full),
        .read_i   (rx_ready && rx_valid),
        .rd_data_o(rx),
        .full_o   (rx_full),
        .empty_o  (rx_empty)
    );

endmodule
