`timescale 1ns / 1ps

module register_op_all(
    input wire [32:0] ins,
    input wire clk,
    input wire rst,
    input wire we,
    input wire alu_src, // 0 for R-type, 1 for I-type
    input wire isCmov , // 1 if conditional move instruction 
    output wire [32:0] alu_out
    );
    //Take the data from src1 and src2
    reg [31:0] rs_1,rs_2,rt,result;
    wire z,n,c,ov;
    //Retrieve the address of the registers from instruction
    //Opcode and func:
    wire [5:0] opcode = ins[31:26];
    wire [5:0] func   = ins[8:3];
    //ALU operation
    wire [3:0] raddr1 = ins[25:22];
    wire [3:0] raddr2 = ins[21:18];
    wire [3:0] waddr  = ins[17:14];
    wire [15:0] imm16 = ins[17:2];

    register_bank U1(.clk(clk),.rst(rst),.we(we), .waddr(waddr),.wdata(result),
        .raddr1(raddr1), .raddr2(raddr2), 
        .rdata1(rs_1), .rdata2(rs_2)) ;
    //reg [5:0] my_func;
    always@(*) begin
        case(opcode)
            6'd0: begin
                //R-type
                case(func)
                //Increment and Decrement
                    6'd3,6'd4: begin
                        rt<=32'd1; //Increment or Decrement by 1
                    end
                //For move and Cmov
                    6'd32,6'd33: begin
                        if(isCmov==1'b0) begin
                            rs_1<=rs_2;
                            rt<=32'd0;
                        end   
                    end
                    default: begin
                        rt<=rs_2;
                    end
                endcase
            end
            6'd1,6'd2,6'd5,6'd6,6'd8,6'd9,6'd10,6'd11,6'd16,6'd17,6'd18,6'd24: begin
                rt<={{16{imm16[15]}}, imm16}; //Sign Extending for I-type
            end
        endcase 

    end 
    simple_alu U2(.a(rs_1),.b(rt),.op(opcode),.func(func),.y(result),.z(z),.n(n),.c(c),.ov(ov));
    assign alu_out = result;
endmodule
