`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.11.2026 12:46:02
// Design Name: 
// Module Name: min_tree16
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


module min_tree16 #(
    parameter WIDTH = 12  
    )(
        input [16*WIDTH-1:0] in_flat,
        output [WIDTH-1:0] min_out
    );
    
    wire [WIDTH-1:0] stage1[7:0];
    wire [WIDTH-1:0] stage2[3:0];
    wire [WIDTH-1:0] stage3[1:0];
    
    genvar i;
    
    generate
        for(i=0; i<8; i=i+1) begin : LEVEL1 
            min2 #(.WIDTH(WIDTH)) u_min2 (
                .a       (in_flat [(16-2*i)*WIDTH-1 -: WIDTH]),
                .b       (in_flat [(15-2*i)*WIDTH-1 -: WIDTH]),
                .min_out (stage1[i])
            );
        end 
        
    endgenerate
    
    generate
        for(i=0; i<4; i=i+1) begin : LEVEL2 
            min2 #(.WIDTH(WIDTH)) u_min2 (
                .a       (stage1[2*i]),
                .b       (stage1[2*i+1]),
                .min_out (stage2[i])
            );
        end
    endgenerate
    
    generate
        for(i=0; i<2; i=i+1) begin : LEVEL3 
            min2 #(.WIDTH(WIDTH)) u_min2 (
                .a       (stage2[2*i]),
                .b       (stage2[2*i+1]),
                .min_out (stage3[i])
            );
        end
    endgenerate
    
    min2 #(.WIDTH(WIDTH)) u_min2_final (
        .a       (stage3[0]),
        .b       (stage3[1]),
        .min_out (min_out)
        
    );
            
endmodule
