module final_state_selector (
    input wire [4:0] pm_00, pm_01, pm_10, pm_11,
    output reg [1:0] final_state                    //final state with the least error
);
    //Internal Signal Define
    reg [4:0] low_metric, high_metric;  //Low: Min of pm_00, pm_01 - High: Min of pm_10, pm_11
    reg [1:0] low_state, high_state;    //State with lower path metric

    //Compare and Low Metric, High Metric Selection Logic
    always @(*) begin
        //Low
        if (pm_00 <= pm_01) begin
            low_metric = pm_00;
            low_state  = 2'b00;
        end
        else begin
            low_metric = pm_01;
            low_state  = 2'b01;
        end

        //High
        if (pm_10 <= pm_11) begin
            high_metric = pm_10;
            high_state  = 2'b10;
        end
        else begin
            high_metric = pm_11;
            high_state  = 2'b11;
        end
    end

    //Final State Selection Logic
    always @(*) begin
        if (low_metric <= high_metric) begin
            final_state = low_state;
        end
        else begin
            final_state = high_state;
        end
    end
endmodule