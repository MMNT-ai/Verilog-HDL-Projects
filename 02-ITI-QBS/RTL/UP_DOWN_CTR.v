module UP_DOWN_CTR(clk,rst,en,up_down,p_count);
    parameter w =3;
    input clk,rst,en,up_down;
    output reg [w-1:0] p_count;

always @(posedge clk or negedge rst)begin
    if (~rst)
        p_count<=0;
    else 
        if(en)
            if (up_down)
                p_count<=p_count+1;
            else
                p_count<=p_count-1;
        else
            p_count<=p_count;
end
endmodule