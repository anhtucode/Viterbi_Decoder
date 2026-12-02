// Input Buffer Module
module input_buffer (
    input wire clk,
    input wire rstn,
    input wire start,
    input wire [15:0] input_data,
    input wire [2:0] stage,
    output reg [1:0] rx_symbol      //symbol for current decode stage
);

    //Data Register Define
    reg [15:0] data_reg;

    //Data Register Update
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            data_reg <= 16'd0; 
        end
        else if (start) begin
            data_reg <= input_data;
        end
        else begin
            data_reg <= data_reg;
        end
    end

    //Symbol Selection
    always @(*) begin
        case (stage)
            3'd0: rx_symbol = data_reg[1:0];
            3'd1: rx_symbol = data_reg[3:2];
            3'd2: rx_symbol = data_reg[5:4];
            3'd3: rx_symbol = data_reg[7:6];
            3'd4: rx_symbol = data_reg[9:8];
            3'd5: rx_symbol = data_reg[11:10];
            3'd6: rx_symbol = data_reg[13:12];
            3'd7: rx_symbol = data_reg[15:14];
            //coverage off
            default: rx_symbol = 2'b00;
            //coverage on
        endcase
    end
endmodule