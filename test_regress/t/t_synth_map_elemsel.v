// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// Parts of array elements written at a variable offset, and loops bounded by a field of a wide
// constant.  The test bench includes this file again, under another module name, as the
// reference.
`ifndef TOP
 `define TOP t
package cfg_pkg;
  typedef struct packed {
    logic [7:0][63:0] base;
    logic [7:0][63:0] len;
    int unsigned n;
    logic [95:0] tag;
    logic [2:0] odd;
    logic [4:0] unused;  // x, which changes how the whole constant is written
  } cfg_t;
  localparam cfg_t CFG = '{
      base: {64'h0, 64'h0, 64'h0, 64'h0, 64'hf0, 64'h80, 64'h40, 64'h10},
      len: {64'h0, 64'h0, 64'h0, 64'h0, 64'h08, 64'h20, 64'h07, 64'h10},
      n: 4, tag: 96'h1234_5678_9abc_def0_0fed_cba9, odd: 3'd5, unused: 'x};
  function automatic logic inside_f(cfg_t c, logic [63:0] a);
    logic [7:0] pass;
    pass = '0;
    for (int unsigned k = 0; k < c.n; k++)
      pass[k] = a >= c.base[k] && {1'b0, a} < 65'(c.base[k]) + c.len[k];
    return |pass;
  endfunction
endpackage
`endif

module `TOP #(parameter cfg_pkg::cfg_t C = cfg_pkg::CFG)
  (input clk, input rst_n, input [2:0] a, input b, input [2:0] h, input [3:0] d, input we,
   input [7:0] addr,
   output logic [19:0] q_bht, output logic [1:0] q_cnt, output logic [15:0] q_nb,
   output logic [15:0] q_any, output logic [11:0] q_comb,
   output logic q_in, output logic [95:0] q_tag, output logic [7:0] q_pick);

  // a branch history table: a struct with an array of counters in it, in a two dimensional array
  typedef struct packed { logic valid; logic [2:0] hist; logic [7:0][1:0] cnt; } ent_t;
  ent_t bht_d[4][2], bht_q[4][2];
  logic [1:0] cnt;
  always_comb begin
    bht_d = bht_q;
    cnt = bht_q[a[1:0]][b].cnt[h];
    if (we) begin
      bht_d[a[1:0]][b].valid = 1'b1;
      if (cnt == 2'b11) begin
        if (!d[0]) bht_d[a[1:0]][b].cnt[h] = cnt - 1;
      end
      else if (d[0]) bht_d[a[1:0]][b].cnt[h] = cnt + 1;
      else if (d[1]) bht_d[a[1:0]][b].cnt[h] = cnt - 1;
      bht_d[a[1:0]][b].hist = {h[1:0], d[0]};
    end
  end
  for (genvar i = 0; i < 4; i++) for (genvar j = 0; j < 2; j++) begin : g
    always_ff @(posedge clk or negedge rst_n)
      if (!rst_n) bht_q[i][j] <= {4'h0, {8{2'b10}}};
      else bht_q[i][j] <= bht_d[i][j];
  end
  assign q_bht = bht_q[a[1:0]][d[2]];
  assign q_cnt = cnt;

  // nonblocking, two writes to one element in a block, the later on top
  logic [15:0] nb[4];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) for (int i = 0; i < 4; i++) nb[i] <= '0;
    else begin
      if (we) nb[a[1:0]][4*h[1:0]+:4] <= d;
      if (b) nb[a[1:0]][8*h[0]+:4] <= ~d;
      if (h == 3'd7) nb[2][4*d[1:0]+:4] <= 4'h6;
    end
  end
  assign q_nb = nb[a[1:0]];

  // an offset that is not a multiple of the width
  logic [15:0] any[4];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) any <= '{default: '0};
    else if (we) any[a[1:0]][{h, b}+:1] <= d[3];
    else if (b) any[a[1:0]][4'(h)+:4] <= d;
  end
  assign q_any = any[d[1:0]];

  // combinational, all of it written first
  logic [11:0] cb[3];
  always_comb begin
    for (int i = 0; i < 3; i++) cb[i] = {addr, d};
    if (a[1:0] != 2'd3) cb[a[1:0]][h[1:0] == 2'd3 ? 0 : 4*h[1:0]+:4] = 4'h9;
  end
  assign q_comb = cb[d[1:0] == 2'd3 ? 0 : d[1:0]];

  // the configuration, directly and as an argument
  assign q_in = cfg_pkg::inside_f(C, {56'h0, addr});
  always_comb begin
    q_tag = C.tag ^ {93'h0, C.odd};
    q_pick = C.base[a][7:0];
    for (int unsigned k = 0; k < C.n; k++) if (addr[k]) q_pick ^= C.len[k][7:0];
  end
endmodule
`undef TOP
