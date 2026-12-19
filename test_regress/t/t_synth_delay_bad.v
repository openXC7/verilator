// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

module t(input clk, output logic q, output logic [1:0] r);
  reg en = 1;
  always_ff @(posedge clk) if (en) q <= ~q;
  initial begin
    r = 2'd1;
    #5 en = 0;
  end
endmodule
