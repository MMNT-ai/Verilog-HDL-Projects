module DFF(
    input clk,rst,d,
    output reg q
);
always @(posedge clk or negedge rst)
    begin
        if(~rst)
            q<=1'b0;
        else 
            q<=d;
    end
endmodule

module EDGE_DETECT(
    input clk,rst,in,
    output  out
);

wire o;
DFF dff1(clk,rst,in,o);
assign out = ~in & o;
endmodule