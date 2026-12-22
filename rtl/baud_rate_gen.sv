`timescale 1ns/1ns

module baud_rate_gen#(
    parameter int BAUD_RATE = 115_200,
    parameter int CLOCK_FREQ = 27_000_000,
    parameter int OVERSAMPLING = 13,
    parameter int DIVISOR = CLOCK_FREQ / (BAUD_RATE * OVERSAMPLING),
    parameter int DIVISOR_WIDTH = $clog2(DIVISOR)
)(
    input logic clk, reset,
    output logic tick
);
    logic [DIVISOR_WIDTH-1:0] counter;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            counter <= 0;
            tick <= 0;
        end else begin
            tick <= 0;
            if (counter == DIVISOR -1) begin
                counter <=0;
                tick <=1;
            end else begin
                counter <= counter+1;
            end
    end 
    end
endmodule