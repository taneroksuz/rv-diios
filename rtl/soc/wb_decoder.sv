import wishbone::*;

module wb_decoder #(
  parameter int                 N    = 1,
  parameter logic [N-1:0][31:0] BASE = '0,
  parameter logic [N-1:0][31:0] MASK = '0
) (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  m_in,
  output wb_out_type m_out,
  output wb_in_type  s_in [0:N-1],
  input  wb_out_type s_out[0:N-1]
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [N-1:0] hit;
  logic [  0:0] error;

  always_comb begin

    m_out     = init_wb_out;
    m_out.err = error;

    for (int i = 0; i < N; i++) begin
      hit[i]      = ~|((m_in.adr & MASK[i]) ^ BASE[i]);
      s_in[i]     = m_in;
      s_in[i].cyc = m_in.cyc & hit[i];
      s_in[i].stb = m_in.stb & hit[i];
      s_in[i].adr = m_in.adr & ~MASK[i];
      m_out.ack   = m_out.ack | s_out[i].ack;
      m_out.err   = m_out.err | s_out[i].err;
      m_out.dat   = m_out.dat | (s_out[i].dat & {32{s_out[i].ack}});
    end

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      error <= 0;
    end
    else begin
      error <= m_in.cyc & m_in.stb & ~|hit;
    end
  end

endmodule
