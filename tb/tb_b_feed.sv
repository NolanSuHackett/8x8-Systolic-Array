`timescale 1ns/1ps

module tb_b_feed;
  parameter bit_length  = 8;
  parameter array_width = 3;

  // these need to be regs if you drive them procedurally:
  reg                          clk;
  reg                          reset_b_feed;
  reg  [bit_length-1:0]        matrix_b     [0:array_width-1][0:array_width-1];
  wire [bit_length-1:0]        b_feed_array [0:array_width-1];

  // pre-declare your integers for loops
  integer i, j, c;

  b_feed #(
    .bit_length(bit_length),
    .array_width(array_width)
  ) uut (
    .clk(clk),
    .reset_b_feed(reset_b_feed),
    .matrix_b(matrix_b),
    .b_feed_array(b_feed_array)
  );

  // toggle clock every 5 ns
  always #5 clk = ~clk;

  // on each clock, print the feed array
  always @(posedge clk) begin
    $write("[%0t] b_feed_array = ", $time);
    for (i = 0; i < array_width; i = i + 1) begin
      $write("%0d ", b_feed_array[i]);
    end
    $write("\n");
  end

  initial begin
    $dumpfile("tb_b_feed.vcd");
    $dumpvars(0, tb_b_feed);

    // initialize matrix, clock, and reset
    clk = 0;
    reset_b_feed = 1; 
    c = 1;


    #10;
    reset_b_feed = 0;
    for (i = 0; i < array_width; i = i + 1) begin
      for (j = 0; j < array_width; j = j + 1) begin
        matrix_b[i][j] = c;
        c = c + 1;
      end
    end

    
    #100;
    $finish;
  end

endmodule
