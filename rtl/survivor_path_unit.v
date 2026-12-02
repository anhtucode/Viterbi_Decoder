module survivor_path_unit (
    input wire clk,
    input wire rstn,
    input wire start,
    input wire forward,
    input wire final_step,
    input wire [1:0] final_state,
    input wire [3:0] survivor_select,
    output reg [7:0] output_data
);
    //Internal Signal and Register Define
    reg [7:0] path [0:3];               //Survivor Path of each state
    wire [6:0] selected_path [0:3];     //Path of the selected prestate
    wire [7:0] next_path [0:3];         //Next Path up to date

    //Select Path Logic
    assign selected_path[0] = (survivor_select[0] == 1'b1) ? path[1][7:1] : path[0][7:1];
    assign selected_path[1] = (survivor_select[1] == 1'b1) ? path[3][7:1] : path[2][7:1];
    assign selected_path[2] = (survivor_select[2] == 1'b1) ? path[1][7:1] : path[0][7:1];
    assign selected_path[3] = (survivor_select[3] == 1'b1) ? path[3][7:1] : path[2][7:1];

    //Next Path up to date Logic
    assign next_path[0] = {1'b0, selected_path[0]};
    assign next_path[1] = {1'b0, selected_path[1]};
    assign next_path[2] = {1'b1, selected_path[2]};
    assign next_path[3] = {1'b1, selected_path[3]};

    //Path update Logic
    integer i;
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            for (i = 0; i <= 3; i = i + 1) begin
                path[i] <= 8'd0;
            end 
        end
        else if (start) begin
            for (i = 0; i <= 3; i = i + 1) begin
                path[i] <= 8'd0;
            end
        end
        else if (forward) begin
            for (i = 0; i <= 3; i = i + 1) begin
                path[i] <= next_path[i];
            end
        end
        else begin
            for (i = 0; i <= 3; i = i + 1) begin
                path[i] <= path[i];
            end
        end
    end

    //Output Data update Logic
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            output_data <= 8'd0;
        end
        else if (start) begin
            output_data <= 8'd0;
        end
        else if (final_step) begin
            output_data <= path[final_state];
        end
        else begin
            output_data <= output_data;
        end
    end
endmodule