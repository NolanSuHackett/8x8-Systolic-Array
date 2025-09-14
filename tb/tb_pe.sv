`timescale 1ns/1ps


module tb_pe;

parameter bit_length = 8;
parameter array_width = 3;

logic clk;
logic reset_pe;
logic [bit_length-1:0] in_a;
logic [bit_length-1:0] in_b;
logic [bit_length-1:0] out_a;
logic [bit_length-1:0] out_b;
logic [2*bit_length + $clog2(array_width) - 1 : 0] current_value;

processing_element #(
    .bit_length(bit_length),
    .array_width(array_width)
) pe_instance(
    .clk(clk),
    .reset_pe(reset_pe),
    .in_a(in_a),
    .in_b(in_b),
    .out_a(out_a),
    .out_b(out_b),
    .current_value(current_value)
);

always #5 clk = ~clk;

initial begin
    $dumpfile ("tb_pe.vcd");
    $dumpvars (0, tb_pe);
    

    clk = 0;
    reset_pe = 1; #10;
    
    reset_pe = 0; 

    in_a = 5;
    in_b = 3;

    #10;
    in_a = 2;
    in_b = 2;
    #10

    $finish;
end
endmodule
