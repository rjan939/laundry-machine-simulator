module overdue_accum (
    input logic clk,
    input logic reset,
    input logic tick_1s,
    input logic enable,
    input logic clear,
    output logic [13:0] overdue_time
);

    always_ff @(posedge clk) begin
        if (reset) begin
            overdue_time <= 0;
        end
        else if (clear) begin
            overdue_time <= 0;
        end
        else if (enable && tick_1s && overdue_time < 14'd9999) begin
            overdue_time <= overdue_time + 1;
        end
    end

endmodule
