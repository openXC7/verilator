// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

module DUAL_RAIL_ERROR (input clk, input clear, output [1:0] rails);
endmodule

// Registers with an enable and a reset to a mixed value, a carry chain, wide
// multiplexers, distributed RAM, and a synchronizer that must not be doubled
module t(input clk, input rst, input pin, input clear, output [1:0] rails,
         output reg [7:0] acc, output reg [7:0] rd, output reg sync);
  reg pin1 = 1'b0;
  reg r = 1'b1;
  reg [7:0] n = 8'd0;
  reg [7:0] mem [0:63];
  DUAL_RAIL_ERROR chk(.clk(clk), .clear(clear), .rails(rails));
  always @(posedge clk) begin
    pin1 <= pin;
    sync <= pin1;
    r <= rst;
  end
  always @(posedge clk) if (r) n <= 8'd0; else n <= n + 8'd37;
  always @(posedge clk)
    if (r) acc <= 8'hA5;
    else if (sync) begin
      case (n[3:0])
        4'd0: acc <= acc + n;
        4'd1, 4'd9: acc <= acc ^ rd;
        4'd2: acc <= {acc[0], acc[7:1]};
        4'd5: acc <= acc - 8'd3;
        4'd7: acc <= ~acc;
        4'd12: acc <= n;
        default: acc <= acc + 8'd1;
      endcase
      mem[n[5:0]] <= acc;
    end
  always @(posedge clk) rd <= mem[acc[5:0]];
endmodule
