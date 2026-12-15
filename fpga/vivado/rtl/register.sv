import wires::*;

module register_bank (
  input  logic        clock,
  input  logic [ 0:0] wren,
  input  logic [ 4:0] waddr,
  input  logic [31:0] wdata,
  input  logic [ 4:0] raddr[0:3],
  output logic [31:0] rdata[0:3]
);
  timeunit 1ns;
  timeprecision 1ps;

  (* ram_style = "distributed" *) logic [31:0] reg_file[0:31] = '{default: '0};

  always_ff @(posedge clock) begin
    if (wren == 1) begin
      reg_file[waddr] <= wdata;
    end
  end

  for (genvar i = 0; i < 4; i++) begin : g_read
    assign rdata[i] = reg_file[raddr[i]];
  end

endmodule

module register (
  input  logic                  reset,
  input  logic                  clock,
  input  register_read_in_type  register0_rin,
  input  register_read_in_type  register1_rin,
  input  register_write_in_type register0_win,
  input  register_write_in_type register1_win,
  output register_out_type      register0_out,
  output register_out_type      register1_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [ 4:0] raddr [0:3];
  logic [31:0] rdata0[0:3];
  logic [31:0] rdata1[0:3];

  logic [31:0] last = '0;

  assign raddr[0] = register0_rin.raddr1;
  assign raddr[1] = register0_rin.raddr2;
  assign raddr[2] = register1_rin.raddr1;
  assign raddr[3] = register1_rin.raddr2;

  register_bank register_bank0_comp (
    .clock(clock),
    .wren (register0_win.wren),
    .waddr(register0_win.waddr),
    .wdata(register0_win.wdata),
    .raddr(raddr),
    .rdata(rdata0)
  );

  register_bank register_bank1_comp (
    .clock(clock),
    .wren (register1_win.wren),
    .waddr(register1_win.waddr),
    .wdata(register1_win.wdata),
    .raddr(raddr),
    .rdata(rdata1)
  );

  always_ff @(posedge clock) begin
    if (register0_win.wren == 1) begin
      last[register0_win.waddr] <= 1'b0;
    end
    if (register1_win.wren == 1) begin
      last[register1_win.waddr] <= 1'b1;
    end
  end

  assign register0_out.rdata1 = last[raddr[0]] ? rdata1[0] : rdata0[0];
  assign register0_out.rdata2 = last[raddr[1]] ? rdata1[1] : rdata0[1];
  assign register1_out.rdata1 = last[raddr[2]] ? rdata1[2] : rdata0[2];
  assign register1_out.rdata2 = last[raddr[3]] ? rdata1[3] : rdata0[3];

endmodule
