
`timescale 1ns/1ps

module processing_element #(
    parameter int bit_length = 8,
    parameter int array_width = 8
)(
    input  logic clk,
    input  logic reset_pe,
    input  logic [bit_length-1:0] in_a,
    input  logic [bit_length-1:0] in_b,
    output logic [bit_length-1:0] out_a,
    output logic [bit_length-1:0] out_b,
    output logic [2*bit_length + $clog2(array_width) - 1 : 0] current_value
);

    always_ff @(posedge clk or posedge reset_pe) begin

        if (reset_pe) begin
            current_value <= '0;
            out_a         <= '0;
            out_b         <= '0;
        end
        else begin
            current_value <= current_value + in_a * in_b;
            out_a <= in_a;
            out_b <= in_b;
        end
    end

endmodule
