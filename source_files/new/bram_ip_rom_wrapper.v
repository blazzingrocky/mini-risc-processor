`timescale 1ns / 1ps
module bram_ip_rom_wrapper(
    input wire clka,
    input wire ena,
    input wire [9:0] addra,
    output wire [31:0] douta
);

    
    blk_mem_gen_1 bram_ip (
        .clka(clka),
        .ena(ena),
        .addra(addra),
        .douta(douta)
    );

endmodule