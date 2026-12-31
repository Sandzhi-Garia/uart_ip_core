`timescale 1ns/1ns

module fifo_tb;
    parameter int DATA_WIDTH = 8;
    parameter int DATA_DEPTH = 16;

    logic clk, reset;
    logic empty, full;
    logic wr_en, rd_en;
    logic [DATA_WIDTH-1:0] data_in, data_out;

fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .DATA_DEPTH(DATA_DEPTH)
) dut (
    .clk(clk),
    .reset(reset),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_in(data_in),
    .data_out(data_out),
    .empty(empty),
    .full(full)
);

always #10 clk = ~clk;

logic [DATA_WIDTH-1:0] model[$];

always @(posedge clk) begin
    if (reset) begin
        model.delete();
    end else begin
        if (wr_en && !full) begin
            model.push_back(data_in);
        end
        if (rd_en && !empty) begin
            if (data_out !== model[0]) begin
                $error("Data mismatch: expected %0h, got %0h", model[0], data_out);
            end
            model.pop_front();
        end
    end

end

initial begin
    $dumpfile("fifo_tb.vcd");
    $dumpvars(0, fifo_tb);
    clk = 0;
    reset = 1;
    wr_en = 0;
    rd_en = 0;
    data_in = 0;

    #20;
    reset = 0;

    @(negedge clk);
    if (full !== 0)
        $error("FIFO should not be full");
    if (empty !== 1)
        $error("FIFO should be empty");

    repeat (DATA_DEPTH+2) begin @(negedge clk); //Write
        wr_en = 1;
        data_in = data_in + 8'h11;
        @(negedge clk);
        wr_en = 0;
    end
    @(negedge clk);
    if (full !==1 || empty != 0) $error("FIFO should be full");

    repeat (DATA_DEPTH+2) begin 
    @(negedge clk); //Read
        rd_en = 1;
    @(negedge clk);
        rd_en = 0;

    @(negedge clk);
    if (empty !==1) $error("FIFO should be empty");

    @(negedge clk);
    wr_en = 1;
    rd_en = 1;
    data_in = 8'h11;

    @(negedge clk);
    wr_en = 0;
    rd_en = 0;

    #20;
    $display("Test finished!");
    $finish;
end
end
endmodule
