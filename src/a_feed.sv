`timescale 1ns/1ps

module a_feed #(
    parameter bit_length = 8,
    parameter array_width = 8
)(
    input logic clk,
    input logic reset_a_feed,
    input logic [bit_length-1:0] matrix_a [0:array_width-1][0:array_width-1],
    output logic [bit_length-1:0] a_feed_array [0:array_width-1]
);

    // Variables for feed cycles
    logic [$clog2(array_width):0] diagcnt_a;
    logic [1:0] phase_a;
    
    // Temporary calculation variables - these will be used with blocking assignments
    logic signed [(array_width)+1:0] rowptr_a, colptr_a;
    logic [(array_width):0] idxtracker_a;

    // Feed Procedure for matrix A
    always_ff @(posedge clk or posedge reset_a_feed) begin
        if (reset_a_feed) begin
            diagcnt_a <= 0;
            phase_a <= 0;
            
            for (int k = 0; k < array_width; k++) begin
                a_feed_array[k] <= '0;
            end
        end 
        else begin
            for (int k = 0; k < array_width; k++) begin
                a_feed_array[k] <= '0;
            end

            if (phase_a == 0) begin
                // Use BLOCKING assignments for loop calculations
                idxtracker_a = 0;
                colptr_a = diagcnt_a;
                rowptr_a = 0;

                for (int pass = 0; pass < array_width; pass++) begin
                    if (colptr_a >= 0 && colptr_a < array_width && 
                        rowptr_a >= 0 && rowptr_a < array_width &&
                        idxtracker_a < array_width) begin
                        a_feed_array[idxtracker_a] <= matrix_a[rowptr_a][colptr_a];
                    end
                    // Use BLOCKING assignments to update for next iteration
                    colptr_a = colptr_a - 1;
                    rowptr_a = rowptr_a + 1;
                    idxtracker_a = idxtracker_a + 1;
                end

                if (diagcnt_a < array_width-1) begin
                    diagcnt_a <= diagcnt_a + 1;
                end
                else begin
                    phase_a <= 1;
                    diagcnt_a <= 0;
                end
            end
            else if (phase_a == 1) begin
                // Use BLOCKING assignments for loop calculations
                idxtracker_a = array_width - 1;
                colptr_a = diagcnt_a + 1;
                rowptr_a = array_width - 1;
                
                for (int pass = 0; pass < array_width; pass++) begin
                    if (colptr_a >= 0 && colptr_a < array_width && 
                        rowptr_a >= 0 && rowptr_a < array_width &&
                        idxtracker_a < array_width) begin
                        a_feed_array[idxtracker_a] <= matrix_a[rowptr_a][colptr_a];
                    end
                    // Use BLOCKING assignments
                    rowptr_a = rowptr_a - 1;
                    colptr_a = colptr_a + 1;
                    idxtracker_a = idxtracker_a - 1;
                end
                
                if (diagcnt_a < array_width - 2) begin
                    diagcnt_a <= diagcnt_a + 1;
                end
                else begin
                    phase_a <= 2;
                end
            end
        end
    end

endmodule