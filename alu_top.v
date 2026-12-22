`timescale 1ns/1ps
// Registered 8-bit ALU with operand isolation
// 0 ADD  1 SUB  2 INC  3 DEC  4 AND  5 OR  6 XOR  7 NOT
// 8 SHL  9 SHR  A MUL  B CMP  C-F unused (hold outputs)
// C flag: carry (ADD/INC), borrow (SUB/DEC/CMP), bit lost (SHL)
module alu_top(
  input clk, rst_n, en,
  input [7:0] a, b,
  input [3:0] op,
  output reg [7:0] result,
  output reg z, c, n, v
);
  // --- instruction decoder ---
  wire n3, n2, n1, n0;
  not (n3, op[3]); not (n2, op[2]); not (n1, op[1]); not (n0, op[0]);
  wire is_logic, is_shift, is_mul, is_cmp, valid;
  wire is_add_grp, is_10, unit_add, incdec, sub, t_sub, t_dec;
  and (is_add_grp, n3, n2);                 // 00xx
  and (is_logic,  n3, op[2]);               // 01xx
  and (is_10,     op[3], n2);               // 10xx
  and (is_shift,  is_10, n1);               // 100x
  and (is_mul,    is_10, op[1], n0);        // 1010
  and (is_cmp,    is_10, op[1], op[0]);     // 1011
  or  (unit_add,  is_add_grp, is_cmp);
  and (incdec,    is_add_grp, op[1]);
  and (t_sub,     is_add_grp, op[0]);
  or  (sub,       t_sub, is_cmp);
  or  (valid,     is_add_grp, is_logic, is_10);

  // --- operand isolation: idle units see zeros ---
  wire [7:0] add_a, add_b0, add_b, log_a, log_b, sh_a, sh_b, mul_a, mul_b;
  gate8 i0(a, unit_add, add_a);  gate8 i1(b, unit_add, add_b0);
  gate8 i2(a, is_logic, log_a);  gate8 i3(b, is_logic, log_b);
  gate8 i4(a, is_shift, sh_a);   gate8 i5(b, is_shift, sh_b);
  gate8 i6(a, is_mul,   mul_a);  gate8 i7(b, is_mul,   mul_b);
  mux2_8 one(add_b0, 8'h01, incdec, add_b);

  // --- functional units ---
  wire [7:0] y_add, y_log, y_sh, y_mul;
  wire cout, ovf, lost;
  addsub8  u_add(add_a, add_b, sub, y_add, cout, ovf);
  logic8   u_log(log_a, log_b, op[1:0], y_log);
  shifter8 u_sh (sh_a, sh_b[2:0], op[0], y_sh, lost);
  mul8     u_mul(mul_a, mul_b, y_mul);

  // --- AND-OR result bus ---
  wire [7:0] r0, r1, r2, r3, bus, res_next;
  gate8 o0(y_add, unit_add, r0);  gate8 o1(y_log, is_logic, r1);
  gate8 o2(y_sh,  is_shift, r2);  gate8 o3(y_mul, is_mul,   r3);
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : ob
    or (bus[i], r0[i], r1[i], r2[i], r3[i]);
  end endgenerate
  wire not_cmp;
  not (not_cmp, is_cmp);
  gate8 o4(bus, not_cmp, res_next);         // CMP writes 0 to result

  // --- flags, taken from the NEW value ---
  wire z_next, carry_or_borrow, c_add, c_sh, c_next, v_next, load;
  nor (z_next, bus[0], bus[1], bus[2], bus[3], bus[4], bus[5], bus[6], bus[7]);
  xor (carry_or_borrow, cout, sub);
  and (c_add, carry_or_borrow, unit_add);
  and (c_sh, lost, is_shift);
  or  (c_next, c_add, c_sh);
  and (v_next, ovf, unit_add);
  and (load, en, valid);

  // --- D flip-flops with clock enable (no gated clock) ---
  always @(posedge clk or negedge rst_n)
    if (!rst_n)    {result, z, c, n, v} <= 12'b0;
    else if (load) {result, z, c, n, v} <= {res_next, z_next, c_next, bus[7], v_next};
endmodule
