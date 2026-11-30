// dark_channel_top.v
// Dark channel: min(R,G,B) per pixel, then 15x15 minimum filter (separable:
// vertical stage then horizontal stage). Q0.12 unsigned in and out.
// Output is bit-exact to scipy.ndimage.minimum_filter(size=15, mode='reflect')
// applied to the per-pixel RGB minimum.

module dark_channel_top #(
    parameter IMG_WIDTH   = 1920,
    parameter IMG_HEIGHT  = 1080,
    parameter PIXEL_WIDTH = 12
)(
    input                         clk,
    input                         rst_n,
    input  [PIXEL_WIDTH-1:0]      pix_r,
    input  [PIXEL_WIDTH-1:0]      pix_g,
    input  [PIXEL_WIDTH-1:0]      pix_b,
    input                         pix_valid,
    output [PIXEL_WIDTH-1:0]      dark_out,
    output                        dark_valid,
    output [10:0]                 dark_row,
    output [10:0]                 dark_col
);

    wire [PIXEL_WIDTH-1:0] pmin;
    wire                   pmin_valid;

    rgb_min #(.PIXEL_WIDTH(PIXEL_WIDTH)) u_rgbmin (
        .clk(clk), .rst_n(rst_n),
        .r(pix_r), .g(pix_g), .b(pix_b), .valid_in(pix_valid),
        .min_out(pmin), .valid_out(pmin_valid)
    );

    wire [PIXEL_WIDTH-1:0] vmin;
    wire                   vmin_valid;

    vertical_min_stage #(
        .IMG_WIDTH(IMG_WIDTH), .IMG_HEIGHT(IMG_HEIGHT), .PIXEL_WIDTH(PIXEL_WIDTH)
    ) u_vert (
        .clk(clk), .rst_n(rst_n),
        .pixel_in(pmin), .pixel_in_valid(pmin_valid),
        .col_min_out(vmin), .col_min_valid(vmin_valid)
    );

    horizontal_min_stage #(
        .IMG_WIDTH(IMG_WIDTH), .IMG_HEIGHT(IMG_HEIGHT), .PIXEL_WIDTH(PIXEL_WIDTH)
    ) u_horz (
        .clk(clk), .rst_n(rst_n),
        .din(vmin), .din_valid(vmin_valid),
        .dout(dark_out), .dout_valid(dark_valid),
        .dout_row(dark_row), .dout_col(dark_col)
    );

endmodule