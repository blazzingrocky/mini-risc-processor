`timescale 1ns / 1ps

module top_all_inst(
    input wire clk,
    input wire rst,              // pressing this starts execution
    input wire display_select,
    output wire [15:0] led
);
    
    // States
    localparam IDLE = 2'b00;
    localparam RUN  = 2'b01;
    localparam HALT = 2'b10;

    wire slow_clk;
    div_clock U9(.clk(clk), .rst(rst), .clk_out(slow_clk));

    // --- State and PC Registers ---
    // These are the only state-holding registers for the FSM.
    reg [1:0] state;
    reg [31:0] pc;

    // --- Wires for Instruction and Data ---
    wire [31:0] ins;
    wire [31:0] rs1_data;
    wire [19:0] imm20;

    // --- Combinational Logic for PC Calculations ---
    wire [31:0] npc;
    wire [31:0] bpc;
    wire [31:0] imm20_signed = {{12{imm20[19]}}, imm20};
    
    // --- Detect HALT instruction ---
    wire halt = (ins[31:26] == 6'd48);

    // Next PC (non-branch) is always PC + 1
    assign npc = pc + 1;

    // Branch target calculation (purely combinational)
    // We use always@(*) to safely derive the bpc value.
    reg [31:0] bpc_comb;
    always @(*) begin
        // Default to 0 (no branch offset)
        bpc_comb = 32'd0; 
        case(ins[31:26])
            6'd40, 6'd41, 6'd42, 6'd43: begin
                case (ins[27:26])
                    2'd0:  bpc_comb = imm20_signed;
                    2'd1:  bpc_comb = ($signed(rs1_data) < 0)  ? imm20_signed : 0;
                    2'd2:  bpc_comb = ($signed(rs1_data) > 0)  ? imm20_signed : 0;
                    2'd3:  bpc_comb = (rs1_data == 0) ? imm20_signed : 0;
                    default: bpc_comb = 32'd0;
                endcase
            end
            default: bpc_comb = 32'd0;
        endcase
    end
    assign bpc = bpc_comb; // Assign combinational result to wire
    
    // Helper wire to detect any branch instruction
    wire is_branch = (ins[31:26] >= 6'd40) && (ins[31:26] <= 6'd43);

    // --- Single Sequential Block for FSM and PC ---
    // This *one* block controls all updates to 'pc' and 'state'.
    // It only uses non-blocking (<=) assignments.
    always @(posedge slow_clk) begin
        if (rst) begin
            // On reset, start at PC 0 and go to RUN state
            pc    <= 32'd0;
            state <= IDLE;
        end
        else begin
            // FSM logic
            case (state)
                RUN: begin
                    if (halt) begin
                        // Halt instruction detected
                        state <= HALT;
                        pc    <= npc; // Freeze the PC
                    end
                    else if (is_branch) begin
                        // Branch instruction
                        state <= RUN; // Stay running
                        pc    <= $signed(npc) + bpc; // Take the branch
                    end
                    else begin
                        // Normal instruction
                        state <= RUN; // Stay running
                        pc    <= npc;  // Go to next instruction
                    end
                end

                IDLE: begin
                    // In IDLE state (after halt), do nothing
                   state <= RUN;
                   pc    <= pc;
                end
                HALT : begin
                    state<=HALT;
                    pc<=pc;
                end
                
                default: begin
                    // Safety: if state is unknown, reset
                    pc    <= 32'd0;
                    state <= RUN;
                end
            endcase
        end
    end

    // --- ROM to fetch instructions ---
    bram_ip_rom_wrapper U0 (
        .clka(clk),
        .ena(1'b1),
        .addra(pc[9:0]),
        .douta(ins)
    );
    
    wire [31:0] target_reg;
    
    // --- Instruction execution ---
    jump_and_all U2 (
        .ins(ins),
        .clk(clk),
        .slow_clk(slow_clk),
        .rst(rst),
        .target(4'd3),
        .imm20(imm20),
        .rs_data(rs1_data),
        .target_reg(target_reg)
    );
    
    // --- LED display ---
    wire [31:0] display_output;
    assign display_output = target_reg;
    assign led = display_select ? display_output[31:16] : display_output[15:0];
    
endmodule