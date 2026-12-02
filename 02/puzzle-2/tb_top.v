`timescale 1ns/1ps
`include "colors.vh"

module tb_top;

// For Testbench signals and variables
integer fd;
integer value;
integer result;

// Inputs
reg tb_clk;
reg tb_rst;
reg tb_valid;
reg [2:0] tb_char;

// Outputs
wire [31:0] tb_dis;

// Device Under Test (DUT)
top uut (
    // Connect inputs
    .clk(tb_clk),
    .rst(tb_rst),
    .valid(tb_valid),
    .char(tb_char),

    // Connect outputs
    .dis(tb_dis)
);

// Clock generation: 100 MHz
initial tb_clk = 0;
always #5 tb_clk = ~tb_clk;

// Simulation
initial begin
    // Initialize inputs
    tb_rst = 1;
    tb_valid = 0;
    tb_char = 0;

    // Hold reset for 2 clock cycles
    repeat (2) @(negedge tb_clk);

    // Read input from input.txt and send them to the DUT
    fd = $fopen("input.txt", "r");

    if (fd == 0) begin
        $display("ERROR: Cannot open input.txt");
        $finish;
    end

    while (!$feof(fd)) begin
        result = $fscanf(fd, "%c", value);

        if (result == 1) begin
            @(negedge tb_clk);
            tb_rst = 0;
            tb_valid = 1;
            case (value)
                "r": tb_char = `R;
                "o": tb_char = `O;
                "y": tb_char = `Y;
                "g": tb_char = `G;
                "b": tb_char = `B;
                "v": tb_char = `V;
                default: tb_valid = 0; // skip newline / other chars
            endcase
        end
    end

    $fclose(fd);

    // Let the last character be counted
    @(negedge tb_clk);
    tb_valid = 0;

    // Display results
    $display("Simulation results: %0d", tb_dis);

    // Finish simulation
    #100;
    $finish;
end

// Waveform generation
initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_top);
end

// Monitor signals
// initial begin
//     $monitor(
//         "Time=%0t | rst=%b | num=%0d | mul=%0d",
//         $time,
//         tb_rst,
//         tb_num,
//         tb_mul
//     );
// end

endmodule