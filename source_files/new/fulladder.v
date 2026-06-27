`timescale 1ns / 1ps
module fulladder(
    input wire a,b,cin,
    output wire sum,
    output wire cout
    );
    assign sum = a ^ b ^ cin;
    assign cout = (a & b) | ( b & cin) | ( cin & a);
endmodule
