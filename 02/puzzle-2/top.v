`timescale 1ns/1ps
`include "colors.vh"

module top (
    // Inputs
    input wire clk,
    input wire rst,

    input wire       valid, // high when char holds a real instruction
    input wire [2:0] char,

    // Outputs
    output reg [31:0] dis
);

// Internal signals
reg [31:0] count [0:5]; // how many times each color appears
reg [31:0] total;       // total number of instructions
integer i;

// Logic: just count the colors
always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < 6; i = i + 1)
            count[i] <= 32'd0;
        total <= 32'd0;
    end else if (valid) begin
        count[char] <= count[char] + 1;
        total       <= total + 1;
    end
end

// The best order is always r, v, b, g, y, o (backwards around the cycle).
// Inside a group every step costs 6; moving to the next present group
// k steps back costs 6 - k. Summing up, the steps "lost" add up to how far
// back the last present color is:
//   dis = 6 * total - (backward position of the last present color)
// with positions r=0, v=1, b=2, g=3, y=4, o=5
always @(*) begin
    if      (count[`O] != 0) dis = 6 * total - 5;
    else if (count[`Y] != 0) dis = 6 * total - 4;
    else if (count[`G] != 0) dis = 6 * total - 3;
    else if (count[`B] != 0) dis = 6 * total - 2;
    else if (count[`V] != 0) dis = 6 * total - 1;
    else                     dis = 6 * total;
end

endmodule
