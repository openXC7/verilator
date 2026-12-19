// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// A latch is an error in anything but an always_latch
module t(input a, input b, input [1:0] s,
  output reg q_star, output reg q_list, output reg q_case, output logic q_comb,
  output reg q_local, output logic q_nested,
  output q_func, output q_ret, output q_fb, output [1:0] q_bit,
  output ok_func, output ok_fpath, output ok_ret,
  output logic ok_latch, output reg ok_star,
  output logic ok_path, output logic ok_auto);
  always @* if (a) q_star = b;
  always @(a or b) if (a) q_list = b;
  always @* case (s)
    2'd0: q_case = a;
    2'd1: q_case = b;
  endcase
  always_comb if (a) q_comb = b;
  // static locals read where they hold their last value
  always @* begin : blk_local
    reg tmp;
    if (a) tmp = b;
    q_local = tmp;
  end
  always_comb begin
    q_nested = 1'b0;
    if (s[0]) begin
      static logic held;
      if (a) held = b;
      q_nested = held;
    end
  end

  // locals of static functions, which keep their value between calls
  function f_local(input x, input y);
    reg tmp;
    if (x) tmp = y;
    f_local = tmp;
  endfunction
  assign q_func = f_local(a, b);
  function f_ret(input x, input y);
    if (x) f_ret = y;
  endfunction
  assign q_ret = f_ret(a, b);
  // an assign that feeds itself
  assign q_fb = a ? b : q_fb;
  for (genvar i = 0; i < 2; ++i) begin : g
    assign q_bit[i] = s[i] ? b : q_bit[i];
  end

  // an automatic function holds nothing
  function automatic f_auto(input x, input y);
    reg tmp;
    if (x) tmp = y;
    f_auto = tmp;
  endfunction
  assign ok_func = f_auto(a, b);
  function f_path(input x, input y);
    reg tmp;
    if (x) tmp = ~y;
    f_path = x ? tmp : 1'b1;
  endfunction
  assign ok_fpath = f_path(a, b);
  function f_case(input [1:0] x, input y);
    integer i;
    f_case = 1'b0;
    for (i = 0; i < 2; i = i + 1) if (x[i]) f_case = f_case ^ y;
    if (x == 2'd3) return y;
  endfunction
  assign ok_ret = f_case(s, b);

  always_latch if (a) ok_latch = b;
  // the temporary is only assigned where it is used
  always @* begin
    ok_star = 1'b0;
    if (a) begin : blk
      reg tmp;
      tmp = b ^ s[0];
      ok_star = tmp;
    end
  end
  // read only where it was assigned
  always_comb begin : blk_path
    static logic t1;
    ok_path = 1'b0;
    if (s[1]) t1 = a & b;
    if (s[1]) ok_path = t1;
  end
  // an automatic holds nothing
  always_comb begin : blk_auto
    automatic logic t2;
    if (a) t2 = b;
    ok_auto = t2;
  end
endmodule
