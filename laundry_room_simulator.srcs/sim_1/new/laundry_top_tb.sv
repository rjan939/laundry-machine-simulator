`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Emma Shaffer
// 
// Create Date: 12/07/2026 11:32:52 PM
// Design Name: 
// Module Name: laundry_top_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module laundry_top_tb;

    logic clk;
    logic reset;
    logic start_button;
    logic collect_button;

    logic reminder_led;
    logic [6:0] seg;
    logic [3:0] an;
    logic dp;

    integer errors;

    laundry_top uut (
        .clk            (clk),
        .reset          (reset),
        .start_button   (start_button),
        .collect_button (collect_button),
        .reminder_led   (reminder_led),
        .seg            (seg),
        .an             (an),
        .dp             (dp)
    );

    always #5 clk = ~clk;

    task automatic press_start;
        begin
            @(negedge clk);
            force uut.start_pulse = 1'b1;
            @(negedge clk);
            release uut.start_pulse;
        end
    endtask

    task automatic press_collect;
        begin
            @(negedge clk);
            force uut.collect_pulse = 1'b1;
            @(negedge clk);
            release uut.collect_pulse;
        end
    endtask

    task automatic one_second;
        begin
            @(negedge clk);
            force uut.tick_1s = 1'b1;
            @(negedge clk);
            force uut.tick_1s = 1'b0;
            @(negedge clk);
            release uut.tick_1s;
        end
    endtask

    task automatic check;
        input logic condition;
        input string description;

        begin
            if (condition !== 1'b1) begin
                $display("FAIL: %s", description);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %s", description);
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        start_button = 0;
        collect_button = 0;
        errors = 0;

        repeat (3) @(negedge clk);
        reset = 0;
        repeat (2) @(negedge clk);

        check(uut.display_value == 0, "Display starts at zero");
        check(reminder_led == 0, "Reminder starts off");

        press_start();
        repeat (2) @(negedge clk);

        check(uut.wash_enable == 1, "Wash is running");
        check(uut.time_left == 10, "Wash timer starts at 10");

        repeat (10) one_second();
        repeat (2) @(negedge clk);

        check(uut.time_left == 0, "Wash timer reaches zero");
        check(uut.done == 1, "System enters finished state");
        check(reminder_led == 1, "Reminder turns on");

        repeat (5) one_second();
        repeat (2) @(negedge clk);

        check(uut.overdue_time == 5, "Overdue time reaches 5");
        check(uut.overdue == 1, "System enters overdue state");
        check(uut.display_value == 5, "Display receives overdue time");

        press_collect();
        repeat (3) @(negedge clk);

        check(uut.overdue == 0, "Overdue state ends after Collect");
        check(uut.overdue_time == 0, "Overdue count clears in idle");
        check(reminder_led == 0, "Reminder turns off after Collect");

        if (errors == 0)
            $display("ALL TOP-LEVEL TESTS PASSED");
        else
            $display("TESTS FINISHED WITH %0d ERROR(S)", errors);

        $finish;
    end

endmodule
