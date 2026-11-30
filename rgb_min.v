`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 14:50:50
// Design Name: 
// Module Name: rgb_min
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


module rgb_min #(
    parameter PIXEL_WIDTH = 12 
    )(
    
        input                        clk,
        input                        rst_n,
        input [PIXEL_WIDTH-1:0]      r,
        input [PIXEL_WIDTH-1:0]      g,
        input [PIXEL_WIDTH-1:0]      b,
        input                        valid_in,
        output reg[PIXEL_WIDTH-1:0]  min_out,
        output reg                   valid_out

    );
    
    wire [PIXEL_WIDTH-1:0] m_rg  = (r<g)       ?r      :g ;
    wire [PIXEL_WIDTH-1:0] m_rgb = (m_rg<b)  ?m_rg :b ;
    
    always @(posedge clk or negedge rst_n)begin 
            if(!rst_n)begin
                min_out   <= {PIXEL_WIDTH{1'b0}};
                valid_out <= 1'b0;
            end else begin
                valid_out   <= valid_in ;
                if(valid_in)
                    min_out <= m_rgb;
                end    
            end
    
endmodule
