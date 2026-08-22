module wait_ROM(
    input [4:0] addr,
    output [7:0] data
);

reg [7:0] arom[31:0];

initial
    $readmemb("../Docs/ROM_DATA.txt", arom);
assign data=arom[addr];
endmodule
