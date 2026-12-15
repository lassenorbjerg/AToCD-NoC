
// FIFO module
// When setting rd_en_i high - the fifo will output valid rdata_o in next clock cycle.
// When setting wr_en_i high - the fifo will write data from wdata_i in next cycle.
// If fifo is full - wr_en_i will be ignored and full_o will be high.
// If fifo is empty - rd_en_i will be ignored and empty_o will be high.
// wr_en_i and rd_en_i high at the same time IS allowed.
// Subsequent enable pulses are allowed.
module fifo #(
    parameter int WIDTH = 32,
    parameter int DEPTH = 512
) (
    input logic clk,
    input logic rst_n_i,

    // Skrivesiden
    input  logic [WIDTH-1:0] wdata_i,
    input  logic             wr_en_i,
    output logic             full_o,
    output logic             almost_full,
    output logic             wr_err,
    output logic             wr_count,

    // Læsesiden
    input  logic             rd_en_i,
    output logic [WIDTH-1:0] rdata_o,
    output logic             empty_o,
    output logic             rd_err,
    output logic             rd_count,
    output logic             almost_empty
);


//  <-----Cut code below this line---->

   // FIFO_SYNC_MACRO: Synchronous First-In, First-Out (FIFO) RAM Buffer
   //                  Artix-7
   // Xilinx HDL Language Template, version 2025.2

   /////////////////////////////////////////////////////////////////
   // DATA_WIDTH | FIFO_SIZE | FIFO Depth | RDCOUNT/WRCOUNT Width //
   // ===========|===========|============|=======================//
   //   37-72    |  "36Kb"   |     512    |         9-bit         //
   //   19-36    |  "36Kb"   |    1024    |        10-bit         //
   //   19-36    |  "18Kb"   |     512    |         9-bit         //
   //   10-18    |  "36Kb"   |    2048    |        11-bit         //
   //   10-18    |  "18Kb"   |    1024    |        10-bit         //
   //    5-9     |  "36Kb"   |    4096    |        12-bit         //
   //    5-9     |  "18Kb"   |    2048    |        11-bit         //
   //    1-4     |  "36Kb"   |    8192    |        13-bit         //
   //    1-4     |  "18Kb"   |    4096    |        12-bit         //
   /////////////////////////////////////////////////////////////////

   FIFO_SYNC_MACRO  #(
      .DEVICE("7SERIES"), // Target Device: "7SERIES" 
      .ALMOST_EMPTY_OFFSET(9'h080), // Sets the almost empty threshold
      .ALMOST_FULL_OFFSET(9'h080),  // Sets almost full threshold
      .DATA_WIDTH(WIDTH), // Valid values are 1-72 (37-72 only valid when FIFO_SIZE="36Kb")
      .DO_REG(0),     // Optional output register (0 or 1)
      .FIFO_SIZE ("18Kb")  // Target BRAM: "18Kb" or "36Kb" 
   ) FIFO_SYNC_MACRO_inst (
      .ALMOSTEMPTY(almost_empty), // 1-bit output almost empty
      .ALMOSTFULL(almost_full),   // 1-bit output almost full
      .DO(rdata_o),                   // Output data, width defined by DATA_WIDTH parameter
      .EMPTY(empty_o),             // 1-bit output empty
      .FULL(full_o),               // 1-bit output full
      .RDCOUNT(rd_count),         // Output read count, width determined by FIFO depth
      .RDERR(rd_err),             // 1-bit output read error
      .WRCOUNT(wr_count),         // Output write count, width determined by FIFO depth
      .WRERR(wr_err),             // 1-bit output write error
      .CLK(clk),                 // 1-bit input clock
      .DI(wdata_i),                   // Input data, width defined by DATA_WIDTH parameter
      .RDEN(rd_en_i),               // 1-bit input read enable
      .RST(rst_n_i),                 // 1-bit input reset
      .WREN(wr_en_i)                // 1-bit input write enable
    );

   // End of FIFO_SYNC_MACRO_inst instantiation
				
				

endmodule : fifo


