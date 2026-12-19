// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// Static variables declared in a block are initialised once, not each time it runs.  The test
// bench includes this file again, under another module name, as the reference.
`ifndef TOP
 `define TOP t
`endif

module `TOP (input clk, input rst_n, input [3:0] a, input en,
  output logic [3:0] q_count, output logic [3:0] q_old, output logic [3:0] q_rst,
  output logic [3:0] q_const, output logic [3:0] q_auto, output logic [3:0] q_path,
  output logic [3:0] q_latch);

  always_ff @(posedge clk) begin : blk_count
    static logic [3:0] n = 4'd5;
    n = n + 4'd1;
    q_count <= n;
  end
  always_ff @(posedge clk) begin : blk_old
    static logic [3:0] old = 4'd9;
    if (en) q_old <= old ^ a;
    old <= a;
  end
  always_ff @(posedge clk or negedge rst_n) begin : blk_rst
    static logic [3:0] n = 4'd3;
    if (!rst_n) n = 4'd0;
    else if (en) n = n + a;
    q_rst <= n;
  end
  always_comb begin : blk_const
    static logic [3:0] k = 4'd6;
    q_const = a + k;
  end
  always_ff @(posedge clk) begin : blk_auto
    automatic logic [3:0] t = 4'd5;
    if (en) t = t + a;
    q_auto <= t;
  end
  // read only where it was assigned: no latch
  always_comb begin : blk_path
    static logic [3:0] t;
    q_path = 4'd0;
    if (en) t = ~a;
    if (en) q_path = t;
  end
  always_latch begin : blk_latch
    static logic [3:0] t = 4'd7;
    if (en) t = a;
    q_latch = t;
  end
endmodule
`undef TOP
