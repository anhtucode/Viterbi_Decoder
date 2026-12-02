//Add-Compare-Select Unit Module
module acs_unit (
    input wire [1:0] bm_00, bm_01, bm_10, bm_11,
    input wire [4:0] pm_00, pm_01, pm_10, pm_11,
    input wire [3:0] pm_valid,
    output reg [4:0] next_pm_00, next_pm_01, next_pm_10, next_pm_11,    //new path metric
    output reg [3:0] survivor_select                                    //bit indicate the low/high prestate of each state, 0: low state (00,10) - 1: high state (01,11)
);
    //Sumary of Path Metric and Branch Metric go into each state
    reg [4:0] sum_00_low, sum_00_high;  //low: 00 - high: 01, Destination: 00
    reg [4:0] sum_01_low, sum_01_high;  //low: 10 - high: 11, Destination: 01
    reg [4:0] sum_10_low, sum_10_high;  //low: 00 - high: 01, Destination: 10
    reg [4:0] sum_11_low, sum_11_high;  //low: 10 - high: 11, Destination: 11

    //Summary Calculation of Path Metric and Branch Metric Logic
    always @(*) begin
        sum_00_low  = pm_00 + bm_00;    //Destination: 00, Source: 00, Output: 00
        sum_00_high = pm_01 + bm_11;    //Destination: 00, Source: 01, Output: 11
        sum_01_low  = pm_10 + bm_10;    //Destination: 01, Source: 10, Output: 10
        sum_01_high = pm_11 + bm_01;    //Destination: 01, Source: 11, Output: 01
        sum_10_low  = pm_00 + bm_11;    //Destination: 10, Source: 00, Output: 11
        sum_10_high = pm_01 + bm_00;    //Destination: 10, Source: 01, Output: 00
        sum_11_low  = pm_10 + bm_01;    //Destination: 11, Source: 10, Output: 01
        sum_11_high = pm_11 + bm_10;    //Destination: 11, Source: 11, Output: 10
    end

    //Next Path Metric Compare and Survivor Path Select Logic
    always @(*) begin
        //Default Value
        next_pm_00 = 0;
        next_pm_01 = 0;
        next_pm_10 = 0;
        next_pm_11 = 0;
        survivor_select = 4'd0;

        //Destination: 00
        if (pm_valid[0] && (!pm_valid[1] || sum_00_low <= sum_00_high)) begin
            next_pm_00 = sum_00_low;
            survivor_select[0] = 0;     //Select: 00
        end
        else if (pm_valid[1]) begin
            next_pm_00 = sum_00_high;
            survivor_select[0] = 1;     //Select: 01
        end
        //coverage off
        else begin
            next_pm_00 = 0;
            survivor_select[0] = 0;
        end
        //coverage on

        //Destination: 01
        if (pm_valid[2] && (!pm_valid[3] || sum_01_low <= sum_01_high)) begin
            next_pm_01 = sum_01_low;
            survivor_select[1] = 0;     //Select: 10
        end
        else if (pm_valid[3]) begin
            next_pm_01 = sum_01_high;
            survivor_select[1] = 1;     //Select: 11
        end
        else begin
            next_pm_01 = 0;
            survivor_select[1] = 0;
        end

        //Destination: 10
        if (pm_valid[0] && (!pm_valid[1] || sum_10_low <= sum_10_high)) begin
            next_pm_10 = sum_10_low;
            survivor_select[2] = 0;     //Select: 00
        end
        else if (pm_valid[1]) begin
            next_pm_10 = sum_10_high;
            survivor_select[2] = 1;     //Select: 01
        end
        // coverage off
        else begin
            next_pm_10 = 0;
            survivor_select[2] = 0;
        end
        // coverage on

        //Destination: 11
        if (pm_valid[2] && (!pm_valid[3] || sum_11_low <= sum_11_high)) begin
            next_pm_11 = sum_11_low;
            survivor_select[3] = 0;     //Select: 10
        end
        else if (pm_valid[3]) begin
            next_pm_11 = sum_11_high;
            survivor_select[3] = 1;     //Select: 11
        end
        else begin
            next_pm_11 = 0;
            survivor_select[3] = 0;
        end
    end 
endmodule