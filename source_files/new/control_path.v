`timescale 1ns / 1ps
module control_path(
    input wire [5:0] op,
    output wire load,
    output wire store,
    output wire we
    );
    reg l, s, w;
    always @(*) begin
        l = 1'b0;
        w =1'b1;
        s = 1'b0;
        case(op)
            6'd32:
                l = 1'b1;
            6'd33: begin
                s = 1'b1;
                w = 1'b0;
            end
        endcase
    end
    assign load =l;
    assign we = w;
    assign store = s;
endmodule
