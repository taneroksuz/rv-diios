import wishbone::*;

module spi #(
  parameter CLOCK_RATE = 2
) (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  wb_in,
  output wb_out_type wb_out,
  output logic       spi_irq,
  output logic       spi_idle,
  output logic       sclk,
  output logic       mosi,
  input  logic       miso,
  output logic       ss
);
  timeunit 1ns;
  timeprecision 1ps;

  typedef struct packed {
    logic [15:0] divider;
    logic [15:0] counter;
    logic [3:0]  control;
    logic [7:0]  tx_shift;
    logic [7:0]  rx_shift;
    logic [3:0]  count;
    logic [0:0]  phase;
    logic [0:0]  busy;
    logic [0:0]  done;
    logic [7:0]  tx_wait;
    logic [0:0]  waiting;
    logic [0:0]  miso;
    logic [31:0] rdata;
    logic [0:0]  ack;
  } register_type;

  localparam register_type init_register = '{divider : 16'(CLOCK_RATE), default: 0};

  register_type r, rin, v;

  logic [0:0] request;
  logic [0:0] write;
  logic [0:0] cpol;
  logic [0:0] cpha;

  always_comb begin

    v = r;

    request = wb_in.cyc & wb_in.stb;
    write   = request & wb_in.we;
    cpol    = r.control[1];
    cpha    = r.control[2];

    v.miso  = miso;
    v.rdata = 0;
    v.ack   = 0;

    if (r.busy == 1) begin
      v.counter = v.counter + 16'h1;
      if (r.counter >= r.divider) begin
        v.counter = 1;
        v.phase   = ~r.phase;
        if (r.phase == 0) begin
          if (cpha == 0) begin
            v.rx_shift = {r.rx_shift[6:0], r.miso};
          end
          else if (r.count != 0) begin
            v.tx_shift = {r.tx_shift[6:0], 1'b0};
          end
        end
        else begin
          if (cpha == 0) begin
            v.tx_shift = {r.tx_shift[6:0], 1'b0};
          end
          else begin
            v.rx_shift = {r.rx_shift[6:0], r.miso};
          end
          v.count = r.count + 4'h1;
          if (r.count == 7) begin
            v.busy = 0;
            v.done = 1;
          end
        end
      end
    end

    if (v.busy == 0 && v.waiting == 1) begin
      v.tx_shift = v.tx_wait;
      v.waiting  = 0;
      v.busy     = 1;
      v.count    = 0;
      v.counter  = 1;
      v.ack      = 1;
    end

    if (request == 1) begin
      case (wb_in.adr[3:2])
        2'b00: begin
          v.rdata = {24'b0, r.rx_shift};
          if (write == 0) begin
            v.ack = 1;
          end
          else if (v.busy == 0) begin
            v.tx_shift = wb_in.dat[7:0];
            v.busy     = 1;
            v.count    = 0;
            v.counter  = 1;
            v.ack      = 1;
          end
          else begin
            v.tx_wait = wb_in.dat[7:0];
            v.waiting = 1;
          end
        end
        2'b01: begin
          v.rdata = {30'b0, r.done, r.busy | r.waiting};
          if (write == 1) begin
            v.done = v.done & ~wb_in.dat[1];
          end
          v.ack = 1;
        end
        2'b10: begin
          v.rdata = {28'b0, r.control};
          if (write == 1) begin
            v.control = wb_in.dat[3:0];
          end
          v.ack = 1;
        end
        2'b11: begin
          v.rdata = {16'b0, r.divider};
          if (write == 1) begin
            v.divider = wb_in.dat[15:0];
          end
          v.ack = 1;
        end
      endcase
    end

    if (v.busy == 0) begin
      v.phase = 0;
    end

    rin = v;

  end

  assign wb_out.ack   = r.ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = r.rdata;

  assign spi_irq  = r.control[3] & r.done;
  assign spi_idle = ~r.busy & ~r.waiting;

  assign sclk = r.phase ^ r.control[1];
  assign mosi = r.tx_shift[7];
  assign ss   = ~r.control[0];

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_register;
    end
    else begin
      r <= rin;
    end
  end

endmodule
