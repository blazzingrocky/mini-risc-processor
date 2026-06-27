`timescale 1ns/1ps

module shifter_unit (
    input  wire [31:0] a,      // input value to shift
    input  wire [31:0] b,      // shift amount (from reg or imm)
    input  wire [1:0]  op,     // 00 = SL, 01 = SRL, 10 = SRA 
    output reg  [31:0] y
);

    wire [4:0] shamt;          // only need 5 bits to cover 0-31 shift
    assign shamt = b[4:0];

    always @(*) begin
        case (op)
            2'b00: y = a << shamt;               // SLA
            2'b01: y = a >> shamt;               // SRL (logical right)
            2'b10: y = $signed(a) >>> shamt;     // SRA (arith right)            default: y = 32'd0;
        endcase
    end

endmodule
