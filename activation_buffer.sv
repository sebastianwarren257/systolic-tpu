module activation_buffer #(parameter N = 4)(
    input Clk,
    input reset,
    output wire signed[N-1:0][7:0] activ_out,
    input [1:0]cycle_count,
    input [1:0]tile_row,
    input [1:0]tile_col,
    input signed [31:0]activ_in,
    input [5:0]address,
    input wri_en
);
    reg signed[7:0] activ_array [255:0];
    genvar i;
    wire [3:0]matrix_row = tile_row * N;
    wire [3:0]matrix_col = tile_col * N;
    wire [3:0] activ_array_row = matrix_row+cycle_count;
    generate
        for(i=0; i<N; i++) begin
            assign activ_out[i] = activ_array[(matrix_row + cycle_count) * 16 + matrix_col + i];
        end
    endgenerate
    always_ff @(posedge Clk) begin
        if (wri_en)begin
            for(int k = 0; k<N; k++)begin
                activ_array[address*4 + k] <= activ_in[8*k +: 8];
            end
        end
    end

endmodule