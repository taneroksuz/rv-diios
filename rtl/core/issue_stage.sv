import constants::*;
import wires::*;
import functions::*;

module issue_stage (
  input  logic                       reset,
  input  logic                       clear,
  input  logic                       clock,
  input  hazard_out_type             hazard_out,
  output hazard_in_type              hazard_in,
  output register_read_in_type       register0_rin,
  output register_read_in_type       register1_rin,
  input  register_out_type           register0_out,
  input  register_out_type           register1_out,
  input  forwarding_out_type         forwarding0_out,
  input  forwarding_out_type         forwarding1_out,
  output forwarding_register_in_type forwarding0_rin,
  output forwarding_register_in_type forwarding1_rin,
  input  csr_out_type                csr_out,
  output csr_read_in_type            csr_rin,
  input  btac_out_type               btac_out,
  input  issue_in_type               a,
  input  issue_in_type               d,
  output issue_out_type              y,
  output issue_out_type              q
);
  timeunit 1ns;
  timeprecision 1ps;

  issue_reg_type r, rin;
  issue_reg_type v;

  always_comb begin

    v = r;

    v.instr0 = d.d.instr0;
    v.instr1 = d.d.instr1;

    v.instr0.pred.taken  = btac_out.pred0.taken;
    v.instr1.pred.taken  = btac_out.pred1.taken;
    v.instr0.pred.taddr  = btac_out.pred0.taddr;
    v.instr1.pred.taddr  = btac_out.pred1.taddr;
    v.instr0.pred.tsat   = btac_out.pred0.tsat;
    v.instr1.pred.tsat   = btac_out.pred1.tsat;
    v.instr0.pred.tmatch = btac_out.pred0.tmatch;
    v.instr1.pred.tmatch = btac_out.pred1.tmatch;

    hazard_in.instr0 = v.instr0;
    hazard_in.instr1 = v.instr1;
    hazard_in.clear = a.m.calc0.op.fence | csr_out.trap | csr_out.mret | btac_out.pred_miss0 | btac_out.pred_miss1 |
        clear;
    hazard_in.stall = d.i.stall | d.e.stall | d.m.stall;
    hazard_in.single = csr_out.step;

    v.calc0 = hazard_out.calc0;
    v.calc1 = hazard_out.calc1;

    if ((d.i.stall | d.e.stall | d.m.stall) == 1) begin
      v            = r;
      v.calc0.op   = r.calc0.op_b;
      v.calc1.op   = r.calc1.op_b;
      v.calc0.pred = r.calc0.pred_b;
      v.calc1.pred = r.calc1.pred_b;
    end

    v.halt  = hazard_out.stall;
    v.stall = 0;

    register0_rin.rden1  = v.calc0.op.rden1;
    register0_rin.rden2  = v.calc0.op.rden2;
    register0_rin.raddr1 = v.calc0.raddr1;
    register0_rin.raddr2 = v.calc0.raddr2;

    register1_rin.rden1  = v.calc1.op.rden1;
    register1_rin.rden2  = v.calc1.op.rden2;
    register1_rin.raddr1 = v.calc1.raddr1;
    register1_rin.raddr2 = v.calc1.raddr2;

    csr_rin.crden  = v.calc0.op.crden | v.calc1.op.crden;
    csr_rin.craddr = v.calc0.op.crden ? v.calc0.caddr : v.calc1.caddr;

    v.calc0.crdata = csr_out.cdata;
    v.calc1.crdata = csr_out.cdata;

    forwarding0_rin.rden1  = v.calc0.op.rden1;
    forwarding0_rin.rden2  = v.calc0.op.rden2;
    forwarding0_rin.raddr1 = v.calc0.raddr1;
    forwarding0_rin.raddr2 = v.calc0.raddr2;
    forwarding0_rin.rdata1 = register0_out.rdata1;
    forwarding0_rin.rdata2 = register0_out.rdata2;

    v.calc0.rdata1 = forwarding0_out.data1;
    v.calc0.rdata2 = forwarding0_out.data2;

    forwarding1_rin.rden1  = v.calc1.op.rden1;
    forwarding1_rin.rden2  = v.calc1.op.rden2;
    forwarding1_rin.raddr1 = v.calc1.raddr1;
    forwarding1_rin.raddr2 = v.calc1.raddr2;
    forwarding1_rin.rdata1 = register1_out.rdata1;
    forwarding1_rin.rdata2 = register1_out.rdata2;

    v.calc1.rdata1 = forwarding1_out.data1;
    v.calc1.rdata2 = forwarding1_out.data2;

    if (a.e.calc0.op.cwren == 1 || a.m.calc0.op.cwren == 1 || a.e.calc1.op.cwren == 1 || a.m.calc1.op.cwren == 1) begin
      v.stall = 1;
    end
    else if (a.e.calc0.op.load == 1 && ((v.calc0.op.rden1 == 1 && a.e.calc0.waddr == v.calc0.raddr1) ||
                                        (v.calc0.op.rden2 == 1 && a.e.calc0.waddr == v.calc0.raddr2))) begin
      v.stall = 1;
    end
    else if (a.e.calc1.op.load == 1 && ((v.calc0.op.rden1 == 1 && a.e.calc1.waddr == v.calc0.raddr1) ||
                                        (v.calc0.op.rden2 == 1 && a.e.calc1.waddr == v.calc0.raddr2))) begin
      v.stall = 1;
    end
    else if (a.e.calc0.op.load == 1 && ((v.calc1.op.rden1 == 1 && a.e.calc0.waddr == v.calc1.raddr1) ||
                                        (v.calc1.op.rden2 == 1 && a.e.calc0.waddr == v.calc1.raddr2))) begin
      v.stall = 1;
    end
    else if (a.e.calc1.op.load == 1 && ((v.calc1.op.rden1 == 1 && a.e.calc1.waddr == v.calc1.raddr1) ||
                                        (v.calc1.op.rden2 == 1 && a.e.calc1.waddr == v.calc1.raddr2))) begin
      v.stall = 1;
    end

    v.calc0.op_b   = v.calc0.op;
    v.calc1.op_b   = v.calc1.op;
    v.calc0.pred_b = v.calc0.pred;
    v.calc1.pred_b = v.calc1.pred;

    if ((v.stall | a.e.stall | a.m.stall) == 1) begin
      v.calc0.op   = init_operation;
      v.calc1.op   = init_operation;
      v.calc0.pred = init_prediction;
      v.calc1.pred = init_prediction;
    end

    if (a.e.calc1.op.jump == 1 && (a.e.calc1.npc == v.calc0.pc)) begin
      v.calc0 = init_calculation;
    end
    if (a.e.calc0.op.jump == 1 && (a.e.calc0.npc == v.calc0.pc)) begin
      v.calc0 = init_calculation;
    end

    if ((a.m.calc0.op.fence | csr_out.trap | csr_out.mret | btac_out.pred_miss0 | btac_out.pred_miss1 | clear) ==
        1) begin
      v.calc0 = init_calculation;
      v.calc1 = init_calculation;
    end

    rin = v;

    y.calc0 = v.calc0;
    y.calc1 = v.calc1;
    y.halt  = v.halt;
    y.stall = v.stall;

    q.calc0 = r.calc0;
    q.calc1 = r.calc1;
    q.halt  = r.halt;
    q.stall = r.stall;

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_issue_reg;
    end
    else begin
      r <= rin;
    end
  end

endmodule
