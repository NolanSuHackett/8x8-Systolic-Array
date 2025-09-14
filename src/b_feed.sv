`timescale 1ns/1ps

module b_feed #(
    parameter bit_length = 8,
    parameter array_width = 8
)(
    input logic clk,
    input logic reset_b_feed,
    input logic [bit_length-1:0] matrix_b [0:array_width-1][0:array_width-1],
    output logic [bit_length-1:0] b_feed_array [0:array_width-1]
);

    // Variables for feed cycles
    logic [$clog2(array_width):0] diagcnt_b;
    logic [1:0] phase_b; // phase 0 = north west half, 1 = south east, 2=done 
    
    // CRITICAL FIX: Move these outside as module-level signals
    logic signed [(array_width)+1:0] rowptr_b, colptr_b;
    logic [(array_width):0] idxtracker_b;

    // Feed Procedure for matrix B
    always_ff @(posedge clk or posedge reset_b_feed) begin
        if (reset_b_feed) begin
            diagcnt_b <= 0;
            phase_b <= 0;

            for (int k = 0; k < array_width; k++) begin
                b_feed_array[k] <= '0;
            end
        end 
        else begin
            for (int k = 0; k < array_width; k++) begin
                b_feed_array[k] <= '0;
            end

            if (phase_b == 0) begin
                // Use BLOCKING assignments for loop calculations
                idxtracker_b = 0;
                colptr_b = 0;
                rowptr_b = diagcnt_b;

                for (int pass = 0; pass < array_width; pass++) begin
                    if (rowptr_b >= 0 && rowptr_b < array_width &&
                        colptr_b >= 0 && colptr_b < array_width &&
                        idxtracker_b < array_width) begin
                        b_feed_array[idxtracker_b] <= matrix_b[rowptr_b][colptr_b];
                    end
                    // Use BLOCKING assignments
                    colptr_b = colptr_b + 1;
                    rowptr_b = rowptr_b - 1;
                    idxtracker_b = idxtracker_b + 1;
                end
            
                if (diagcnt_b < array_width-1) begin
                    diagcnt_b <= diagcnt_b + 1;
                end
                else begin
                    phase_b <= 1;
                    diagcnt_b <= 0;
                end
            end
            else if (phase_b == 1) begin
                // Use BLOCKING assignments
                idxtracker_b = array_width - 1;
                colptr_b = array_width - 1;
                rowptr_b = diagcnt_b + 1;
                
                for (int pass = 0; pass < array_width; pass++) begin
                    if (rowptr_b >= 0 && rowptr_b < array_width &&
                        colptr_b >= 0 && colptr_b < array_width &&
                        idxtracker_b < array_width) begin
                        b_feed_array[idxtracker_b] <= matrix_b[rowptr_b][colptr_b];
                    end
                    // Use BLOCKING assignments
                    rowptr_b = rowptr_b + 1;
                    colptr_b = colptr_b - 1;
                    idxtracker_b = idxtracker_b - 1;
                end
                
                if (diagcnt_b < array_width - 2) begin
                    diagcnt_b <= diagcnt_b + 1;
                end
                else begin
                    phase_b <= 2;
                end
            end
        end
    end

endmodule