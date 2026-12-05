module second_tick (
    input logic clk,
    input logic reset,
    output logic tick_1s
);

    logic [26:0] counter;

    always_ff @(posedge clk) begin
        if (reset) begin
            counter <= 0;
            tick_1s <= 0;
        end
        else if (counter == 27'd99999999) begin
            counter <= 0;
            tick_1s <= 1;
        end
        else begin
            counter <= counter + 1;
            tick_1s <= 0;
        end
    end

endmodule
