`timescale 1ns/1ns

module uart_rx_tb;
    parameter int DATA_WIDTH = 8;
    logic reset, clk;
    logic baud_tick, rx, rx_valid, rx_busy, rx_error;
    logic [DATA_WIDTH -1:0] rx_data, expected;
    int count = 0;


uart_rx #(
    .DATA_WIDTH(DATA_WIDTH)
) dut(
    .clk(clk), 
    .reset(reset),
    .baud_tick(baud_tick), 
    .rx(rx), 
    .rx_valid(rx_valid),
    .rx_busy(rx_busy), 
    .rx_error(rx_error),
    .rx_data(rx_data)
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

task send_byte(input logic [DATA_WIDTH-1:0] value);
    rx = 0;
    repeat(13) @(negedge baud_tick);

    for(int i = 0; i<DATA_WIDTH; i++) begin
        rx = value[i];
        repeat(13) @(negedge baud_tick); 
    end
    rx = 1;
    repeat(13) @(negedge baud_tick);
endtask

always @(posedge clk) begin
    if (rx_valid && rx_data !== expected)
        $error("expected %h, got %h", expected, rx_data);
    if (rx_valid)
        count++;
    if(rx_error)
        $error("unexpected rx_error");
end

initial begin
    #100_000;
    $error("Did not recieve a signal");
    $finish;
end

initial begin
    $dumpfile("uart_rx_tb.vcd");
    $dumpvars(0, uart_rx_tb);
    clk = 0;
    reset = 1;
    rx = 1;

    @(negedge clk);
    
    @(negedge clk);
    reset = 0;

    expected = 8'hA5;
    send_byte(expected);

    expected = 8'h00;
    send_byte(expected);

    expected = 8'hFF;
    send_byte(expected);

    expected = 8'h01;
    send_byte(expected);

    repeat(20) @(negedge clk);
    if(count !=4) 
        $error("expected 4 byte, got %0d", count);
    $display("Test finished");
    $finish;
end

endmodule 