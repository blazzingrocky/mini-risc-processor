`timescale 1ns / 1ps
module logic_unit(
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [2:0] op,
    output reg [31:0] logic_out
    );
    localparam [3:0] AND   = 3'd0;
    localparam [3:0] OR    = 3'd1;
    localparam [3:0] XOR   = 3'd2;
    localparam [3:0] NOR   = 3'd3; 
    localparam [3:0] NOT   = 3'd4;
    always @(*) begin
        case (op)
            AND:  logic_out = a & b;
            OR: logic_out = a | b;
            XOR: logic_out = a ^ b;
            NOR: logic_out = ~ (a | b);  
            NOT: logic_out = ~ a;  
            default: logic_out = 0;
        endcase
    end   
endmodule
