// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

module t(input clk, input [3:0] d, output logic [3:0] q);
  // counts its calls: state that is in no register of the module
  function static logic [3:0] calls(input logic [3:0] x);
    static logic [3:0] n = 4'd3;
    n = n + x;
    return n;
  endfunction
  always_ff @(posedge clk) q <= calls(d);
endmodule
