// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// Assertions make no hardware, and neither do the checks of 'unique if'.  The test bench
// includes this file again, under another module name, as the reference, with plain ifs: where
// conditions overlap the first true one is taken, but the simulator's check takes none.
`ifndef TOP
 `define TOP t
 `define UNIQUE unique
 `define UNIQUE0 unique0
 `define PRIORITY priority
`endif

module `TOP (input clk, input rst_n, input a, input b, input c, input [1:0] s,
  output logic q_unique, output logic [1:0] q_unique0, output logic [1:0] q_priority,
  output logic [1:0] q_hold, output logic [1:0] q_latch, output logic q_ff,
  output logic [1:0] q_case);

  always_comb begin
    `UNIQUE if (a && b) q_unique = 1'b1;
    else if (c) q_unique = 1'b0;
    else q_unique = s[0];
  end
  always_comb begin
    `UNIQUE0 if (s == 2'd0) q_unique0 = 2'd1;
    else if (s == 2'd1) q_unique0 = 2'd2;
    else q_unique0 = {a, b};
  end
  always_comb begin
    // branches that overlap: the first wins
    `PRIORITY if (a) q_priority = 2'd1;
    else if (b) q_priority = 2'd2;
    else if (1'b1) q_priority = s;
  end
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) q_hold <= '0;
    else begin
      `UNIQUE0 if (s == 2'd1) q_hold <= {a, b};
      else if (s == 2'd2) q_hold <= {b, c};
    end
  end
  // not full, but nothing is held: a value that matches no item keeps the one from before
  always_comb begin
    q_case = {c, a};
    `UNIQUE case (s)
      2'd0: q_case = 2'd1;
      2'd1: q_case = {a, b};
      2'd2: q_case = 2'd2;
    endcase
  end
  // the one place a latch is meant
  always_latch begin
    `UNIQUE0 if (s == 2'd3) q_latch = {a, c};
    else if (!rst_n) q_latch = '0;
  end

  always_ff @(posedge clk) begin
    q_ff <= a;
    assert (q_ff == q_ff) else $error("immediate");
    if (c) assert #0 (a || !a);
  end
  chk_concurrent: assert property (@(posedge clk) disable iff ((rst_n !== 1'b1) || a)
                                   (b & ~c) |=> (b |-> (b || c)))
  else $error("concurrent");
  chk_cover: cover property (@(posedge clk) a ##1 b);
  chk_assume: assume property (@(posedge clk) $stable(a) || 1'b1);
endmodule
`undef TOP
