//Viterbi Decoder Top Module
module viterbi_top (
    input  wire        clk,
    input  wire        rstn,             //asynchronous reset
    input  wire        viterbi_enable,
    input  wire [15:0] input_data,       //encoded data
    output wire [7:0]  output_data,      //decoded data
    output wire        output_done       //decode completely
);
    //Internal Signals
    wire start, forward, final_step;
    wire [2:0] stage;
    wire [3:0] pm_valid;
    wire [1:0] rx_symbol;
    wire [1:0] bm_00, bm_01, bm_10, bm_11;
    wire [4:0] pm_00, pm_01, pm_10, pm_11;
    wire [4:0] next_pm_00, next_pm_01, next_pm_10, next_pm_11;
    wire [3:0] survivor_select;
    wire [1:0] final_state;

    //Viterbi Controller Module
    viterbi_controller u_viterbi_controller (
        .clk(clk),
        .rstn(rstn),
        .viterbi_enable(viterbi_enable),
        .start(start),           
        .forward(forward),    
        .final_step(final_step),   
        .output_done(output_done),            
        .stage(stage),  
        .pm_valid(pm_valid) 
    );

    //Input Buffer Module
    input_buffer u_input_buffer (
        .clk(clk),
        .rstn(rstn),
        .start(start),
        .input_data(input_data),
        .stage(stage),
        .rx_symbol(rx_symbol)     
    );

    //Branch Metric Unit Module
    branch_metric_unit u_branch_metric_unit (
        .rx_symbol(rx_symbol) ,
        .bm_00(bm_00),     
        .bm_01(bm_01),     
        .bm_10(bm_10),     
        .bm_11(bm_11)      
    );

    //Add Compare Select Unit Module
    acs_unit u_acs_unit (
        .bm_00(bm_00), 
        .bm_01(bm_01), 
        .bm_10(bm_10), 
        .bm_11(bm_11),
        .pm_00(pm_00), 
        .pm_01(pm_01), 
        .pm_10(pm_10), 
        .pm_11(pm_11),
        .pm_valid(pm_valid),
        .next_pm_00(next_pm_00), 
        .next_pm_01(next_pm_01), 
        .next_pm_10(next_pm_10), 
        .next_pm_11(next_pm_11),   
        .survivor_select(survivor_select)                                   
    );

    //Path Metric Unit Module
    path_metric_unit u_path_metric_unit (
        .clk(clk),
        .rstn(rstn),
        .start(start),
        .forward(forward),
        .next_pm_00(next_pm_00), 
        .next_pm_01(next_pm_01), 
        .next_pm_10(next_pm_10), 
        .next_pm_11(next_pm_11), 
        .pm_00(pm_00), 
        .pm_01(pm_01), 
        .pm_10(pm_10), 
        .pm_11(pm_11)                      
    );

    //Final State Selector Module
    final_state_selector u_final_state_selector(
        .pm_00(pm_00), 
        .pm_01(pm_01), 
        .pm_10(pm_10), 
        .pm_11(pm_11),     
        .final_state(final_state)                 
    );

    //Survivor Path Unit Module
    survivor_path_unit u_survivor_path_unit (
        .clk(clk),
        .rstn(rstn),
        .start(start),
        .forward(forward),
        .final_step(final_step),
        .final_state(final_state),
        .survivor_select(survivor_select),
        .output_data(output_data)
    );

endmodule