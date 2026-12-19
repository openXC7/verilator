// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// Memories whose words are a packed dimension, and arrays of memories with a constant bank.  The
// test bench includes this file again, under another module name, as the reference.
`ifndef TOP
 `define TOP t
`endif

module `TOP (input clk, input rst_n, input [1:0] we, input [3:0][4:0] a, input [1:0][31:0] d,
  input e,
  output logic [3:0][31:0] q_rf, output logic [1:0][31:0] q_unp, output logic [31:0] q_flat,
  output logic [11:0] q_odd, output logic [7:0] q_part, output logic [15:0] q_sync,
  output logic [1:0][15:0] q_tdp, output logic [31:0] q_deep, output logic [31:0] q_init,
  output logic [15:0] q_low, output logic [31:0] q_whole, output logic [7:0] q_const,
  output logic [7:0] q_clr, output logic [7:0] q_dyn);

  // a register file: a bank per write port, the words packed
  logic [31:0][31:0] rf[2];
  for (genvar j = 0; j < 2; ++j) begin : g_rf
    always @(posedge clk) if (we[j]) rf[j][a[j]] <= d[j];
    assign q_rf[j] = rf[j][a[2]];
    assign q_rf[j+2] = rf[j][a[3]];
  end
  initial for (int i = 0; i < 2; i++) for (int j = 0; j < 32; j++) rf[i][j] = $random();

  // the same, all unpacked
  logic [31:0] unp[2][32];
  for (genvar j = 0; j < 2; ++j) begin : g_unp
    always_ff @(posedge clk) if (we[j]) unp[j][a[j]] <= d[1-j];
    assign q_unp[j] = unp[j][a[3-j]];
  end

  // no unpacked dimension at all
  logic [31:0][31:0] flat;
  always_ff @(posedge clk) if (we[0]) flat[a[1]] <= d[1];
  assign q_flat = flat[a[0]];

  // words, and a word size, that are no power of two: kept in range here
  logic [19:0][11:0] odd;
  wire [4:0] a_odd = a[2] > 5'd19 ? 5'd3 : a[2];
  always_ff @(posedge clk) if (we[1]) odd[a_odd] <= d[0][11:0];
  assign q_odd = odd[a[3] > 5'd19 ? 5'd1 : a[3]];

  // parts of a word, written and read
  logic [31:0][1:0][7:0] part;
  always_ff @(posedge clk) begin
    if (we[0]) part[a[0]][0] <= d[0][7:0];
    if (we[1]) part[a[0]][1] <= d[0][15:8];
  end
  assign q_part = part[a[1]][1] ^ part[a[1]][0];

  // read into a register, with an enable
  logic [31:0][15:0] sync[2];
  always_ff @(posedge clk) begin
    if (we[0]) sync[1][a[0]] <= d[0][15:0];
    if (we[1]) sync[0][a[0]] <= d[1][15:0];
    if (e) q_sync <= sync[1][a[1]];
  end
  wire [15:0] sync0 = sync[0][a[2]];

  // two ports on every bank
  logic [31:0][15:0] tdp;
  always_ff @(posedge clk) if (we[0]) tdp[a[0]] <= d[0][15:0]; else q_tdp[0] <= tdp[a[0]];
  assign q_tdp[1] = sync0;

  // three dimensions, the outer two constant in some accesses only
  logic [15:0][31:0] deep[2][2];
  always_ff @(posedge clk) begin
    if (we[0]) deep[0][a[0][4]][a[0][3:0]] <= d[0];
  end
  always_ff @(posedge clk) begin
    if (we[1]) deep[1][0][a[1][3:0]] <= d[1];
  end
  assign q_deep = deep[0][e][a[2][3:0]] ^ deep[1][0][a[3][3:0]];

  // contents from an initial block
  logic [31:0][31:0] ini[2];
  initial for (int i = 0; i < 2; i++) for (int j = 0; j < 32; j++) ini[i][j] = 32'(i * 1000 + j * 7);
  always_ff @(posedge clk) begin
    if (we == 2'b11) ini[0][a[0]] <= d[0];
    if (we == 2'b01) ini[1][a[0]] <= d[1];
  end
  assign q_init = ini[0][a[1]] + ini[1][a[2]];

  // a declared low bound other than 0
  logic [32:1][15:0] low;
  always_ff @(posedge clk) if (we[0]) low[6'(a[0]) + 6'd1] <= d[0][31:16];
  assign q_low = low[6'(a[1]) + 6'd1];

  // not memories: used whole, read at constant addresses, cleared, or written combinationally
  logic [7:0][31:0] whole;
  always_ff @(posedge clk) if (we[0]) whole[a[0][2:0]] <= d[0];
  assign q_whole = ^whole ? whole[a[1][2:0]] : ~whole[a[1][2:0]];
  logic [31:0][7:0] cst;
  always_ff @(posedge clk) if (we[1]) cst[a[1]] <= d[1][7:0];
  always_comb begin
    q_const = cst[a[2]];
    for (int i = 0; i < 32; i++) q_const ^= cst[i];
  end
  logic [31:0][7:0] clr;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) clr <= '0;
    else if (we[0]) clr[a[0]] <= d[0][7:0];
  assign q_clr = clr[a[1]];
  logic [31:0][7:0] dyn;
  always_comb begin
    for (int i = 0; i < 32; i++) dyn[i] = d[0][7:0] + 8'(i);
    dyn[a[0]] = d[1][7:0];
  end
  assign q_dyn = dyn[a[1]];
endmodule
`undef TOP
