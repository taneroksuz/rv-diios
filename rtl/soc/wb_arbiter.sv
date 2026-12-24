import wishbone::*;

module wb_arbiter #(
  parameter N = 2
) (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  m_in [0:N-1],
  output wb_out_type m_out[0:N-1],
  output wb_in_type  s_in,
  input  wb_out_type s_out
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam W = $clog2(N);

  logic [N-1:0] request;
  logic [  0:0] busy;
  logic [W-1:0] owner;
  logic [W-1:0] last;
  logic [  0:0] free;
  logic [W-1:0] grant;
  logic [W-1:0] select;
  logic [  W:0] index;

  always_comb begin

    for (int i = 0; i < N; i++) begin
      request[i] = m_in[i].cyc & m_in[i].stb;
    end

    free  = ~busy | s_out.ack | s_out.err;
    grant = last;
    for (int k = N; k >= 1; k--) begin
      index = (W + 1)'(last) + (W + 1)'(k);
      if (index >= (W + 1)'(N)) index = index - (W + 1)'(N);
      if (request[index[W-1:0]] == 1) grant = index[W-1:0];
    end
    select = free ? grant : owner;

    s_in     = m_in[select];
    s_in.stb = free & request[grant];
    s_in.cyc = s_in.stb | busy;

    for (int i = 0; i < N; i++) begin
      m_out[i]       = (busy == 1 && owner == W'(i)) ? s_out : init_wb_out;
      m_out[i].stall = request[i] & ~(free & (grant == W'(i)));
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
