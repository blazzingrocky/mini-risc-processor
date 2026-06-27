`timescale 1ns / 1ps
module add_or_sub(
    input wire [31:0] a,
    input wire [31:0] b_1,
    input wire [2:0] func,
    output wire [31:0] s, // must be wire for continuous assign
    output wire cout
    );
    wire [32:0] sum;      
    reg [32:0] b;
    reg cin;
    wire [32:0] one=32'd1;
    wire c_1,c_2,c_3,c_4,c_5,c_6,c_7,c_8;
    ripple_4 U1(.a(a[3:0]),.b(b[3:0]),.cin(cin), .sum(sum[3:0]),.cout(c_1));
    ripple_4 U2(.a(a[7:4]),.b(b[7:4]),.cin(c_1), .sum(sum[7:4]), .cout(c_2));
    ripple_4 U3(.a(a[11:8]),.b(b[11:8]),.cin(c_2), .sum(sum[11:8]), .cout(c_3));
    ripple_4 U4(.a(a[15:12]),.b(b[15:12]),.cin(c_3), .sum(sum[15:12]), .cout(c_4));
    ripple_4 U5(.a(a[19:16]),.b(b[19:16]),.cin(c_4), .sum(sum[19:16]), .cout(c_5));
    ripple_4 U6(.a(a[23:20]),.b(b[23:20]),.cin(c_5), .sum(sum[23:20]), .cout(c_6));
    ripple_4 U7(.a(a[27:24]),.b(b[27:24]),.cin(c_6),.sum(sum[27:24]), .cout(c_7));
    ripple_4 U8(.a(a[31:28]),.b(b[31:28]),.cin(c_7),.sum(sum[31:28]), .cout(c_8));
    always@(*) begin
        case(func)
            3'd1: begin
                b<=b_1;
                cin<=1'b0;
            end
            3'd2: begin
                b<=~b_1;
                cin<=1'b1; 
            end
            3'd3: begin
                b<=one;
                cin<=1'b0;
            end
            3'd4: begin
                b<=~one;
                cin<=1'b1;
            end
            3'd5: begin
                b<=~b_1;
                cin<=1'b1;
            end
            3'd6: begin
                b<=~b_1;
                cin<=1'b1;
            end
            default: b<=32'd0;
        endcase 
    end
    //wire of = c_8 ^ sum[31];
    assign s = (func == 3'd5) ? {31'd0, sum[31]} :
           (func == 3'd6) ? {31'd0, ~sum[31]} :
           sum;
    assign cout=c_8;
//    assign slt = cout ^ s[31]
//    assign sgt = cout ^ s[31];
endmodule