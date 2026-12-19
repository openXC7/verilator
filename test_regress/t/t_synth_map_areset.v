// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// Asynchronous resets however their reset arm is written.  The test bench includes this file
// again, under another module name, as the reference for the mapped netlist.
`ifndef TOP
 `define TOP t
`endif

module `TOP #(parameter bit OPT = 1'b1, parameter bit OFF = 1'b0)
  (input clk, input rst_n, input rst, input [7:0] d, input [2:0] a, input e, input we,
   output logic [99:0] q_wide, output logic [7:0] q_loop, output logic [7:0] q_pat,
   output logic [7:0] q_par, output logic [7:0] q_flush, output logic q_both0,
   output logic q_both1, output logic [7:0] q_const, output logic [15:0] q_slice,
   output logic [15:0] q_cut, output logic [7:0] q_held, output logic [7:0] q_mixed,
   output logic [7:0] q_same, output logic q_gate, output logic [7:0] q_eq,
   output logic [7:0] q_nest, output logic [7:0] q_func, output logic [7:0] q_only,
   output logic [7:0] q_ram, output logic [7:0] q_each);

  typedef struct packed { logic [3:0] hi; logic [1:0] mid; logic [1:0] lo; } s_t;
  s_t pat;
  logic [7:0] arr[8];  // 64 bits: registers
  logic [11:0] mem[16];  // 192 bits: cleared, so registers as well
  logic [7:0] ram[64];  // never cleared, in a block with a reset
  logic [7:0] each[4];

  // over 64 bits of reset value
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) q_wide <= {36'h5_a5a5_0001, 64'h8000_0000_0000_0123};
    else if (e) q_wide <= {q_wide[91:0], d};

  // loops, with blocking and nonblocking index uses
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (int i = 0; i < 8; ++i) arr[i] <= 8'(i * 3);
      for (int i = 0; i < 16; ++i) mem[i] <= '0;
      q_loop <= '0;
    end
    else begin
      if (we) begin
        arr[a] <= d;
        mem[{e, a}] <= {d[3:0], d};
      end
      q_loop <= arr[a ^ 3'd1] ^ mem[{we, a}][11:4];
    end
  end

  // a loop around the if
  always_ff @(posedge clk, posedge rst) begin
    for (int i = 0; i < 4; ++i) begin
      if (rst) each[i] <= 8'h11 << i;
      else if (a[1:0] == 2'(i)) each[i] <= d;
    end
  end
  assign q_each = each[a[2:1]];

  // an assignment pattern
  always_ff @(posedge clk or negedge rst_n)
    if (~rst_n) pat <= '{mid: 2'h2, default: '0};
    else pat <= s_t'(d);
  assign q_pat = pat;

  // parameter ifs in the reset arm, and around all of it
  always_ff @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      if (OPT) q_par <= 8'h3c;
      if (OFF) q_par <= 8'hff;
    end
    else q_par <= d;
  end
  always_ff @(posedge clk or negedge rst_n) begin
    if (OPT) begin
      if (!rst_n) q_nest <= 8'h42;
      else q_nest <= d + 8'd1;
    end
  end

  // a synchronous clear below the reset
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) q_flush <= 8'h80;
    else if (we) q_flush <= '0;
    else if (e) q_flush <= q_flush + d;

  // both arms constant: the edge says which is the reset
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) q_both0 <= 1'b0;
    else q_both0 <= 1'b1;
  always_ff @(posedge clk or posedge rst)
    if (rst) q_both1 <= 1'b1;
    else q_both1 <= 1'b0;
  always_ff @(posedge clk or negedge rst_n)
    if (rst_n) q_const <= 8'h81;
    else q_const <= 8'h18;

  // slices with enables of their own; arms cut differently
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) q_slice <= 16'h1234;
    else begin
      if (e) q_slice[7:0] <= d;
      q_slice[15:8] <= d ^ 8'h5;
    end
  end
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      q_cut[3:0] <= 4'h9;
      q_cut[15:4] <= 12'habc;
    end
    else begin
      q_cut[7:0] <= d;
      if (we) q_cut[15:8] <= ~d;
    end
  end

  // a register, or part of one, that the reset leaves alone
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) q_mixed[7:4] <= 4'h6;
    else begin
      if (e) q_mixed <= d;
      if (we) q_held <= d;
    end
  end

  // folded to a gate; compared with a constant; a function; only the reset arm
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) q_gate <= 1'b1;
    else q_gate <= d[0] & e;
  // q_same: the same in both arms, as if it had no reset
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      q_func <= init(4'h5);
      q_same <= d;
    end
    else begin
      q_func <= init(d[3:0]);
      q_same <= d;
    end
  end
  always @(posedge clk or posedge rst)
    if (rst == 1'b1) q_eq <= 8'h0f;
    else q_eq <= q_eq + 8'd1;
  function automatic logic [7:0] init(input logic [3:0] x);
    for (int i = 0; i < 4; ++i) init[i*2+:2] = {x[i], ~x[i]};
  endfunction
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) q_only <= 8'h77;
  end

  // a memory written in the block is not written in reset
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) q_ram <= '0;
    else begin
      if (we) ram[{e, e, 1'b0, a}] <= d;
      q_ram <= ram[{e, e, 1'b0, a}];
    end
  end
endmodule
`undef TOP
