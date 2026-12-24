import wishbone::*;

module wb_arbiter (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  m_in [0:1],
  output wb_out_type m_out[0:1],
  output wb_in_type  s_in,
  input  wb_out_type s_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [1:0] request;
  logic [0:0] busy;
  logic [0:0] owner;
  logic [0:0] last;
  logic [0:0] free;
  logic [0:0] grant;
  logic [0:0] select;

  always_comb begin

    request[0] = m_in[0].cyc & m_in[0].stb;
    request[1] = m_in[1].cyc & m_in[1].stb;

    free   = ~busy | s_out.ack | s_out.err;
    grant  = &request ? ~last : request[1];
    select = free ? grant : owner;

    s_in     = m_in[select];
    s_in.stb = free & request[grant];
    s_in.cyc = s_in.stb | busy;

    for (int i = 0; i < 2; i++) begin
      m_out[i]       = (busy == 1 && owner == i[0]) ? s_out : init_wb_out;
      m_out[i].stall = request[i] & ~(free & (grant == i[0]));
    end

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      busy  <= 0;
      owner <= 0;
      last  <= 0;
    end
    else begin
      if (s_in.stb == 1) begin
        busy  <= 1;
        owner <= grant;
        last  <= grant;
      end
      else if (s_out.ack == 1 || s_out.err == 1) begin
        busy <= 0;
      end
    end
  end

endmodule
