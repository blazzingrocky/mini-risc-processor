`timescale 1ns / 1ps
module top_level_module(
    input wire clk,           // FPGA clock (100MHz typical)
    input wire reset_btn,     // Reset button (BTNU)
    input wire execute_btn,   // Execute button (BTNC)  
    input wire [15:0] sw,     // 16 switches
    output wire [15:0] led    // 16 LEDs
);

    // Button debouncing and synchronization
    reg [2:0] reset_sync_reg;
    reg [2:0] execute_sync_reg;
    wire reset_sync;
    wire execute_sync;
   
    
    always @(posedge clk) begin
        reset_sync_reg <= {reset_sync_reg[1:0], reset_btn};
    end
    assign reset_sync = reset_sync_reg[2];
   
    
    reg execute_prev;
    always @(posedge clk) begin
        execute_sync_reg <= {execute_sync_reg[1:0], execute_btn};
        execute_prev <= execute_sync_reg[2];
    end
    assign execute_sync = execute_sync_reg[2] & ~execute_prev;
   
    
    risc_processor processor (
        .clk(clk),
        .reset(reset_sync),
        .execute(execute_sync),
        .switches(sw),
        .leds(led)
    );

endmodule
