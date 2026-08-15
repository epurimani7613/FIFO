module sync_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH_LOG2 = 4;
    localparam DEPTH = 1 << DEPTH_LOG2;
    
    logic clk;
    logic rst_n;
    
    logic wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic full;
    
    logic rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic empty;
    
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH_LOG2(DEPTH_LOG2)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .full(full),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .empty(empty)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, sync_fifo_tb);
        
        // Initialize
        rst_n = 0;
        wr_en = 0;
        wr_data = 0;
        rd_en = 0;
        
        // Apply reset
        #20 rst_n = 1;
        #10;
        
        // 1. Sequential write-until-full
        $display("--- Test 1: Write until full ---");
        for (int i = 0; i < DEPTH; i++) begin
            @(posedge clk);
            wr_en = 1;
            wr_data = i + 8'hA0;
        end
        @(posedge clk);
        wr_en = 0;
        if (!full) $error("FIFO should be full!");
        
        // Try writing when full
        @(posedge clk);
        wr_en = 1;
        wr_data = 8'hFF;
        @(posedge clk);
        wr_en = 0;
        
        // 2. Sequential read-until-empty
        $display("--- Test 2: Read until empty ---");
        for (int i = 0; i < DEPTH; i++) begin
            @(posedge clk);
            rd_en = 1;
            @(posedge clk); // wait for data to appear
            rd_en = 0;
            if (rd_data !== (i + 8'hA0)) $error("Mismatch at %0d: Expected %h, Got %h", i, i + 8'hA0, rd_data);
        end
        @(posedge clk);
        if (!empty) $error("FIFO should be empty!");
        
        // 3. Simultaneous read/write
        $display("--- Test 3: Simultaneous Read/Write ---");
        // Pre-fill some elements
        @(posedge clk); wr_en = 1; wr_data = 8'h11;
        @(posedge clk); wr_en = 1; wr_data = 8'h22;
        @(posedge clk); wr_en = 1; wr_data = 8'h33;
        // Simultaneous read/write
        @(posedge clk); wr_en = 1; wr_data = 8'h44; rd_en = 1;
        @(posedge clk); wr_en = 1; wr_data = 8'h55; rd_en = 1;
        @(posedge clk); wr_en = 0; rd_en = 0;
        
        #50;
        $display("--- All tests finished successfully ---");
        $finish;
    end
    
endmodule
