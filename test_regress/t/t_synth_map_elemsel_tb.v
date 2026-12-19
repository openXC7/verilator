// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// The mapped netlist of t_synth_map_elemsel.v against its behaviour, with
// models of the cells it is made of

module LUT1 #(parameter [1:0] INIT = 0) (input I0, output O);
  assign O = INIT[I0];
endmodule
module LUT2 #(parameter [3:0] INIT = 0) (input I0, input I1, output O);
  assign O = INIT[{I1, I0}];
endmodule
module LUT3 #(parameter [7:0] INIT = 0) (input I0, input I1, input I2, output O);
  assign O = INIT[{I2, I1, I0}];
endmodule
module LUT4 #(parameter [15:0] INIT = 0) (input I0, input I1, input I2, input I3, output O);
  assign O = INIT[{I3, I2, I1, I0}];
endmodule
module LUT5 #(parameter [31:0] INIT = 0) (input I0, input I1, input I2, input I3, input I4, output O);
  assign O = INIT[{I4, I3, I2, I1, I0}];
endmodule
module LUT6 #(parameter [63:0] INIT = 0)
  (input I0, input I1, input I2, input I3, input I4, input I5, output O);
  assign O = INIT[{I5, I4, I3, I2, I1, I0}];
endmodule
module FDRE #(parameter [0:0] INIT = 0) (input C, input CE, input D, input R, output reg Q = INIT);
  always @(posedge C) if (R) Q <= 1'b0; else if (CE) Q <= D;
endmodule
module FDSE #(parameter [0:0] INIT = 1) (input C, input CE, input D, input S, output reg Q = INIT);
  always @(posedge C) if (S) Q <= 1'b1; else if (CE) Q <= D;
endmodule

module FDCE #(parameter [0:0] INIT = 0) (input C, input CE, input D, input CLR, output reg Q = INIT);
  always @(posedge C or posedge CLR) if (CLR) Q <= 1'b0; else if (CE) Q <= D;
endmodule
module FDPE #(parameter [0:0] INIT = 1) (input C, input CE, input D, input PRE, output reg Q = INIT);
  always @(posedge C or posedge PRE) if (PRE) Q <= 1'b1; else if (CE) Q <= D;
endmodule
module MUXF7(input I0, input I1, input S, output O);
  assign O = S ? I1 : I0;
endmodule
module MUXF8(input I0, input I1, input S, output O);
  assign O = S ? I1 : I0;
endmodule
module CARRY4(input CI, input CYINIT, input [3:0] DI, input [3:0] S, output reg [3:0] CO,
              output reg [3:0] O);
  always_comb begin
    reg carry;
    carry = CI | CYINIT;
    for (int i = 0; i < 4; ++i) begin
      O[i] = S[i] ^ carry;
      CO[i] = S[i] ? carry : DI[i];
      carry = CO[i];
    end
  end
endmodule
module RAM64X1D #(parameter [63:0] INIT = 0)
  (input WCLK, input WE, input D, input A0, input A1, input A2, input A3, input A4, input A5,
   input DPRA0, input DPRA1, input DPRA2, input DPRA3, input DPRA4, input DPRA5, output SPO,
   output DPO);
  reg [63:0] mem = INIT;
  assign SPO = mem[{A5, A4, A3, A2, A1, A0}];
  assign DPO = mem[{DPRA5, DPRA4, DPRA3, DPRA2, DPRA1, DPRA0}];
  always @(posedge WCLK) if (WE) mem[{A5, A4, A3, A2, A1, A0}] <= D;
endmodule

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
`define TOP ref_t
`include "t/t_synth_map_elemsel.v"

module tb;
  logic clk = 0, rst_n = 1, b = 0, we = 0;
  logic [2:0] a = 0, h = 0;
  logic [3:0] d = 0;
  logic [7:0] addr = 0;
  wire [19:0] q_bht_m, q_bht_r;
  wire [1:0] q_cnt_m, q_cnt_r;
  wire [15:0] q_nb_m, q_nb_r;
  wire [15:0] q_any_m, q_any_r;
  wire [11:0] q_comb_m, q_comb_r;
  wire q_in_m, q_in_r;
  wire [95:0] q_tag_m, q_tag_r;
  wire [7:0] q_pick_m, q_pick_r;
  t dut(.clk(clk), .rst_n(rst_n), .a(a), .b(b), .h(h), .d(d), .we(we), .addr(addr),
    .q_bht(q_bht_m),
    .q_cnt(q_cnt_m),
    .q_nb(q_nb_m),
    .q_any(q_any_m),
    .q_comb(q_comb_m),
    .q_in(q_in_m),
    .q_tag(q_tag_m),
    .q_pick(q_pick_m));
  ref_t refm(.clk(clk), .rst_n(rst_n), .a(a), .b(b), .h(h), .d(d), .we(we), .addr(addr),
    .q_bht(q_bht_r),
    .q_cnt(q_cnt_r),
    .q_nb(q_nb_r),
    .q_any(q_any_r),
    .q_comb(q_comb_r),
    .q_in(q_in_r),
    .q_tag(q_tag_r),
    .q_pick(q_pick_r));
  task check;
    if (q_bht_m !== q_bht_r) begin
      $write("%%Error: %0t: q_bht netlist %h source %h\n", $time, q_bht_m, q_bht_r);
      $stop;
    end
    if (q_cnt_m !== q_cnt_r) begin
      $write("%%Error: %0t: q_cnt netlist %h source %h\n", $time, q_cnt_m, q_cnt_r);
      $stop;
    end
    if (q_nb_m !== q_nb_r) begin
      $write("%%Error: %0t: q_nb netlist %h source %h\n", $time, q_nb_m, q_nb_r);
      $stop;
    end
    if (q_any_m !== q_any_r) begin
      $write("%%Error: %0t: q_any netlist %h source %h\n", $time, q_any_m, q_any_r);
      $stop;
    end
    if (q_comb_m !== q_comb_r) begin
      $write("%%Error: %0t: q_comb netlist %h source %h\n", $time, q_comb_m, q_comb_r);
      $stop;
    end
    if (q_in_m !== q_in_r) begin
      $write("%%Error: %0t: q_in netlist %h source %h\n", $time, q_in_m, q_in_r);
      $stop;
    end
    if (q_tag_m !== q_tag_r) begin
      $write("%%Error: %0t: q_tag netlist %h source %h\n", $time, q_tag_m, q_tag_r);
      $stop;
    end
    if (q_pick_m !== q_pick_r) begin
      $write("%%Error: %0t: q_pick netlist %h source %h\n", $time, q_pick_m, q_pick_r);
      $stop;
    end
  endtask
  initial begin
    #1 rst_n = 0;
    #1 rst_n = 1;
    #1 check;
    for (int i = 0; i < 20000; ++i) begin
      #1 clk = 1;
      #1 check;
      clk = 0;
      {a, b, h, d, we, addr} = 20'($urandom);
      #1 check;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
