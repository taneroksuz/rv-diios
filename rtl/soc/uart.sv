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
  timeunit 1ns; timeprecision 1ps;

  localparam FULL = CLOCK_RATE - 1;
  localparam HALF = CLOCK_RATE + (CLOCK_RATE / 2) - 1;

  localparam TX_DATA = 32'h00;
  localparam TX_IRQ  = 32'h08;
  localparam RX_DATA = 32'h10;
  localparam RX_IRQ  = 32'h18;

  typedef struct packed {
    logic [31:0] tx_counter;
    logic [3:0]  tx_state;
    logic [9:0]  tx_data;
    logic [31:0] rx_counter;
    logic [3:0]  rx_state;
    logic [8:0]  rx_data;
    logic [0:0]  rx_irq;
    logic [1:0]  rx_sync;
    logic [7:0]  rdata;
    logic [0:0]  ready;
  } register_type;

  register_type init_register = '{tx_data : 10'h3FF, rx_sync : 2'b11, default: 0};

  register_type r, rin, v;

  always_comb begin

    v = r;

    v.rx_sync = {v.rx_sync[0], rx};

    v.tx_counter = v.tx_counter + 1;
    v.rx_counter = v.rx_counter + 1;

    v.rdata = 0;
    v.ready = 0;

    if (uart_in.mem_valid == 1) begin
      if (HARDWARE == 0 && uart_in.mem_addr[4] == 0) begin
        v.ready = 1;
      end
      else if (|uart_in.mem_wstrb == 1) begin
        if (uart_in.mem_addr == TX_DATA && v.tx_state == 0) begin
          v.tx_data  = {1'b1, uart_in.mem_wdata[7:0], 1'b0};
          v.tx_state = 1;
        end
        else if (uart_in.mem_addr == TX_IRQ) begin
          v.ready = 1;
        end
        else if (uart_in.mem_addr == RX_IRQ) begin
          v.ready  = 1;
          v.rx_irq = 0;
        end
      end
      else begin
        if (uart_in.mem_addr == TX_IRQ) begin
          v.ready = 1;
        end
        else if (uart_in.mem_addr == RX_DATA) begin
          v.rdata = v.rx_data[8:1];
          v.ready = 1;
        end
        else if (uart_in.mem_addr == RX_IRQ) begin
          v.rdata = {8{v.rx_irq}};
          v.ready = 1;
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
          v.ready      = 1;
        end
      end
      default: begin
        if (r.tx_counter > FULL) begin
          v.tx_data    = {1'b1, v.tx_data[9:1]};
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
          v.rx_data    = {r.rx_sync[1], v.rx_data[8:1]};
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
          v.rx_data    = {r.rx_sync[1], v.rx_data[8:1]};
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
  assign tx                 = r.tx_data[0];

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
      if (uart_in.mem_valid == 1 && uart_in.mem_addr[4] == 0) begin
        $write("%c", uart_in.mem_wdata[7:0]);
      end
    end
  end

endmodule
