`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Emma Shaffer
// 
// Create Date: 12/07/2026 11:22:55 PM
// Design Name: 
// Module Name: laundry_top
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

module laundry_top (
    input  logic       clk,
    input  logic       reset,
    input  logic       start_button,
    input  logic       collect_button,

    output logic       reminder_led,
    output logic [6:0] seg,
    output logic [3:0] an,
    output logic       dp
);

    logic tick_1s;
    logic start_pulse;
    logic collect_pulse;

    logic wash_load;
    logic wash_enable;
    logic wash_done;

    logic overdue_clear;
    logic overdue_enable;
    logic done;
    logic overdue;

    logic [3:0]  time_left;
    logic [13:0] overdue_time;
    logic [13:0] display_value;

    second_tick tick_generator (
        .clk     (clk),
        .reset   (reset),
        .tick_1s (tick_1s)
    );

    button_conditioner start_conditioner (
        .clk          (clk),
        .reset        (reset),
        .button_in    (start_button),
        .button_pulse (start_pulse)
    );

    button_conditioner collect_conditioner (
        .clk          (clk),
        .reset        (reset),
        .button_in    (collect_button),
        .button_pulse (collect_pulse)
    );

    laundry_fsm controller (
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

    wash_timer wash_counter (
        .clk       (clk),
        .reset     (reset),
        .tick_1s   (tick_1s),
        .load      (wash_load),
        .enable    (wash_enable),
        .time_left (time_left),
        .wash_done (wash_done)
    );

    overdue_accum overdue_counter (
        .clk          (clk),
        .reset        (reset),
        .tick_1s      (tick_1s),
        .enable       (overdue_enable),
        .clear        (overdue_clear),
        .overdue_time (overdue_time)
    );

    reminder reminder_control (
        .clk          (clk),
        .reset        (reset),
        .tick_1s      (tick_1s),
        .done         (done),
        .overdue      (overdue),
        .reminder_led (reminder_led)
    );

    always_comb begin
        if (wash_enable)
            display_value = {10'b0, time_left};
        else
            display_value = overdue_time;
    end

    laundry_display display_driver (
        .clk   (clk),
        .reset (reset),
        .value (display_value),
        .seg   (seg),
        .an    (an),
        .dp    (dp)
    );

endmodule
