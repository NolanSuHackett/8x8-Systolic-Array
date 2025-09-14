`timescale 1ns/1ps

module systolic_array #(
    parameter int bit_length   = 8,
    parameter int array_width  = 8
)(
    input  logic                           clk,
    input  logic                           reset_sys,
    input  logic [bit_length-1:0]          row_feed_a [0:array_width-1],
    input  logic [bit_length-1:0]          col_feed_b [0:array_width-1],
    output wire [2*bit_length + $clog2(array_width)-1:0] output_matrix [0:array_width-1][0:array_width-1]
);

  // Make these nets, not regs, so PEs can drive them
  wire [bit_length-1:0] a_chain [0:array_width-1][0:array_width];
  wire [bit_length-1:0] b_chain [0:array_width][0:array_width-1];

  // --- feed the first column/row; zero on reset ---
  generate
    for (genvar i = 0; i < array_width; i++) begin
      // continuous assign with reset mux
      assign a_chain[i][0] = reset_sys ? '0 : row_feed_a[i];
      assign b_chain[0][i] = reset_sys ? '0 : col_feed_b[i];
    end
  endgenerate

  // --- instantiate all PEs; each PE must clear its internal state on reset ---
  generate
    for (genvar i = 0; i < array_width; i++) begin : ROW
      for (genvar j = 0; j < array_width; j++) begin : COL
        processing_element #(
          .bit_length (bit_length),
          .array_width(array_width)
        ) pe_inst (
          .clk          (clk),
          .reset_pe     (reset_sys),
          .in_a         (a_chain[i][j]),
          .in_b         (b_chain[i][j]),
          .out_a        (a_chain[i][j+1]),
          .out_b        (b_chain[i+1][j]),
          .current_value(output_matrix[i][j])
        );
      end
    end
  endgenerate

endmodule
