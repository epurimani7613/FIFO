module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH_LOG2 = 4 // Depth will be 2^DEPTH_LOG2
)(
    input  logic                    clk,
    input  logic                    rst_n,
    
    input  logic                    wr_en,
    input  logic [DATA_WIDTH-1:0]   wr_data,
    output logic                    full,
    
    input  logic                    rd_en,
    output logic [DATA_WIDTH-1:0]   rd_data,
    output logic                    empty
);

    localparam DEPTH = 1 << DEPTH_LOG2;
    
    // Memory array
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    
    // Pointers, with an extra bit for MSB toggling to detect full/empty
    logic [DEPTH_LOG2:0] wr_ptr;
    logic [DEPTH_LOG2:0] rd_ptr;
    
    // Write logic
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
        end else if (wr_en && !full) begin
            mem[wr_ptr[DEPTH_LOG2-1:0]] <= wr_data;
            wr_ptr <= wr_ptr + 1'b1;
        end
    end
    
    // Read logic
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_ptr <= '0;
            rd_data <= '0;
        end else if (rd_en && !empty) begin
            rd_data <= mem[rd_ptr[DEPTH_LOG2-1:0]];
            rd_ptr <= rd_ptr + 1'b1;
        end
    end
    
    // Full/Empty generation
    // Empty: pointers are exactly equal
    assign empty = (wr_ptr == rd_ptr);
    
    // Full: MSBs are different, lower bits are the same
    assign full = (wr_ptr[DEPTH_LOG2] != rd_ptr[DEPTH_LOG2]) &&
                  (wr_ptr[DEPTH_LOG2-1:0] == rd_ptr[DEPTH_LOG2-1:0]);

endmodule
