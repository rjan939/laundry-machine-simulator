`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/06/2026 10:58:43 PM
// Design Name: 
// Module Name: button_conditioner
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


module button_conditioner#(parameter integer DEBOUNCE_CYCLES = 1_000_000
)( // 1,000,000 cycles at 100 MHz = 10 ms
    input clk,
    input reset,
    input button_in,
    output logic button_pulse
    );
    
    localparam integer COUNTER_WIDTH = 
        (DEBOUNCE_CYCLES > 1) ? $clog2(DEBOUNCE_CYCLES): 1;
        
    (*ASYNC_REG = "TRUE" *) logic button_sync_1;
    (*ASYNC_REG = "TRUE" *) logic button_sync_2;
    
    logic button_stable;
    
    logic [COUNTER_WIDTH-1:0] debounce_counter;
    
    always_ff @(posedge clk) begin
        if (reset) begin
            button_sync_1 <= 1'b0;
            button_sync_2 <= 1'b0;
        end
        else begin
            button_sync_1 <= button_in;
            button_sync_2 <= button_sync_1;
        end
    end
    
    always_ff @(posedge clk) begin
        if (reset) begin
            button_stable <= 1'b0;
            debounce_counter <= 1'b0;
            button_pulse <= 1'b0;
        end
        else begin
            // Default: pulse stays high for only one clock cycle
            button_pulse <= 1'b0;
            if (button_sync_2 == button_stable) begin
                // no change
                debounce_counter <= 1'b0;
            end
            else if (debounce_counter == DEBOUNCE_CYCLES - 1) begin
                // new input state has remained stable long enough.
                button_stable <= button_sync_2;
                debounce_counter <= 1'b0;
                
                if (button_sync_2 == 1'b1) begin
                    button_pulse <= 1'b1;
                end
            end
            else begin
                debounce_counter <= debounce_counter + 1'b1;
            end
       end
    end
endmodule
