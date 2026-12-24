import configure::*;
import wishbone::*;

module ram (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  ram_in,
  output wb_out_type ram_out
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam DEPTH = $clog2(RAM_DEPTH);

  logic [31:0] ram_block[0:RAM_DEPTH-1];

  wb_out_type mem_out = '0;

  logic [0:0] valid;
  logic [3:0] wstrb;

  assign valid = ram_in.cyc & ram_in.stb;
  assign wstrb = ram_in.we ? ram_in.sel : 4'h0;

  logic [31:0] counter = 0;

  initial begin
    $readmemh("ram.dat", ram_block);
  end

  always_ff @(posedge clock) begin

    if (valid == 1) begin

      if (wstrb[0] == 1) ram_block[ram_in.adr[(DEPTH+1):2]][7:0] <= ram_in.dat[7:0];
      if (wstrb[1] == 1) ram_block[ram_in.adr[(DEPTH+1):2]][15:8] <= ram_in.dat[15:8];
      if (wstrb[2] == 1) ram_block[ram_in.adr[(DEPTH+1):2]][23:16] <= ram_in.dat[23:16];
      if (wstrb[3] == 1) ram_block[ram_in.adr[(DEPTH+1):2]][31:24] <= ram_in.dat[31:24];

      mem_out.dat <= ram_block[ram_in.adr[(DEPTH+1):2]];
      mem_out.err <= 0;
      mem_out.ack <= 1;

    end

    if (valid == 1) begin
      counter <= 0;
    end
    else begin
      counter <= counter + 1;
    end

    if (counter == 16) begin
      ram_out <= mem_out;
      mem_out <= '0;
    end
    else begin
      ram_out <= '0;
    end

  end

endmodule
