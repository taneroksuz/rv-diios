import wishbone::*;

module dma (
  input  logic             reset,
  input  logic             clock,
  input  wb_in_type        wb_in,
  output wb_out_type       wb_out,
  output wb_in_type        dma_in,
  input  wb_out_type       dma_out,
  output logic             dma_irq,
  input  logic       [2:0] dma_req
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam [1:0] idle  = 0;
  localparam [1:0] read  = 1;
  localparam [1:0] write = 2;

  typedef struct packed {
    logic [31:0] source;
    logic [31:0] destination;
    logic [31:0] count;
    logic [7:0]  control;
    logic [1:0]  state;
    logic [0:0]  strobe;
    logic [31:0] data;
    logic [0:0]  done;
    logic [0:0]  error;
    logic [31:0] rdata;
    logic [0:0]  ack;
  } register_type;

  localparam register_type init_register = 0;

  register_type r, rin, v;

  logic [ 0:0] request;
  logic [ 0:0] write_reg;
  logic [ 1:0] size;
  logic [ 0:0] trigger;
  logic [ 1:0] offset;
  logic [ 3:0] mask;
  logic [31:0] increment;

  function automatic logic [3:0] lanes(logic [1:0] size, logic [1:0] offset);
    case (size)
      2'b00:   return 4'b0001 << offset;
      2'b01:   return offset[1] ? 4'b1100 : 4'b0011;
      default: return 4'b1111;
    endcase
  endfunction

  always_comb begin

    v = r;

    request   = wb_in.cyc & wb_in.stb;
    write_reg = request & wb_in.we;
    size      = r.control[2:1];
    increment = size == 0 ? 32'd1 : size == 1 ? 32'd2 : 32'd4;
    trigger   = r.control[7:6] == 0 ? 1'b1 : dma_req[r.control[7:6]-2'h1];
    offset    = r.state == write ? r.destination[1:0] : r.source[1:0];
    mask      = lanes(size, offset);

    v.rdata = 0;
    v.ack   = 0;

    dma_in     = init_wb_in;
    dma_in.cyc = r.state != idle;
    dma_in.stb = r.strobe;
    dma_in.we  = r.state == write;
    dma_in.sel = mask;
    dma_in.adr = r.state == write ? r.destination : r.source;
    dma_in.dat = r.data;

    if (r.strobe == 1 && dma_out.stall == 0) begin
      v.strobe = 0;
    end

    case (r.state)
      read: begin
        if (r.strobe == 0 && dma_out.err == 1) begin
          v.state      = idle;
          v.error      = 1;
          v.done       = 1;
          v.control[0] = 0;
        end
        else if (r.strobe == 0 && dma_out.ack == 1) begin
          case (size)
            2'b00:   v.data = {4{dma_out.dat[8*r.source[1:0]+:8]}};
            2'b01:   v.data = {2{dma_out.dat[16*r.source[1]+:16]}};
            default: v.data = dma_out.dat;
          endcase
          v.state  = write;
          v.strobe = 1;
        end
      end
      write: begin
        if (r.strobe == 0 && dma_out.err == 1) begin
          v.state      = idle;
          v.error      = 1;
          v.done       = 1;
          v.control[0] = 0;
        end
        else if (r.strobe == 0 && dma_out.ack == 1) begin
          v.count = r.count - 1;
          if (r.control[3] == 1) v.source = r.source + increment;
          if (r.control[4] == 1) v.destination = r.destination + increment;
          v.state = idle;
          if (r.count == 1) begin
            v.done       = 1;
            v.control[0] = 0;
          end
        end
      end
      default: begin
        if (r.control[0] == 1 && r.count == 0) begin
          v.control[0] = 0;
          v.done       = 1;
        end
        else if (r.control[0] == 1 && trigger == 1) begin
          v.state  = read;
          v.strobe = 1;
        end
      end
    endcase

    if (request == 1) begin
      case (wb_in.adr[4:2])
        3'b000: begin
          v.rdata = r.source;
          if (write_reg == 1 && r.control[0] == 0) v.source = wb_in.dat;
        end
        3'b001: begin
          v.rdata = r.destination;
          if (write_reg == 1 && r.control[0] == 0) v.destination = wb_in.dat;
        end
        3'b010: begin
          v.rdata = r.count;
          if (write_reg == 1 && r.control[0] == 0) v.count = wb_in.dat;
        end
        3'b011: begin
          v.rdata = {24'b0, r.control};
          if (write_reg == 1) begin
            if (r.control[0] == 0) begin
              v.control = wb_in.dat[7:0];
              v.done    = 0;
              v.error   = 0;
            end
            else if (wb_in.dat[0] == 0) begin
              v.control[0] = 0;
            end
          end
        end
        3'b100: begin
          v.rdata = {29'b0, r.error, r.done, r.control[0] | (r.state != idle)};
          if (write_reg == 1) begin
            if (wb_in.dat[1] == 1) v.done = 0;
            if (wb_in.dat[2] == 1) v.error = 0;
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

  assign dma_irq = r.control[5] & r.done;

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      r <= init_register;
    end
    else begin
      r <= rin;
    end
  end

endmodule
