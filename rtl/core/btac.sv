package btac_wires;
  timeunit 1ns;
  timeprecision 1ps;

  import configure::*;

  localparam B_DEPTH = $clog2(BTB_DEPTH);
  localparam T_DEPTH = $clog2(BHT_DEPTH);

  typedef struct packed {
    logic [0:0]          wen;
    logic [B_DEPTH-1:0]  waddr;
    logic [B_DEPTH-1:0]  raddr0;
    logic [B_DEPTH-1:0]  raddr1;
    logic [64-B_DEPTH:0] wdata;
  } btb_in_type;

  typedef struct packed {
    logic [64-B_DEPTH:0] rdata0;
    logic [64-B_DEPTH:0] rdata1;
  } btb_out_type;

  typedef struct packed {
    logic [0:0]         wen;
    logic [T_DEPTH-1:0] waddr;
    logic [T_DEPTH-1:0] raddr0;
    logic [T_DEPTH-1:0] raddr1;
    logic [1:0]         wdata;
  } bht_in_type;

  typedef struct packed {
    logic [1:0] rdata0;
    logic [1:0] rdata1;
  } bht_out_type;

endpackage

import configure::*;
import wires::*;
import btac_wires::*;

module btb (
  input  logic        clock,
  input  btb_in_type  btb_in,
  output btb_out_type btb_out
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam B_DEPTH = $clog2(BTB_DEPTH);

  logic [64-B_DEPTH:0] btb_array0[0:BTB_DEPTH-1] = '{default: '0};
  logic [64-B_DEPTH:0] btb_array1[0:BTB_DEPTH-1] = '{default: '0};

  always_ff @(posedge clock) begin
    if (btb_in.wen == 1) begin
      btb_array0[btb_in.waddr] <= btb_in.wdata;
    end
  end

  always_ff @(posedge clock) begin
    if (btb_in.wen == 1) begin
      btb_array1[btb_in.waddr] <= btb_in.wdata;
    end
  end

  always_ff @(posedge clock) begin
    btb_out.rdata0 <= btb_array0[btb_in.raddr0];
  end

  always_ff @(posedge clock) begin
    btb_out.rdata1 <= btb_array1[btb_in.raddr1];
  end

endmodule

import configure::*;
import wires::*;
import btac_wires::*;

module bht (
  input  logic        clock,
  input  bht_in_type  bht_in,
  output bht_out_type bht_out
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam T_DEPTH = $clog2(BHT_DEPTH);

  logic [1:0] bht_array0[0:BHT_DEPTH-1] = '{default: '0};
  logic [1:0] bht_array1[0:BHT_DEPTH-1] = '{default: '0};

  always_ff @(posedge clock) begin
    if (bht_in.wen == 1) begin
      bht_array0[bht_in.waddr] <= bht_in.wdata;
    end
  end

  always_ff @(posedge clock) begin
    if (bht_in.wen == 1) begin
      bht_array1[bht_in.waddr] <= bht_in.wdata;
    end
  end

  always_ff @(posedge clock) begin
    bht_out.rdata0 <= bht_array0[bht_in.raddr0];
  end

  always_ff @(posedge clock) begin
    bht_out.rdata1 <= bht_array1[bht_in.raddr1];
  end

endmodule

module btac_ctrl (
  input  logic         reset,
  input  logic         clock,
  input  btac_in_type  btac_in,
  output btac_out_type btac_out,
  input  btb_out_type  btb_out,
  output btb_in_type   btb_in,
  input  bht_out_type  bht_out,
  output bht_in_type   bht_in
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam B_DEPTH = $clog2(BTB_DEPTH);
  localparam T_DEPTH = $clog2(BHT_DEPTH);

  function [1:0] saturation;
    input logic [1:0] sat;
    input logic [0:0] jump;
    begin
      if (jump == 0 && |sat == 1) saturation = sat - 1;
      else if (jump == 1 && &sat == 0) saturation = sat + 1;
      else saturation = sat;
    end
  endfunction

  typedef struct packed {
    logic [B_DEPTH-1:0]  waddr;
    logic [B_DEPTH-1:0]  raddr0;
    logic [B_DEPTH-1:0]  raddr1;
    logic [64-B_DEPTH:0] wdata;
    logic [0:0]          wen;
    logic [31:0]         pc0;
    logic [31:0]         pc1;
    logic [31:0]         maddr0;
    logic [31:0]         maddr1;
    logic [0:0]          miss0;
    logic [0:0]          miss1;
    logic [0:0]          hit0;
    logic [0:0]          hit1;
    logic [0:0]          valid0;
    logic [0:0]          valid1;
    logic [0:0]          branch0;
    logic [0:0]          branch1;
    logic [0:0]          match0;
    logic [0:0]          match1;
    logic [0:0]          alloc0;
    logic [0:0]          alloc1;
    logic [0:0]          upd0;
    logic [0:0]          upd1;
    logic [0:0]          kill0;
    logic [0:0]          kill1;
    logic [B_DEPTH:0]    fcount;
  } btb_reg_type;

  localparam btb_reg_type init_btb_reg = '{
      waddr : 0,
      raddr0 : 0,
      raddr1 : 0,
      wdata : 0,
      wen : 0,
      pc0 : 0,
      pc1 : 0,
      maddr0 : 0,
      maddr1 : 0,
      miss0 : 0,
      miss1 : 0,
      hit0 : 0,
      hit1 : 0,
      valid0 : 0,
      valid1 : 0,
      branch0 : 0,
      branch1 : 0,
      match0 : 0,
      match1 : 0,
      alloc0 : 0,
      alloc1 : 0,
      upd0 : 0,
      upd1 : 0,
      kill0 : 0,
      kill1 : 0,
      fcount : 0
  };

  typedef struct packed {
    logic [T_DEPTH-1:0] waddr;
    logic [T_DEPTH-1:0] raddr0;
    logic [T_DEPTH-1:0] raddr1;
    logic [1:0]         wdata;
    logic [0:0]         wen;
    logic [1:0]         sat0;
    logic [1:0]         sat1;
    logic [0:0]         upd0;
    logic [0:0]         upd1;
  } bht_reg_type;

  localparam bht_reg_type init_bht_reg = '{
      waddr : 0,
      raddr0 : 0,
      raddr1 : 0,
      wdata : 0,
      wen : 0,
      sat0 : 0,
      sat1 : 0,
      upd0 : 0,
      upd1 : 0
  };

  btb_reg_type r_btb, rin_btb, v_btb;
  bht_reg_type r_bht, rin_bht, v_bht;

  always_comb begin

    v_btb = r_btb;
    v_bht = r_bht;

    v_btb.pc0    = btac_in.get_pc0;
    v_btb.pc1    = btac_in.get_pc1;
    v_btb.raddr0 = btac_in.get_pc0[B_DEPTH:1];
    v_btb.raddr1 = btac_in.get_pc1[B_DEPTH:1];

    v_bht.raddr0 = btac_in.get_pc0[T_DEPTH:1];
    v_bht.raddr1 = btac_in.get_pc1[T_DEPTH:1];

    btb_in.raddr0 = v_btb.raddr0;
    btb_in.raddr1 = v_btb.raddr1;
    bht_in.raddr0 = v_bht.raddr0;
    bht_in.raddr1 = v_bht.raddr1;

    btac_out.pred0.taddr = btb_out.rdata0[31:0];
    btac_out.pred1.taddr = btb_out.rdata1[31:0];

    v_btb.match0  = (btb_out.rdata0[62-B_DEPTH:32] == r_btb.pc0[31:B_DEPTH+1]);
    v_btb.match1  = (btb_out.rdata1[62-B_DEPTH:32] == r_btb.pc1[31:B_DEPTH+1]);
    v_btb.branch0 = btb_out.rdata0[63-B_DEPTH];
    v_btb.branch1 = btb_out.rdata1[63-B_DEPTH];
    v_btb.valid0  = btb_out.rdata0[64-B_DEPTH];
    v_btb.valid1  = btb_out.rdata1[64-B_DEPTH];

    btac_out.pred0.taken = v_btb.branch0 ? bht_out.rdata0[1] & v_btb.match0 & v_btb.valid0 :
        v_btb.match0 & v_btb.valid0;
    btac_out.pred1.taken = v_btb.branch1 ? bht_out.rdata1[1] & v_btb.match1 & v_btb.valid1 :
        v_btb.match1 & v_btb.valid1;
    btac_out.pred0.tsat = bht_out.rdata0;
    btac_out.pred1.tsat = bht_out.rdata1;
    btac_out.pred0.tmatch = v_btb.match0 & v_btb.valid0;
    btac_out.pred1.tmatch = v_btb.match1 & v_btb.valid1;

    v_btb.maddr0 = 0;
    v_btb.maddr1 = 0;
    v_btb.miss0  = 0;
    v_btb.miss1  = 0;
    v_btb.hit0   = 0;
    v_btb.hit1   = 0;
    v_btb.kill0  = 0;
    v_btb.kill1  = 0;

    if (btac_in.upd_pred0.taken == 1 && btac_in.upd_jump0 == 1) begin
      v_btb.maddr0 = btac_in.upd_addr0;
      v_btb.miss0  = |(btac_in.upd_addr0 ^ btac_in.upd_pred0.taddr);
      v_btb.hit0   = ~v_btb.miss0;
    end
    if (btac_in.upd_pred1.taken == 1 && btac_in.upd_jump1 == 1) begin
      v_btb.maddr1 = btac_in.upd_addr1;
      v_btb.miss1  = |(btac_in.upd_addr1 ^ btac_in.upd_pred1.taddr);
      v_btb.hit1   = ~v_btb.miss1;
    end
    if (btac_in.upd_pred0.taken == 0 && btac_in.upd_jump0 == 1) begin
      v_btb.maddr0 = btac_in.upd_addr0;
      v_btb.miss0  = 1;
    end
    if (btac_in.upd_pred1.taken == 0 && btac_in.upd_jump1 == 1) begin
      v_btb.maddr1 = btac_in.upd_addr1;
      v_btb.miss1  = 1;
    end
    if (btac_in.upd_branch0 == 1 && btac_in.upd_pred0.taken == 1 && btac_in.upd_jump0 == 0) begin
      v_btb.maddr0 = btac_in.upd_npc0;
      v_btb.miss0  = 1;
    end
    if (btac_in.upd_branch1 == 1 && btac_in.upd_pred1.taken == 1 && btac_in.upd_jump1 == 0) begin
      v_btb.maddr1 = btac_in.upd_npc1;
      v_btb.miss1  = 1;
    end
    if (btac_in.upd_branch0 == 0 && btac_in.upd_jump0 == 0 && btac_in.upd_pred0.taken == 1) begin
      v_btb.maddr0 = btac_in.upd_npc0;
      v_btb.miss0  = 1;
      v_btb.kill0  = 1;
    end
    if (btac_in.upd_branch1 == 0 && btac_in.upd_jump1 == 0 && btac_in.upd_pred1.taken == 1) begin
      v_btb.maddr1 = btac_in.upd_npc1;
      v_btb.miss1  = 1;
      v_btb.kill1  = 1;
    end

    v_btb.alloc0 = (btac_in.upd_branch0 | btac_in.upd_jump0) & ~btac_in.upd_pred0.tmatch;
    v_btb.alloc1 = (btac_in.upd_branch1 | btac_in.upd_jump1) & ~btac_in.upd_pred1.tmatch;

    v_btb.upd0 = v_btb.hit0 | v_btb.miss0 | v_btb.alloc0;
    v_btb.upd1 = v_btb.hit1 | v_btb.miss1 | v_btb.alloc1;

    v_btb.wen = v_btb.upd0 | v_btb.upd1;
    v_btb.waddr = v_btb.upd0 ? btac_in.upd_pc0[B_DEPTH:1] : btac_in.upd_pc1[B_DEPTH:1];
    v_btb.wdata = v_btb.upd0 ? {~v_btb.kill0, btac_in.upd_branch0, btac_in.upd_pc0[31:B_DEPTH+1], btac_in.upd_addr0} :
        {~v_btb.kill1, btac_in.upd_branch1, btac_in.upd_pc1[31:B_DEPTH+1], btac_in.upd_addr1};

    v_bht.upd0 = v_btb.upd0 & btac_in.upd_branch0;
    v_bht.upd1 = v_btb.upd1 & btac_in.upd_branch1;

    v_bht.wen = v_bht.upd0 | v_bht.upd1;
    v_bht.waddr = v_bht.upd0 ? btac_in.upd_pc0[T_DEPTH:1] : btac_in.upd_pc1[T_DEPTH:1];
    v_bht.sat0 = v_btb.alloc0 ? (btac_in.upd_jump0 ? 2'b10 : 2'b01) :
        saturation(btac_in.upd_pred0.tsat, btac_in.upd_jump0);
    v_bht.sat1 = v_btb.alloc1 ? (btac_in.upd_jump1 ? 2'b10 : 2'b01) :
        saturation(btac_in.upd_pred1.tsat, btac_in.upd_jump1);
    v_bht.wdata = v_bht.upd0 ? v_bht.sat0 : v_bht.sat1;

    btb_in.wen   = v_btb.wen;
    btb_in.waddr = v_btb.waddr;
    btb_in.wdata = v_btb.wdata;
    bht_in.wen   = v_bht.wen;
    bht_in.waddr = v_bht.waddr;
    bht_in.wdata = v_bht.wdata;

    if (r_btb.fcount[B_DEPTH] == 0) begin
      v_btb.fcount = r_btb.fcount + 1;

      btb_in.wen   = 1;
      btb_in.waddr = r_btb.fcount[B_DEPTH-1:0];
      btb_in.wdata = 0;

      btac_out.pred0.taken  = 0;
      btac_out.pred1.taken  = 0;
      btac_out.pred0.tmatch = 0;
      btac_out.pred1.tmatch = 0;
    end

    rin_btb = v_btb;
    rin_bht = v_bht;

    btac_out.pred_maddr0 = v_btb.maddr0;
    btac_out.pred_maddr1 = v_btb.maddr1;
    btac_out.pred_miss0  = v_btb.miss0;
    btac_out.pred_miss1  = v_btb.miss1;

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r_btb <= init_btb_reg;
      r_bht <= init_bht_reg;
    end
    else begin
      r_btb <= rin_btb;
      r_bht <= rin_bht;
    end
  end

endmodule

module btac (
  input  logic         reset,
  input  logic         clock,
  input  btac_in_type  btac_in,
  output btac_out_type btac_out
);
  timeunit 1ns;
  timeprecision 1ps;

  generate

    if (BTAC_ENABLE == 1) begin

      btb_in_type  btb_in;
      btb_out_type btb_out;
      bht_in_type  bht_in;
      bht_out_type bht_out;

      btb btb_comp (
        .clock  (clock),
        .btb_in (btb_in),
        .btb_out(btb_out)
      );

      bht bht_comp (
        .clock  (clock),
        .bht_in (bht_in),
        .bht_out(bht_out)
      );

      btac_ctrl btac_ctrl_comp (
        .reset   (reset),
        .clock   (clock),
        .btac_in (btac_in),
        .btac_out(btac_out),
        .btb_in  (btb_in),
        .btb_out (btb_out),
        .bht_in  (bht_in),
        .bht_out (bht_out)
      );

    end
    else begin

      typedef struct packed {
        logic [31:0] maddr0;
        logic [31:0] maddr1;
        logic [0:0]  miss0;
        logic [0:0]  miss1;
      } reg_type;

      localparam reg_type init_reg = '{maddr0 : 0, maddr1 : 0, miss0 : 0, miss1 : 0};

      reg_type r, rin, v;

      always_comb begin

        v = r;

        v.maddr0 = btac_in.upd_addr0;
        v.maddr1 = btac_in.upd_addr1;
        v.miss0  = btac_in.upd_jump0;
        v.miss1  = btac_in.upd_jump1;

        rin = v;

        btac_out.pred0.taken  = 0;
        btac_out.pred1.taken  = 0;
        btac_out.pred0.taddr  = 0;
        btac_out.pred1.taddr  = 0;
        btac_out.pred0.tsat   = 0;
        btac_out.pred1.tsat   = 0;
        btac_out.pred0.tmatch = 0;
        btac_out.pred1.tmatch = 0;
        btac_out.pred_maddr0  = v.maddr0;
        btac_out.pred_maddr1  = v.maddr1;
        btac_out.pred_miss0   = v.miss0;
        btac_out.pred_miss1   = v.miss1;

      end

      always_ff @(posedge clock) begin
        if (reset == 0) begin
          r <= init_reg;
        end
        else begin
          r <= rin;
        end
      end

    end

  endgenerate

endmodule
