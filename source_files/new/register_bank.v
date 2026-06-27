`timescale 1ns/1ps
module register_bank (
    input  wire        clk,           // clock
    input wire rst,
    input  wire        we,            // write enable
    input wire [3:0] target,
    input  wire [3:0]  waddr,         // 4-bit write address (R0-R15)
    input  wire [31:0] wdata,         // data to write
    input  wire [3:0]  raddr1,        // read address 1
    input  wire [3:0]  raddr2,        // read address 2
    output reg [31:0] rdata1,        // read data 1
    output reg [31:0] rdata2,         // read data 2
    output wire [31:0] target_reg
);

    // 16 registers of 32 bits each
    reg [31:0] R [0:15];
        // Hard-code initial values
    initial begin
        R[0]  = 32'h00000000;
        R[1]  = 32'h00000001;
        R[2]  = 32'h00000002;
        R[3]  = 32'h00000003;
        R[4]  = 32'h00000004;
        R[5]  = 32'h00000005;
        R[6]  = 32'h00000006;
        R[7]  = 32'h00000007;
        R[8]  = 32'h00000008;
        R[9]  = 32'h00000009;
        R[10] = 32'h0000000A;
        R[11] = 32'h0000000B;
        R[12] = 32'h0000000C;
        R[13] = 32'h0000000D;
        R[14] = 32'h0000000E;
        R[15] = 32'h0000000F;
    end
    // Write port (synchronous)
    always @(posedge clk) begin
        if (rst) begin
            R[0]  = 32'h00000000;
            R[1]  = 32'h00000001;
            R[2]  = 32'h00000002;
            R[3]  = 32'h00000003;
            R[4]  = 32'h00000004;
            R[5]  = 32'h00000005;
            R[6]  = 32'h00000006;
            R[7]  = 32'h00000007;
            R[8]  = 32'h00000008;
            R[9]  = 32'h00000009;
            R[10] = 32'h0000000A;
            R[11] = 32'h0000000B;
            R[12] = 32'h0000000C;
            R[13] = 32'h0000000D;
            R[14] = 32'h0000000E;
            R[15] = 32'h0000000F;
         end
         else if(we) begin
            R[waddr]<=wdata;
         end
    end
    always @(*) begin
        rdata1<=R[raddr1];
        rdata2<=R[raddr2];
    end
    assign target_reg=R[target];
endmodule
