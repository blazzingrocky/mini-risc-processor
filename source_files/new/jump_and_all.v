`timescale 1ns / 1ps
module jump_and_all(
    input wire [31:0] ins,
    //input wire [31:0] pc,
    input wire clk,
    input wire slow_clk,
    input wire rst,
    input wire [3:0] target,
    output wire [19:0] imm20,
    output wire [31:0] rs_data,
    output wire [31:0] target_reg
);
    // Values coming from register bank
    wire [31:0] rs1_data, rs2_data,rt_data;
    // Local copies that can be modified internally
    reg [31:0] rs_1, rs_2, rt;
    wire [31:0] result;
    wire [31:0] rs_1_data;
    assign rt_data = rt;
    assign rs_1_data = rs_1;
    wire z, n, c, ov;
    wire [31:0] wdata;
    wire isCmov, load, store;
    wire we;
    // Decode fields
    wire [5:0] opcode = ins[31:26];
    wire [5:0] func   = ins[13:8];
    wire [3:0] waddr  = ins[21:18];
    wire [3:0] raddr1 = ins[25:22];
    wire [3:0] raddr2 = (store==1'b1)?ins[21:18]:ins[17:14];
    wire [15:0] imm16 = ins[17:2];
    assign imm20 = ins[21:2];
    wire [1:0] isbr   = opcode[1:0];
    wire [5:0] op     = ins[31:26];

    wire load_or_store = load | store;

    // Register bank
    register_bank U1(
        .clk(slow_clk),
        .rst(rst),
        .we(we),
        .target(target),
        .waddr(waddr),
        .wdata(wdata),
        .raddr1(raddr1),
        .raddr2(raddr2),
        .rdata1(rs1_data),
        .rdata2(rs2_data),
        .target_reg(target_reg)
    );

    assign isCmov = (rs1_data < rs2_data) ? 1'b1 : 1'b0;
    reg [5:0] func_add;

    // Combinational behavior
    always @(*) begin
        // Default copies
        rs_1 = rs1_data;
        rs_2 = rs2_data;
        rt   = 32'd0;

        case (opcode)
            6'd0: begin
                // R-type
                case (func)
                    6'd3, 6'd4: rt = 32'd1; // increment/decrement
                    6'd33: begin     // move / cmov
                        if (isCmov == 1'b0)
                            rs_1 = rs2_data; // modify local rs_1
                        rt = 32'd0;
                        func_add = 6'd1;
                    end
                    6'd32: begin     // move / cmov
                        rt = 32'd0;
                        func_add = 6'd1;
                    end
                    default: rt = rs2_data;
                endcase
            end

            // I-type
            6'd1,6'd2,6'd5,6'd6,6'd8,6'd9,6'd10,6'd11,
            6'd16,6'd17,6'd18,6'd24: begin
                rt = {{16{imm16[15]}}, imm16}; // sign extend
            end
        endcase
    end

    // ALU and control path
    wire [5:0] func_final;
    assign func_final = (func==6'd32 || func == 6'd33)? 6'd1 : func;

    wire [31:0] result_2;
    simple_alu U2(
        .a(rs_1_data),
        .b(rt_data),
        .op(opcode),
        .func(func_final),
        .y(result),
        .z(z), .n(n), .c(c), .ov(ov)
    );
    wire we_others,we_ls;
    risc_processor U0(
        .clk(clk),
        .reset(1'b0),
        .execute(load_or_store),
        .op_select(store),
        .base(rs1_data),
        .offset(imm16),
        .data(rs2_data),
        .we(we_ls),
        .mem_read_data(result_2)
    );
  
    assign wdata = (load==1'b1) ? result_2 : result;
    assign we = (load_or_store==1'b1)?we_ls:we_others;
    control_path cp(
        .op(opcode),
        .load(load),
        .store(store),
        .we(we_others)
    );

    assign rs_data=rs_1_data;
endmodule
