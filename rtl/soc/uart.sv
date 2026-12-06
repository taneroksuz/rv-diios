import configure::*;
import wires::*;

module uart #(
  parameter CLOCK_RATE
) (
  input  logic        reset,
  input  logic        clock,
  input  mem_in_type  uart_in,
  output mem_out_type uart_out,
  output logic        uart_irq,
  input               rx,
  output              tx
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam WIDTH = $clog2(CLOCK_RATE + (CLOCK_RATE / 2) + 1);

  localparam logic [WIDTH-1:0] FULL = WIDTH'(CLOCK_RATE - 1);
  localparam logic [WIDTH-1:0] HALF = WIDTH'(CLOCK_RATE + (CLOCK_RATE / 2) - 1);

  typedef struct packed {
    logic [WIDTH-1:0] tx_counter;
    logic [3:0]       tx_state;
    logic [8:0]       tx_shift;
    logic [7:0]       tx_buffer;
    logic [0:0]       tx_pending;
    logic [WIDTH-1:0] rx_counter;
    logic [3:0]       rx_state;
    logic [7:0]       rx_data;
    logic [0:0]       rx_irq;
    logic [1:0]       rx_sync;
    logic [7:0]       rdata;
    logic [0:0]       ready;
  } register_type;

  register_type init_register = '{tx_shift : 9'h1FF, rx_sync : 2'b11, default: 0};

  register_type r, rin, v;

  always_comb begin

    v = r;

    v.rx_sync = {v.rx_sync[0], rx};

    v.tx_counter = v.tx_counter + 1;
    v.rx_counter = v.rx_counter + 1;

    v.rdata = 0;
    v.ready = 0;

    if (uart_in.mem_valid == 1) begin
      if (uart_in.mem_addr[2] == 0) begin
        if (|uart_in.mem_wstrb == 0) begin
          v.rdata = v.rx_data;
          v.ready = 1;
        end
        else if (HARDWARE == 0) begin
          v.ready = 1;
        end
        else if (v.tx_state == 0 && v.tx_pending == 0) begin
          v.tx_shift = {uart_in.mem_wdata[7:0], 1'b0};
          v.tx_state = 1;
          v.ready    = 1;
        end
        else begin
          v.tx_buffer  = uart_in.mem_wdata[7:0];
          v.tx_pending = 1;
        end
      end
      else begin
        if (|uart_in.mem_wstrb == 0) begin
          v.rdata = {7'b0, v.rx_irq};
          v.ready = 1;
        end
        else begin
          v.rx_irq = 0;
          v.ready  = 1;
        end
      end
    end

    case (r.tx_state)
      0: begin
        v.tx_counter = 0;
      end
      10: begin
        if (r.tx_counter > FULL) begin
          v.tx_counter = 0;
          v.tx_state   = 0;
          if (v.tx_pending == 1) begin
            v.tx_shift   = {v.tx_buffer, 1'b0};
            v.tx_state   = 1;
            v.tx_pending = 0;
            v.ready      = 1;
          end
        end
      end
      default: begin
        if (r.tx_counter > FULL) begin
          v.tx_shift   = {1'b1, v.tx_shift[8:1]};
          v.tx_state   = v.tx_state + 4'h1;
          v.tx_counter = 0;
        end
      end
    endcase

    case (r.rx_state)
      0: begin
        if (r.rx_sync[1] == 0) begin
          v.rx_state = 1;
        end
        v.rx_counter = 0;
      end
      1: begin
        if (r.rx_counter > HALF) begin
          v.rx_data    = {r.rx_sync[1], v.rx_data[7:1]};
          v.rx_state   = v.rx_state + 4'h1;
          v.rx_counter = 0;
        end
      end
      9: begin
        if (r.rx_counter > FULL) begin
          v.rx_counter = 0;
          v.rx_state   = 0;
          v.rx_irq     = 1;
        end
      end
      default: begin
        if (r.rx_counter > FULL) begin
          v.rx_data    = {r.rx_sync[1], v.rx_data[7:1]};
          v.rx_state   = v.rx_state + 4'h1;
          v.rx_counter = 0;
        end
      end
    endcase

    rin = v;

  end

  assign uart_out.mem_rdata = {24'b0, r.rdata};
  assign uart_out.mem_error = 0;
  assign uart_out.mem_ready = r.ready;
  assign uart_irq           = r.rx_irq;
  assign tx                 = r.tx_shift[0];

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
      if (uart_in.mem_valid == 1 && |uart_in.mem_wstrb == 1 && uart_in.mem_addr[2] == 0) begin
        $write("%c", uart_in.mem_wdata[7:0]);
      end
    end
  end

endmodule
