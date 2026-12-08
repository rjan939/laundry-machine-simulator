`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Emma Shaffer
// 
// Create Date: 12/07/2026 11:14:39 PM
// Design Name: 
// Module Name: laundry_display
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


module laundry_display (
    input  logic        clk,
    input  logic        reset,
    input  logic [13:0] value,
    output logic [6:0]  seg,
    output logic [3:0]  an,
    output logic        dp
);

    logic [16:0] refresh_count;
    logic [3:0] digit;

    always_ff @(posedge clk) begin
        if (reset)
            refresh_count <= 0;
        else
            refresh_count <= refresh_count + 1'b1;
    end

    always_comb begin
        case (refresh_count[16:15])
            2'b00: begin
                an = 4'b1110;
                digit = value % 10;
            end
            2'b01: begin
                an = 4'b1101;
                digit = (value / 10) % 10;
            end
            2'b10: begin
                an = 4'b1011;
                digit = (value / 100) % 10;
            end
            2'b11: begin
                an = 4'b0111;
                digit = (value / 1000) % 10;
            end
        endcase
    end

    always_comb begin
        case (digit)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end

    assign dp = 1'b1;

endmodule