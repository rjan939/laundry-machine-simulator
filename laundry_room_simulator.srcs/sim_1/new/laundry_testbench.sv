`timescale 1ns / 1ps

module laundry_testbench;

    // ------------------------------------------------------------
    // Signals
    // ------------------------------------------------------------

    logic clk;
    logic reset;

    // Simulated physical buttons
    logic start_button;
    logic collect_button;

    // Outputs from the button conditioners
    logic start_pulse;
    logic collect_pulse;

    // Simulated one-second tick
    logic tick_1s;

    // FSM controls
    logic wash_load;
    logic wash_enable;
    logic overdue_clear;
    logic overdue_enable;
    logic done;
    logic overdue;

    // Timer outputs
    logic [3:0]  time_left;
    logic        wash_done;
    logic [13:0] overdue_time;

    // Reminder output
    logic reminder_led;


    // ------------------------------------------------------------
    // Clock: 100 MHz
    // ------------------------------------------------------------
    // Period = 10 ns, so toggle every 5 ns.

    initial clk = 1'b0;
    always #5 clk = ~clk;


    // ------------------------------------------------------------
    // Module instances
    // ------------------------------------------------------------

    // Center button: start wash
    button_conditioner #(
        .DEBOUNCE_CYCLES(4)
    ) start_button_inst (
        .clk          (clk),
        .reset        (reset),
        .button_in    (start_button),
        .button_pulse (start_pulse)
    );

    // Right button: collect laundry
    button_conditioner #(
        .DEBOUNCE_CYCLES(4)
    ) collect_button_inst (
        .clk          (clk),
        .reset        (reset),
        .button_in    (collect_button),
        .button_pulse (collect_pulse)
    );

    laundry_fsm #(
        .OVERDUE_THRESHOLD(14'd5)
    ) fsm_inst (
        .clk            (clk),
        .reset          (reset),

        .start_pulse    (start_pulse),
        .collect_pulse  (collect_pulse),

        .wash_done      (wash_done),
        .overdue_time   (overdue_time),

        .wash_load      (wash_load),
        .wash_enable    (wash_enable),

        .overdue_clear  (overdue_clear),
        .overdue_enable (overdue_enable),

        .done           (done),
        .overdue        (overdue)
    );

    wash_timer wash_timer_inst (
        .clk       (clk),
        .reset     (reset),
        .tick_1s   (tick_1s),
        .load      (wash_load),
        .enable    (wash_enable),
        .time_left (time_left),
        .wash_done (wash_done)
    );

    overdue_accum overdue_accum_inst (
        .clk          (clk),
        .reset        (reset),
        .tick_1s      (tick_1s),
        .enable       (overdue_enable),
        .clear        (overdue_clear),
        .overdue_time (overdue_time)
    );

    reminder reminder_inst (
        .clk          (clk),
        .reset        (reset),
        .tick_1s      (tick_1s),
        .done         (done),
        .overdue      (overdue),
        .reminder_led (reminder_led)
    );


    // ------------------------------------------------------------
    // Testbench tasks
    // ------------------------------------------------------------

    // Hold the start button long enough to pass the shortened
    // debounce interval, then release it.
    task automatic press_start;
        begin
            @(negedge clk);
            start_button = 1'b1;
            repeat (12) @(negedge clk);

            start_button = 1'b0;
            repeat (12) @(negedge clk);
        end
    endtask


    // Hold and release the collect button.
    task automatic press_collect;
        begin
            @(negedge clk);
            collect_button = 1'b1;
            repeat (12) @(negedge clk);

            collect_button = 1'b0;
            repeat (12) @(negedge clk);
        end
    endtask


    // Generate one tick lasting one full clock cycle.
    task automatic send_tick;
        begin
            @(negedge clk);
            tick_1s = 1'b1;

            @(negedge clk);
            tick_1s = 1'b0;

            // Allow the FSM to respond to updated timer values.
            repeat (3) @(negedge clk);
        end
    endtask


    // Check that a condition is true and stop if it isn't.
    task automatic check(
        input logic condition,
        input string message
    );
        begin
            if (condition !== 1'b1) begin
                $display("FAIL: %s at time %0t", message, $time);
                $fatal(1, "Test stopped.");
            end
            else begin
                $display("PASS: %s", message);
            end
        end
    endtask


    // ------------------------------------------------------------
    // Test sequence
    // ------------------------------------------------------------

    initial begin
        // Initialize inputs.
        reset          = 1'b1;
        start_button   = 1'b0;
        collect_button = 1'b0;
        tick_1s        = 1'b0;

        $display("Starting laundry system test...");

        // Hold reset for a few clock cycles.
        repeat (3) @(negedge clk);
        reset = 1'b0;
        repeat (2) @(negedge clk);

        // --------------------------------------------------------
        // Test 1: Initial IDLE state
        // --------------------------------------------------------

        check(time_left == 0, "Wash timer is zero after reset");
        check(overdue_time == 0, "Overdue counter is zero after reset");
        check(wash_enable == 0, "Wash timer is disabled in IDLE");
        check(done == 0 && overdue == 0, "FSM is not done or overdue");
        check(reminder_led == 0, "Reminder LED is off in IDLE");

        // --------------------------------------------------------
        // Test 2: Start the wash
        // --------------------------------------------------------

        $display("\nPressing start button...");
        press_start();

        check(time_left == 10, "Wash timer loaded 10");
        check(wash_enable == 1, "Wash timer is enabled");
        check(done == 0 && overdue == 0, "Wash is not yet done");
        check(reminder_led == 0, "Reminder LED is off during wash");

        // --------------------------------------------------------
        // Test 3: Count down to completion
        // --------------------------------------------------------

        $display("\nCounting down wash timer...");

        for (int expected = 9; expected >= 0; expected--) begin
            send_tick();

            check(time_left == expected,
                  $sformatf("Wash timer reached %0d", expected));
        end

        check(wash_done == 1, "Wash timer signals completion");
        check(done == 1 && overdue == 0, "FSM entered DONE");
        check(reminder_led == 1, "Reminder LED is steady on in DONE");
        check(overdue_time == 0, "Overdue counter starts at zero");

        // --------------------------------------------------------
        // Test 4: Reach overdue threshold
        // --------------------------------------------------------

        $display("\nCounting time since wash finished...");

        for (int expected = 1; expected <= 4; expected++) begin
            send_tick();

            check(overdue_time == expected,
                  $sformatf("Overdue counter reached %0d", expected));
            check(done == 1 && overdue == 0,
                  "FSM remains in DONE before threshold");
            check(reminder_led == 1, "LED stays on in DONE");
        end

        // Fifth tick: the FSM should enter OVERDUE.
        send_tick();

        check(overdue_time == 5, "Overdue counter reached threshold");
        check(done == 0 && overdue == 1, "FSM entered OVERDUE");
        check(reminder_led == 1, "LED starts on in OVERDUE");

        // --------------------------------------------------------
        // Test 5: Check LED flashing
        // --------------------------------------------------------

        $display("\nChecking reminder LED flash...");

        send_tick();
        check(reminder_led == 0, "LED turns off on next tick");

        send_tick();
        check(reminder_led == 1, "LED turns back on on following tick");
        check(overdue_time == 7, "Overdue counter continues counting");

        // --------------------------------------------------------
        // Test 6: Collect laundry
        // --------------------------------------------------------

        $display("\nPressing collect button...");
        press_collect();

        check(done == 0 && overdue == 0, "FSM returned to IDLE");
        check(reminder_led == 0, "LED turns off after collection");
        check(overdue_time == 0, "Overdue counter clears in IDLE");
        check(wash_enable == 0, "Wash timer is disabled in IDLE");

        // --------------------------------------------------------
        // Test 7: Start again, then reset during wash
        // --------------------------------------------------------

        $display("\nStarting another wash, then resetting...");
        press_start();

        check(time_left == 10, "Wash timer loads for another cycle");
        check(wash_enable == 1, "Second wash is running");

        @(negedge clk);
        reset = 1'b1;
        repeat (3) @(negedge clk);
        reset = 1'b0;
        repeat (2) @(negedge clk);

        check(time_left == 0, "Reset clears wash timer");
        check(overdue_time == 0, "Reset clears overdue counter");
        check(wash_enable == 0, "Reset returns FSM to IDLE");
        check(reminder_led == 0, "Reset turns reminder LED off");

        $display("\nALL TESTS PASSED!");
        $finish;
    end

endmodule