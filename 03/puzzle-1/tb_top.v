`timescale 1ns/1ps

module tb_top;

// For Testbench signals and variables
integer fd;
integer ch;
integer next_ch;

// Inputs
reg tb_clk;
reg tb_rst;
reg tb_is_tree;
reg tb_valid;
reg tb_last;

// Outputs
wire tb_ready;
wire [31:0] tb_res;

// Device Under Test (DUT)
top uut (
    // Connect inputs
    .clk(tb_clk),
    .rst(tb_rst),
    .is_tree(tb_is_tree),
    .valid(tb_valid),
    .last(tb_last),

    // Connect outputs
    .ready(tb_ready),
    .count(tb_res)
);

// Clock generation: 100 MHz
initial tb_clk = 0;
always #5 tb_clk = ~tb_clk;

// Simulation
initial begin
    // Initialize inputs
    tb_rst = 1;
    tb_is_tree = 0;
    tb_valid = 0;
    tb_last = 0;

    // Hold reset for 2 clock cycles
    repeat (2) @(negedge tb_clk);
    tb_rst = 0;

    // Read input from input.txt and send it to the DUT, one cell per clock
    fd = $fopen("input.txt", "r");

    if (fd == 0) begin
        $display("ERROR: Cannot open input.txt");
        $finish;
    end

    ch = $fgetc(fd);
    while (ch != -1) begin
        // Look ahead to the next cell (skipping newlines) to know if this is the last one
        next_ch = $fgetc(fd);
        while (next_ch == "\n" || next_ch == "\r")
            next_ch = $fgetc(fd);

        if (ch != "\n" && ch != "\r") begin
            tb_is_tree = (ch == "#");
            tb_valid = 1;
            tb_last = (next_ch == -1);
            @(negedge tb_clk);
        end

        ch = next_ch;
    end

    tb_valid = 0;
    tb_last = 0;
    $fclose(fd);

    // Wait for the DUT to finish computing
    @(posedge uut.compute_done);

    // Display results
    $display("Simulation results: %0d", tb_res);

    // Finish simulation
    #100;
    $finish;
end

// Waveform generation
initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_top);
end

endmodule
