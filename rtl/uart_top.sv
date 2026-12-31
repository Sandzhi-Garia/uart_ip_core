module uart_top #(
    parameter int DATA_WIDTH = 8,
    parameter int DATA_DEPTH = 16,
    parameter int BAUD_RATE = 115_200,
    parameter int CLOCK_FREQ = 27_000_000,
    parameter int OVERSAMPLING = 13
)(
    input logic clk, reset, rx,
    output logic tx
);

    logic baud_tick, tx_tick, tx_busy, wr_en;
    logic fifo_empty, fifo_full, fifo_rd_en;
    logic [DATA_WIDTH-1:0] fifo_data_out, data_in;
    logic tx_start, tx_done;
    logic [$clog2(OVERSAMPLING)-1:0] tx_div;

    baud_rate_gen #(
        .BAUD_RATE(BAUD_RATE),
        .CLOCK_FREQ(CLOCK_FREQ),
        .OVERSAMPLING(OVERSAMPLING)
    ) u_baud_gen (
        .clk(clk),
        .reset(reset),
        .tick(baud_tick)
    );


    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            tx_div <= 0;
            tx_tick <= 0;
        end else if (!tx_busy) begin
            tx_div <=0;
            tx_tick <= 0;
        end else begin
            tx_tick <= 0;
            if (baud_tick) begin
                if (tx_div == OVERSAMPLING-1) begin
                    tx_div <= 0;
                    tx_tick <= 1;
                end else
                    tx_div <= tx_div + 1;
            end 
        end
    end 

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DATA_DEPTH(DATA_DEPTH)
    ) u_fifo (
        .clk(clk),
        .reset(reset),
        .wr_en(wr_en),
        .rd_en(fifo_rd_en),
        .data_in(data_in),
        .data_out(fifo_data_out),
        .full(fifo_full),
        .empty(fifo_empty)
    );

    uart_rx #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_uart_rx (
        .clk(clk), 
        .reset(reset), 
        .baud_tick(baud_tick),
        .rx(rx),
        .rx_busy(), 
        .rx_valid(wr_en),
        .rx_error(), 
        .rx_data(data_in)
    );

    uart_tx #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_uart_tx (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(fifo_data_out),
        .baud_tick(tx_tick),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    assign fifo_rd_en = tx_start;
    assign tx_start = !fifo_empty && !tx_busy;
    
endmodule