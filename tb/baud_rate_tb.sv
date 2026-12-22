`timescale 1ns/1ns

module baud_rate_tb;
    parameter int BAUD_RATE = 115_200;
    parameter int CLK_FREQ = 27_000_000;
    parameter int OVERSAMPLING = 13;
    parameter int DIVISOR = CLK_FREQ / (BAUD_RATE * OVERSAMPLING);
    parameter int DIVISOR_WIDTH = $clog2(DIVISOR);


    logic clk, reset, tick;
    int cycles, tick_count;

baud_rate_gen #(
    .BAUD_RATE(BAUD_RATE),
    .CLOCK_FREQ(CLK_FREQ),
    .OVERSAMPLING(OVERSAMPLING)
) dut(
    .clk(clk),
    .reset(reset),
    .tick(tick)
);

always #10 clk = ~clk;

initial begin
    $dumpfile("baud_rate_tb.vcd");
    $dumpvars(0, baud_rate_tb);
    clk = 0;
    reset = 1;
    @(negedge clk) reset = 0;
    #1_000_000;
    if (tick_count < 2)
        $error("Tick count too low: expected at least 2, got %0d", tick_count);
    $display("Test finished. Tick count: %0d", tick_count);
    $finish;
end

always @(posedge clk) begin
    if (reset) begin
        cycles <= -1;
        tick_count <= 0;
    end else if (tick) begin
        if (cycles != DIVISOR-1)
            $error("Wrong period: expected %0d, got %0d", DIVISOR, cycles+1);
        cycles <= 0;
        tick_count <= tick_count + 1;
    end else begin
        cycles <= cycles + 1;
end 
end 

endmodule