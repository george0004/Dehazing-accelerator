`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 12:33:29
// Design Name: 
// Module Name: min2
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


module min2 #(
    parameter WIDTH = 12
    )(
        input  [WIDTH-1:0] a,
        input  [WIDTH-1:0] b,
        output [WIDTH-1:0] min_out
        
    );
    
        assign min_out = (a<b)? a:b;
endmodule
