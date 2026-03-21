module alu_register #(
    parameter WIDTH = 8
)(
    input clk_i, // clock signal
    input rst_i, // reset signal
    input valid_i, // operation validity signal

    input [WIDTH-1:0] first_i,
    input [WIDTH-1:0] second_i,
    input [1:0] opcode_i,

    output valid_o, // result validity signal
    output [WIDTH-1:0] result_o // operation result bus
);

// combinational logic
reg [WIDTH-1:0] result;
always @(*) begin
    result = {WIDTH{1'b0}};
    
    if (valid_i) begin 
        case (opcode_i)
            2'b00: result = $signed(first_i) + $signed(second_i);
            2'b01: result = (first_i <= second_i);
            2'b10: result = second_i << first_i;
            2'b11: result = ~(first_i | second_i);
            default: result = {WIDTH{1'b0}};
        endcase        
    end
end

// sequential logic
// d-trigger for saving result of operation
reg [WIDTH-1:0] saved_result;
reg [WIDTH-1:0] tmp_res;
always @(posedge clk_i) begin    
    if (valid_i) begin
        saved_result <= result; // save
    end
    tmp_res <= saved_result; // get result from prev. tact
end
assign result_o = tmp_res;

// d-trigger for saving value of signal 'valid_i'
reg saved_valid;
reg tmp_val;
always @(posedge clk_i) begin     
    if (rst_i) begin // synchronous reset of d_trigger
        saved_valid = 0;
    end
    else begin 
        saved_valid <= valid_i;
    end
    tmp_val <= saved_valid;
end
assign valid_o = tmp_val;

endmodule
