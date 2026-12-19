// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// The mapped netlist of t_synth_map_static.v against its behaviour, with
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

module LDCE #(parameter [0:0] INIT = 0) (input G, input GE, input D, input CLR, output reg Q = INIT);
  always_latch if (CLR) Q = 1'b0; else if (G && GE) Q = D;
endmodule
module LDPE #(parameter [0:0] INIT = 1) (input G, input GE, input D, input PRE, output reg Q = INIT);
  always_latch if (PRE) Q = 1'b1; else if (G && GE) Q = D;
endmodule

`define TOP ref_t
`include "t/t_synth_map_static.v"

module tb;
  logic clk = 0, rst_n = 1, en = 0;
  logic [3:0] a = 0;
  wire [3:0] q_count_m, q_count_r;
  wire [3:0] q_old_m, q_old_r;
  wire [3:0] q_rst_m, q_rst_r;
  wire [3:0] q_const_m, q_const_r;
  wire [3:0] q_auto_m, q_auto_r;
  wire [3:0] q_path_m, q_path_r;
  wire [3:0] q_latch_m, q_latch_r;
  t dut(.clk(clk), .rst_n(rst_n), .a(a), .en(en),
    .q_count(q_count_m),
    .q_old(q_old_m),
    .q_rst(q_rst_m),
    .q_const(q_const_m),
    .q_auto(q_auto_m),
    .q_path(q_path_m),
    .q_latch(q_latch_m));
  ref_t refm(.clk(clk), .rst_n(rst_n), .a(a), .en(en),
    .q_count(q_count_r),
    .q_old(q_old_r),
    .q_rst(q_rst_r),
    .q_const(q_const_r),
    .q_auto(q_auto_r),
    .q_path(q_path_r),
    .q_latch(q_latch_r));
  task check;
    if (q_count_m !== q_count_r) begin
      $write("%%Error: %0t: q_count netlist %h source %h\n", $time, q_count_m, q_count_r);
      $stop;
    end
    if (q_old_m !== q_old_r) begin
      $write("%%Error: %0t: q_old netlist %h source %h\n", $time, q_old_m, q_old_r);
      $stop;
    end
    if (q_rst_m !== q_rst_r) begin
      $write("%%Error: %0t: q_rst netlist %h source %h\n", $time, q_rst_m, q_rst_r);
      $stop;
    end
    if (q_const_m !== q_const_r) begin
      $write("%%Error: %0t: q_const netlist %h source %h\n", $time, q_const_m, q_const_r);
      $stop;
    end
    if (q_auto_m !== q_auto_r) begin
      $write("%%Error: %0t: q_auto netlist %h source %h\n", $time, q_auto_m, q_auto_r);
      $stop;
    end
    if (q_path_m !== q_path_r) begin
      $write("%%Error: %0t: q_path netlist %h source %h\n", $time, q_path_m, q_path_r);
      $stop;
    end
    if (q_latch_m !== q_latch_r) begin
      $write("%%Error: %0t: q_latch netlist %h source %h\n", $time, q_latch_m, q_latch_r);
      $stop;
    end
  endtask
  initial begin
    #1 check;
    for (int i = 0; i < 2000; ++i) begin
      #1 clk = 1;
      #1 check;  // the first clocks see the power-up values
      clk = 0;
      if (i == 4) rst_n = 0;
      if (i == 6) rst_n = 1;
      #1 a = 4'($urandom);
      #1 en = 1'($urandom);
      #1 check;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
