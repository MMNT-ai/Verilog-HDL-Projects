`timescale 1ns / 1ps

module Seconds_CTR_tb;

    // Inputs to DUT
    reg clk;
    reg rst;

    // Outputs from DUT
    wire [6:0] units;
    wire [6:0] tens;

    // Error counter for self-checking
    integer error_count = 0;
    integer expected_tens = 0;
    integer expected_units = 0;
    integer i;

    // Instantiate Design Under Test (DUT)
    Seconds_CTR uut (
        .clk(clk),
        .rst(rst),
        .units(units),
        .tens(tens)
    );

    // Clock Generation: Period = 20ns (50 MHz)
    always begin
        #10 clk = ~clk;
    end

    // Stimulus & Verification Block
    initial begin
        clk = 0;
        rst = 1;
        expected_tens = 0;
        expected_units = 0;

        // Apply reset
        #40;
        @(negedge clk);
        rst = 0;

        // Loop through 70 seconds to test 00-59 and rollover
        for (i = 0; i < 70; i = i + 1) begin
            // Update reference model on each cycle
            if (expected_units == 9) begin
                expected_units = 0;
                if (expected_tens == 5)
                    expected_tens = 0;
                else
                    expected_tens = expected_tens + 1;
            end else begin
                expected_units = expected_units + 1;
            end

            @(negedge clk); // Sample DUT outputs safely after posedge update

            // Verify DUT against expected values
            if (uut.units_ctr !== expected_units[3:0] || uut.tens_ctr !== expected_tens[3:0]) begin
                $display("ERROR at %0t ps: Expected %0d%0d, Got %0d%0d", 
                         $time, expected_tens, expected_units, uut.tens_ctr, uut.units_ctr);
                error_count = error_count + 1;
            end
        end

        // Final result verification
        #20;
        $display("\n==================================================");
        if (error_count == 0) begin
            $display(">> SUCCESS: DONE WITH NO ERRORS <<");
        end else begin
            $display(">> FAILURE: Test finished with %0d errors <<", error_count);
        end
        $display("==================================================\n");

        $stop;
    end

endmodule
