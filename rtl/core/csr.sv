import constants::*;
import wires::*;
import memory_map::*;

module csr (
  input  logic                        reset,
  input  logic                        clock,
  input  csr_read_in_type             csr_rin,
  input  csr_write_in_type            csr_win,
  input  csr_exception_in_type        csr_ein,
  output csr_out_type                 csr_out,
  input  logic                 [ 0:0] meip,
  input  logic                 [ 0:0] msip,
  input  logic                 [ 0:0] mtip,
  input  logic                 [63:0] mtime,
  input  logic                 [ 0:0] haltreq
);
  timeunit 1ns;
  timeprecision 1ps;

  csr_machine_reg_type csr_machine_reg;

  logic [0:0] exception = 0;
  logic [0:0] interrupt = 0;
  logic [7:0] cause = 0;
  logic [0:0] mret = 0;

  logic [63:0] incr;

  logic [ 0:0] dmode = 0;
  logic [ 1:0] dtrap = 0;
  logic [ 0:0] dret = 0;
  logic [ 0:0] ebreakm = 0;
  logic [ 0:0] step = 0;
  logic [ 2:0] dcause = 0;
  logic [31:0] dpc = 0;
  logic [31:0] dscratch0 = 0;
  logic [31:0] dscratch1 = 0;

  logic [0:0] retire;

  assign retire = csr_ein.valid0 | csr_ein.valid1;

  always_comb begin
    if ((csr_ein.valid0 & csr_ein.valid1) == 1) begin
      incr = 2;
    end
    else if ((csr_ein.valid0 | csr_ein.valid1) == 1) begin
      incr = 1;
    end
    else begin
      incr = 0;
    end
  end

  always_comb begin
    if (csr_rin.crden == 1) begin
      case (csr_rin.craddr)
        csr_misa: csr_out.cdata = 32'h40001104;
        csr_mvendorid: csr_out.cdata = 32'h00000000;
        csr_marchid: csr_out.cdata = 32'h00000000;
        csr_mimpid: csr_out.cdata = 32'h00000000;
        csr_mhartid: csr_out.cdata = 32'h00000000;
        csr_mstatus:
        csr_out.cdata = {
          csr_machine_reg.mstatus.sd,
          8'h0,
          csr_machine_reg.mstatus.tsr,
          csr_machine_reg.mstatus.tw,
          csr_machine_reg.mstatus.tvm,
          csr_machine_reg.mstatus.mxr,
          csr_machine_reg.mstatus.summ,
          csr_machine_reg.mstatus.mprv,
          csr_machine_reg.mstatus.xs,
          csr_machine_reg.mstatus.fs,
          csr_machine_reg.mstatus.mpp,
          2'h0,
          csr_machine_reg.mstatus.spp,
          csr_machine_reg.mstatus.mpie,
          1'h0,
          csr_machine_reg.mstatus.spie,
          csr_machine_reg.mstatus.upie,
          csr_machine_reg.mstatus.mie,
          1'h0,
          csr_machine_reg.mstatus.sie,
          csr_machine_reg.mstatus.uie
        };
        csr_mie:
        csr_out.cdata = {
          20'h0,
          csr_machine_reg.mie.meie,
          1'h0,
          csr_machine_reg.mie.seie,
          csr_machine_reg.mie.ueie,
          csr_machine_reg.mie.mtie,
          1'h0,
          csr_machine_reg.mie.stie,
          csr_machine_reg.mie.utie,
          csr_machine_reg.mie.msie,
          1'h0,
          csr_machine_reg.mie.ssie,
          csr_machine_reg.mie.usie
        };
        csr_mtvec: csr_out.cdata = csr_machine_reg.mtvec;
        csr_mscratch: csr_out.cdata = csr_machine_reg.mscratch;
        csr_mepc: csr_out.cdata = csr_machine_reg.mepc;
        csr_mcause: csr_out.cdata = csr_machine_reg.mcause;
        csr_mtval: csr_out.cdata = csr_machine_reg.mtval;
        csr_mip:
        csr_out.cdata = {
          20'h0,
          csr_machine_reg.mip.meip,
          1'h0,
          csr_machine_reg.mip.seip,
          csr_machine_reg.mip.ueip,
          csr_machine_reg.mip.mtip,
          1'h0,
          csr_machine_reg.mip.stip,
          csr_machine_reg.mip.utip,
          csr_machine_reg.mip.msip,
          1'h0,
          csr_machine_reg.mip.ssip,
          csr_machine_reg.mip.usip
        };
        csr_mcycle: csr_out.cdata = csr_machine_reg.mcycle[31:0];
        csr_mcycleh: csr_out.cdata = csr_machine_reg.mcycle[63:32];
        csr_minstret: csr_out.cdata = csr_machine_reg.minstret[31:0];
        csr_minstreth: csr_out.cdata = csr_machine_reg.minstret[63:32];
        csr_pmpcfg0: csr_out.cdata = csr_machine_reg.pmpcfg[0];
        csr_pmpcfg1: csr_out.cdata = csr_machine_reg.pmpcfg[1];
        csr_pmpcfg2: csr_out.cdata = csr_machine_reg.pmpcfg[2];
        csr_pmpcfg3: csr_out.cdata = csr_machine_reg.pmpcfg[3];
        csr_pmpaddr0: csr_out.cdata = csr_machine_reg.pmpaddr[0];
        csr_pmpaddr1: csr_out.cdata = csr_machine_reg.pmpaddr[1];
        csr_pmpaddr2: csr_out.cdata = csr_machine_reg.pmpaddr[2];
        csr_pmpaddr3: csr_out.cdata = csr_machine_reg.pmpaddr[3];
        csr_pmpaddr4: csr_out.cdata = csr_machine_reg.pmpaddr[4];
        csr_pmpaddr5: csr_out.cdata = csr_machine_reg.pmpaddr[5];
        csr_pmpaddr6: csr_out.cdata = csr_machine_reg.pmpaddr[6];
        csr_pmpaddr7: csr_out.cdata = csr_machine_reg.pmpaddr[7];
        csr_pmpaddr8: csr_out.cdata = csr_machine_reg.pmpaddr[8];
        csr_pmpaddr9: csr_out.cdata = csr_machine_reg.pmpaddr[9];
        csr_pmpaddr10: csr_out.cdata = csr_machine_reg.pmpaddr[10];
        csr_pmpaddr11: csr_out.cdata = csr_machine_reg.pmpaddr[11];
        csr_pmpaddr12: csr_out.cdata = csr_machine_reg.pmpaddr[12];
        csr_pmpaddr13: csr_out.cdata = csr_machine_reg.pmpaddr[13];
        csr_pmpaddr14: csr_out.cdata = csr_machine_reg.pmpaddr[14];
        csr_pmpaddr15: csr_out.cdata = csr_machine_reg.pmpaddr[15];
        csr_dcsr: csr_out.cdata = {4'd4, 12'b0, ebreakm, 6'b0, dcause, 3'b0, step, 2'b11};
        csr_dpc: csr_out.cdata = dpc;
        csr_dscratch0: csr_out.cdata = dscratch0;
        csr_dscratch1: csr_out.cdata = dscratch1;
        default: csr_out.cdata = 0;
      endcase
    end
    else begin
      csr_out.cdata = 0;
    end

    csr_out.trap = exception | interrupt;
    csr_out.mret = mret;
    csr_out.irpt = (csr_machine_reg.mstatus.mie & ~dmode & ~step &
                    ((csr_machine_reg.mie.meie & csr_machine_reg.mip.meip) |
                     (csr_machine_reg.mie.mtie & csr_machine_reg.mip.mtip) |
                     (csr_machine_reg.mie.msie & csr_machine_reg.mip.msip))) | (haltreq & ~dmode);
    csr_out.dmode = dmode;
    csr_out.step = step & ~dmode;
    csr_out.mepc = dret ? dpc : csr_machine_reg.mepc;
    if (dtrap != 0) begin
      csr_out.mtvec = dtrap == 1 ? DEBUG_HALT : DEBUG_EXCEPTION;
    end
    else if (csr_machine_reg.mtvec[1:0] == 1 && csr_machine_reg.mcause[31] == 1) begin
      csr_out.mtvec = {(csr_machine_reg.mtvec[31:2] + {26'b0, csr_machine_reg.mcause[3:0]}), 2'b0};
    end
    else begin
      csr_out.mtvec = {csr_machine_reg.mtvec[31:2], 2'b0};
    end
    csr_out.fs = csr_machine_reg.mstatus.fs;

  end

  always_ff @(posedge clock) begin

    if (reset == 0) begin
      csr_machine_reg <= init_csr_machine_reg;
      exception       <= 0;
      interrupt       <= 0;
      cause           <= 0;
      mret            <= 0;
      dmode           <= 0;
      dtrap           <= 0;
      dret            <= 0;
      ebreakm         <= 0;
      step            <= 0;
      dcause          <= 0;
      dpc             <= 0;
      dscratch0       <= 0;
      dscratch1       <= 0;
    end
    else begin
      if (csr_win.cwren == 1) begin
        case (csr_win.cwaddr)
          csr_mstatus: begin
            csr_machine_reg.mstatus.sd   <= csr_win.cdata[31];
            csr_machine_reg.mstatus.tsr  <= csr_win.cdata[22];
            csr_machine_reg.mstatus.tw   <= csr_win.cdata[21];
            csr_machine_reg.mstatus.tvm  <= csr_win.cdata[20];
            csr_machine_reg.mstatus.mxr  <= csr_win.cdata[19];
            csr_machine_reg.mstatus.summ <= csr_win.cdata[18];
            csr_machine_reg.mstatus.mprv <= csr_win.cdata[17];
            csr_machine_reg.mstatus.xs   <= csr_win.cdata[16:15];
            csr_machine_reg.mstatus.fs   <= csr_win.cdata[14:13];
            if (csr_win.cdata[12:11] == m_mode || csr_win.cdata[12:11] == u_mode) begin
              csr_machine_reg.mstatus.mpp <= csr_win.cdata[12:11];
            end
            csr_machine_reg.mstatus.spp  <= csr_win.cdata[8];
            csr_machine_reg.mstatus.mpie <= csr_win.cdata[7];
            csr_machine_reg.mstatus.spie <= csr_win.cdata[5];
            csr_machine_reg.mstatus.upie <= csr_win.cdata[4];
            csr_machine_reg.mstatus.mie  <= csr_win.cdata[3];
            csr_machine_reg.mstatus.sie  <= csr_win.cdata[1];
            csr_machine_reg.mstatus.uie  <= csr_win.cdata[0];
          end
          csr_mtvec:     csr_machine_reg.mtvec <= csr_win.cdata;
          csr_mscratch:  csr_machine_reg.mscratch <= csr_win.cdata;
          csr_mepc:      csr_machine_reg.mepc <= csr_win.cdata;
          csr_mcause:    csr_machine_reg.mcause <= csr_win.cdata;
          csr_mtval:     csr_machine_reg.mtval <= csr_win.cdata;
          csr_mie: begin
            csr_machine_reg.mie.meie <= csr_win.cdata[11];
            csr_machine_reg.mie.seie <= csr_win.cdata[9];
            csr_machine_reg.mie.ueie <= csr_win.cdata[8];
            csr_machine_reg.mie.mtie <= csr_win.cdata[7];
            csr_machine_reg.mie.stie <= csr_win.cdata[5];
            csr_machine_reg.mie.utie <= csr_win.cdata[4];
            csr_machine_reg.mie.msie <= csr_win.cdata[3];
            csr_machine_reg.mie.ssie <= csr_win.cdata[1];
            csr_machine_reg.mie.usie <= csr_win.cdata[0];
          end
          csr_mip: begin
            csr_machine_reg.mip.seip <= csr_win.cdata[9];
            csr_machine_reg.mip.ueip <= csr_win.cdata[8];
            csr_machine_reg.mip.stip <= csr_win.cdata[5];
            csr_machine_reg.mip.utip <= csr_win.cdata[4];
            csr_machine_reg.mip.ssip <= csr_win.cdata[1];
            csr_machine_reg.mip.usip <= csr_win.cdata[0];
          end
          csr_mcycle:    csr_machine_reg.mcycle[31:0] <= csr_win.cdata;
          csr_mcycleh:   csr_machine_reg.mcycle[63:32] <= csr_win.cdata;
          csr_minstret:  csr_machine_reg.minstret <= {csr_machine_reg.minstret[63:32], csr_win.cdata};
          csr_minstreth: csr_machine_reg.minstret <= {csr_win.cdata, csr_machine_reg.minstret[31:0]};
          csr_pmpcfg0:   csr_machine_reg.pmpcfg[0] <= csr_win.cdata;
          csr_pmpcfg1:   csr_machine_reg.pmpcfg[1] <= csr_win.cdata;
          csr_pmpcfg2:   csr_machine_reg.pmpcfg[2] <= csr_win.cdata;
          csr_pmpcfg3:   csr_machine_reg.pmpcfg[3] <= csr_win.cdata;
          csr_pmpaddr0:  csr_machine_reg.pmpaddr[0] <= csr_win.cdata;
          csr_pmpaddr1:  csr_machine_reg.pmpaddr[1] <= csr_win.cdata;
          csr_pmpaddr2:  csr_machine_reg.pmpaddr[2] <= csr_win.cdata;
          csr_pmpaddr3:  csr_machine_reg.pmpaddr[3] <= csr_win.cdata;
          csr_pmpaddr4:  csr_machine_reg.pmpaddr[4] <= csr_win.cdata;
          csr_pmpaddr5:  csr_machine_reg.pmpaddr[5] <= csr_win.cdata;
          csr_pmpaddr6:  csr_machine_reg.pmpaddr[6] <= csr_win.cdata;
          csr_pmpaddr7:  csr_machine_reg.pmpaddr[7] <= csr_win.cdata;
          csr_pmpaddr8:  csr_machine_reg.pmpaddr[8] <= csr_win.cdata;
          csr_pmpaddr9:  csr_machine_reg.pmpaddr[9] <= csr_win.cdata;
          csr_pmpaddr10: csr_machine_reg.pmpaddr[10] <= csr_win.cdata;
          csr_pmpaddr11: csr_machine_reg.pmpaddr[11] <= csr_win.cdata;
          csr_pmpaddr12: csr_machine_reg.pmpaddr[12] <= csr_win.cdata;
          csr_pmpaddr13: csr_machine_reg.pmpaddr[13] <= csr_win.cdata;
          csr_pmpaddr14: csr_machine_reg.pmpaddr[14] <= csr_win.cdata;
          csr_pmpaddr15: csr_machine_reg.pmpaddr[15] <= csr_win.cdata;
          csr_dcsr: begin
            ebreakm <= csr_win.cdata[15];
            step    <= csr_win.cdata[2];
          end
          csr_dpc:       dpc <= {csr_win.cdata[31:1], 1'b0};
          csr_dscratch0: dscratch0 <= csr_win.cdata;
          csr_dscratch1: dscratch1 <= csr_win.cdata;
          default:       ;
        endcase
      end
      else begin
        csr_machine_reg.minstret <= csr_machine_reg.minstret + incr;
      end

      csr_machine_reg.mcycle <= csr_machine_reg.mcycle + 1;

      if (meip == 1) begin
        csr_machine_reg.mip.meip <= 1;
        cause                    <= interrupt_mach_extern;
      end
      else begin
        csr_machine_reg.mip.meip <= 0;
      end

      if (mtip == 1) begin
        csr_machine_reg.mip.mtip <= 1;
        cause                    <= interrupt_mach_timer;
      end
      else begin
        csr_machine_reg.mip.mtip <= 0;
      end

      if (msip == 1) begin
        csr_machine_reg.mip.msip <= 1;
        cause                    <= interrupt_mach_soft;
      end
      else begin
        csr_machine_reg.mip.msip <= 0;
      end

      exception <= 0;
      interrupt <= 0;
      dtrap     <= 0;

      if (csr_ein.exception == 1 && dmode == 1) begin
        dtrap     <= csr_ein.ecause == except_breakpoint ? 2'd1 : 2'd2;
        exception <= 1;
      end
      else if (csr_ein.exception == 1 && csr_ein.ecause == except_breakpoint && ebreakm == 1) begin
        dpc       <= csr_ein.epc;
        dcause    <= 1;
        dmode     <= 1;
        dtrap     <= 1;
        exception <= 1;
      end
      else if (csr_ein.exception == 1) begin
        csr_machine_reg.mstatus.mpie <= csr_machine_reg.mstatus.mie;
        csr_machine_reg.mstatus.mie  <= 0;
        csr_machine_reg.mepc         <= csr_ein.epc;
        csr_machine_reg.mtval        <= csr_ein.etval;
        csr_machine_reg.mcause       <= {24'b0, csr_ein.ecause};
        exception                    <= 1;
        if (step == 1) begin
          dpc    <= {csr_machine_reg.mtvec[31:2], 2'b0};
          dcause <= 4;
          dmode  <= 1;
          dtrap  <= 1;
        end
      end
      else if ((csr_ein.irpt & haltreq & ~dmode) == 1) begin
        dpc       <= csr_ein.npc;
        dcause    <= 3;
        dmode     <= 1;
        dtrap     <= 1;
        interrupt <= 1;
      end
      else if ((step & ~dmode & retire) == 1) begin
        dpc       <= csr_ein.mret ? csr_machine_reg.mepc : csr_ein.npc;
        dcause    <= 4;
        dmode     <= 1;
        dtrap     <= 1;
        interrupt <= 1;
      end
      else if (csr_ein.irpt == 1) begin
        csr_machine_reg.mstatus.mpie <= csr_machine_reg.mstatus.mie;
        csr_machine_reg.mstatus.mie  <= 0;
        csr_machine_reg.mepc         <= csr_ein.npc;
        csr_machine_reg.mtval        <= 0;
        csr_machine_reg.mcause       <= {1'b1, 23'b0, cause};
        interrupt                    <= 1;
      end

      mret <= 0;
      dret <= 0;

      if (csr_ein.dret == 1) begin
        dmode <= 0;
        dret  <= 1;
        mret  <= 1;
      end
      else if (csr_ein.mret == 1) begin
        csr_machine_reg.mstatus.mie  <= csr_machine_reg.mstatus.mpie;
        csr_machine_reg.mstatus.mpie <= 0;
        mret                         <= ~(step & ~dmode);
      end

    end

  end

endmodule
