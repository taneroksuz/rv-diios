import wishbone::*;

module dm (
  input  logic              reset,
  input  logic              clock,
  input  logic              hart_reset,
  input  logic       [ 0:0] dmi_valid,
  input  logic       [ 0:0] dmi_write,
  input  logic       [ 6:0] dmi_addr,
  input  logic       [31:0] dmi_wdata,
  output logic       [31:0] dmi_rdata,
  output logic       [ 0:0] haltreq,
  output logic       [ 0:0] ndmreset,
  input  wb_in_type         wb_in,
  output wb_out_type        wb_out,
  output wb_in_type         sba_in,
  input  wb_out_type        sba_out
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam PROGBUF = 4;

  localparam [1:0] idle = 0;
  localparam [1:0] go   = 1;
  localparam [1:0] exec = 2;

  localparam logic [31:0] nop_instr    = 32'h00000013;
  localparam logic [31:0] ebreak_instr = 32'h00100073;

  localparam logic [31:0] rom[0:18] = '{
      32'h0100006f,
      32'h7b241073,
      32'h80002623,
      32'h0080006f,
      32'h7b241073,
      32'h80002023,
      32'h81002403,
      32'h00041863,
      32'h81402403,
      32'h00041c63,
      32'hfedff06f,
      32'h80002223,
      32'h7b202473,
      32'h0000100f,
      32'h84000067,
      32'h80002423,
      32'h7b202473,
      32'h0000100f,
      32'h7b200073
  };

  typedef struct packed {
    logic [0:0]               dmactive;
    logic [0:0]               ndmreset;
    logic [0:0]               haltreq;
    logic [0:0]               resethalt;
    logic [0:0]               resethaltreq;
    logic [9:0]               hartsel;
    logic [0:0]               halted;
    logic [0:0]               resumeack;
    logic [0:0]               havereset;
    logic [0:0]               resume;
    logic [1:0]               state;
    logic [2:0]               cmderr;
    logic [31:0]              data0;
    logic [PROGBUF-1:0][31:0] progbuf;
    logic [5:0][31:0]         abstract;
    logic [31:0]              command;
    logic [0:0]               autoexecdata;
    logic [PROGBUF-1:0]       autoexecprogbuf;
    logic [0:0]               sbbusyerror;
    logic [0:0]               sbreadonaddr;
    logic [2:0]               sbaccess;
    logic [0:0]               sbautoincrement;
    logic [0:0]               sbreadondata;
    logic [2:0]               sberror;
    logic [31:0]              sbaddress;
    logic [31:0]              sbdata;
    logic [0:0]               sbbusy;
    logic [0:0]               sbstrobe;
    logic [0:0]               sbwrite;
    logic [0:0]               ack;
    logic [31:0]              rdata;
  } register_type;

  localparam register_type init_register = 0;

  register_type r, rin, v;

  logic [ 0:0] selected;
  logic [ 0:0] request;
  logic [ 0:0] write;
  logic [ 8:0] offset;
  logic [ 0:0] sb_start_read;
  logic [ 0:0] sb_start_write;
  logic [ 0:0] busy_access;
  logic [ 0:0] autoexec;
  logic [ 0:0] execute;
  logic [ 1:0] sb_offset;
  logic [31:0] sb_increment;
  logic [31:0] hart_rdata;
  logic [ 0:0] busy;
  logic [11:0] regno;

  function automatic logic [31:0] merge(logic [31:0] old, logic [31:0] data, logic [3:0] sel);
    for (int i = 0; i < 4; i++) begin
      if (sel[i] == 1) old[8*i+:8] = data[8*i+:8];
    end
    return old;
  endfunction

  function automatic logic [3:0] lanes(logic [2:0] size, logic [1:0] offset);
    case (size)
      3'd0:    return 4'b0001 << offset;
      3'd1:    return offset[1] ? 4'b1100 : 4'b0011;
      default: return 4'b1111;
    endcase
  endfunction

  always_comb begin

    v = r;

    selected = r.hartsel == 0;
    busy     = r.state != idle;

    hart_rdata = 0;

    request = wb_in.cyc & wb_in.stb;
    write   = request & wb_in.we;
    offset  = wb_in.adr[10:2];

    v.ack   = request;
    v.rdata = 0;

    if (request == 1) begin
      if (offset[8:6] == 3'b001) begin
        if (offset[5:0] < 6'd19) v.rdata = rom[offset[4:0]];
      end
      else begin
        case (offset)
          9'h000: if (write == 1 && r.state == exec) v.state = idle;
          9'h001: if (write == 1 && r.state == go) v.state = exec;
          9'h002: begin
            if (write == 1) begin
              v.halted    = 0;
              v.resume    = 0;
              v.resumeack = 1;
            end
          end
          9'h003: if (write == 1 && r.state == exec && r.cmderr == 0) v.cmderr = 3;
          9'h004: v.rdata = {31'b0, r.state == go};
          9'h005: v.rdata = {31'b0, r.resume};
          9'h008: begin
            v.rdata = r.data0;
            if (write == 1) v.data0 = merge(r.data0, wb_in.dat, wb_in.sel);
          end
          9'h016: v.rdata = nop_instr;
          9'h01B: v.rdata = ebreak_instr;
          default: begin
            if (offset >= 9'h010 && offset < 9'h016) v.rdata = r.abstract[offset[2:0]];
            if (offset >= 9'h017 && offset < 9'h01B) v.rdata = r.progbuf[offset[1:0]-2'd3];
          end
        endcase
      end
      if (offset == 9'h000 && write == 1) begin
        v.halted    = 1;
        v.resethalt = 0;
      end
    end

    sb_offset    = r.sbaddress[1:0];
    sb_increment = 32'd1 << r.sbaccess;

    sba_in     = init_wb_in;
    sba_in.cyc = r.sbbusy;
    sba_in.stb = r.sbstrobe;
    sba_in.we  = r.sbwrite;
    sba_in.sel = lanes(r.sbaccess, sb_offset);
    sba_in.adr = r.sbaddress;
    case (r.sbaccess)
      3'd0:    sba_in.dat = {4{r.sbdata[7:0]}};
      3'd1:    sba_in.dat = {2{r.sbdata[15:0]}};
      default: sba_in.dat = r.sbdata;
    endcase

    if (r.sbstrobe == 1 && sba_out.stall == 0) begin
      v.sbstrobe = 0;
    end

    if (r.sbbusy == 1 && r.sbstrobe == 0) begin
      if (sba_out.err == 1) begin
        v.sbbusy  = 0;
        v.sberror = 2;
      end
      else if (sba_out.ack == 1) begin
        v.sbbusy = 0;
        if (r.sbwrite == 0) begin
          case (r.sbaccess)
            3'd0:    v.sbdata = {24'b0, sba_out.dat[8*sb_offset+:8]};
            3'd1:    v.sbdata = {16'b0, sba_out.dat[16*sb_offset[1]+:16]};
            default: v.sbdata = sba_out.dat;
          endcase
        end
        if (r.sbautoincrement == 1) begin
          v.sbaddress = r.sbaddress + sb_increment;
        end
      end
    end

    sb_start_read  = 0;
    sb_start_write = 0;
    busy_access    = 0;
    autoexec       = 0;
    execute        = 0;

    dmi_rdata = 0;

    case (dmi_addr)
      7'h04: begin
        dmi_rdata   = r.data0;
        busy_access = 1;
        autoexec    = r.autoexecdata;
      end
      7'h10: dmi_rdata = {2'b0, 4'b0, r.hartsel, 14'b0, r.ndmreset, r.dmactive};
      7'h11:
      dmi_rdata = {
        7'b0,
        ~hart_reset,
        1'b0,
        1'b1,
        2'b0,
        {2{selected & r.havereset}},
        {2{selected & r.resumeack}},
        {2{~selected}},
        {2{selected & ~hart_reset}},
        {2{selected & hart_reset & ~r.halted}},
        {2{selected & hart_reset & r.halted}},
        1'b1,
        1'b0,
        1'b1,
        1'b0,
        4'd3
      };
      7'h12: dmi_rdata = {8'b0, 4'd1, 3'b0, 1'b1, 4'd1, 12'h820};
      7'h16: dmi_rdata = {3'b0, 5'(PROGBUF), 11'b0, busy, 1'b0, r.cmderr, 4'b0, 4'd1};
      7'h18: dmi_rdata = {11'b0, 5'(r.autoexecprogbuf), 15'b0, r.autoexecdata};
      7'h20, 7'h21, 7'h22, 7'h23: begin
        dmi_rdata   = r.progbuf[dmi_addr[1:0]];
        busy_access = 1;
        autoexec    = r.autoexecprogbuf[dmi_addr[1:0]];
      end
      7'h38:
      dmi_rdata = {
        3'd1,
        6'b0,
        r.sbbusyerror,
        r.sbbusy,
        r.sbreadonaddr,
        r.sbaccess,
        r.sbautoincrement,
        r.sbreadondata,
        r.sberror,
        7'd32,
        5'b00111
      };
      7'h39: dmi_rdata = r.sbaddress;
      7'h3C: dmi_rdata = r.sbdata;
      7'h40: dmi_rdata = {31'b0, selected & r.halted};
      default: ;
    endcase

    if (dmi_valid == 1 && r.dmactive == 1) begin
      if (busy_access == 1 && busy == 1 && r.cmderr == 0) begin
        v.cmderr = 1;
      end
      if (autoexec == 1 && r.state == idle) begin
        execute = 1;
      end
      if (dmi_write == 1) begin
        case (dmi_addr)
          7'h04:                      if (busy == 0) v.data0 = dmi_wdata;
          7'h10: begin
            v.ndmreset = dmi_wdata[1];
            if (busy == 0) begin
              v.haltreq = dmi_wdata[31];
              v.hartsel = dmi_wdata[25:16];
              if (selected == 1) begin
                if (dmi_wdata[28] == 1) v.havereset = 0;
                if (dmi_wdata[3] == 1) v.resethaltreq = 1;
                if (dmi_wdata[2] == 1) v.resethaltreq = 0;
                if (dmi_wdata[30] == 1 && dmi_wdata[31] == 0 && r.halted == 1) begin
                  v.resume    = 1;
                  v.resumeack = 0;
                end
              end
            end
          end
          7'h16:                      v.cmderr = r.cmderr & ~dmi_wdata[10:8];
          7'h17: begin
            if (busy == 1) begin
              if (r.cmderr == 0) v.cmderr = 1;
            end
            else begin
              v.command = dmi_wdata;
              execute   = 1;
            end
          end
          7'h18: begin
            v.autoexecdata    = dmi_wdata[0];
            v.autoexecprogbuf = dmi_wdata[16+:PROGBUF];
          end
          7'h20, 7'h21, 7'h22, 7'h23: if (busy == 0) v.progbuf[dmi_addr[1:0]] = dmi_wdata;
          7'h38: begin
            if (dmi_wdata[22] == 1) v.sbbusyerror = 0;
            v.sbreadonaddr    = dmi_wdata[20];
            v.sbaccess        = dmi_wdata[19:17];
            v.sbautoincrement = dmi_wdata[16];
            v.sbreadondata    = dmi_wdata[15];
            v.sberror         = r.sberror & ~dmi_wdata[14:12];
          end
          7'h39: begin
            if (r.sbbusy == 1) begin
              v.sbbusyerror = 1;
            end
            else begin
              v.sbaddress   = dmi_wdata;
              sb_start_read = r.sbreadonaddr;
            end
          end
          7'h3C: begin
            if (r.sbbusy == 1) begin
              v.sbbusyerror = 1;
            end
            else begin
              v.sbdata       = dmi_wdata;
              sb_start_write = 1;
            end
          end
          default:                    ;
        endcase
      end
      else if (dmi_addr == 7'h3C) begin
        if (r.sbbusy == 1) v.sbbusyerror = 1;
        else sb_start_read = r.sbreadondata;
      end
    end

    regno = v.command[11:0];

    if (execute == 1 && r.cmderr == 0) begin
      if (v.command[31:24] != 0 || v.command[19] == 1 || (v.command[17] == 1 && v.command[22:20] != 2)) begin
        v.cmderr = 2;
      end
      else if (v.command[17] == 1 && v.command[15:12] != 0 && v.command[15:5] != 11'h080) begin
        v.cmderr = 3;
      end
      else if (selected == 0 || r.halted == 0) begin
        v.cmderr = 4;
      end
      else begin
        v.abstract = {6{nop_instr}};
        if (v.command[17] == 1 && v.command[12] == 1) begin
          if (v.command[16] == 1) begin
            v.abstract[0] = {12'h820, 5'd0, 3'b010, v.command[4:0], 7'b0000011};
          end
          else begin
            v.abstract[0] = {7'h41, v.command[4:0], 5'd0, 3'b010, 5'h00, 7'b0100011};
          end
        end
        else if (v.command[17] == 1) begin
          v.abstract[0] = {12'h7B3, 5'd8, 3'b001, 5'd0, 7'b1110011};
          if (v.command[16] == 1) begin
            v.abstract[1] = {12'h820, 5'd0, 3'b010, 5'd8, 7'b0000011};
            v.abstract[2] = {regno, 5'd8, 3'b001, 5'd0, 7'b1110011};
          end
          else begin
            v.abstract[1] = {regno, 5'd0, 3'b010, 5'd8, 7'b1110011};
            v.abstract[2] = {7'h41, 5'd8, 5'd0, 3'b010, 5'h00, 7'b0100011};
          end
          v.abstract[3] = {12'h7B3, 5'd0, 3'b010, 5'd8, 7'b1110011};
        end
        v.abstract[5] = v.command[18] ? nop_instr : ebreak_instr;
        v.state       = go;
      end
    end

    if ((sb_start_read | sb_start_write) == 1 && r.sberror == 0 && v.sbbusyerror == 0) begin
      if (r.sbaccess > 2) begin
        v.sberror = 4;
      end
      else if ((v.sbaddress & (sb_increment - 32'd1)) != 0) begin
        v.sberror = 3;
      end
      else begin
        v.sbbusy   = 1;
        v.sbstrobe = 1;
        v.sbwrite  = sb_start_write;
      end
    end

    if (dmi_valid == 1 && dmi_write == 1 && dmi_addr == 7'h10) begin
      v.dmactive = dmi_wdata[0];
    end

    if (v.dmactive == 0) begin
      hart_rdata  = v.rdata;
      v           = init_register;
      v.rdata     = hart_rdata;
      v.halted    = r.halted;
      v.havereset = r.havereset;
      v.resumeack = r.resumeack;
      v.ack       = request;
    end

    if (hart_reset == 0) begin
      v.halted    = 0;
      v.resume    = 0;
      v.havereset = 1;
      v.resethalt = v.haltreq | v.resethaltreq;
      if (r.state != idle) v.state = idle;
    end

    rin = v;

  end

  assign wb_out.ack   = r.ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = r.rdata;

  assign haltreq  = (r.haltreq | r.resethalt) & selected;
  assign ndmreset = r.ndmreset;

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_register;
    end
    else begin
      r <= rin;
    end
  end

endmodule
