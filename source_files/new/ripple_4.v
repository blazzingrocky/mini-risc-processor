`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.09.2025 15:30:47
// Design Name: 
// Module Name: ripple_4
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


module ripple_4(
    input wire [3:0] a,b,
    input wire cin,
    output wire [3:0] sum,
    output wire cout
    );
    
    wire [3:0] s;
    wire c_1,c_2,c_3,c_4;
    fulladder U1(.a(a[0]),.b(b[0]),.cin(cin),.sum(s[0]), .cout(c_1));
    fulladder U2(.a(a[1]),.b(b[1]),.cin(c_1),.sum(s[1]), .cout(c_2));
    fulladder U3(.a(a[2]),.b(b[2]),.cin(c_2),.sum(s[2]), .cout(c_3));
    fulladder U4(.a(a[3]),.b(b[3]),.cin(c_3),.sum(s[3]), .cout(c_4));
    assign cout=c_4;
    assign sum=s;
endmodule

