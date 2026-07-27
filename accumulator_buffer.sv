module accumulator_buffer #(parameter N = 4)( //need de-skewed output have to add in top level later.
    input Clk,
    input reset,
    input signed [N-1:0][31:0] psum_in,
    input [1:0] tile_row,
    input [1:0] tile_col,
    input [1:0]cycle_count,
    output wire signed [N-1:0][31:0] accumulator_out,
    input wri_en
);
    reg signed[31:0] accumulator_array [255:0];
    genvar i;
    wire [3:0]matrix_row = tile_row * N;
    wire [3:0]matrix_col = tile_col * N;
    wire [3:0] acc_row = matrix_row+cycle_count;
    generate
        for(i=0; i<N; i++) begin
            assign accumulator_out[i] = accumulator_array[acc_row * 16 + matrix_col + i];
        end
    endgenerate
    always_ff @(posedge Clk) begin
        if (wri_en)begin
            for(int k = 0; k<N; k++)begin
                accumulator_array[acc_row * 16 + matrix_col + k] <= psum_in[k];
            end
        end
    end

endmodule