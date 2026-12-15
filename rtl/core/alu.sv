import wires::*;
import functions::*;

module alu (
  input  alu_in_type  alu_in,
  output alu_out_type alu_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [31:0] rdata2;
  logic [31:0] result;

  logic [0:0] subtract;

  logic [32:0] op1;
  logic [32:0] op2;
  logic [32:0] sum;

  logic [ 0:0] shift_sign;
  logic [31:0] shift_in;
  logic [31:0] shift_right;
  logic [31:0] shift_left;

  always_comb begin

    rdata2 = multiplexer(alu_in.imm, alu_in.rdata2, alu_in.sel);

    subtract = alu_in.alu_op.alu_sub | alu_in.alu_op.alu_slt | alu_in.alu_op.alu_sltu;

    op1 = {alu_in.alu_op.alu_slt & alu_in.rdata1[31], alu_in.rdata1};
    op2 = {alu_in.alu_op.alu_slt & rdata2[31], rdata2} ^ {33{subtract}};
    sum = op1 + op2 + {32'b0, subtract};

    for (int i = 0; i < 32; i = i + 1) begin
      shift_in[i] = (alu_in.alu_op.alu_sll == 1) ? alu_in.rdata1[31-i] : alu_in.rdata1[i];
    end

    shift_sign  = alu_in.alu_op.alu_sra & alu_in.rdata1[31];
    shift_right = 32'($signed({shift_sign, shift_in}) >>> rdata2[4:0]);

    for (int i = 0; i < 32; i = i + 1) begin
      shift_left[i] = shift_right[31-i];
    end

    result = {32{alu_in.alu_op.alu_add | alu_in.alu_op.alu_sub}} & sum[31:0];
    result = result | ({32{alu_in.alu_op.alu_sll}} & shift_left);
    result = result | ({32{alu_in.alu_op.alu_srl | alu_in.alu_op.alu_sra}} & shift_right);
    result = result | {31'b0, (alu_in.alu_op.alu_slt | alu_in.alu_op.alu_sltu) & sum[32]};
    result = result | ({32{alu_in.alu_op.alu_and}} & alu_in.rdata1 & rdata2);
    result = result | ({32{alu_in.alu_op.alu_or}} & (alu_in.rdata1 | rdata2));
    result = result | ({32{alu_in.alu_op.alu_xor}} & (alu_in.rdata1 ^ rdata2));

    alu_out.result = result;

  end

endmodule
