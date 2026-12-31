`timescale 1ns/1ps

module uart_top_tb;
    parameter int DATA_WIDTH = 8;
    parameter int DATA_DEPTH = 16;
    logic reset, clk, rx, tx;

uart_top #(
    .DATA_WIDTH(DATA_WIDTH),
    .DATA_DEPTH(DATA_DEPTH)
) dut(
    .clk(clk), 
    .reset(reset), 
    .tx(tx), 
    .rx(rx)
);

always #18.519 clk = ~clk;

logic [DATA_WIDTH-1:0] expected, received;
int count = 0;
logic [DATA_WIDTH-1:0] model[$];

initial begin
    #2_000_000;
    $error("Timeout");
    $finish;
end

task send_byte(input logic [DATA_WIDTH-1:0] value);
    rx = 0;
    repeat (234) @(negedge clk);
    for(int i = 0; i< DATA_WIDTH; i++) begin
        rx = value[i];
        repeat (234) @(negedge clk);
    end
    rx = 1;
    repeat (234) @(negedge clk);
endtask 

always begin
    @(negedge tx);
    repeat(351) @(negedge clk);
    for(int i = 0; i<DATA_WIDTH; i++) begin
        received[i] = tx;
        repeat(234) @(negedge clk);
    end
    if(tx !== 1) $error("bad stop bit");
    expected = model.pop_front();
    if(received !== expected)
        $error("expected %h, got %h", expected, received);
    count++;
end

initial begin 
    $dumpfile("uart_top_tb.vcd");
    $dumpvars(0, uart_top_tb);
    clk = 0;
    reset = 1;
    rx = 1;

    @(negedge clk);
    
    @(negedge clk);
    reset = 0;

    model.push_back(8'hA5);  send_byte(8'hA5);
    model.push_back(8'h00);  send_byte(8'h00);
    model.push_back(8'hFF);  send_byte(8'hFF);
    model.push_back(8'h01);  send_byte(8'h01);

    repeat (5000) @(negedge clk);
    if (count != 4) $error("expected 4 bytes, got %0d", count);
    $display("Test finished");
    $finish;
end 

endmodule