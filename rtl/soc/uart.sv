import configure::*;
import wishbone::*;

module uart #(
  parameter CLOCK_RATE = 217
) (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  wb_in,
  output wb_out_type wb_out,
  output logic       uart_irq,
  output logic       uart_rx_valid,
  output logic       uart_tx_ready,
  input  logic       rx,
  output logic       tx
);
  timeunit 1ns;
  timeprecision 1ps;

  typedef struct packed {
    logic [15:0] divider;
    logic [1:0]  enable;
    logic [15:0] tx_counter;
    logic [3:0]  tx_state;
    logic [8:0]  tx_shift;
    logic [7:0]  tx_buffer;
    logic [0:0]  tx_full;
    logic [7:0]  tx_wait;
    logic [0:0]  tx_waiting;
    logic [15:0] rx_counter;
    logic [3:0]  rx_state;
    logic [7:0]  rx_shift;
    logic [7:0]  rx_data;
    logic [0:0]  rx_valid;
    logic [0:0]  rx_overrun;
    logic [1:0]  rx_sync;
    logic [31:0] rdata;
    logic [0:0]  ack;
  } register_type;

  localparam register_type init_register = '{divider : 16'(CLOCK_RATE), tx_shift : 9'h1FF, rx_sync : 2'b11, default: 0};

  register_type r, rin, v;

  logic [0:0] request;
  logic [0:0] write;

  always_comb begin

    v = r;

    request = wb_in.cyc & wb_in.stb;
    write   = request & wb_in.we;

    v.rx_sync = {v.rx_sync[0], rx};

    v.rdata = 0;
    v.ack   = 0;

    if (v.tx_waiting == 1 && v.tx_full == 0) begin
      v.tx_buffer  = v.tx_wait;
      v.tx_full    = 1;
      v.tx_waiting = 0;
      v.ack        = 1;
    end

    if (request == 1) begin
      case (wb_in.adr[3:2])
        2'b00: begin
          if (write == 0) begin
            v.rdata    = {24'b0, v.rx_data};
            v.rx_valid = 0;
            v.ack      = 1;
          end
          else if (HARDWARE == 0) begin
            v.ack = 1;
          end
          else if (v.tx_full == 0) begin
            v.tx_buffer = wb_in.dat[7:0];
            v.tx_full   = 1;
            v.ack       = 1;
          end
          else begin
            v.tx_wait    = wb_in.dat[7:0];
            v.tx_waiting = 1;
          end
        end
        2'b01: begin
          v.rdata = {28'b0, v.tx_state != 0, ~v.tx_full, v.rx_overrun, v.rx_valid};
          if (write == 1) begin
            v.rx_valid   = v.rx_valid & ~wb_in.dat[0];
            v.rx_overrun = v.rx_overrun & ~wb_in.dat[1];
          end
          v.ack = 1;
        end
        2'b10: begin
          v.rdata = {30'b0, v.enable};
          if (write == 1) begin
            v.enable = wb_in.dat[1:0];
          end
          v.ack = 1;
        end
        2'b11: begin
          v.rdata = {16'b0, v.divider};
          if (write == 1) begin
            v.divider = wb_in.dat[15:0];
          end
          v.ack = 1;
        end
      endcase
    end

    v.tx_counter = v.tx_counter + 16'h1;
    v.rx_counter = v.rx_counter + 16'h1;

    if (r.tx_state == 0) begin
      v.tx_counter = 1;
      if (r.tx_full == 1) begin
        v.tx_shift = {r.tx_buffer, 1'b0};
        v.tx_full  = 0;
        v.tx_state = 1;
      end
    end
    else if (r.tx_counter >= r.divider) begin
      v.tx_counter = 1;
      v.tx_shift   = {1'b1, r.tx_shift[8:1]};
      v.tx_state   = r.tx_state == 10 ? 4'h0 : r.tx_state + 4'h1;
    end

    if (r.rx_state == 0) begin
      v.rx_counter = 1;
      if (r.rx_sync[1] == 0) begin
        v.rx_state = 1;
      end
    end
    else if (r.rx_state == 1 ? r.rx_counter >= r.divider + {1'b0, r.divider[15:1]} : r.rx_counter >= r.divider) begin
      v.rx_counter = 1;
      if (r.rx_state == 9) begin
        v.rx_state = 0;
        if (r.rx_sync[1] == 1) begin
          v.rx_data    = r.rx_shift;
          v.rx_overrun = v.rx_overrun | v.rx_valid;
          v.rx_valid   = 1;
        end
      end
      else begin
        v.rx_shift = {r.rx_sync[1], r.rx_shift[7:1]};
        v.rx_state = r.rx_state + 4'h1;
      end
    end

    rin = v;

  end

  assign wb_out.ack    = r.ack;
  assign wb_out.err    = 0;
  assign wb_out.stall  = 0;
  assign wb_out.dat    = r.rdata;
  assign uart_irq      = (r.enable[0] & r.rx_valid) | (r.enable[1] & ~r.tx_full);
  assign uart_rx_valid = r.rx_valid;
  assign uart_tx_ready = ~r.tx_full & ~r.tx_waiting;
  assign tx            = r.tx_shift[0];

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_register;
    end
    else begin
      r <= rin;
    end
  end

  if (HARDWARE == 0) begin : uart_simulation
    always_ff @(posedge clock) begin
      if (reset == 1 && write == 1 && wb_in.adr[3:2] == 0) begin
        $write("%c", wb_in.dat[7:0]);
      end
    end
  end

endmodule
