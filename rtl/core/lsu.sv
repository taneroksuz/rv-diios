import wires::*;

module lsu (
  input  lsu_in_type  lsu_in,
  output lsu_out_type lsu_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [ 7:0] data_b;
  logic [15:0] data_h;
  logic [ 0:0] sign_b;
  logic [ 0:0] sign_h;
  logic [ 0:0] op_byte;
  logic [ 0:0] op_half;

  always_comb begin

    op_byte = lsu_in.lsu_op.lsu_lb | lsu_in.lsu_op.lsu_lbu;
    op_half = lsu_in.lsu_op.lsu_lh | lsu_in.lsu_op.lsu_lhu;

    data_h = (|lsu_in.byteenable[3:2] == 1) ? lsu_in.ldata[31:16] : lsu_in.ldata[15:0];
    data_b = (lsu_in.byteenable[1] | lsu_in.byteenable[3]) ? data_h[15:8] : data_h[7:0];

    sign_b = lsu_in.lsu_op.lsu_lb & data_b[7];
    sign_h = lsu_in.lsu_op.lsu_lh & data_h[15];

    if (op_byte == 1) begin
      lsu_out.result = {{24{sign_b}}, data_b};
    end
    else if (op_half == 1) begin
      lsu_out.result = {{16{sign_h}}, data_h};
    end
    else begin
      lsu_out.result = lsu_in.ldata;
    end

  end

endmodule
