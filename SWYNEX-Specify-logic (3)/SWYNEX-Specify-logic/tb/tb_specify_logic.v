`timescale 1ns/1ns
module tb_specify_logic;
    reg clk = 0, reset = 0, enable = 0, input_a = 0, input_b = 0, exp = 0;
    wire y, q;
    reg [4:0] vec [0:15];
    integer i, fails = 0;

    specify_logic dut (.clk(clk), .reset(reset), .enable(enable),
                       .input_a(input_a), .input_b(input_b), .y(y), .q(q));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("evidence/waveform.vcd");
        $dumpvars(0, tb_specify_logic);
        $readmemb("output/vectors.mem", vec);
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            {reset, enable, input_a, input_b, exp} = vec[i];
            #1;
            if (y !== exp) fails = fails + 1;
            @(posedge clk); #1;
            if (q !== exp) fails = fails + 1;
            $display("row %0d: reset=%b enable=%b a=%b b=%b expected=%b y=%b q=%b %s",
                     i+1, reset, enable, input_a, input_b, exp, y, q,
                     (y === exp && q === exp) ? "PASS" : "FAIL");
        end
        // Synchronous reset: q must hold 1 until the next rising edge.
        @(negedge clk) {reset, enable, input_a, input_b} = 4'b0111;
        @(posedge clk); #1;
        @(negedge clk) reset = 1; #1;
        if (q !== 1'b1) fails = fails + 1;
        $display("sync reset, before edge: q=%b (expected 1)", q);
        @(posedge clk); #1;
        if (q !== 1'b0) fails = fails + 1;
        $display("sync reset, after edge:  q=%b (expected 0)", q);
        $display("TOTAL FAILURES: %0d", fails);
        $finish;
    end
endmodule
