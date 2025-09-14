`timescale 1ns/1ps

module top_systolic #(
    parameter bit_length = 8,
    parameter array_width = 8
)(
    input  logic clk,
    input  logic reset_top,
    input  logic [bit_length-1:0] matrix_a [0:array_width-1][0:array_width-1],
    input  logic [bit_length-1:0] matrix_b [0:array_width-1][0:array_width-1],

    output wire [2*bit_length + $clog2(array_width) - 1 : 0] output_matrix [0:array_width-1][0:array_width-1]
);

    wire [bit_length-1:0] row_to_sys [0:array_width-1];
    wire [bit_length-1:0] col_to_sys [0:array_width-1];



    // ---------- a_feed Module ----------
    a_feed #(
        .bit_length(bit_length),
        .array_width(array_width)
    ) row_feed (
        .clk(clk),
        .reset_a_feed(reset_top),
        .matrix_a(matrix_a),
        .a_feed_array(row_to_sys)
    );

    // ---------- b_feed Module ----------
    b_feed #(
        .bit_length(bit_length),
        .array_width(array_width)
    ) col_feed (
        .clk(clk),
        .reset_b_feed(reset_top),
        .matrix_b(matrix_b),
        .b_feed_array(col_to_sys)
    );

    // ---------- systolic_array Module ----------
    systolic_array #(
        .bit_length(bit_length),
        .array_width(array_width)
    ) sysarray (
        .clk(clk),
        .reset_sys(reset_top),
        .row_feed_a(row_to_sys),
        .col_feed_b(col_to_sys),
        .output_matrix(output_matrix)
    );

endmodule