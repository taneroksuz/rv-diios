package wishbone;
  timeunit 1ns;
  timeprecision 1ps;

  typedef struct packed {
    logic [0:0]  cyc;
    logic [0:0]  stb;
    logic [0:0]  we;
    logic [3:0]  sel;
    logic [31:0] adr;
    logic [31:0] dat;
  } wb_in_type;

  localparam wb_in_type init_wb_in = 0;

  typedef struct packed {
    logic [0:0]  ack;
    logic [0:0]  err;
    logic [0:0]  stall;
    logic [31:0] dat;
  } wb_out_type;

  localparam wb_out_type init_wb_out = 0;

endpackage
