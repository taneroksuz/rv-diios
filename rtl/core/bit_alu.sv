import wires::*;
import functions::*;

module bit_alu (
  input  bit_alu_in_type  bit_alu_in,
  output bit_alu_out_type bit_alu_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [31:0] rdata1;
  logic [31:0] cnt_in;
  logic [31:0] result;

  zbb_op_type bit_zbb;

  always_comb begin

    rdata1  = bit_alu_in.rdata1;
    bit_zbb = bit_alu_in.bit_op.bit_zbb;

    cnt_in = bit_zbb.bit_clz ? bit_rev1(rdata1) : rdata1;

    result = {32{bit_zbb.bit_clz | bit_zbb.bit_ctz}} & bit_ctz(cnt_in);
    result = result | ({32{bit_zbb.bit_cpop}} & bit_cpop(rdata1));
    result = result | ({32{bit_zbb.bit_orcb}} & bit_orcb(rdata1));
    result = result | ({32{bit_zbb.bit_rev8}} & bit_rev8(rdata1));
    result = result | ({32{bit_zbb.bit_sextb}} & bit_sextb(rdata1));
    result = result | ({32{bit_zbb.bit_sexth}} & bit_sexth(rdata1));
    result = result | ({32{bit_zbb.bit_zexth}} & bit_zexth(rdata1));

    bit_alu_out.result = result;

  end

endmodule
