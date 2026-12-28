// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// The dual-rail netlist of t_synth_map_dualrail.v, with models of the cells it is made of: the rails agree while nothing
// is wrong, the outputs are what the source gives, and an upset in any flip-flop but the two that sample a pin is noticed

/* verilator lint_off DECLFILENAME */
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
  integer id;
  initial begin
    id = tb.nffs;
    tb.nffs = tb.nffs + 1;
  end
  always @(posedge C)
    if (tb.wipe) Q <= INIT;
    else Q <= (R ? 1'b0 : CE ? D : Q) ^ (tb.victim == id);
endmodule
module FDSE #(parameter [0:0] INIT = 1) (input C, input CE, input D, input S, output reg Q = INIT);
  integer id;
  initial begin
    id = tb.nffs;
    tb.nffs = tb.nffs + 1;
  end
  always @(posedge C)
    if (tb.wipe) Q <= INIT;
    else Q <= (S ? 1'b1 : CE ? D : Q) ^ (tb.victim == id);
endmodule
module MUXF7 (input I0, input I1, input S, output O);
  assign O = S ? I1 : I0;
endmodule
module MUXF8 (input I0, input I1, input S, output O);
  assign O = S ? I1 : I0;
endmodule
module CARRY4 (input CI, input CYINIT, input [3:0] DI, input [3:0] S, output [3:0] CO, output [3:0] O);
  wire c0 = CI | CYINIT;
  wire c1 = S[0] ? c0 : DI[0];
  wire c2 = S[1] ? c1 : DI[1];
  wire c3 = S[2] ? c2 : DI[2];
  wire c4 = S[3] ? c3 : DI[3];
  assign CO = {c4, c3, c2, c1};
  assign O = S ^ {c3, c2, c1, c0};
endmodule
module RAM64X1D #(parameter [63:0] INIT = 0)
  (input WCLK, input WE, input D, input A0, input A1, input A2, input A3, input A4, input A5,
   input DPRA0, input DPRA1, input DPRA2, input DPRA3, input DPRA4, input DPRA5, output SPO, output DPO);
  reg [63:0] m = INIT;
  assign SPO = m[{A5, A4, A3, A2, A1, A0}];
  assign DPO = m[{DPRA5, DPRA4, DPRA3, DPRA2, DPRA1, DPRA0}];
  always @(posedge WCLK)
    if (tb.wipe) m <= INIT;
    else if (WE) m[{A5, A4, A3, A2, A1, A0}] <= D;
endmodule

module tb;
  integer nffs = 0;
  integer victim = -1;
  reg wipe = 0, clk = 0, rst = 1, pin = 0, clear = 0;
  wire [1:0] rails;
  wire [7:0] acc, rd;
  wire sync;
  t dut(.clk(clk), .rst(rst), .pin(pin), .clear(clear), .rails(rails), .acc(acc), .rd(rd), .sync(sync));

  // the source's behaviour
  reg p1, s, r;
  reg [7:0] n, a, q, m [0:63];
  integer wrong = 0, missed = 0;
  task step(input integer cyc, input integer who);
    rst = cyc < 4;
    pin = cyc > 8 && (cyc % 7) != 0;
    victim = who;
    #1 clk = 1;
    #1 clk = 0;
    victim = -1;
    begin
      automatic reg [7:0] a1 = a, n1 = n, q1 = q;
      q = m[a1[5:0]];
      if (r) a = 8'hA5;
      else if (s) begin
        case (n1[3:0])
          4'd0: a = a1 + n1;
          4'd1, 4'd9: a = a1 ^ q1;
          4'd2: a = {a1[0], a1[7:1]};
          4'd5: a = a1 - 8'd3;
          4'd7: a = ~a1;
          4'd12: a = n1;
          default: a = a1 + 8'd1;
        endcase
      end
      if (s) m[n1[5:0]] = a1;
      n = r ? 8'd0 : n1 + 8'd37;
      s = p1;
      p1 = pin;
      r = rst;
    end
  endtask
  task start;
    wipe = 1;
    #1 clk = 1;
    #1 clk = 0;
    wipe = 0;
    p1 = 0; s = 0; r = 1; n = 0; a = 0; q = 0;
    for (int i = 0; i < 64; ++i) m[i] = 0;
  endtask
  initial begin
    #1;
    start;
    for (int c = 0; c < 400; ++c) begin
      step(c, -1);
      if (rails !== 2'b01 || (c > 2 && (acc !== a || rd !== q || sync !== s))) wrong = wrong + 1;
    end
    for (int f = 0; f < nffs; ++f) begin
      start;
      for (int c = 0; c < 60; ++c) step(c, c == 25 ? f : -1);
      if (rails === 2'b01) missed = missed + 1;
    end
    if (wrong != 0 || missed != 2) begin
      $write("%%Error: %0d wrong cycles, %0d of %0d upsets missed (2 expected)\n", wrong, missed, nffs);
      $stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
