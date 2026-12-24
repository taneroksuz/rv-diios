import wishbone::*;

module clic #(
  parameter SOURCES    = 8,
  parameter LEVEL_BITS = 3
) (
  input  logic                     reset,
  input  logic                     clock,
  input  wb_in_type                wb_in,
  output wb_out_type               wb_out,
  input  logic       [SOURCES-1:0] clic_irq,
  output logic                     clic_meip
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam LEVELS = 2 ** LEVEL_BITS;
  localparam ID     = $clog2(SOURCES);

  logic [SOURCES-1:0] irq_last;
  logic [SOURCES-1:0] edge_pending;
  logic [SOURCES-1:0] pending;
  logic [SOURCES-1:0] enable;
  logic [SOURCES-1:0] trigger;
  logic [SOURCES-1:0] polarity;

  logic [LEVEL_BITS-1:0] level[0:SOURCES-1];

  logic [       7:0] threshold;
  logic [LEVELS-1:0] active;
  logic [       7:0] current;

  logic [   0:0] best_valid;
  logic [ID-1:0] best_id;
  logic [   7:0] best_level;

  logic [SOURCES-1:0] irq_level;
  logic [SOURCES-1:0] irq_edge;

  logic [          31:0] rdata;
  logic [           0:0] ack;
  logic [           0:0] request;
  logic [           0:0] write;
  logic [           0:0] claim;
  logic [           0:0] complete;
  logic [           0:0] source;
  logic [        ID-1:0] index;
  logic [LEVEL_BITS-1:0] top;

  function automatic logic [7:0] extend(logic [LEVEL_BITS-1:0] value);
    return {value, {(8 - LEVEL_BITS) {1'b1}}};
  endfunction

  always_comb begin

    request  = wb_in.cyc & wb_in.stb;
    write    = request & wb_in.we;
    source   = wb_in.adr[12];
    index    = wb_in.adr[ID+1:2];
    claim    = request & ~write & ~source & (wb_in.adr[4:2] == 3);
    complete = write & ~source & (wb_in.adr[4:2] == 3);

    irq_level = clic_irq ^ polarity;
    irq_edge  = irq_level & ~(irq_last ^ polarity);
    pending   = (trigger & edge_pending) | (~trigger & irq_level);

    top = 0;
    for (int l = 0; l < LEVELS; l++) begin
      if (active[l] == 1) top = l[LEVEL_BITS-1:0];
    end
    current = |active ? extend(top) : 8'h00;

    best_valid = 0;
    best_id    = 0;
    best_level = 0;
    for (int i = 0; i < SOURCES; i++) begin
      if (pending[i] == 1 && enable[i] == 1 && (best_valid == 0 || extend(level[i]) >= best_level)) begin
        best_valid = 1;
        best_id    = i[ID-1:0];
        best_level = extend(level[i]);
      end
    end
    best_valid = best_valid && best_level > current && best_level > threshold;

    clic_meip = best_valid;

  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      irq_last     <= 0;
      edge_pending <= 0;
      enable       <= 0;
      trigger      <= 0;
      polarity     <= 0;
      threshold    <= 0;
      active       <= 0;
      for (int i = 0; i < SOURCES; i++) begin
        level[i] <= 0;
      end
      rdata <= 0;
      ack   <= 0;
    end
    else begin
      irq_last     <= clic_irq;
      edge_pending <= edge_pending | (irq_edge & trigger);
      ack          <= request;
      rdata        <= 0;
      if (claim == 1) begin
        if (best_valid == 1) begin
          rdata                              <= 32'(best_id);
          active[best_level[7:8-LEVEL_BITS]] <= 1;
          edge_pending[best_id]              <= 0;
        end
        else begin
          rdata <= '1;
        end
      end
      if (complete == 1) begin
        active[top] <= 0;
      end
      if (request == 1 && source == 0) begin
        case (wb_in.adr[4:2])
          3'b000:  rdata <= {27'b0, 4'(LEVEL_BITS), 1'b0};
          3'b001:  rdata <= 32'(SOURCES);
          3'b010: begin
            rdata <= {24'b0, threshold};
            if (write == 1) threshold <= wb_in.dat[7:0];
          end
          3'b100:  rdata <= {24'b0, current};
          default: ;
        endcase
      end
      if (request == 1 && source == 1 && wb_in.adr[11:2] < SOURCES) begin
        rdata <= {
          extend(level[index]), 5'b0, polarity[index], trigger[index], 1'b0, 7'b0, enable[index], 7'b0, pending[index]
        };
        if (write == 1) begin
          if (wb_in.sel[0] == 1 && (wb_in.sel[2] ? wb_in.dat[17] : trigger[index]) == 1)
            edge_pending[index] <= wb_in.dat[0];
          if (wb_in.sel[1] == 1) enable[index] <= wb_in.dat[8];
          if (wb_in.sel[2] == 1) begin
            trigger[index]  <= wb_in.dat[17];
            polarity[index] <= wb_in.dat[18];
          end
          if (wb_in.sel[3] == 1) level[index] <= wb_in.dat[31:32-LEVEL_BITS];
        end
      end
    end
  end

  assign wb_out.ack   = ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = rdata;

endmodule
