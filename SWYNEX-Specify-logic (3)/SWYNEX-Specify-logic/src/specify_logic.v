// Task 01 reference model. Spec: y = ~reset & enable & input_a & input_b
`timescale 1ns/1ns
module specify_logic (
    input  wire clk,
    input  wire reset,    // synchronous, active high
    input  wire enable,   // active high
    input  wire input_a,
    input  wire input_b,
    output wire y,        // combinational value from the truth table
    output reg  q         // y registered on the rising edge of clk
);
    assign y = ~reset & enable & input_a & input_b;

    always @(posedge clk) begin
        if (reset) q <= 1'b0;
        else       q <= y;
    end
endmodule
