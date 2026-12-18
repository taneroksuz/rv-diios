import wires::*;

module div (
  input  logic        reset,
  input  logic        clock,
  input  div_in_type  div_in,
  output div_out_type div_out
);
  timeunit 1ns;
  timeprecision 1ps;

  div_reg_type r, rin;
  div_reg_type v;

  logic [ 0:0] op_signed;
  logic [ 0:0] start;
  logic [32:0] diff;
  logic [31:0] value;
  logic [ 0:0] negate;
  logic [31:0] magnitude;

  always_comb begin

    v = r;

    op_signed = div_in.div_op.divs | div_in.div_op.rem;
    start     = r.counter == 0;

    diff = r.result[63:31] + ({r.op2_neg, r.op2} ^ {33{~r.op2_neg}}) + {32'b0, ~r.op2_neg};

    value     = (start == 1) ? div_in.rdata1 : (r.remainder == 1) ? r.result[63:32] : r.result[31:0];
    negate    = (start == 1) ? op_signed & div_in.rdata1[31] : (r.remainder == 1) ? r.op1_neg : r.negativ;
    magnitude = (value ^ {32{negate}}) + {31'b0, negate};

    div_out.result = magnitude;
    div_out.ready  = 0;

    case (r.counter)
      0: begin
        v.op1_neg   = negate;
        v.op2_neg   = op_signed & div_in.rdata2[31];
        v.negativ   = v.op1_neg ^ v.op2_neg;
        v.remainder = div_in.div_op.rem | div_in.div_op.remu;
        v.op2       = div_in.rdata2;
        for (int i = 31; i >= 0; i = i - 1) begin
          v.counter = i[5:0];
          if (magnitude[i] == 1) begin
            break;
          end
        end
        v.counter = 6'h1F - v.counter;
        v.result  = {32'b0, magnitude << v.counter[4:0]};
        v.counter = v.counter + 6'h1;
        if (div_in.rdata2 == 0) begin
          v.negativ = 0;
          v.result  = {magnitude, 32'hFFFFFFFF};
          v.counter = 33;
        end
        if (div_in.enable == 0) begin
          v.counter = 0;
        end
      end
      33: begin
        v.counter     = 0;
        div_out.ready = 1;
      end
      default: begin
        v.result  = {(diff[32] == 1) ? r.result[62:31] : diff[31:0], r.result[30:0], ~diff[32]};
        v.counter = r.counter + 6'h1;
      end
    endcase

    if (div_in.clear == 1) begin
      v.counter = 0;
    end

    rin = v;

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_div_reg;
    end
    else begin
      r <= rin;
    end

  end

endmodule
