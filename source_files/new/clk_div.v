`timescale 1ns / 1ps

module div_clock (
    input wire clk,    // 100 MHz input clock
    input wire rst,    // active-high reset
    output wire clk_out // divided clock output
);

    // First T flip-flop: divide-by-2
    reg q1;
    always @(posedge clk or posedge rst) begin
        if (rst)
            q1 <= 1'b0;
        else
            q1 <= ~q1;
    end

    // Second T flip-flop: divide-by-4 (clocked by q1)
    reg q2;
    always @(posedge q1 or posedge rst) begin
        if (rst)
            q2 <= 1'b0;
        else
            q2 <= ~q2;
    end

    assign clk_out = q2;

endmodule
