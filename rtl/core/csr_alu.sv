import wires::*;
import functions::*;

module csr_alu (
  input  csr_alu_in_type  csr_alu_in,
  output csr_alu_out_type csr_alu_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [31:0] rdata1;
  logic [ 0:0] op_set;
  logic [ 0:0] op_clr;

  always_comb begin

    rdata1 = multiplexer(csr_alu_in.imm, csr_alu_in.rdata1, csr_alu_in.sel);
    op_set = csr_alu_in.csr_op.csrrs | csr_alu_in.csr_op.csrrsi;
    op_clr = csr_alu_in.csr_op.csrrc | csr_alu_in.csr_op.csrrci;

    csr_alu_out.cdata = ({32{op_set | op_clr}} & csr_alu_in.cdata & ~({32{op_clr}} & rdata1)) |
        ({32{~op_clr}} & rdata1);

  end

endmodule
