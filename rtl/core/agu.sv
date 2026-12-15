import constants::*;
import wires::*;
import functions::*;

module agu (
  input  agu_in_type  agu_in,
  output agu_out_type agu_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [31:0] address;
  logic [ 0:0] sel;

  logic [0:0] op_byte;
  logic [0:0] op_half;
  logic [0:0] op_word;

  logic [3:0] lane;

  always_comb begin

    sel = agu_in.auipc | agu_in.jal | agu_in.branch;

    address    = multiplexer(agu_in.rdata1, agu_in.pc, sel) + agu_in.imm;
    address[0] = address[0] & ~agu_in.jalr;

    op_byte = agu_in.lsu_op.lsu_sb | agu_in.lsu_op.lsu_lb | agu_in.lsu_op.lsu_lbu;
    op_half = agu_in.lsu_op.lsu_sh | agu_in.lsu_op.lsu_lh | agu_in.lsu_op.lsu_lhu;
    op_word = agu_in.lsu_op.lsu_sw | agu_in.lsu_op.lsu_lw;

    lane = {address[1] & address[0], address[1] & ~address[0], ~address[1] & address[0], ~address[1] & ~address[0]};

    agu_out.address    = address;
    agu_out.byteenable = {4{op_word}} | ({4{op_half}} & {{2{address[1]}}, {2{~address[1]}}}) | ({4{op_byte}} & lane);

    agu_out.exception = (agu_in.load | agu_in.store) & ((op_half & address[0]) | (op_word & |address[1:0]));
    agu_out.ecause    = (agu_in.load == 1) ? except_load_addr_misalign : except_store_addr_misalign;

  end

endmodule
