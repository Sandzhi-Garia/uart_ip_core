module fifo #(parameter int DATA_WIDTH = 8, 
            parameter int DATA_DEPTH = 16
)(
    input logic clk, reset,
    input logic wr_en, rd_en,
    input logic [DATA_WIDTH-1:0] data_in,
    output logic [DATA_WIDTH-1:0] data_out,
    output logic full, empty
);
    localparam int ADDR_WIDTH = $clog2(DATA_DEPTH);

    logic [DATA_WIDTH-1:0] memory [0:DATA_DEPTH-1];
    logic [ADDR_WIDTH:0] wr_ptr, rd_ptr;
    assign full = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) && (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);
    assign empty = (wr_ptr == rd_ptr);

    assign data_out = memory[rd_ptr[ADDR_WIDTH-1:0]];

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            wr_ptr <= 0;
            rd_ptr <=0;
        end else begin
            if (wr_en && !full) begin
                memory[wr_ptr[ADDR_WIDTH-1:0]] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
            end
            if (rd_en && !empty) begin
                rd_ptr <= rd_ptr + 1'b1;
            end

        end
    end
endmodule