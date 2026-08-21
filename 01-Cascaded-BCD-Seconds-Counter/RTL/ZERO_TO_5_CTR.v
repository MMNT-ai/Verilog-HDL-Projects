module ZERO_TO_5_CTR(
input clk,rst,en_in,
output reg [3:0] Q
);

always @(posedge clk or posedge rst)
begin
if(rst)
Q<=0;
else
if (en_in)
begin
if (Q==4'b0101)
Q <=0;
else
Q <= Q +1'b1;
end
end
endmodule