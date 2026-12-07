`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/06/2026 10:57:11 PM
// Design Name: 
// Module Name: laundry_fsm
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


module laundry_fsm#(parameter logic [13:0] OVERDUE_THRESHOLD = 14'd5
)(
    input clk,
    input reset,
    input start_pulse,
    input collect_pulse,
    input wash_done,
    input logic [13:0] overdue_time,
    output logic wash_load,
    output logic wash_enable,
    output logic overdue_clear,
    output logic overdue_enable,
    output logic done,
    output logic overdue
    );
    
    typedef enum logic [1:0] {
        IDLE,
        WASH,
        DONE,
        OVERDUE
    } state_t;
    
    state_t state;
    state_t next_state;
    
    always_ff @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else 
            state <= next_state;
    end
    
    always_comb begin
        next_state = state;
        case (state)
            IDLE: begin
                if (start_pulse)
                    next_state = WASH;
            end
            
            WASH: begin
                if (wash_done)
                    next_state = DONE;
            end
            
            DONE: begin
                if (collect_pulse)
                    next_state = IDLE;
                else if (overdue_time >= OVERDUE_THRESHOLD)
                    next_state = OVERDUE;
            end
            
            OVERDUE: begin
                if (collect_pulse)
                    next_state = IDLE;
            end
            
            default: begin
                next_state = IDLE;
            end
        endcase
    end
    
    always_comb begin
        wash_load = 1'b0;
        wash_enable = 1'b0;
        overdue_clear = 1'b0;
        overdue_enable = 1'b0;
        done = 1'b0;
        overdue = 1'b0;
        
        case (state)
            IDLE: begin
                overdue_clear = 1'b1;
                if (start_pulse) begin
                    wash_load = 1'b1;
                end
            end
            
            WASH: begin
                wash_enable = 1'b1;   
            end
            
            DONE: begin
                overdue_enable = 1'b1;
                done = 1'b1;
            end
            
            OVERDUE: begin
                overdue_enable = 1'b1;
                overdue = 1'b1;
            end
            
            default: begin
            end
        endcase
    end
        
endmodule


