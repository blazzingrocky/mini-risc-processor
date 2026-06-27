`timescale 1ns / 1ps
module simple_alu (
    input  wire [31:0] a, b,
    input  wire [5:0]  op,       // ALU 
    input wire [5:0] func,
    output reg  [31:0] y,
    output wire        z, n, c, ov
);

    // Wires from submodules (for R-type)
    wire [31:0] arith_out, logic_out, shift_out;
    wire        arith_c, arith_v;
    // for I - type
    wire [31:0] arith_out_1, logic_out_1, shift_out_1;
    wire        arith_c_1, arith_v_1;

    // Instantiate submodules for R-type
    add_or_sub u_arith (
        .a(a), .b_1(b), .func(func[2:0]),
        .s(arith_out),
        .cout(arith_c)
    );

    logic_unit u_logic (
        .a(a), .b(b), .op(func[2:0]),
        .logic_out(logic_out)
    );

    shifter_unit u_shift (
        .a(a), .b(b), .op(func[1:0]),
        .y(shift_out)
    );
    // Instantiate submodules for I-type
    add_or_sub u_arith_1 (
        .a(a), .b_1(b), .func(op[2:0]),
        .s(arith_out_1),
        .cout(arith_c_1)
    );

    logic_unit u_logic_2 (
        .a(a), .b(b), .op(op[2:0]),
        .logic_out(logic_out_1)
    );

    shifter_unit u_shift_2 (
        .a(a), .b(b), .op(op[1:0]),
        .y(shift_out_1)
    );

    // Extra ops
    wire [31:0] lui_out = {b[15:0], a[15:0]};          // LUI
    // HAM (popcount)
    integer i;
    reg [5:0] count;
    always @(*) begin
        count = 0;
        for (i=0; i<32; i=i+1) count = count + a[i];
    end
    wire [31:0] ham_out = {26'd0, count};
    // Result select
    always @(*) begin
        //R-type is handeled here
        if(op==6'd0) begin
            case(func[5:3])
                3'd0: y=arith_out;   
                3'd1: y=logic_out;
                3'd2: y=shift_out;
                3'd3: y=ham_out;
            endcase
       end
       else begin
            case(op[5:3]) 
                3'd0: y=arith_out_1;   
                3'd1: y=logic_out_1;
                3'd2: y=shift_out_1;
                3'd3: y=lui_out;
            endcase
       end  
    end

    // Flags (from arithmetic + result)
    assign c = (op==6'd0)?arith_c:arith_c_1;
    assign z = (y == 32'd0);
    assign n = y[31];
    assign ov = (op==6'd0)?(u_arith.c_7 ^ arith_c):(u_arith_1.c_7^arith_c_1);

endmodule

