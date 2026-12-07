module wash_timer (
    input logic clk,
    input logic reset,
    input logic tick_1s,
    input logic load,
    input logic enable,
    output logic [3:0] time_left,
    output logic wash_done
);

    always_ff @(posedge clk) begin
        if (reset) begin
            time_left <= 0;
        end
        else if (load) begin
            time_left <= 4'd10;
        end
        else if (enable && tick_1s && time_left > 0) begin
            time_left <= time_left - 1;
        end
    end

    assign wash_done = (time_left == 0);

endmodule
