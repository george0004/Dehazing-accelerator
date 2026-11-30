`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 14:39:35
// Design Name: 
// Module Name: reflect_index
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


module reflect_index #(
    parameter N = 1080,
    parameter IDX_WIDTH = 13
)(  
    input signed [IDX_WIDTH-1:0] idx_in,
    output reg signed [IDX_WIDTH-1:0] idx_out   

    );
    
    always @(*)begin
        if(idx_in < 0)
            idx_out = -idx_in - 1;
        else if (idx_in >= N)
            idx_out = (2*N) - idx_in - 1 ;
        else idx_out = idx_in ; 
    end
        
endmodule
