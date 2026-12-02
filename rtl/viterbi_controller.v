// Viterbi Controller Module
module viterbi_controller (
    input wire clk,
    input wire rstn,
    input wire viterbi_enable,
    output reg start,           //start decode
    output reg forward,         //change to next stage
    output reg final_step,      //final step of decoder
    output reg output_done,            
    output reg [2:0] stage,     //current stage of decoder for choose symbol from input_buffer
    output reg [3:0] pm_valid   //valid signal for 4 state, 0: not valid - 1: valid
);
    //State Encoding
    localparam IDLE     = 2'b00;
    localparam FORWARD  = 2'b01;
    localparam FINAL    = 2'b10;
    localparam DONE     = 2'b11;

    //State Register Define
    reg [1:0] state, n_state;

    //State Transition
    always @(posedge clk or negedge rstn) begin
        if(!rstn)
            state <= IDLE;
        else
            state <= n_state;
    end

    //Next State Logic
    always @(*) begin
        n_state = state;
        case (state)
            IDLE: begin
                if (viterbi_enable) begin
                    n_state = FORWARD;
                end
            end 
            FORWARD: begin
                if (stage == 7) begin
                    n_state = FINAL;
                end
                else begin
                    n_state = FORWARD;
                end
            end
            FINAL: begin
                n_state = DONE;
            end
            DONE: begin
                n_state = IDLE;
            end
            default: n_state = IDLE;
        endcase
    end

    //Output Control Logic
    always @(*) begin
        start = 1'b0;
        forward = 1'b0;
        final_step = 1'b0;
        output_done = 1'b0;
        case (state)
            IDLE: begin
                if (viterbi_enable) begin
                    start = 1'b1;
                end
            end
            FORWARD: begin
                forward = 1'b1;
            end
            FINAL: begin
                final_step = 1'b1;
            end
            DONE: begin
                output_done = 1'b1;
            end
            default: begin
                start = 1'b0;
                forward = 1'b0;
                final_step = 1'b0;
                output_done = 1'b0;
            end
        endcase
    end

    //Stage Counter Update
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            stage <= 3'd0;
        end
        else if (start) begin
            stage <= 3'd0;
        end
        else if (forward == 1'b1 && stage != 3'd7) begin
            stage <= stage + 3'd1;
        end
        else begin
            stage <= stage;
        end
    end

    //Output Logic pm_valid
    always @(*) begin
        if (stage == 3'd0) begin
            pm_valid = 4'b0001;
        end
        else if (stage == 3'd1) begin
            pm_valid = 4'b0101;
        end
        else begin
            pm_valid = 4'b1111;
        end
    end
endmodule