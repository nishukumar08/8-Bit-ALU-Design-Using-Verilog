`timescale 1ns/1ps
// 4-bit carry-lookahead block
module cla4(input [3:0] a, b, input cin,
            output [3:0] s, output c3, gg, pg);
  wire [3:0] g, p;
  wire c1, c2;
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : hb
    half_adder h(a[i], b[i], p[i], g[i]);
  end endgenerate
  wire t10, t20, t21, t30, t31, t32, u1, u2, u3;
  and (t10, p[0], cin);
  or  (c1, g[0], t10);
  and (t21, p[1], g[0]);
  and (t20, p[1], p[0], cin);
  or  (c2, g[1], t21, t20);
  and (t32, p[2], g[1]);
  and (t31, p[2], p[1], g[0]);
  and (t30, p[2], p[1], p[0], cin);
  or  (c3, g[2], t32, t31, t30);
  and (u1, p[3], g[2]);
  and (u2, p[3], p[2], g[1]);
  and (u3, p[3], p[2], p[1], g[0]);
  or  (gg, g[3], u1, u2, u3);
  and (pg, p[3], p[2], p[1], p[0]);
  xor (s[0], p[0], cin);
  xor (s[1], p[1], c1);
  xor (s[2], p[2], c2);
  xor (s[3], p[3], c3);
endmodule

// 8-bit two-level CLA adder/subtractor (sub = 1 gives a - b)
module addsub8(input [7:0] a, b, input sub,
               output [7:0] s, output cout, ovf);
  wire [7:0] bx;
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : inv
    xor (bx[i], b[i], sub);
  end endgenerate
  wire g0, p0, g1, p1, c4, c7, t0, t1, unused;
  cla4 lo(a[3:0], bx[3:0], sub, s[3:0], unused, g0, p0);
  and (t0, p0, sub);
  or  (c4, g0, t0);
  cla4 hi(a[7:4], bx[7:4], c4, s[7:4], c7, g1, p1);
  and (t1, p1, c4);
  or  (cout, g1, t1);
  xor (ovf, cout, c7);
endmodule
