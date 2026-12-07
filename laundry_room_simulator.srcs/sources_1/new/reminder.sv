`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/06/2026 11:00:59 PM
// Design Name: 
// Module Name: reminder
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


module reminder(
    input clk,
    input reset,
    input tick_1s,
    input done,
    input overdue,
    output logic reminder_led
    );
    
    logic flash_state;
    
    always_ff @(posedge clk) begin
        if (reset) begin
            flash_state <= 1'b0;
        end
        else if (!overdue) begin
            flash_state <= 1'b1;
        end
        else if (tick_1s) begin
            flash_state <= ~flash_state;
        end
    end
    
    always_comb begin
        if (overdue) begin
            reminder_led = flash_state;
        end
        else if (done) begin
            reminder_led = 1'b1;
        end
        else begin
            reminder_led = 1'b0;
        end
    end
endmodule
