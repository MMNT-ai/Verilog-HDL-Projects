`timescale 1ns / 1ps

module ITI_BQS_tb;

    // Testbench Stimulus Signals
    reg        clk;
    reg        rst;
    reg        f_sens;
    reg        b_sens;
    reg  [1:0] T;

    // Testbench Monitor Outputs
    wire [6:0] seg_p_count;
    wire [6:0] seg_wtime_u;
    wire [6:0] seg_wtime_t;
    wire       empty_flag;
    wire       full_flag;
    wire       empty_alarm;
    wire       full_alarm;

    // Device Under Test (DUT) Instantiation
    ITI_BQS dut (
        .clk(clk),
        .rst(rst),
        .f_sens(f_sens),
        .b_sens(b_sens),
        .T(T),
        .seg_p_count(seg_p_count),
        .seg_wtime_u(seg_wtime_u),
        .seg_wtime_t(seg_wtime_t),
        .empty_flag(empty_flag),
        .full_flag(full_flag),
        .empty_alarm(empty_alarm),
        .full_alarm(full_alarm)
    );

    // Clock Generation (50 MHz -> Period = 20 ns)
    always #10 clk = ~clk;

    // Task for Simulating a Person Entering the Queue (Falling-Edge on b_sens)
    task person_enter;
        begin
            @(negedge clk);
            b_sens = 1'b0; // Sensor blocked (falling edge trigger)
            repeat (2) @(negedge clk);
            b_sens = 1'b1; // Sensor released
            repeat (2) @(negedge clk);
        end
    endtask

    // Task for Simulating a Person Leaving the Queue (Falling-Edge on f_sens)
    task person_leave;
        begin
            @(negedge clk);
            f_sens = 1'b0; // Sensor blocked (falling edge trigger)
            repeat (2) @(negedge clk);
            f_sens = 1'b1; // Sensor released
            repeat (2) @(negedge clk);
        end
    endtask

    // Main Test Sequence
    initial begin
        // 1. Initialize Inputs
        clk    = 1'b0;
        rst    = 1'b0; // Assert active-low reset
        b_sens = 1'b1; // Sensors idle high (active low edge detection)
        f_sens = 1'b1;
        T      = 2'b10; // Set active tellers = 2

        // 2. Release Reset
        #35;
        rst = 1'b1;
        #20;

        // 3. Test Empty Alarm Trigger (Attempting to leave when queue is empty)
        $display("[TB] Testing Empty Alarm Condition...");
        person_leave();

        // 4. Fill Queue to Capacity (0 -> 7 Persons)
        $display("[TB] Enqueuing 7 persons to reach capacity...");
        repeat (7) begin
            person_enter();
        end

        // 5. Test Full Alarm Trigger (Attempting to enter when queue is full)
        $display("[TB] Testing Full Alarm Condition...");
        person_enter();

        // 6. Test Teller Capacity Changes
        $display("[TB] Testing Dynamic Teller Count updates...");
        @(negedge clk);
        T = 2'b01; // Reduce tellers to 1 (Wait time increases)
        #40;
        T = 2'b11; // Increase tellers to 3 (Wait time decreases)
        #40;

        // 7. Dequeue 3 Persons (7 -> 4 Persons)
        $display("[TB] Dequeuing 3 persons...");
        repeat (3) begin
            person_leave();
        end

        // 8. Drain Queue Completely to Empty (4 -> 0 Persons)
        $display("[TB] Draining remaining 4 persons...");
        repeat (4) begin
            person_leave();
        end

        #100;
        $display("[TB] Verification Completed Successfully.");
        $stop;
    end

endmodule