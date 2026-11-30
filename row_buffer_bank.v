`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.11.2026 19:42:55
// Design Name: 
// Module Name: row_buffer_bank
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module row_buffer_bank #(
    parameter IMG_WIDTH = 1920,
    parameter PIXEL_WIDTH = 12,
    parameter ADDR_W      = 11,
    parameter NUM_BANKS   = 15,
    parameter SEL_W       = 4
    
    )(
    
    input                   clk,
    input                   wr_en,
    input [SEL_W-1:0]       wr_bank,
    input [ADDR_W-1:0]      wr_col,
    input [PIXEL_WIDTH-1:0] wr_data,
    input  [ADDR_W-1:0]     rd_col,
    input [NUM_BANKS*SEL_W-1:0] rd_bank_sel_flat,
    input [NUM_BANKS*PIXEL_WIDTH-1:0] tap_out_flat
    
    );
    
    wire [NUM_BANKS*PIXEL_WIDTH-1:0] bank_dout_flat;
 
    genvar b;
    generate
        for (b = 0; b < NUM_BANKS; b = b + 1) begin : BANK
            sync_ram #(
                .DATA_W (PIXEL_WIDTH),
                .DEPTH  (IMG_WIDTH),
                .ADDR_W (ADDR_W)
            ) u_ram (
                .clk   (clk),
                .we    (wr_en && (wr_bank == b)),
                .waddr (wr_col),
                .wdata (wr_data),
                .raddr (rd_col),
                .rdata (bank_dout_flat[b*PIXEL_WIDTH +: PIXEL_WIDTH])
            );
        end
    endgenerate
 
    reg [NUM_BANKS*SEL_W-1:0] sel_d1;
    always @(posedge clk)
        sel_d1 <= rd_bank_sel_flat;
 
    genvar t;
    generate
        for (t = 0; t < NUM_BANKS; t = t + 1) begin : TAP
            assign tap_out_flat[t*PIXEL_WIDTH +: PIXEL_WIDTH] =
                bank_dout_flat[sel_d1[t*SEL_W +: SEL_W]*PIXEL_WIDTH +: PIXEL_WIDTH];
        end
    endgenerate
 
endmodule
