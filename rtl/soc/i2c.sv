import wishbone::*;

module i2c #(
  parameter CLOCK_RATE = 62
) (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  wb_in,
  output wb_out_type wb_out,
  output logic       i2c_irq,
  input  logic       scl_i,
  input  logic       sda_i,
  output logic       scl_oe,
  output logic       sda_oe
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam [1:0] idle  = 0;
  localparam [1:0] start = 1;
  localparam [1:0] data  = 2;
  localparam [1:0] stop  = 3;

  typedef struct packed {
    logic [15:0] divider;
    logic [15:0] counter;
    logic [0:0]  enable;
    logic [4:0]  command;
    logic [1:0]  state;
    logic [1:0]  quarter;
    logic [3:0]  count;
    logic [8:0]  shift;
    logic [7:0]  tx_data;
    logic [7:0]  rx_data;
    logic [0:0]  nack;
    logic [0:0]  done;
    logic [0:0]  scl;
    logic [0:0]  sda;
    logic [1:0]  scl_sync;
    logic [1:0]  sda_sync;
    logic [31:0] rdata;
    logic [0:0]  ack;
  } register_type;

  localparam register_type init_register = '{
      divider : 16'(CLOCK_RATE),
      scl : 1,
      sda : 1,
      scl_sync : 2'b11,
      sda_sync : 2'b11,
      default: 0
  };

  register_type r, rin, v;

  logic [0:0] request;
  logic [0:0] write;
  logic [0:0] tick;

  always_comb begin

    v = r;

    request = wb_in.cyc & wb_in.stb;
    write   = request & wb_in.we;

    v.scl_sync = {r.scl_sync[0], scl_i};
    v.sda_sync = {r.sda_sync[0], sda_i};

    v.rdata = 0;
    v.ack   = 0;

    tick = 0;
    if (r.state != idle) begin
      v.counter = r.counter + 16'h1;
      if (r.counter >= r.divider && (r.scl == 0 || r.scl_sync[1] == 1)) begin
        v.counter = 1;
        tick      = 1;
      end
    end

    if (tick == 1) begin
      v.quarter = r.quarter + 2'h1;
      case (r.state)
        start: begin
          case (r.quarter)
            0: v.sda = 1;
            1: v.scl = 1;
            2: v.sda = 0;
            3: begin
              v.scl   = 0;
              v.state = idle;
            end
          endcase
        end
        data: begin
          case (r.quarter)
            0: v.sda = r.shift[8];
            1: v.scl = 1;
            2: v.shift = {r.shift[7:0], r.sda_sync[1]};
            3: begin
              v.scl   = 0;
              v.count = r.count + 4'h1;
              if (r.count == 8) begin
                v.rx_data = r.shift[8:1];
                v.nack    = r.shift[0];
                v.sda     = 1;
                v.state   = idle;
              end
            end
          endcase
        end
        stop: begin
          case (r.quarter)
            0: v.sda = 0;
            1: v.scl = 1;
            2: v.sda = 1;
            3: v.state = idle;
          endcase
        end
        default: ;
      endcase
    end

    if (v.state == idle && v.command != 0) begin
      v.quarter = 0;
      v.counter = 1;
      if (v.command[0] == 1) begin
        v.state      = start;
        v.command[0] = 0;
      end
      else if (v.command[2] == 1 || v.command[3] == 1) begin
        v.state      = data;
        v.count      = 0;
        v.shift      = v.command[3] ? {8'hFF, v.command[4]} : {v.tx_data, 1'b1};
        v.command[3] = 0;
        v.command[2] = 0;
      end
      else if (v.command[1] == 1) begin
        v.state      = stop;
        v.command[1] = 0;
      end
      if (v.command[3:0] == 0) begin
        v.command = 0;
      end
    end
    else if (r.state != idle && v.state == idle && v.command == 0) begin
      v.done = 1;
    end

    if (request == 1) begin
      case (wb_in.adr[4:2])
        3'b000: begin
          v.rdata = {24'b0, r.rx_data};
          if (write == 1) begin
            v.tx_data = wb_in.dat[7:0];
          end
        end
        3'b001: begin
          if (write == 1 && r.state == idle && r.command == 0) begin
            v.command = wb_in.dat[4:0];
            v.done    = 0;
          end
        end
        3'b010: begin
          v.rdata = {29'b0, r.done, r.nack, r.state != idle || r.command != 0};
          if (write == 1) begin
            v.done = v.done & ~wb_in.dat[2];
          end
        end
        3'b011: begin
          v.rdata = {31'b0, r.enable};
          if (write == 1) begin
            v.enable = wb_in.dat[0];
          end
        end
        3'b100: begin
          v.rdata = {16'b0, r.divider};
          if (write == 1) begin
            v.divider = wb_in.dat[15:0];
          end
        end
        default: ;
      endcase
      v.ack = 1;
    end

    rin = v;

  end

  assign wb_out.ack   = r.ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = r.rdata;

  assign i2c_irq = r.enable & r.done;
  assign scl_oe  = ~r.scl;
  assign sda_oe  = ~r.sda;

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_register;
    end
    else begin
      r <= rin;
    end
  end

endmodule
