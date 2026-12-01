`timescale 1ns/1ps

module top (
    // Inputs
    input wire clk,
    input wire rst,

    input wire [9:0] num, // inputs are from 0 to 999

    // Outputs
    output wire [30:0] mul // product of biggest frequency numbers
);

// Internal signals
// Array of registers to count occurrences of each number
reg [31:0] count [0:999]; // 1000 entries of 32 bits numbers
reg [31:0] max_count_1, max_count_2, max_count_3;
reg [9:0] most_frequent_num_1; // biggest frequency number
reg [9:0] most_frequent_num_2; // second biggest frequency number
reg [9:0] most_frequent_num_3; // third biggest frequency number
integer i;

// Logic
always @(posedge clk) begin
    if (rst) begin
        most_frequent_num_1 <= 10'd0;
        most_frequent_num_2 <= 10'd0;
        most_frequent_num_3 <= 10'd0;
        for (i = 0; i < 1000; i = i + 1)
            count[i] <= 0;

        max_count_1 <= 32'd0;
        max_count_2 <= 32'd0;
        max_count_3 <= 32'd0;
    
    end else begin
        // Increment the count for the received number
        count[num] <= count[num] + 1;

        // Find the three most frequent numbers
        if ((count[num] + 1) > max_count_1) begin
            max_count_1 <= count[num] + 1;

            if (num != most_frequent_num_1) begin
                max_count_3 <= max_count_2;
                max_count_2 <= max_count_1;

                most_frequent_num_3 <= most_frequent_num_2;
                most_frequent_num_2 <= most_frequent_num_1;
                most_frequent_num_1 <= num;
            end
        end else if ((count[num] + 1) > max_count_2) begin
            max_count_2 <= count[num] + 1;

            if (num != most_frequent_num_2) begin
                max_count_3 <= max_count_2;
                
                most_frequent_num_3 <= most_frequent_num_2;
                most_frequent_num_2 <= num;
            end
        end else if ((count[num] + 1) > max_count_3) begin
            max_count_3 <= count[num] + 1;

            if (num != most_frequent_num_3) begin
                most_frequent_num_3 <= num;
            end
        end
    end
end

assign mul = most_frequent_num_1 * most_frequent_num_2 * most_frequent_num_3; 

endmodule
