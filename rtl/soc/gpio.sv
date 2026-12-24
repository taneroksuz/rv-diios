import wishbone::*;

module gpio #(
  parameter WIDTH = 32
) (
  input  logic                   reset,
  input  logic                   clock,
  input  wb_in_type              wb_in,
  output wb_out_type             wb_out,
  output logic                   gpio_irq,
  input  logic       [WIDTH-1:0] gpio_i,
  output logic       [WIDTH-1:0] gpio_o,
  output logic       [WIDTH-1:0] gpio_oe
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [WIDTH-1:0] sync0;
  logic [WIDTH-1:0] sync1;
  logic [WIDTH-1:0] last;
  logic [WIDTH-1:0] data;
  logic [WIDTH-1:0] direction;
  logic [WIDTH-1:0] enable;
  logic [WIDTH-1:0] edges;
  logic [WIDTH-1:0] pending;
  logic [WIDTH-1:0] event_in;
  logic [WIDTH-1:0] wdata;
  logic [     31:0] rdata;
  logic [      0:0] ack;
  logic [      0:0] request;
  logic [      0:0] write;

  always_comb begin
    request  = wb_in.cyc & wb_in.stb;
    write    = request & wb_in.we;
    wdata    = wb_in.dat[WIDTH-1:0];
    event_in = (sync1 & ~last & ~edges) | (~sync1 & last & edges);
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      sync0     <= 0;
      sync1     <= 0;
      last      <= 0;
      data      <= 0;
      direction <= 0;
      enable    <= 0;
      edges     <= 0;
      pending   <= 0;
      rdata     <= 0;
      ack       <= 0;
    end
    else begin
      sync0   <= gpio_i;
      sync1   <= sync0;
      last    <= sync1;
      pending <= pending | event_in;
      ack     <= request;
      rdata   <= 0;
      if (request == 1) begin
        case (wb_in.adr[4:2])
          3'b000: rdata <= 32'(sync1);
          3'b001: begin
            rdata <= 32'(data);
            if (write == 1) data <= wdata;
          end
          3'b010: begin
            rdata <= 32'(direction);
            if (write == 1) direction <= wdata;
          end
          3'b011: begin
            rdata <= 32'(enable);
            if (write == 1) enable <= wdata;
          end
          3'b100: begin
            rdata <= 32'(edges);
            if (write == 1) edges <= wdata;
          end
          3'b101: begin
            rdata <= 32'(pending);
            if (write == 1) pending <= (pending & ~wdata) | event_in;
          end
          3'b110: begin
            if (write == 1) data <= data | wdata;
          end
          3'b111: begin
            if (write == 1) data <= data & ~wdata;
          end
        endcase
      end
    end
  end

  assign wb_out.ack   = ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = rdata;

  assign gpio_irq = |(pending & enable);
  assign gpio_o   = data;
  assign gpio_oe  = direction;

endmodule
