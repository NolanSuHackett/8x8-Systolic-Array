`timescale 1ns/1ps

module tb_top_systolic;

parameter bit_length = 8;
parameter array_width = 3;

// Defining Controlled inputs for the testbench
reg clk;
reg reset_top;
logic [bit_length-1:0] matrix_a [0:array_width-1][0:array_width-1];
logic [bit_length-1:0] matrix_b [0:array_width-1][0:array_width-1];

// defining output for the testbench
wire [2*bit_length + $clog2(array_width) - 1 : 0] output_matrix [0:array_width-1][0:array_width-1];

top_systolic #(
    .bit_length(bit_length),
    .array_width(array_width)
) uut (
    .clk(clk),
    .reset_top(reset_top),
    .matrix_a(matrix_a),
    .matrix_b(matrix_b),
    .output_matrix(output_matrix)
);

always #5 clk = ~clk;

// Display feeds and output
always @(posedge clk) begin
    $display("\n--- Top Systolic Array at time %0t ---", $time);
    
    // Show the feed arrays
    $write("row_feed = [");
    for (int i = 0; i < array_width; i++) begin
        $write(" %0d", uut.row_to_sys[i]);
    end
    $write(" ] | col_feed = [");
    for (int i = 0; i < array_width; i++) begin
        $write(" %0d", uut.col_to_sys[i]);
    end
    $write(" ]\n");
    
    // Show output matrix
    for (int i = 0; i < array_width; i++) begin
        $write("row %0d: [", i);
        for (int j = 0; j < array_width; j++) begin
            $write(" %0d", output_matrix[i][j]);
        end
        $write(" ]\n");
    end
    
    // Show feed states
    $display("  Feed States: A(phase:%0d, diag:%0d) B(phase:%0d, diag:%0d)", 
             uut.row_feed.phase_a, uut.row_feed.diagcnt_a,
             uut.col_feed.phase_b, uut.col_feed.diagcnt_b);
end

initial begin
    $dumpfile("tb_top_systolic.vcd");
    $dumpvars(0, tb_top_systolic);

    clk = 0;
    reset_top = 1;
    
    // Initialize matrices
    matrix_a[0][0] = 12; matrix_a[0][1] =  5; matrix_a[0][2] = 19;
    matrix_a[1][0] =  7; matrix_a[1][1] = 14; matrix_a[1][2] =  3;
    matrix_a[2][0] =  8; matrix_a[2][1] =  6; matrix_a[2][2] = 10;

    matrix_b[0][0] =  4; matrix_b[0][1] =  1; matrix_b[0][2] = 17;
    matrix_b[1][0] = 13; matrix_b[1][1] = 11; matrix_b[1][2] =  9;
    matrix_b[2][0] =  2; matrix_b[2][1] = 16; matrix_b[2][2] =  0;
    
    // Hold reset for a few cycles
    repeat(1) @(posedge clk);
    
    // Release reset
    reset_top = 0;
    
    // Run simulation
    #100;
    
    $display("\n========== SIMULATION COMPLETE ==========");
    $finish;
end

endmodule