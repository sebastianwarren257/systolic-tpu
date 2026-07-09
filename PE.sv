module PE(
    input Clk,
    input reset,
    input load_phase,
    input wire signed[7:0] weight_in,
    input wire signed[7:0] activ_in,
    input wire signed[31:0] psum_in,
    output reg signed[7:0] activ_out,
    output reg signed[31:0] psum_out,
    output reg signed[7:0] weight_out
);
    reg signed[7:0] weight;
    always_ff @(posedge Clk) begin
        if(reset) begin
            activ_out <= 8'b0;
            psum_out <= 32'b0;
            weight_out <= 8'b0;
            weight <= 8'b0;
        end else begin
            if(load_phase) begin
                weight <= weight_in;
                weight_out <= weight_in;
                psum_out <= 32'b0;
                activ_out <= 8'b0;
            end else begin
                psum_out <= (weight * activ_in) + psum_in;
                activ_out <= activ_in;
                weight_out <= 8'b0;
            end
        end
    end

endmodule