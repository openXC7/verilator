// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

`define REF
`include "t_synth_semantics.v"

// Models of the cells the netlist is made of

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

module tb;
  logic clk = 0, ra = 1, rb = 1, en = 0;
  logic [7:0] d = 0;
  logic [3:0] idx = 0;

  typedef struct packed {
    logic q_two_rst;
    logic [7:0] q_iff;
    logic [1:0] seen;
    logic [7:0] nested;
    logic [7:0] part;
    logic [3:0] oor;
    logic wild;
    logic [63:0] dec;
    logic [7:0] tab;
    logic [3:0] if_cnt;
    logic [3:0] if_twice;
    logic [3:0] if_plus;
    logic [7:0] farr;
    logic [3:0] xmr;
    logic aeq;
    logic [7:0] shifted;
    logic [7:0] q_init;
    logic [3:0] w_or;
    logic [3:0] w_and;
    logic [3:0] w_inst;
    logic [3:0] q_delay;
    logic [7:0] w_elem;
    logic [47:0] q_slots;
    logic w_udp;
  } outs_t;
  outs_t got, expected;
`define PORTS(v) \
    .clk, .ra, .rb, .en, .d, .idx, .q_two_rst(v.q_two_rst), .q_iff(v.q_iff), .seen(v.seen), \
    .nested(v.nested), .part(v.part), .oor(v.oor), .wild(v.wild), .dec(v.dec), .tab(v.tab), \
    .if_cnt(v.if_cnt), .if_twice(v.if_twice), .if_plus(v.if_plus), .farr(v.farr), \
    .xmr(v.xmr), .aeq(v.aeq), .shifted(v.shifted), .q_init(v.q_init), .w_or(v.w_or), .w_and(v.w_and), \
    .w_inst(v.w_inst), .q_delay(v.q_delay), .w_elem(v.w_elem), .q_slots(v.q_slots), \
    .w_udp(v.w_udp)
  t dut(`PORTS(got));
  t_ref model(`PORTS(expected));

`define CHECK(n) \
  if (got.n !== expected.n) begin \
    $display("%%Error: %s: n at %0t: got %h expected %h", what, $time, got.n, expected.n); \
    errors++; \
  end
  int errors = 0;
  task automatic check(input string what);
    `CHECK(q_two_rst)
    `CHECK(q_iff)
    `CHECK(seen)
    `CHECK(nested)
    `CHECK(part)
    `CHECK(oor)
    `CHECK(wild)
    `CHECK(dec)
    `CHECK(tab)
    `CHECK(if_cnt)
    `CHECK(if_twice)
    `CHECK(if_plus)
    `CHECK(farr)
    `CHECK(xmr)
    `CHECK(aeq)
    `CHECK(shifted)
    `CHECK(q_init)
    `CHECK(w_or)
    `CHECK(w_and)
    `CHECK(w_inst)
    `CHECK(q_delay)
    `CHECK(w_elem)
    `CHECK(q_slots)
    `CHECK(w_udp)
  endtask

  initial begin
    #1 check("start");
    // reset by each of the two in turn
    ra = 0; #1 check("ra"); ra = 1; #1 check("ra off");
    d = 8'h02; #1 clk = 1; #1 check("clock"); clk = 0; #1;
    rb = 0; #1 check("rb"); rb = 1; #1 check("rb off");
    for (int n = 0; n < 2000; n++) begin
      d = 8'($urandom); idx = 4'($urandom); en = 1'($urandom);
      ra = ($urandom & 7) != 0;
      rb = ($urandom & 7) != 0;
      #1 check("comb");
      clk = 1; #1 check("clocked");
      clk = 0; #1;
    end
    if (errors != 0) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
