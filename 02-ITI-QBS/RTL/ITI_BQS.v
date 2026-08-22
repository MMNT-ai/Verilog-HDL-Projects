module ITI_BQS (
    input clk,rst,f_sens,b_sens,       
    input  [1:0] T,            
    output  [6:0] seg_p_count,seg_wtime_u,seg_wtime_t,  
    output empty_flag,full_flag,empty_alarm,full_alarm
);

//interconnection wires
wire enter,leave,en,updown;
wire [2:0] pcount;
wire [7:0] wtime;

//edge detectors
EDGE_DETECT back_sensor(clk,rst,b_sens,enter);
EDGE_DETECT front_sensor(clk,rst,f_sens,leave);

//controller FSM
controller_FSM control(clk,rst,enter,leave,pcount,en,updown,empty_flag,full_flag,empty_alarm,full_alarm);

//up-down Counter
UP_DOWN_CTR counter(clk,rst,en,updown,pcount);

//Wait time calculated storedin ROM
wait_ROM ROM({T,pcount},wtime);

//3 7-Segmant Decoders 

seg7_decoder p_decoder({1'b0,pcount},seg_p_count);
seg7_decoder w_time_units_decoder(wtime[3:0],seg_wtime_u);
seg7_decoder w_time_tens_decoder(wtime[7:4],seg_wtime_t);



endmodule