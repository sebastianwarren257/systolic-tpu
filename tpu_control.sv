module tpu_control #(parameter N =4)(
    input Clk,
    input reset,
    input start,
    output reg done,
    output reg load_phase,
    output reg acc_wri_en,
    output reg [1:0] cycle_count,
    output reg [1:0] i,j,k,
    output reg feedback_en
);
    reg [3:0] compute_counter;
    localparam IDLE = 0, LOAD_W = 1, COMPUTE = 2, STORE = 3, DONE = 4;
    reg [2:0]state, nextstate;
    always_ff @(posedge Clk) begin
        if(reset)begin 
            state <= IDLE;
            i <= 0; j <= 0; k <= 0;
            cycle_count <= 0;
            compute_counter <= 1;
        end
        else state <= nextstate;
        if(state == LOAD_W) begin
            cycle_count <= cycle_count + 1;
        end
        if(state == COMPUTE) begin
            compute_counter <= compute_counter + 1;
            if(compute_counter <= 4 || compute_counter >= 8) begin
                cycle_count <= cycle_count + 1;
            end
            if(compute_counter==7)begin
                cycle_count <= 0;
            end
        end
        if(state == STORE && nextstate != STORE) begin
            i <= i + 1;
            if(i == N-1) begin
                i <= 0;
                j <= j + 1;
                if(j == N-1) begin
                    j <= 0;
                    k <= k + 1;
                end
            end
        end
        if(nextstate != state) begin
            cycle_count <= 0;
            compute_counter <= 1;
        end
    end

    always_comb begin
        nextstate = state;
        load_phase = 0;
        acc_wri_en = 0;
        done = 0;
        feedback_en = 0;
        case(state)
            IDLE: begin
                if(start) nextstate = LOAD_W;
            end
            LOAD_W: begin
                load_phase = 1;
                if(cycle_count == N-1) nextstate = COMPUTE;
                else begin
                    nextstate = LOAD_W;
                end
            end
            COMPUTE: begin
                if(k > 0) feedback_en = 1;
                load_phase = 0;
                if(compute_counter >= 8) begin
                    acc_wri_en = 1;
                end
                if(compute_counter == 3*N - 1) begin
                    nextstate = STORE;
                end
            end
            STORE: begin
                //acc_wri_en = 1;
                //if(cycle_count == N-1) begin
                    if(i == N-1)begin
                        if(k == N-1 && j == N-1)begin
                            nextstate = DONE;
                        end else nextstate = LOAD_W;
                    end else nextstate = COMPUTE;
                //end
            end
            DONE: begin
                done = 1;
            end
            default: nextstate = IDLE;
        endcase
    end

endmodule