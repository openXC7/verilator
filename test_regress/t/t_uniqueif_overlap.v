// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// IEEE 1800-2023 12.4.2: a violated 'unique if' is reported, and the first true branch taken

`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);

module t;
  int u, u0, w;
  logic [1:0] s;
  initial begin
    for (int i = 0; i < 4; ++i) begin
      s = 2'(i);
      u = 9;
      u0 = 9;
      w = 9;
      unique if (s[0]) u = 1;
      else if (s[1]) u = 2;
      else u = 3;
      unique0 if (s[0]) u0 = 1;
      else if (s[1]) u0 = 2;
      // no branch is true when s is 0
      unique if (s[0]) w = 1;
      else if (s[1]) w = 2;
      `checkd(u, s[0] ? 1 : s[1] ? 2 : 3);
      `checkd(u0, s[0] ? 1 : s[1] ? 2 : 9);
      `checkd(w, s[0] ? 1 : s[1] ? 2 : 9);
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
