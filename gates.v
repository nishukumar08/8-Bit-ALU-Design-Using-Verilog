`timescale 1ns/1ps
// Building blocks made only from primitive logic gates
module half_adder(input a, b, output s, c);
  xor (s, a, b);
  and (c, a, b);
endmodule

module mux2(input d0, d1, sel, output y);
  wire ns, p, q;
  not (ns, sel);
  and (p, d0, ns);
  and (q, d1, sel);
  or  (y, p, q);
endmodule

module mux2_8(input [7:0] d0, d1, input sel, output [7:0] y);
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : m
    mux2 u(d0[i], d1[i], sel, y[i]);
  end endgenerate
endmodule

// AND-gate enable: used for operand isolation and result selection
module gate8(input [7:0] d, input en, output [7:0] y);
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : g
    and (y[i], d[i], en);
  end endgenerate
endmodule
