module sync_fifo(
    input clk,
    input rst_n,
    input wr_en,
    input rd_en,
    input [7:0] wr_data,
    output reg [7:0] rd_data,
    output full,
    output empty
);

reg [7:0] mem [0:15];
reg [4:0] wr_ptr;
reg [4:0] rd_ptr;

// Write operation
always @(posedge clk or negedge rst_n)
begin
    if (!rst_n)
        wr_ptr <= 0;
    else if (wr_en && !full)
    begin
        mem[wr_ptr[3:0]] <= wr_data;
        wr_ptr <= wr_ptr + 1'b1;
    end
end

// Read operation
always @(posedge clk or negedge rst_n)
begin
    if (!rst_n)
    begin
        rd_ptr <= 0;
        rd_data <= 0;
    end
    else if (rd_en && !empty)
    begin
        rd_data <= mem[rd_ptr[3:0]];
        rd_ptr <= rd_ptr + 1'b1;
    end
end

// Empty condition
assign empty = (wr_ptr == rd_ptr);

// Full condition
assign full = (wr_ptr[4] != rd_ptr[4]) &&
              (wr_ptr[3:0] == rd_ptr[3:0]);

endmodule
