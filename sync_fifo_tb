`timescale 1ns/1ps

module sync_fifo_tb;

reg clk, rst_n, wr_en, rd_en;
reg [7:0] wr_data;
wire [7:0] rd_data;
wire full, empty;

sync_fifo dut (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .wr_data(wr_data),
    .rd_data(rd_data),
    .full(full),
    .empty(empty)
);

// Clock generation
initial clk = 0;
always #5 clk = ~clk;

initial
begin
    rst_n = 0;
    wr_en = 0;
    rd_en = 0;
    wr_data = 0;

    #10 rst_n = 1;

    // Write operation
    wr_en = 1;
    wr_data = 8'd10;
    #10;

    wr_data = 8'd20;
    #10;

    wr_data = 8'd30;
    #10;

    wr_data = 8'd40;
    #10;

    wr_en = 0;

    // Read operation
    rd_en = 1;
    #10;
    #10;
    #10;
    #10;

    rd_en = 0;

    #20 $finish;
end

initial
begin
    $dumpfile("dump.vcd");
    $dumpvars(0, sync_fifo_tb);

    $monitor("Time=%0t Write=%d Read=%d Full=%b Empty=%b",
              $time, wr_data, rd_data, full, empty);
end

endmodule
