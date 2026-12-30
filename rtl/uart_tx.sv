module uart_tx #(parameter int DATA_WIDTH = 8)
(
    input logic clk, reset,
    input logic tx_start,
    input logic [DATA_WIDTH-1:0] tx_data,
    input logic baud_tick,
    output logic tx, tx_busy, tx_done
);

typedef enum logic [1:0]{
    IDLE = 2'b00,
    START_BIT = 2'b01,
    DATA_BITS = 2'b10,
    STOP_BIT = 2'b11
} state_t;

state_t state, next_state;

logic [DATA_WIDTH-1:0] shift_reg; //shifts bits to the right
logic [$clog2(DATA_WIDTH):0] bit_count;

always_ff @(posedge clk or posedge reset) begin
    if(reset) 
        state <= IDLE;
    else if(baud_tick || state == IDLE) begin
        state <= next_state;
    end
end

always_comb begin
    next_state = state;
    case(state)
        IDLE: if(tx_start) next_state = START_BIT;
        START_BIT: next_state = DATA_BITS;
        DATA_BITS: if(bit_count == DATA_WIDTH-1) next_state = STOP_BIT;
        STOP_BIT: next_state = IDLE;
        default: next_state = IDLE;
    endcase
end

always_ff @(posedge clk or posedge reset) begin
    if (reset)
        bit_count <= 0;
    else if (state == IDLE)
        bit_count <= 0;
    else if (baud_tick && state == DATA_BITS)
        bit_count <= bit_count + 1;
end

always_ff @(posedge clk or posedge reset)
    if (reset) tx_done <= 0;
    else       tx_done <= (state == STOP_BIT) && baud_tick;

always_ff @(posedge clk or posedge reset) begin
    if(reset) 
        shift_reg <= 0;
    else if(state == IDLE && tx_start)
        shift_reg <= tx_data;
    else if(state == DATA_BITS && baud_tick)
        shift_reg <= shift_reg >> 1;
end

always_comb begin
    case(state)
        IDLE: tx = 1'b1;
        START_BIT: tx = 1'b0;
        DATA_BITS: tx = shift_reg[0];
        STOP_BIT: tx = 1'b1;
        default: tx = 1'b1;
    endcase
end

assign tx_busy = (state != IDLE);

endmodule 