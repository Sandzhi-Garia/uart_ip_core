`timescale 1ns/1ns

module uart_top_tb;
    parameter int DATA_WIDTH = 8;
    parameter int FIFO_DEPTH = 16;

uart_top #(
    .DATA_WIDTH(DATA_WIDTH),
    .FIFO_DEPTH(FIFO_DEPTH)
) dut(
    .clk(clk), 
    .reset(reset), 
    .wr_en(wr_en),
    .data_in(data_in), 
    .tx(tx), 
    .tx_busy(tx_busy), 

);

initial begin 
end 

endmodule