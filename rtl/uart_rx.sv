module uart_rx #(
    parameter int DATA_WIDTH = 8,
    parameter int FIFO_DEPTH = 16,
    parameter int OVERSAMPLING = 13,
    parameter int BAUD_RATE = 115_200,
    parameter int CLOCK_FREQ = 27_000_000
)(
    input logic clk, reset,
    input logic baud_tick, rx,
    output logic [DATA_WIDTH-1:0] rx_data,
    output logic rx_valid, rx_busy, rx_error

);
    typedef enum logic [1:0]{
    IDLE = 2'b00,
    START_BIT = 2'b01,
    DATA_BITS = 2'b10,
    STOP_BIT = 2'b11
} state_t;

state_t state, next_state;

logic rx_sync1, rx_sync2;
logic [DATA_WIDTH-1:0] rx_shift_reg;
logic [$clog2(OVERSAMPLING)-1:0] tick_count;
logic [$clog2(DATA_WIDTH)-1:0] bit_count;

logic mid_bit; //middle of the current bit, used for sampling the rx line
assign mid_bit = (state == START_BIT) ? (tick_count == OVERSAMPLING/2-1) : (tick_count == OVERSAMPLING-1);

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        rx_sync1 <= 1'b1;
        rx_sync2 <= 1'b1;
    end else begin
        rx_sync1 <= rx;
        rx_sync2 <= rx_sync1;
    end
end

always_ff @(posedge clk or posedge reset) begin
    if (reset) state <= IDLE;
    else if(baud_tick)
        state <= next_state;
end

always_comb begin
    next_state = state;
    case(state)
        IDLE:
            if(!rx_sync2) next_state = START_BIT;
        START_BIT: if (mid_bit) begin 
            if (rx_sync2) next_state = IDLE; 
            else next_state = DATA_BITS;   
        end
        DATA_BITS: if (mid_bit && bit_count == DATA_WIDTH-1) next_state = STOP_BIT;
        STOP_BIT: if (mid_bit) next_state = IDLE; 
        default: next_state = IDLE;
    endcase
end

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        bit_count <= 0;
        tick_count <= 0;
    end else if (baud_tick) begin
        if (state == IDLE) begin
            bit_count <= 0;
            tick_count <= 0;
        end else if (mid_bit) begin
            tick_count <= 0;
            if (state == DATA_BITS)
                bit_count <= bit_count + 1;
        end else
            tick_count <= tick_count + 1;
    end
end 

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        rx_shift_reg <= 0;
    end else if (baud_tick && state == DATA_BITS && mid_bit) begin
        rx_shift_reg <= {rx_sync2, rx_shift_reg[DATA_WIDTH-1:1]};
    end 
end 

always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        rx_valid <= 0;
        rx_data <= 0;
        rx_error <= 0;
    end else begin
        rx_valid <= 0;
        rx_error <= 0;
        if (baud_tick && state == STOP_BIT && mid_bit) begin
            rx_valid <= 1;
            rx_data <= rx_shift_reg;
            if (!rx_sync2) //stop bit should be high, if low then framing error
                rx_error <= 1;
        end
    end
end

assign rx_busy = (state != IDLE);

endmodule