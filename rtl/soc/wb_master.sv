import wires::*;
import wishbone::*;

module wb_master (
  input  logic        reset,
  input  logic        clock,
  input  mem_in_type  mem_in,
  output mem_out_type mem_out,
  output wb_in_type   wb_in,
  input  wb_out_type  wb_out
);
  timeunit 1ns;
  timeprecision 1ps;

  mem_in_type request;

  logic [0:0] pending;
  logic [0:0] busy;

  always_comb begin

    wb_in.stb = pending;
    wb_in.cyc = pending | busy;
    wb_in.we  = |request.mem_wstrb;
    wb_in.sel = |request.mem_wstrb ? request.mem_wstrb : 4'hF;
    wb_in.adr = request.mem_addr;
    wb_in.dat = request.mem_wdata;

    mem_out.mem_ready = wb_out.ack | wb_out.err;
    mem_out.mem_error = wb_out.err;
    mem_out.mem_rdata = wb_out.dat;

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      request <= init_mem_in;
      pending <= 0;
      busy    <= 0;
    end
    else begin
      if (mem_in.mem_valid == 1) begin
        request <= mem_in;
        pending <= 1;
      end
      else if (wb_out.stall == 0) begin
        pending <= 0;
      end
      busy <= (busy & ~(wb_out.ack | wb_out.err)) | (pending & ~wb_out.stall);
    end
  end

endmodule
