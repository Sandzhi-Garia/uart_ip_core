`timescale 1ns/1ns
 module uart_tx_tb;
    parameter int DATA_WIDTH = 8;
    logic clk, reset;
    logic tx_start, baud_tick, tx_busy, tx_done, tx;
    logic [DATA_WIDTH-1:0] tx_data;

uart_tx #(
    .DATA_WIDTH(DATA_WIDTH)
) dut(
    .clk(clk),
    .reset(reset),
    .tx_start(tx_start),
    .baud_tick(baud_tick),
    .tx(tx),
    .tx_busy(tx_busy),
    .tx_done(tx_done),
    .tx_data(tx_data)
);

always #10 clk = ~clk;

initial begin
    baud_tick = 0;
    forever begin
        repeat(3) @(negedge clk);
        baud_tick = 1;
        @(negedge clk);
        baud_tick = 0;
    end
end

initial begin
    #100_000;
    $error("Timeout: transmission did not finish");
    $finish;
end

initial begin
    $dumpfile("uart_tx_tb.vcd");
    $dumpvars(0, uart_tx_tb);
    clk = 0;
    reset = 1;

    @(negedge clk);
    tx_start = 0;
    tx_data = 0;

    @(negedge clk);
    reset = 0;
    repeat(2) @(negedge clk);

    tx_data = 8'hA5;
    tx_start = 1;

    @(negedge clk);
    tx_start = 0;

    @(negedge tx_busy);
    repeat(10) @(negedge clk);
    $display("Test finished");
    $finish;
end

endmodule