import wishbone::*;

module wdt #(
  parameter TIMEOUT = 25000000
) (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  wb_in,
  output wb_out_type wb_out,
  output logic       wdt_irq,
  output logic       wdt_reset,
  input  logic       boot
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam logic [31:0] KEY = 32'h5A5A5A5A;

  logic [ 1:0] control;
  logic [31:0] timeout;
  logic [31:0] counter;
  logic [ 0:0] flag;
  logic [ 0:0] cause;
  logic [ 3:0] hold;
  logic [31:0] rdata;
  logic [ 0:0] ack;
  logic [ 0:0] request;
  logic [ 0:0] write;

  always_comb begin
    request = wb_in.cyc & wb_in.stb & ~|hold;
    write   = request & wb_in.we;
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      control <= 0;
      timeout <= TIMEOUT;
      counter <= TIMEOUT;
      flag    <= 0;
      cause   <= 0;
      hold    <= 0;
      rdata   <= 0;
      ack     <= 0;
    end
    else if (|hold == 1) begin
      control <= 0;
      timeout <= TIMEOUT;
      counter <= TIMEOUT;
      flag    <= 0;
      hold    <= hold - 4'h1;
      rdata   <= 0;
      ack     <= 0;
    end
    else begin
      if (control[0] == 1) begin
        if (counter == 0) begin
          counter <= timeout;
          flag    <= 1;
          if (flag == 1 && control[1] == 1) begin
            cause <= 1;
            hold  <= 4'hF;
          end
        end
        else begin
          counter <= counter - 1;
        end
      end
      ack   <= request;
      rdata <= 0;
      if (request == 1) begin
        case (wb_in.adr[4:2])
          3'b000: begin
            rdata <= {30'b0, control};
            if (write == 1) control <= wb_in.dat[1:0];
          end
          3'b001: begin
            rdata <= timeout;
            if (write == 1) timeout <= wb_in.dat;
          end
          3'b010: begin
            if (write == 1 && wb_in.dat == KEY) begin
              counter <= timeout;
              flag    <= 0;
            end
          end
          3'b011:  rdata <= counter;
          3'b100: begin
            rdata <= {29'b0, boot, cause, flag};
            if (write == 1) begin
              if (wb_in.dat[0] == 1) flag <= 0;
              if (wb_in.dat[1] == 1) cause <= 0;
            end
          end
          default: ;
        endcase
      end
    end
  end

  assign wb_out.ack   = ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = rdata;

  assign wdt_irq   = flag;
  assign wdt_reset = |hold;

endmodule
