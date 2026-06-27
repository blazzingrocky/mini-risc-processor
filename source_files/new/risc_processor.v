`timescale 1ns / 1ps
module risc_processor(
    input wire clk,
    //input wire slow_clk,
    input wire reset,
    input wire execute,
    input wire op_select,
    input wire [31:0] base,
    input wire [15:0] offset,
    input wire [31:0] data,
    output wire we,
   // input wire [15:0] switches,
    output wire [31:0] mem_read_data
);

   
    //reg [31:0] register_file [0:15];
    //wire [31:0] mem_read_data;
    wire [31:0] mem_write_data;
    wire [31:0] mem_address;
    wire mem_write_enable;
   
   //reg [31:0] display_value;

    reg execute_delayed;
    reg [3:0] dst_reg_addr_delayed;
    reg op_select_delayed;
  //wire [31:0] base,display_value;
    
    wire [31:0] sign_extended_offset;
    assign sign_extended_offset = {{16{offset[15]}}, offset};
    
    assign mem_address = base + sign_extended_offset;
   
    
    assign mem_write_data = data;
    assign mem_write_enable = op_select & execute;
   
    // ========== IP BRAM INSTANCE ==========
    
    bram_ip_wrapper data_mem (
        .clka(clk),
      //   .rsta(reset),
        .ena(1'b1),                    // Always enabled
        .wea(mem_write_enable),        // Write enable
        .addra(mem_address[9:0]),      // 10-bit address for 1024 words
        .dina(mem_write_data),         // Write data
        .douta(mem_read_data)          // Read data
    );
   
    always @(posedge clk) begin
        if (reset) begin
            execute_delayed <= 0;
            dst_reg_addr_delayed <= 0;
            op_select_delayed <= 0;
        end else begin
            execute_delayed <= execute;
           // dst_reg_addr_delayed <= dst_reg_addr;
            op_select_delayed <= op_select;
        end
    end
   assign we = execute && !op_select;

endmodule
