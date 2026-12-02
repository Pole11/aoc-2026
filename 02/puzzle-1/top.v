`timescale 1ns/1ps
`include "colors.vh"

module top (
    // Inputs
    input wire clk,
    input wire rst,

    input wire [2:0] char,

    // Outputs
    output reg [31:0] dis
);

// Internal signals
reg [2:0] prev_char;
// 6x6 constant matrix indexed by colors: mat[x][y], e.g. mat[`R][`G]
// Each entry holds a value from 0 to 6 (3 bits). Read-only (ROM).
reg [2:0] mat [0:5][0:5];

initial begin
    mat[`R][`R] = 3'd6; mat[`R][`O] = 3'd1; mat[`R][`Y] = 3'd2; mat[`R][`G] = 3'd3; mat[`R][`B] = 3'd4; mat[`R][`V] = 3'd5;
    mat[`O][`R] = 3'd5; mat[`O][`O] = 3'd6; mat[`O][`Y] = 3'd1; mat[`O][`G] = 3'd2; mat[`O][`B] = 3'd3; mat[`O][`V] = 3'd4;
    mat[`Y][`R] = 3'd4; mat[`Y][`O] = 3'd5; mat[`Y][`Y] = 3'd6; mat[`Y][`G] = 3'd1; mat[`Y][`B] = 3'd2; mat[`Y][`V] = 3'd3;
    mat[`G][`R] = 3'd3; mat[`G][`O] = 3'd4; mat[`G][`Y] = 3'd5; mat[`G][`G] = 3'd6; mat[`G][`B] = 3'd1; mat[`G][`V] = 3'd2;
    mat[`B][`R] = 3'd2; mat[`B][`O] = 3'd3; mat[`B][`Y] = 3'd4; mat[`B][`G] = 3'd5; mat[`B][`B] = 3'd6; mat[`B][`V] = 3'd1;
    mat[`V][`R] = 3'd1; mat[`V][`O] = 3'd2; mat[`V][`Y] = 3'd3; mat[`V][`G] = 3'd4; mat[`V][`B] = 3'd5; mat[`V][`V] = 3'd6;
end

// Logic
always @(posedge clk) begin
    if (rst) begin
        prev_char <= 3'd0;
        dis <= 32'd0;
    end else begin
        prev_char <= char;

        dis <= dis + mat[prev_char][char];
    end
end

endmodule
