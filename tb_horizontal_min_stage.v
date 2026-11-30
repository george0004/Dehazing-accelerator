`timescale 1ns/1ps
// Streams stage_in.hex through horizontal_min_stage and compares with
// stage_golden.hex (1-D min along each row, reflect). Also checks the
// row/col position tags. Generate vectors with:
//   python3 gen_stage_vectors.py h <W> <H>
// HBLANK > 0 inserts idle cycles after each row.
module tb_horizontal_min_stage;
    parameter IMG_WIDTH   = 64;
    parameter IMG_HEIGHT  = 48;
    parameter PIXEL_WIDTH = 12;
    parameter HBLANK      = 0;

    localparam NPIX = IMG_WIDTH * IMG_HEIGHT;

    reg clk = 1'b0;
    reg rst_n = 1'b0;
    always #5 clk = ~clk;

    reg [11:0] in_mem   [0:NPIX-1];
    reg [11:0] gold_mem [0:NPIX-1];

    reg  [11:0] din;
    reg         din_valid;
    wire [11:0] dout;
    wire        dout_valid;
    wire [10:0] dout_row, dout_col;

    integer i, out_count, errors, extra, pos_errs;

    horizontal_min_stage #(
        .IMG_WIDTH(IMG_WIDTH), .IMG_HEIGHT(IMG_HEIGHT), .PIXEL_WIDTH(PIXEL_WIDTH)
    ) dut (
        .clk(clk), .rst_n(rst_n), .din(din), .din_valid(din_valid),
        .dout(dout), .dout_valid(dout_valid), .dout_row(dout_row), .dout_col(dout_col)
    );

    initial begin
        out_count = 0; errors = 0; extra = 0; pos_errs = 0;
        $readmemh("stage_in.hex",     in_mem);
        $readmemh("stage_golden.hex", gold_mem);
        din = 0; din_valid = 0;
        repeat (5) @(posedge clk);
        #1 rst_n = 1'b1;
        repeat (3) @(posedge clk);
        #1;
        for (i = 0; i < NPIX; i = i + 1) begin
            din = in_mem[i];
            din_valid = 1'b1;
            @(posedge clk); #1;
            if (HBLANK != 0 && ((i % IMG_WIDTH) == IMG_WIDTH-1)) begin
                din_valid = 1'b0;
                repeat (HBLANK) begin @(posedge clk); #1; end
            end
        end
        din_valid = 1'b0;
        repeat (100) @(posedge clk);
        $display("outputs=%0d (expected %0d) mismatches=%0d position_errors=%0d extra=%0d",
                 out_count, NPIX, errors, pos_errs, extra);
        if (errors == 0 && pos_errs == 0 && extra == 0 && out_count == NPIX)
            $display("tb_horizontal_min_stage: PASS");
        else
            $display("tb_horizontal_min_stage: FAIL");
        $finish;
    end

    always @(posedge clk) begin
        if (dout_valid) begin
            if (out_count < NPIX) begin
                if (dout !== gold_mem[out_count]) begin
                    errors = errors + 1;
                    if (errors <= 10)
                        $display("MISMATCH idx=%0d (row %0d col %0d): got %h exp %h",
                                 out_count, dout_row, dout_col, dout, gold_mem[out_count]);
                end
                if (dout_row != (out_count / IMG_WIDTH) || dout_col != (out_count % IMG_WIDTH))
                    pos_errs = pos_errs + 1;
            end else
                extra = extra + 1;
            out_count = out_count + 1;
        end
    end
endmodule