//Path Metric Unit Module
module path_metric_unit (
    input wire clk,
    input wire rstn,
    input wire start,
    input wire forward,
    input wire [4:0] next_pm_00, next_pm_01, next_pm_10, next_pm_11, 
    output reg [4:0] pm_00, pm_01, pm_10, pm_11                         //path metric of each state at current stage
);
    //Update Path Metric Register Logic
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            pm_00 <= 5'd0;
            pm_01 <= 5'd0;
            pm_10 <= 5'd0;
            pm_11 <= 5'd0;
        end
        else if (start) begin
            pm_00 <= 5'd0;
            pm_01 <= 5'd0;
            pm_10 <= 5'd0;
            pm_11 <= 5'd0;
        end
        else if (forward) begin
            pm_00 <= next_pm_00;
            pm_01 <= next_pm_01;
            pm_10 <= next_pm_10;
            pm_11 <= next_pm_11;
        end
        else begin
            pm_00 <= pm_00;
            pm_01 <= pm_01;
            pm_10 <= pm_10;
            pm_11 <= pm_11;
        end
    end
endmodule