// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

module sub(input clk, output reg [3:0] q);
  always @(posedge clk) q <= q + 1;
endmodule
interface ifc(input clk);
  logic [3:0] cnt;
  sub u(.clk(clk), .q(cnt));
endinterface
module t(input clk, output [3:0] o);
  ifc i(.clk(clk));
  assign o = i.cnt;
endmodule
