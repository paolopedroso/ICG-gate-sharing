module test_clockgate (
    input wire clk,
    
    // with num_icg_cluster: 1, we should have 1 icg cells
    input wire fifo_wr_en,
    
    
    output reg [3:0] wr_ptr,
    output reg [4:0] count,
);

    always @(posedge clk) begin
        if (fifo_wr_en) begin
            wr_ptr <= wr_ptr + 4'd1;
        end
    end
    
    always @(posedge clk) begin
        if (fifo_wr_en) begin
            count <= count + 5'd1;
        end
    end
    

endmodule
