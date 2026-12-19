// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

primitive dff_udp(output reg q, input c, input d);
  table
    (01) 0 : ? : 0;
    (01) 1 : ? : 1;
    (?0) ? : ? : -;
    ? * : ? : -;
  endtable
endprimitive

module t(input clk, input d, output q);
  dff_udp u (q, clk, d);
endmodule
