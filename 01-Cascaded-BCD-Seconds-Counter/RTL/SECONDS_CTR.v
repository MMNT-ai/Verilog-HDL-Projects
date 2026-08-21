module Seconds_CTR (
    input  wire clk,
    input  wire rst,
    output wire [6:0] units,
    output wire [6:0] tens
);

    wire en;
    wire [3:0] tens_ctr;
    wire [3:0] units_ctr;

    BCD_CTR units_ctr_dut (
        .clk(clk),
        .rst(rst),
        .Q(units_ctr),
        .en_out(en)
    );

    ZERO_TO_5_CTR tens_ctr_dut (
        .clk(clk),
        .rst(rst),
        .en_in(en),
        .Q(tens_ctr)
    );

    seg7_decoder units_dec (
        .bcd(units_ctr),
        .seg(units)
    );

    seg7_decoder tens_dec (
        .bcd(tens_ctr),
        .seg(tens)
    );

endmodule
