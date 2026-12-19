// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

module t(input clk, input rst_n, input we, input [9:0] a, input [15:0] d, input [15:0] boot,
         output logic [15:0] pc, output logic [15:0] late, output logic [15:0] q);
  // an asynchronous load: no register has one
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) pc <= boot;
    else pc <= pc + 16'd2;
  // the last assignment overrides the reset
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) late <= '0;
    else late <= d;
    if (we) late <= 16'h1;
  end
  // a memory too big to be registers
  logic [15:0] mem[512];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) for (int i = 0; i < 512; ++i) mem[i] <= '0;
    else if (we) mem[a[8:0]] <= d;
  end
  always_ff @(posedge clk) q <= mem[a[8:0]];
endmodule
