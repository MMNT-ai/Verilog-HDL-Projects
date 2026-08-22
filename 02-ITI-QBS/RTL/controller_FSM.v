module controller_FSM #(
    parameter w = 3
)
    (
    input clk,rst,enter,leave,
    input [w-1:0]p_count,
    output reg en,up_down,
    output empty_flag,full_flag,empty_alarm,full_alarm
);
parameter empty=2'b00,
          count=2'b01,
          full = 2'b10;
reg [1:0] state;

nor(empty_flag,p_count[0],p_count[1],p_count[2]);
and(full_flag,p_count[0],p_count[1],p_count[2]);
assign empty_alarm = empty_flag & leave;
assign full_alarm = full_flag & enter ;

always @(posedge clk or negedge rst)
    begin
        if (~rst)
            begin
                state<=empty;
                en<=0;
                up_down<=0;
            end
        else 
            begin
                case(state)
                    empty:
                    begin
                    if(enter & ~leave)
                        begin
                            state<=count;
                            up_down<=1'b1;
                            en<=1'b1;
                        end
                    else
                        begin
                            en<=1'b0;
                            up_down<=1'b0;
                        end
                    end
                   count: 
                   begin
                        if (enter && !leave) begin
                            if (p_count == 3'd6) begin
                            state   <= full;
                            en      <= 1'b1;
                            up_down <= 1'b1;
                        end else begin
                            state   <= count;
                            en      <= 1'b1;
                            up_down <= 1'b1;
                            end
                        end else if (!enter && leave) begin
                        if (p_count == 3'd1) begin
                            state   <= empty;
                            en      <= 1'b1;
                            up_down <= 1'b0;
                        end else begin
                            state   <= count;
                            en      <= 1'b1;
                            up_down <= 1'b0;
                            end
                        end else begin
                        state   <= count;
                        en      <= 1'b0;
                        up_down <= 1'b0;
                        end
                    end
                    full:
                    begin
                        if(leave && ~enter)
                            begin
                                en<=1'b1;
                                state<=count;
                                up_down<=0;
                            end
                        else
                            begin
                                en<=1'b0;
                                state<=full;
                            end
                    end
                    default:
                    begin
                        state<=empty;
                        en<=0;
                        up_down<=0;
                    end
                endcase
            end
    end

endmodule