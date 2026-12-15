import wires::*;

module bcu (
  input  bcu_in_type  bcu_in,
  output bcu_out_type bcu_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [0:0] op_signed;
  logic [0:0] equal;
  logic [0:0] less;

  logic [32:0] diff;

  always_comb begin

    op_signed = bcu_in.bcu_op.bcu_blt | bcu_in.bcu_op.bcu_bge;

    diff = {op_signed & bcu_in.rdata1[31], bcu_in.rdata1} - {op_signed & bcu_in.rdata2[31], bcu_in.rdata2};

    equal = ~|(bcu_in.rdata1 ^ bcu_in.rdata2);
    less  = diff[32];

    bcu_out.branch = bcu_in.enable & ((bcu_in.bcu_op.bcu_beq & equal) | (bcu_in.bcu_op.bcu_bne & ~equal) |
                                      ((bcu_in.bcu_op.bcu_blt | bcu_in.bcu_op.bcu_bltu) & less) |
                                      ((bcu_in.bcu_op.bcu_bge | bcu_in.bcu_op.bcu_bgeu) & ~less));

  end

endmodule
