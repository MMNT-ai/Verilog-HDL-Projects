module BCD_CTR (
    input  wire clk,
    input  wire rst,
    output reg  [3:0] Q,
    output wire en_out    
);

    assign en_out = (Q == 4'b1001);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            Q <= 4'b0000;
        end else begin
            if (Q == 4'b1001)
                Q <= 4'b0000;
            else
                Q <= Q + 1'b1;
        end
    end

endmodule