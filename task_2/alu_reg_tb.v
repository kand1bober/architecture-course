`timescale 1ns/1ps

module alu_register_tb;

parameter WIDTH = 8;

// входы
reg clk;
reg rst;
reg valid_i;
reg [WIDTH-1:0] first_i;
reg [WIDTH-1:0] second_i;
reg [1:0] opcode_i;

// выходы (ВАЖНО: wire!)
wire valid_o;
wire [WIDTH-1:0] result_o;

// DUT
alu_register #(.WIDTH(WIDTH)) dut (
    .clk_i(clk),
    .rst_i(rst),
    .valid_i(valid_i),
    .first_i(first_i),
    .second_i(second_i),
    .opcode_i(opcode_i),
    .valid_o(valid_o),
    .result_o(result_o)
);

//
// CLOCK
//
always #5 clk = ~clk;

//
// WAVEFORM
//
initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, alu_register_tb);
end

//
// MONITOR
//
initial begin
    $display("time | rst valid_i valid_o | a b op | result");
    $monitor("%4t |  %b     %b      %b   | %3d %3d %2b | %3d",
        $time, rst, valid_i, valid_o,
        first_i, second_i, opcode_i, result_o);
end

//
// TASK: отправка операции
//
task apply_op;
    input [WIDTH-1:0] a;
    input [WIDTH-1:0] b;
    input [1:0] op;
begin
    @(posedge clk);
    valid_i  = 1;
    first_i  = a;
    second_i = b;
    opcode_i = op;

    @(posedge clk);
    valid_i = 0;
end
endtask

//
// TEST
//
initial begin
    // init
    clk = 0;
    rst = 1;
    valid_i = 0;
    first_i = 0;
    second_i = 0;
    opcode_i = 0;

    $display("\n=== RESET PHASE ===");

    // держим reset
    repeat (3) @(posedge clk);
    rst = 0;

    $display("\n=== FUNCTION TEST ===");

    // --------------------------
    // ADD
    // --------------------------
    apply_op(10, 5, 2'b00);

    // --------------------------
    // COMPARE
    // --------------------------
    apply_op(3, 7, 2'b01);

    // --------------------------
    // SHIFT
    // --------------------------
    apply_op(2, 3, 2'b10);

    // --------------------------
    // NOR
    // --------------------------
    apply_op(8'hF0, 8'h0F, 2'b11);

    // подождать pipeline
    repeat (6) @(posedge clk);

    $display("\n=== VALID GAP TEST ===");

    // проверка: valid_i = 0 → ничего не происходит
    @(posedge clk);
    valid_i = 0;
    first_i = 100;
    second_i = 50;
    opcode_i = 2'b00;

    repeat (3) @(posedge clk);

    $display("\n=== RESET DURING WORK ===");

    // операция перед reset
    apply_op(7, 1, 2'b00);

    // включаем reset
    @(posedge clk);
    rst = 1;

    @(posedge clk);
    rst = 0;

    // ещё такты
    repeat (5) @(posedge clk);

    $display("\n=== END ===");
    $finish;
end

endmodule