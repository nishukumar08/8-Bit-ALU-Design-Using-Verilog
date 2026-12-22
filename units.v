`timescale 1ns/1ps
// sel: 00 AND, 01 OR, 10 XOR, 11 NOT a
module logic8(input [7:0] a, b, input [1:0] sel, output [7:0] y);
  wire [7:0] w_and, w_or, w_xor, w_not, lo, hi;
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : l
    and (w_and[i], a[i], b[i]);
    or  (w_or[i],  a[i], b[i]);
    xor (w_xor[i], a[i], b[i]);
    not (w_not[i], a[i]);
  end endgenerate
  mux2_8 m0(w_and, w_or,  sel[0], lo);
  mux2_8 m1(w_xor, w_not, sel[0], hi);
  mux2_8 m2(lo, hi, sel[1], y);
endmodule

// 3-stage barrel shifter. right = 0: left shift, lost = a 1 was shifted out
module shifter8(input [7:0] a, input [2:0] n, input right,
                output [7:0] y, output lost);
  wire [7:0] ar, x0, x1, x2, x3, yr;
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : rv
    assign ar[i] = a[7-i];          // wiring only: bit reversal
    assign yr[i] = x3[7-i];
  end endgenerate
  mux2_8 in_sel (a, ar, right, x0);
  mux2_8 s1(x0, {x0[6:0], 1'b0}, n[0], x1);
  mux2_8 s2(x1, {x1[5:0], 2'b0}, n[1], x2);
  mux2_8 s4(x2, {x2[3:0], 4'b0}, n[2], x3);
  mux2_8 out_sel(x3, yr, right, y);
  wire l0, l1, l2, o1, o2, any, left;
  and (l0, n[0], x0[7]);
  or  (o1, x1[7], x1[6]);
  and (l1, n[1], o1);
  or  (o2, x2[7], x2[6], x2[5], x2[4]);
  and (l2, n[2], o2);
  or  (any, l0, l1, l2);
  not (left, right);
  and (lost, any, left);
endmodule

// Array multiplier, low 8 bits of a * b
module mul8(input [7:0] a, b, output [7:0] p);
  wire [7:0] acc [0:7];
  gate8 pp0(a, b[0], acc[0]);
  genvar i;
  generate for (i = 1; i < 8; i = i + 1) begin : row
    wire [7:0] pp;
    wire c, v;
    gate8 g(a << i, b[i], pp);
    addsub8 add(acc[i-1], pp, 1'b0, acc[i], c, v);
  end endgenerate
  assign p = acc[7];
endmodule
