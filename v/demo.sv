module demo (
    input CLK_1,
    input E_1,
    input E_2,
    input CLK_2,
    input wire [2:0] D_1,
    input wire [2:0] D_2,
    output reg [3:0] Q_1,
    output reg [3:0] Q_2
);
    wire latched_en;

    always @* begin
        if (CLK_1) begin
            latched_en <= E_1;
        end
    end

    always @(posedge CLK_2) begin
        if (latched_en) begin
            Q_1 <= D_1 + 4'd1;
        end
    end

    always @(posedge CLK_2) begin
        if (E_2) begin
            Q_2 <= D_2 + 4'd1;
        end
    end
endmodule
