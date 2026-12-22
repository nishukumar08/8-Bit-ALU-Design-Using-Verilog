`timescale 1ns/1ps
// Exhaustive self-checking testbench: 12 ops x 256 x 256
module tb_alu;
  reg clk = 0, rst_n = 0, en = 1;
  reg [7:0] a = 0, b = 0;
  reg [3:0] op = 0;
  wire [7:0] result;
  wire z, c, n, v;
  integer i, j, k, errors = 0, tests = 0;
  reg [8:0] w;
  reg [7:0] f, er;
  reg ec, ev;
  reg [11:0] held;

  always #5 clk = ~clk;
  alu_top dut(clk, rst_n, en, a, b, op, result, z, c, n, v);

  task model;   // independent behavioural reference
    begin
      ec = 0; ev = 0; w = 0;
      case (op)
        0: begin w = a + b; ec = w[8]; ev = (a[7]==b[7]) && (w[7]!=a[7]); end
        1, 11: begin w = a - b; ec = a < b; ev = (a[7]!=b[7]) && (w[7]!=a[7]); end
        2: begin w = a + 1; ec = w[8]; ev = a == 8'h7F; end
        3: begin w = a - 1; ec = a == 0; ev = a == 8'h80; end
        4: w = a & b;
        5: w = a | b;
        6: w = a ^ b;
        7: w = {1'b0, ~a};
        8: begin w = a << b[2:0]; ec = (({8'b0, a} << b[2:0]) >> 8) != 0; end
        9: w = a >> b[2:0];
        10: w = a * b;
      endcase
      f = w[7:0];
      er = (op == 11) ? 8'h00 : f;
    end
  endtask

  initial begin
    repeat (2) @(negedge clk);
    if ({result, z, c, n, v} !== 0) errors = errors + 1;
    rst_n = 1;
    for (k = 0; k < 12; k = k + 1)
      for (i = 0; i < 256; i = i + 1)
        for (j = 0; j < 256; j = j + 1) begin
          @(negedge clk); op = k; a = i; b = j;
          @(posedge clk); #1; model; tests = tests + 1;
          if ({result, z, c, n, v} !== {er, f == 0, ec, f[7], ev}) begin
            errors = errors + 1;
            if (errors < 10) $display("FAIL op=%h a=%h b=%h got=%h %b%b%b%b", op, a, b, result, z, c, n, v);
          end
        end
    // hold checks: en = 0 and unused opcodes
    held = {result, z, c, n, v};
    @(negedge clk); en = 0; op = 0; a = 3; b = 4;
    @(posedge clk); #1; if ({result, z, c, n, v} !== held) errors = errors + 1;
    en = 1;
    for (k = 12; k < 16; k = k + 1) begin
      @(negedge clk); op = k;
      @(posedge clk); #1; if ({result, z, c, n, v} !== held) errors = errors + 1;
    end
    $display("vectors=%0d errors=%0d", tests, errors);
    $finish;
  end
endmodule
