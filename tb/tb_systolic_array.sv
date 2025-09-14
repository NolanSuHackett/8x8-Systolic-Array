`timescale 1ns/1ps

module tb_systolic_array;

parameter bit_length = 8;
parameter array_width = 3;

logic clk;
logic reset_sys;
logic [bit_length-1:0] row_feed_a [0:array_width-1];
logic [bit_length-1:0] col_feed_b [0:array_width-1];
wire [2*bit_length + $clog2(array_width) - 1 : 0] output_matrix [0:array_width-1][0:array_width-1];

systolic_array #(
    .bit_length(bit_length),
    .array_width(array_width)
) uut (
    .clk(clk),
    .reset_sys(reset_sys),
    .row_feed_a(row_feed_a),
    .col_feed_b(col_feed_b),
    .output_matrix(output_matrix)
);


always #5 clk = ~clk;

always @(posedge clk) begin
  $display("\n--- output_matrix at time %0t ---", $time);
  for (int i = 0; i < array_width; i++) begin
    // print row i as a vector
    $write("row %0d: [", i);
    for (int j = 0; j < array_width; j++) begin
      // %0h = hex, %0d = decimal, %0b = binary
      $write(" %0d", output_matrix[i][j]);
    end
    $write(" ]\n");
  end
end

initial begin



    $dumpfile ("tb_systolic_array.vcd");
    $dumpvars (0, tb_systolic_array);

    clk = 0;
    reset_sys = 1; #10;
    reset_sys = 0;

    // Cycle 1 (k=0 diagonal): [5,0,0], [6,0,0]
    row_feed_a[0] = 5; row_feed_a[1] = 0; row_feed_a[2] = 0;
    col_feed_b[0] = 6; col_feed_b[1] = 0; col_feed_b[2] = 0;
    #10;    
    // Cycle 2 (k=1): [2,0,0], [4,1,0]
    row_feed_a[0] = 2; row_feed_a[1] = 0; row_feed_a[2] = 0;
    col_feed_b[0] = 4; col_feed_b[1] = 1; col_feed_b[2] = 0;
    #10;    
    // Cycle 3 (k=2): [9,7,3], [2,9,3]
    row_feed_a[0] = 9; row_feed_a[1] = 7; row_feed_a[2] = 3;
    col_feed_b[0] = 2; col_feed_b[1] = 9; col_feed_b[2] = 3;
    #10;    
    // Cycle 4 (k=3): [0,4,8], [0,5,0]
    row_feed_a[0] = 0; row_feed_a[1] = 4; row_feed_a[2] = 8;
    col_feed_b[0] = 0; col_feed_b[1] = 5; col_feed_b[2] = 0;
    #10;    
    // Cycle 5 (k=4): [0,0,1], [0,0,8]
    row_feed_a[0] = 0; row_feed_a[1] = 0; row_feed_a[2] = 1;
    col_feed_b[0] = 0; col_feed_b[1] = 0; col_feed_b[2] = 8;
    #10;    
    // final clear (optional)
    for (int i = 0; i < array_width; i++) begin
      row_feed_a[i] = 0;
      col_feed_b[i] = 0;
    end
    #30;




    $finish;
end
endmodule