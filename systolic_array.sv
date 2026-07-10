module systolic_array #(parameter N = 4)(
    input Clk,
    input reset,
    input load_phase,
    input wire signed[N-1:0][7:0] weight_in,
    input wire signed[N-1:0][7:0] activ_in,
    input wire signed[N-1:0][31:0] psum_in,
    output wire signed[N-1:0][31:0] psum_out
);
    wire signed[7:0] weight_array [N][N+1];
    wire signed[31:0] psum_array [N+1][N];
    wire signed[7:0] activ_array [N][N+1];
    genvar i, j;
    generate
        for(i=0; i<N; i++) begin: genrow
            assign activ_array[i][0] = activ_in[i];
            assign weight_array[i][0] = weight_in[i];
        end
        for(j=0; j<N; j++) begin: gencol
            assign psum_array[0][j] = psum_in[j];
        end
    genvar x, y;
        for(x=0; x<N; x++) begin : row
            for(y=0;y<N;y++) begin : column
                PE pe_inst(
                    .Clk(Clk),
                    .reset(reset),
                    .load_phase(load_phase),
                    .weight_in(weight_array[x][y]),
                    .activ_in(activ_array[x][y]),
                    .psum_in(psum_array[x][y]),
                    .weight_out(weight_array[x][y+1]),
                    .activ_out(activ_array[x][y+1]),
                    .psum_out(psum_array[x+1][y])
                );
            end
        end
        for(x=0; x<N; x++) begin : finalcol
            assign psum_out[x] = psum_array[N][x];
        end
    endgenerate
endmodule