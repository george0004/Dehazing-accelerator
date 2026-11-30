`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.11.2026 19:30:50
// Design Name: 
// Module Name: sync_ram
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


module sync_ram #(

    parameter DATA_W = 12,
    parameter DEPTH  = 1080,
    parameter ADDR_W = 11

    )(
    
    input               clk,
    input               we,
    input [ADDR_W-1:0]  waddr,
    input [DATA_W-1:0]  wdata,
    input [ADDR_W-1:0]  raddr,
    output reg [DATA_W-1:0] rdata
        
    );
    
    reg [DATA_W-1:0] mem[0:DEPTH-1];
    
    always @(posedge clk )begin
        if(we)
            mem[waddr] <= wdata;
            rdata <= (we &&(waddr == raddr))? wdata : mem[raddr];
    end
    
endmodule
