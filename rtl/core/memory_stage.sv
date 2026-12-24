import constants::*;
import wires::*;

module memory_stage (
  input  logic                     reset,
  input  logic                     clear,
  input  logic                     clock,
  input  lsu_out_type              lsu0_out,
  output lsu_in_type               lsu0_in,
  input  lsu_out_type              lsu1_out,
  output lsu_in_type               lsu1_in,
  input  mem_out_type              dmem0_out,
  input  mem_out_type              dmem1_out,
  output mem_in_type               dmem0_in,
  output mem_in_type               dmem1_in,
  input  csr_out_type              csr_out,
  output forwarding_memory_in_type forwarding0_min,
  output forwarding_memory_in_type forwarding1_min,
  output register_write_in_type    register0_win,
  output register_write_in_type    register1_win,
  output csr_write_in_type         csr_win,
  output csr_exception_in_type     csr_ein,
  input  memory_in_type            a,
  input  memory_in_type            d,
  output memory_out_type           y,
  output memory_out_type           q
);
  timeunit 1ns;
  timeprecision 1ps;

  memory_reg_type r, rin;
  memory_reg_type v;

  logic [0:0] interrupt;

  always_comb begin

    v = r;

    v.calc0 = d.e.calc0;
    v.calc1 = d.e.calc1;

    if (d.m.stall == 1) begin
      v          = r;
      v.calc0.op = r.calc0.op_b;
      v.calc1.op = r.calc1.op_b;
    end

    v.stall = 0;

    lsu0_in.ldata      = dmem0_out.mem_rdata;
    lsu0_in.byteenable = v.calc0.byteenable;
    lsu0_in.lsu_op     = v.calc0.lsu_op;

    v.calc0.ldata = lsu0_out.result;

    lsu1_in.ldata      = dmem1_out.mem_rdata;
    lsu1_in.byteenable = v.calc1.byteenable;
    lsu1_in.lsu_op     = v.calc1.lsu_op;

    v.calc1.ldata = lsu1_out.result;

    if (dmem0_out.mem_ready == 1) begin
      if (v.calc0.op.load == 1) begin
        v.calc0.wdata = v.calc0.ldata[31:0];
      end
      v.ready0 = 1;
    end

    if (dmem1_out.mem_ready == 1) begin
      if (v.calc1.op.load == 1) begin
        v.calc1.wdata = v.calc1.ldata[31:0];
      end
      v.ready1 = 1;
    end

    if ((v.calc0.op.load | v.calc0.op.store) == 1) begin
      v.stall = ~v.ready0;
    end

    if ((v.calc1.op.load | v.calc1.op.store) == 1) begin
      v.stall = v.stall | ~v.ready1;
    end

    v.calc0.op_b = v.calc0.op;
    v.calc1.op_b = v.calc1.op;

    if (v.calc0.op.fence == 1) begin
      v.calc1 = init_calculation;
    end

    if (v.stall == 1) begin
      v.calc0.op = init_operation;
      v.calc1.op = init_operation;
    end
    else begin
      v.ready0 = 0;
      v.ready1 = 0;
    end

    if ((csr_out.trap | csr_out.mret | clear) == 1) begin
      v.calc0 = init_calculation;
      v.calc1 = init_calculation;
    end

    if (v.calc0.op_b.fence == 1) begin
      v.calc0.op.fence = 1;
    end

    forwarding0_min.wren  = v.calc0.op.wren;
    forwarding0_min.waddr = v.calc0.waddr;
    forwarding0_min.wdata = v.calc0.wdata;

    forwarding1_min.wren  = v.calc1.op.wren;
    forwarding1_min.waddr = v.calc1.waddr;
    forwarding1_min.wdata = v.calc1.wdata;

    register0_win.wren  = v.calc0.op.wren & |(v.calc0.waddr);
    register0_win.waddr = v.calc0.waddr;
    register0_win.wdata = v.calc0.wdata;

    register1_win.wren  = v.calc1.op.wren & |(v.calc1.waddr);
    register1_win.waddr = v.calc1.waddr;
    register1_win.wdata = v.calc1.wdata;

    csr_win.cwren  = v.calc0.op.cwren | v.calc1.op.cwren;
    csr_win.cwaddr = v.calc0.op.cwren ? v.calc0.caddr : v.calc1.caddr;
    csr_win.cdata  = v.calc0.op.cwren ? v.calc0.cwdata : v.calc1.cwdata;

    interrupt = csr_out.irpt & (v.calc0.op.valid | v.calc1.op.valid) & ~(
        v.calc0.op.cwren | v.calc1.op.cwren | v.calc0.op.mret | v.calc0.op.exception | v.calc1.op.exception);

    dmem0_in.mem_valid = (a.e.calc0.op.load |
                          a.e.calc0.op.store) & ~interrupt & ~(csr_out.step & (v.calc0.op.valid | v.calc1.op.valid));
    dmem0_in.mem_instr = 0;
    dmem0_in.mem_mode = 0;
    dmem0_in.mem_addr = a.e.calc0.address;
    dmem0_in.mem_wdata = a.e.calc0.sdata;
    dmem0_in.mem_wstrb = (a.e.calc0.op.load) == 1 ? 4'h00 : a.e.calc0.byteenable;

    dmem1_in.mem_valid = (a.e.calc1.op.load |
                          a.e.calc1.op.store) & ~interrupt & ~(csr_out.step & (v.calc0.op.valid | v.calc1.op.valid));
    dmem1_in.mem_instr = 0;
    dmem1_in.mem_mode = 0;
    dmem1_in.mem_addr = a.e.calc1.address;
    dmem1_in.mem_wdata = a.e.calc1.sdata;
    dmem1_in.mem_wstrb = (a.e.calc1.op.load) == 1 ? 4'h00 : a.e.calc1.byteenable;

    csr_ein.valid0 = v.calc0.op.valid;
    csr_ein.valid1 = v.calc1.op.valid;
    csr_ein.irpt   = interrupt;

    if (v.calc1.op.valid == 1) begin
      csr_ein.npc = v.calc1.op.jump ? v.calc1.address : v.calc1.npc;
    end
    else begin
      csr_ein.npc = v.calc0.op.jump ? v.calc0.address : v.calc0.npc;
    end

    csr_ein.mret      = v.calc0.op.mret;
    csr_ein.dret      = v.calc0.op.mret & (v.calc0.caddr == csr_dret);
    csr_ein.exception = v.calc0.op.exception | v.calc1.op.exception;
    csr_ein.epc       = v.calc0.op.exception ? v.calc0.pc : v.calc1.pc;
    csr_ein.ecause    = v.calc0.op.exception ? v.calc0.ecause : v.calc1.ecause;
    csr_ein.etval     = v.calc0.op.exception ? v.calc0.etval : v.calc1.etval;

    rin = v;

    y.calc0 = v.calc0;
    y.calc1 = v.calc1;
    y.stall = v.stall;

    q.calc0 = r.calc0;
    q.calc1 = r.calc1;
    q.stall = r.stall;

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_memory_reg;
    end
    else begin
      r <= rin;
    end
  end

endmodule
