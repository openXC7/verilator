// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Jonathan Kimmitt
// SPDX-License-Identifier: CC0-1.0

// Compiled twice, as the design (DUT) that is mapped to a netlist and as the
// reference (REF) the test bench compares that netlist with.

// verilator lint_off WIDTHTRUNC
// verilator lint_off MULTIDRIVEN
// verilator lint_off SELRANGE

`ifdef REF
 `define NAME(n) n``_ref
`else
 `define NAME(n) n
`endif

primitive `NAME(udp)(output y, input a, input b, input c);
  table
    0 0 ? : 1;
    1 ? 0 : 1;
    1 1 1 : 0;
    0 1 ? : 0;
    1 0 1 : 0;
  endtable
endprimitive

package `NAME(pkg);
  parameter int TABLE[4] = '{3, 14, 15, 92};
endpackage

// An interface with a port and logic of its own, and a method
interface `NAME(ifc)(input logic clk, input logic [3:0] step);
  logic [3:0] cnt = 4'd2;
  logic [3:0] twice;
  always_ff @(posedge clk) cnt <= cnt + step;
  assign twice = cnt << 1;
  function automatic logic [3:0] plus(input logic [3:0] x);
    return cnt + x;
  endfunction
endinterface

module `NAME(leaf)(input logic [3:0] i, output logic [3:0] o);
  logic [3:0] inner;
  assign inner = ~i;
  assign o = inner ^ 4'h5;
endmodule

module `NAME(t)(
    input logic clk,
    input logic ra, input logic rb, input logic en,
    input logic [7:0] d,
    input logic [3:0] idx,
    output logic q_two_rst,
    output logic [7:0] q_iff,
    output logic [1:0] seen,
    output logic [7:0] nested,
    output logic [7:0] part,
    output logic [3:0] oor,
    output logic wild,
    output logic [63:0] dec,
    output logic [7:0] tab,
    output logic [3:0] if_cnt, output logic [3:0] if_twice, output logic [3:0] if_plus,
    output logic [7:0] farr,
    output logic [3:0] xmr,
    output logic aeq,
    output logic [7:0] shifted,
    output logic [7:0] q_init,
    output logic [3:0] w_or, output logic [3:0] w_and, output logic [3:0] w_inst,
    output logic [3:0] q_delay,
    output logic [7:0] w_elem,
    output logic [47:0] q_slots,
    output logic w_udp
);
  // Two asynchronous resets to the same value, of a one-bit register
  always_ff @(posedge clk or negedge ra or negedge rb)
    if (!ra || !rb) q_two_rst <= 1'b1;
    else q_two_rst <= d[0];

  always_ff @(posedge clk iff en) q_iff <= d;

  // break before an assignment of the same iteration
  always_comb begin
    seen = '0;
    for (int i = 0; i < 2; i++) begin
      if (!d[i]) break;
      seen[i] = 1'b1;
      if (d[i + 2]) break;
    end
  end

  // locals of one name in nested blocks of a function
  function automatic logic [7:0] f_nested(input logic [7:0] a);
    logic [7:0] x;
    x = a + 8'd1;
    begin : inner
      logic [7:0] x;
      x = a ^ 8'h55;
      f_nested = x;
    end
    f_nested = f_nested + x;
  endfunction
  assign nested = f_nested(d);

  // a part-select that reaches past the end still has the bits before it
  wire [3:0] partRaw = d[idx[2:0] +: 4];
  assign part = {4'b0, partRaw & (4'hf >> (idx[2:0] > 4 ? idx[2:0] - 3'd4 : 3'd0))};

  // a write out of range changes nothing
  logic [3:0] small_arr[8];
  always_comb begin
    for (int i = 0; i < 8; i++) small_arr[i] = 4'(i);
`ifdef REF
    if (idx < 8) small_arr[idx[2:0]] = 4'hf;
`else
    small_arr[idx] = 4'hf;
`endif
  end
  assign oor = small_arr[d[2:0]];

  // wildcards beside bits that are not constant
`ifdef REF
  assign wild = d[7:4] == idx;
`else
  assign wild = d ==? {idx, 4'bxxxx};
`endif

  // an unsized decimal with the top bit of its minimum width set
`ifdef REF
  assign dec = 64'h1_2a05_f200;
`else
  assign dec = 5000000000;
`endif

  // elements of an unpacked parameter of a package
  assign tab = 8'(`NAME(pkg)::TABLE[d[1:0]]);

  `NAME(ifc) bus(.clk(clk), .step(d[3:0]));
  assign if_cnt = bus.cnt;
  assign if_twice = bus.twice;
  assign if_plus = bus.plus(idx);

  // an array local to a function
  function automatic logic [7:0] f_arr(input logic [7:0] a);
    logic [7:0] w[4];
    w[0] = a;
    for (int i = 1; i < 4; i++) w[i] = (w[i-1] << 1) ^ 8'(i);
    return w[3] ^ w[a[1:0]];
  endfunction
  assign farr = f_arr(d);

  // a hierarchical reference into an instance
  logic [3:0] leaf_o;
  `NAME(leaf) u(.i(d[3:0]), .o(leaf_o));
  assign xmr = u.inner ^ leaf_o;

  // arrays compared, and assigned in slices
  logic [7:0] pipe[3];
  always_ff @(posedge clk)
    if (!ra) pipe <= '{default: 8'h0};
    else begin
      pipe[0] <= d;
      pipe[1:2] <= pipe[0:1];
    end
  assign shifted = pipe[2];
  logic [7:0] other[3];
  assign other = '{d, d, d};
  assign aeq = pipe == other;

  // the last initial value counts
  initial q_init = 8'h11;
  initial q_init = q_init + 8'h22;
  always_ff @(posedge clk) if (en) q_init <= q_init + d;

  // nets with several drivers that their type resolves
`ifdef REF
  assign w_or = d[3:0] | (idx & 4'h9) | {1'b0, d[5:4], 1'b0};
  assign w_and = d[3:0] & {idx[1:0], d[7:6]};
  assign w_inst = leaf_o | idx;
`else
  wor [3:0] n_or;
  assign n_or = d[3:0];
  assign n_or[2:1] = d[5:4];
  assign n_or = idx & 4'h9;
  assign w_or = n_or;
  wand [3:0] n_and;
  assign n_and = d[3:0];
  assign n_and[1:0] = d[7:6];
  assign {n_and[3], n_and[2]} = idx[1:0];
  assign w_and = n_and;
  wor [3:0] n_inst;
  `NAME(leaf) u2(.i(d[3:0]), .o(n_inst));
  assign n_inst = idx;
  assign w_inst = n_inst;
`endif

  // a delay takes no time in hardware, but the statement after it counts
  always @(posedge clk) begin
    q_delay <= d[3:0];
`ifdef REF
    if (en) q_delay <= ~d[3:0];
`else
    if (en) #0 q_delay <= ~d[3:0];
`endif
  end

  // out of range in one element of a packed array is not in range in the next
  logic [1:0][3:0] elems;
  always_comb begin
    elems = d;
`ifdef REF
    if (idx < 4) elems[0][idx[1:0]] = 1'b1;
`else
    elems[0][5] = ~d[5];
    elems[0][idx] = 1'b1;
`endif
  end
  assign w_elem = elems;

  // a variable part of a member of a variable element, which may not be there
  typedef struct packed { logic v; logic [1:0][6:0] key; logic p; } slot_t;
  slot_t [2:0] slots;
  always_ff @(posedge clk)
    if (en) begin
`ifdef REF
      for (int i = 0; i < 3; i++)
        if (d[1:0] == 2'(i)) begin
          slots[i].v <= 1'b1;
          for (int b = 0; b < 3; b++)
            if (int'(d[4:2]) + b < 7) slots[i].key[d[5]][int'(d[4:2]) + b] <= idx[b];
        end
`else
      slots[d[1:0]].v <= 1'b1;
      slots[d[1:0]].key[d[5]][d[4:2] +: 3] <= idx[2:0];
`endif
    end
  assign q_slots = slots;

  // a user-defined primitive
  `NAME(udp) u_udp (w_udp, d[0], d[1], d[2]);
endmodule
