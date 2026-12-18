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

  alu_op_type alu_op;
  bcu_op_type bcu_op;
  zba_op_type bit_zba;
  zbb_op_type bit_zbb;
  zbs_op_type bit_zbs;

  logic [1:0] index;
  logic [0:0] shadd;
  logic [0:0] subtract;
  logic [0:0] op_signed;

  logic [32:0] op1;
  logic [32:0] op2;
  logic [32:0] sum;

  logic [0:0] equal;
  logic [0:0] less;

  logic [ 0:0] shift_left;
  logic [ 0:0] shift_right;
  logic [ 0:0] rotate;
  logic [31:0] shift_in;
  logic [31:0] shift_fill;
  logic [31:0] shift_out;
  logic [31:0] shift_rev;

  logic [ 0:0] minmax;
  logic [ 0:0] pick;
  logic [ 0:0] single;
  logic [31:0] mask;
  logic [31:0] operand;
  logic [ 3:0] table_op;

  always_comb begin

    alu_op  = alu_in.alu_op;
    bcu_op  = alu_in.bcu_op;
    bit_zba = alu_in.bit_op.bit_zba;
    bit_zbb = alu_in.bit_op.bit_zbb;
    bit_zbs = alu_in.bit_op.bit_zbs;

    rdata2 = multiplexer(alu_in.imm, alu_in.rdata2, alu_in.sel);

    index     = {bit_zba.bit_sh2add | bit_zba.bit_sh3add, bit_zba.bit_sh1add | bit_zba.bit_sh3add};
    shadd     = bit_zba.bit_sh1add | bit_zba.bit_sh2add | bit_zba.bit_sh3add;
    subtract  = ~(alu_op.alu_add | shadd);
    op_signed = alu_op.alu_slt | bcu_op.bcu_blt | bcu_op.bcu_bge | bit_zbb.bit_max | bit_zbb.bit_min;

    op1 = {op_signed & alu_in.rdata1[31], alu_in.rdata1 << index};
    op2 = {op_signed & rdata2[31], rdata2} ^ {33{subtract}};
    sum = op1 + op2 + {32'b0, subtract};

    equal = ~|sum[31:0];
    less  = sum[32];

    alu_out.branch = (bcu_op.bcu_beq & equal) | (bcu_op.bcu_bne & ~equal) |
        ((bcu_op.bcu_blt | bcu_op.bcu_bltu) & less) | ((bcu_op.bcu_bge | bcu_op.bcu_bgeu) & ~less);

    shift_left  = alu_op.alu_sll | bit_zbb.bit_rol;
    shift_right = alu_op.alu_srl | alu_op.alu_sra | bit_zbb.bit_ror;
    rotate      = bit_zbb.bit_rol | bit_zbb.bit_ror;

    shift_in   = (shift_left == 1) ? bit_rev1(alu_in.rdata1) : alu_in.rdata1;
    shift_fill = (rotate == 1) ? shift_in : {32{alu_op.alu_sra & alu_in.rdata1[31]}};
    shift_out  = 32'({shift_fill, shift_in} >> rdata2[4:0]);
    shift_rev  = bit_rev1(shift_out);

    minmax = bit_zbb.bit_max | bit_zbb.bit_maxu | bit_zbb.bit_min | bit_zbb.bit_minu;
    pick   = less ~^ (bit_zbb.bit_min | bit_zbb.bit_minu);

    single  = bit_zbs.bit_bclr | bit_zbs.bit_binv | bit_zbs.bit_bset;
    mask    = 32'b1 << rdata2[4:0];
    operand = (single == 1) ? mask : rdata2;

    table_op[3] = alu_op.alu_and | alu_op.alu_or | bit_zbb.bit_orn | bit_zbb.bit_xnor | bit_zbs.bit_bset | minmax;
    table_op[2] = alu_op.alu_or | alu_op.alu_xor | bit_zbb.bit_andn | bit_zbb.bit_orn | bit_zbs.bit_bset |
        bit_zbs.bit_binv | bit_zbs.bit_bclr | (minmax & pick);
    table_op[1] = alu_op.alu_or | alu_op.alu_xor | bit_zbs.bit_bset | bit_zbs.bit_binv | (minmax & ~pick);
    table_op[0] = bit_zbb.bit_orn | bit_zbb.bit_xnor;

    for (int i = 0; i < 32; i = i + 1) begin
      result[i] = table_op[{alu_in.rdata1[i], operand[i]}];
    end

    result = result | ({32{alu_op.alu_add | alu_op.alu_sub | shadd}} & sum[31:0]);
    result = result | ({32{shift_left}} & shift_rev);
    result = result | ({32{shift_right}} & shift_out);
    result = result | {31'b0, ((alu_op.alu_slt | alu_op.alu_sltu) & less) | (bit_zbs.bit_bext & shift_out[0])};

    alu_out.result = result;

  end

endmodule
