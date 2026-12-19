// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// A latch is an error in anything but an always_latch
module t(input a, input b, input [1:0] s,
  output reg q_star, output reg q_list, output reg q_case, output logic q_comb,
  output reg q_local, output logic q_nested,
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
