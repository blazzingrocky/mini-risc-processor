`timescale 1ns / 1ps

module register_op(
    input wire out_switch,
    input wire [2:0] aluop,
    input wire clk,
    input wire rst,
    input wire we, 
    input wire [3:0] waddr,
    input wire [3:0] raddr1,
    input wire [3:0] raddr2,
    output wire [15:0] out
    );
    //Take the data from src1 and src2
    wire [31:0] op1,op2,result;
    wire z,n,c,ov;
    register_bank U1(.clk(clk),.rst(rst),.we(we), .waddr(waddr),.wdata(result),
        .raddr1(raddr1), .raddr2(raddr2), 
        .rdata1(op1), .rdata2(op2)) ;
    reg [5:0] my_func;
    always@(*) begin
        case(aluop)
            3'd0: begin
                my_func<=6'd1;
            end
            3'd1: begin
                my_func<=6'd2;
            end
            3'd2: begin
                my_func<=6'd8;
            end
            3'd3: begin
                my_func<=6'd9;
            end
            3'd4: begin
               my_func<=6'd10;
            end
            3'd5: begin
                my_func<=6'd16;
            end
            3'd6: begin
                my_func<=6'd17;
            end
            3'd7: begin
                my_func<=6'd5;
            end
            default:  my_func<=6'd0;
        endcase 
    end 
    simple_alu U2(.a(op1),.b(op2),.op(6'b0),.func(my_func),.y(result),.z(z),.n(n),.c(c),.ov(ov));
    assign out = (out_switch==1'b1)? U1.R[waddr][31:16] : U1.R[waddr][15:0];
endmodule

