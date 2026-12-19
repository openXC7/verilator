// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// The mapped netlist of t_synth_map_areset.v against its behaviour, with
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

`define TOP ref_t
`include "t/t_synth_map_areset.v"

module tb;
  logic clk = 0, rst_n = 1, rst = 0, e = 0, we = 0;
  logic [7:0] d = 0;
  logic [2:0] a = 0;
  wire [99:0] q_wide_m, q_wide_r;
  wire [7:0] q_loop_m, q_loop_r;
  wire [7:0] q_pat_m, q_pat_r;
  wire [7:0] q_par_m, q_par_r;
  wire [7:0] q_flush_m, q_flush_r;
  wire q_both0_m, q_both0_r;
  wire q_both1_m, q_both1_r;
  wire [7:0] q_const_m, q_const_r;
  wire [15:0] q_slice_m, q_slice_r;
  wire [15:0] q_cut_m, q_cut_r;
  wire [7:0] q_held_m, q_held_r;
  wire [7:0] q_mixed_m, q_mixed_r;
  wire [7:0] q_same_m, q_same_r;
  wire q_gate_m, q_gate_r;
  wire [7:0] q_eq_m, q_eq_r;
  wire [7:0] q_nest_m, q_nest_r;
  wire [7:0] q_func_m, q_func_r;
  wire [7:0] q_only_m, q_only_r;
  wire [7:0] q_ram_m, q_ram_r;
  wire [7:0] q_each_m, q_each_r;
  t dut(.clk(clk), .rst_n(rst_n), .rst(rst), .d(d), .a(a), .e(e), .we(we),
    .q_wide(q_wide_m),
    .q_loop(q_loop_m),
    .q_pat(q_pat_m),
    .q_par(q_par_m),
    .q_flush(q_flush_m),
    .q_both0(q_both0_m),
    .q_both1(q_both1_m),
    .q_const(q_const_m),
    .q_slice(q_slice_m),
    .q_cut(q_cut_m),
    .q_held(q_held_m),
    .q_mixed(q_mixed_m),
    .q_same(q_same_m),
    .q_gate(q_gate_m),
    .q_eq(q_eq_m),
    .q_nest(q_nest_m),
    .q_func(q_func_m),
    .q_only(q_only_m),
    .q_ram(q_ram_m),
    .q_each(q_each_m));
  ref_t refm(.clk(clk), .rst_n(rst_n), .rst(rst), .d(d), .a(a), .e(e), .we(we),
    .q_wide(q_wide_r),
    .q_loop(q_loop_r),
    .q_pat(q_pat_r),
    .q_par(q_par_r),
    .q_flush(q_flush_r),
    .q_both0(q_both0_r),
    .q_both1(q_both1_r),
    .q_const(q_const_r),
    .q_slice(q_slice_r),
    .q_cut(q_cut_r),
    .q_held(q_held_r),
    .q_mixed(q_mixed_r),
    .q_same(q_same_r),
    .q_gate(q_gate_r),
    .q_eq(q_eq_r),
    .q_nest(q_nest_r),
    .q_func(q_func_r),
    .q_only(q_only_r),
    .q_ram(q_ram_r),
    .q_each(q_each_r));
  task check(input string when_);
    if (q_wide_m !== q_wide_r) begin
      $write("%%Error: %0t %s: q_wide netlist %h source %h\n", $time, when_, q_wide_m, q_wide_r);
      $stop;
    end
    if (q_loop_m !== q_loop_r) begin
      $write("%%Error: %0t %s: q_loop netlist %h source %h\n", $time, when_, q_loop_m, q_loop_r);
      $stop;
    end
    if (q_pat_m !== q_pat_r) begin
      $write("%%Error: %0t %s: q_pat netlist %h source %h\n", $time, when_, q_pat_m, q_pat_r);
      $stop;
    end
    if (q_par_m !== q_par_r) begin
      $write("%%Error: %0t %s: q_par netlist %h source %h\n", $time, when_, q_par_m, q_par_r);
      $stop;
    end
    if (q_flush_m !== q_flush_r) begin
      $write("%%Error: %0t %s: q_flush netlist %h source %h\n", $time, when_, q_flush_m, q_flush_r);
      $stop;
    end
    if (q_both0_m !== q_both0_r) begin
      $write("%%Error: %0t %s: q_both0 netlist %h source %h\n", $time, when_, q_both0_m, q_both0_r);
      $stop;
    end
    if (q_both1_m !== q_both1_r) begin
      $write("%%Error: %0t %s: q_both1 netlist %h source %h\n", $time, when_, q_both1_m, q_both1_r);
      $stop;
    end
    if (q_const_m !== q_const_r) begin
      $write("%%Error: %0t %s: q_const netlist %h source %h\n", $time, when_, q_const_m, q_const_r);
      $stop;
    end
    if (q_slice_m !== q_slice_r) begin
      $write("%%Error: %0t %s: q_slice netlist %h source %h\n", $time, when_, q_slice_m, q_slice_r);
      $stop;
    end
    if (q_cut_m !== q_cut_r) begin
      $write("%%Error: %0t %s: q_cut netlist %h source %h\n", $time, when_, q_cut_m, q_cut_r);
      $stop;
    end
    if (q_held_m !== q_held_r) begin
      $write("%%Error: %0t %s: q_held netlist %h source %h\n", $time, when_, q_held_m, q_held_r);
      $stop;
    end
    if (q_mixed_m !== q_mixed_r) begin
      $write("%%Error: %0t %s: q_mixed netlist %h source %h\n", $time, when_, q_mixed_m, q_mixed_r);
      $stop;
    end
    if (q_same_m !== q_same_r) begin
      $write("%%Error: %0t %s: q_same netlist %h source %h\n", $time, when_, q_same_m, q_same_r);
      $stop;
    end
    if (q_gate_m !== q_gate_r) begin
      $write("%%Error: %0t %s: q_gate netlist %h source %h\n", $time, when_, q_gate_m, q_gate_r);
      $stop;
    end
    if (q_eq_m !== q_eq_r) begin
      $write("%%Error: %0t %s: q_eq netlist %h source %h\n", $time, when_, q_eq_m, q_eq_r);
      $stop;
    end
    if (q_nest_m !== q_nest_r) begin
      $write("%%Error: %0t %s: q_nest netlist %h source %h\n", $time, when_, q_nest_m, q_nest_r);
      $stop;
    end
    if (q_func_m !== q_func_r) begin
      $write("%%Error: %0t %s: q_func netlist %h source %h\n", $time, when_, q_func_m, q_func_r);
      $stop;
    end
    if (q_only_m !== q_only_r) begin
      $write("%%Error: %0t %s: q_only netlist %h source %h\n", $time, when_, q_only_m, q_only_r);
      $stop;
    end
    if (q_ram_m !== q_ram_r) begin
      $write("%%Error: %0t %s: q_ram netlist %h source %h\n", $time, when_, q_ram_m, q_ram_r);
      $stop;
    end
    if (q_each_m !== q_each_r) begin
      $write("%%Error: %0t %s: q_each netlist %h source %h\n", $time, when_, q_each_m, q_each_r);
      $stop;
    end
  endtask
  initial begin
    // registers the reset leaves alone, and the RAM, start at the same value in both
    for (int i = 0; i < 64; ++i) refm.ram[i] = 0;
    refm.q_held = 0;
    refm.q_mixed = 0;
    refm.q_same = 0;
    #1 rst_n = 0;
    rst = 1;
    #1 check("first reset, no clock yet");
    for (int i = 0; i < 4000; ++i) begin
      #1 clk = 1;
      #1 check("clock");
      clk = 0;
      {d, a, e, we} = 13'($urandom);
      #1 check("inputs changed");
      // the resets come and go between clock edges
      if (rst_n ? $urandom_range(0, 30) == 0 : $urandom_range(0, 2) == 0) begin
        // q_same would load in simulation on the reset's edge, which no register without a
        // reset does: have it loaded already
        d = refm.q_same;
        rst_n = ~rst_n;
        #1 check("rst_n changed");
      end
      // and are over before the next one
      if (rst_n && $urandom_range(0, 15) == 0) begin
        d = refm.q_same;
        rst_n = 0;
        #1 check("rst_n pulse");
        rst_n = 1;
        #1 check("after rst_n pulse");
      end
      if (rst ? $urandom_range(0, 2) == 0 : $urandom_range(0, 30) == 0) begin
        rst = ~rst;
        #1 check("rst changed");
      end
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
