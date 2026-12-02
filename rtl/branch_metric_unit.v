//Branch Metric Unit Module
module branch_metric_unit (
    input wire [1:0] rx_symbol,
    output reg [1:0] bm_00,     //hamming distance of rx_symbol with 00
    output reg [1:0] bm_01,     //hamming distance of rx_symbol with 01
    output reg [1:0] bm_10,     //hamming distance of rx_symbol with 10
    output reg [1:0] bm_11      //hamming distance of rx_symbol with 11
);
    //Branch Metric Calculation Logic
    always @(*) begin
        bm_00 = {1'b0, rx_symbol[1]} + {1'b0, rx_symbol[0]};
        bm_01 = {1'b0, rx_symbol[1]} + {1'b0, ~rx_symbol[0]};
        bm_10 = {1'b0, ~rx_symbol[1]} + {1'b0, rx_symbol[0]};
        bm_11 = {1'b0, ~rx_symbol[1]} + {1'b0, ~rx_symbol[0]};
    end
endmodule