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
  mem_in_type current;

  logic [0:0] pending;
  logic [0:0] busy;

  always_comb begin

    current = pending ? request : mem_in;

    wb_in.stb = pending | mem_in.mem_valid;
    wb_in.cyc = wb_in.stb | busy;
    wb_in.we  = |current.mem_wstrb;
    wb_in.sel = |current.mem_wstrb ? current.mem_wstrb : 4'hF;
    wb_in.adr = current.mem_addr;
    wb_in.dat = current.mem_wdata;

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
      if (pending == 0) begin
        request <= mem_in;
      end
      pending <= wb_in.stb & wb_out.stall;
      busy    <= (busy & ~(wb_out.ack | wb_out.err)) | (wb_in.stb & ~wb_out.stall);
    end
  end

endmodule
