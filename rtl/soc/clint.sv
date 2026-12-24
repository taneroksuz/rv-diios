import wishbone::*;

module clint #(
  parameter CLOCK_RATE = 1
) (
  input  logic              reset,
  input  logic              clock,
  input  wb_in_type         wb_in,
  output wb_out_type        wb_out,
  output logic       [63:0] clint_mtime,
  output logic              clint_msip,
  output logic              clint_mtip
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam DEPTH = CLOCK_RATE > 1 ? $clog2(CLOCK_RATE) : 1;

  localparam logic [DEPTH-1:0] FULL = DEPTH'(CLOCK_RATE > 1 ? CLOCK_RATE - 1 : 0);

  logic [DEPTH-1:0] count;
  logic [     63:0] mtime;
  logic [     63:0] mtimecmp;
  logic [      0:0] msip;
  logic [      0:0] mtip;
  logic [     31:0] rdata;
  logic [      0:0] ack;

  logic [ 0:0] request;
  logic [ 1:0] region;
  logic [ 0:0] high;
  logic [31:0] mask;

  function automatic logic [31:0] merge(logic [31:0] data, logic [31:0] wdata, logic [31:0] wmask);
    return (data & ~wmask) | (wdata & wmask);
  endfunction

  always_comb begin
    request = wb_in.cyc & wb_in.stb;
    region  = wb_in.adr[15:14];
    high    = wb_in.adr[2];
    mask    = {{8{wb_in.sel[3]}}, {8{wb_in.sel[2]}}, {8{wb_in.sel[1]}}, {8{wb_in.sel[0]}}};
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      count    <= 0;
      mtime    <= 0;
      mtimecmp <= '1;
      msip     <= 0;
      mtip     <= 0;
      rdata    <= 0;
      ack      <= 0;
    end
    else begin
      if (count == FULL) begin
        count <= 0;
        mtime <= mtime + 64'h1;
      end
      else begin
        count <= count + DEPTH'(1);
      end
      mtip  <= mtime >= mtimecmp;
      ack   <= request;
      rdata <= 0;
      if (request == 1) begin
        case (region)
          2'b00: begin
            rdata <= {31'b0, msip};
            if (wb_in.we == 1 && high == 0 && wb_in.sel[0] == 1) begin
              msip <= wb_in.dat[0];
            end
          end
          2'b01: begin
            rdata <= high ? mtimecmp[63:32] : mtimecmp[31:0];
            if (wb_in.we == 1 && high == 0) mtimecmp[31:0] <= merge(mtimecmp[31:0], wb_in.dat, mask);
            if (wb_in.we == 1 && high == 1) mtimecmp[63:32] <= merge(mtimecmp[63:32], wb_in.dat, mask);
          end
          2'b10: begin
            rdata <= high ? mtime[63:32] : mtime[31:0];
            if (wb_in.we == 1 && high == 0) mtime[31:0] <= merge(mtime[31:0], wb_in.dat, mask);
            if (wb_in.we == 1 && high == 1) mtime[63:32] <= merge(mtime[63:32], wb_in.dat, mask);
          end
          default: ;
        endcase
      end
    end
  end

  assign wb_out.ack   = ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = rdata;

  assign clint_mtime = mtime;
  assign clint_msip  = msip;
  assign clint_mtip  = mtip;

endmodule
