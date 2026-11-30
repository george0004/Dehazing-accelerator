`timescale 1ns/1ps
// Streams stage_in.hex through vertical_min_stage and compares with
// stage_golden.hex (1-D min down each column, reflect). Generate vectors with:
//   python3 gen_stage_vectors.py v <W> <H>
// After the last pixel the stage drains by itself (7 row-times), so the
// testbench just waits. HBLANK > 0 inserts idle cycles after each row.
module tb_vertical_min_stage;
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

    reg  [11:0] pixel_in;
    reg         pixel_in_valid;
    wire [11:0] col_min_out;
    wire        col_min_valid;

    integer i, out_count, errors, extra;

    vertical_min_stage #(
        .IMG_WIDTH(IMG_WIDTH), .IMG_HEIGHT(IMG_HEIGHT), .PIXEL_WIDTH(PIXEL_WIDTH)
    ) dut (
        .clk(clk), .rst_n(rst_n), .pixel_in(pixel_in), .pixel_in_valid(pixel_in_valid),
        .col_min_out(col_min_out), .col_min_valid(col_min_valid)
    );

    initial begin
        out_count = 0; errors = 0; extra = 0;
        $readmemh("stage_in.hex",     in_mem);
        $readmemh("stage_golden.hex", gold_mem);
        pixel_in = 0; pixel_in_valid = 0;
        repeat (5) @(posedge clk);
        #1 rst_n = 1'b1;
        repeat (3) @(posedge clk);
        #1;
        for (i = 0; i < NPIX; i = i + 1) begin
            pixel_in = in_mem[i];
            pixel_in_valid = 1'b1;
            @(posedge clk); #1;
            if (HBLANK != 0 && ((i % IMG_WIDTH) == IMG_WIDTH-1)) begin
                pixel_in_valid = 1'b0;
                repeat (HBLANK) begin @(posedge clk); #1; end
            end
        end
        pixel_in_valid = 1'b0;
        repeat (12*IMG_WIDTH + 200) @(posedge clk);
        $display("outputs=%0d (expected %0d) mismatches=%0d extra=%0d",
                 out_count, NPIX, errors, extra);
        if (errors == 0 && extra == 0 && out_count == NPIX)
            $display("tb_vertical_min_stage: PASS");
        else
            $display("tb_vertical_min_stage: FAIL");
        $finish;
    end

    always @(posedge clk) begin
        if (col_min_valid) begin
            if (out_count < NPIX) begin
                if (col_min_out !== gold_mem[out_count]) begin
                    errors = errors + 1;
                    if (errors <= 10)
                        $display("MISMATCH idx=%0d (row %0d col %0d): got %h exp %h",
                                 out_count, out_count / IMG_WIDTH, out_count % IMG_WIDTH,
                                 col_min_out, gold_mem[out_count]);
                end
            end else
                extra = extra + 1;
            out_count = out_count + 1;
        end
    end
endmodule