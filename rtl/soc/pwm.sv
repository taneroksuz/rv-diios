import wishbone::*;

module pwm #(
  parameter CHANNELS = 4
) (
  input  logic                      reset,
  input  logic                      clock,
  input  wb_in_type                 wb_in,
  output wb_out_type                wb_out,
  output logic                      pwm_irq,
  output logic       [CHANNELS-1:0] pwm_o
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [ 1:0] control;
  logic [31:0] period;
  logic [31:0] counter;
  logic [ 0:0] flag;
  logic [31:0] duty    [0:CHANNELS-1];
  logic [31:0] active  [0:CHANNELS-1];
  logic [31:0] rdata;
  logic [ 0:0] ack;
  logic [ 0:0] request;
  logic [ 0:0] write;
  logic [ 0:0] wrap;

  always_comb begin
    request = wb_in.cyc & wb_in.stb;
    write   = request & wb_in.we;
    wrap    = counter >= period;
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      control <= 0;
      period  <= 0;
      counter <= 0;
      flag    <= 0;
      for (int i = 0; i < CHANNELS; i++) begin
        duty[i]   <= 0;
        active[i] <= 0;
        pwm_o[i]  <= 0;
      end
      rdata <= 0;
      ack   <= 0;
    end
    else begin
      if (control[0] == 0 || wrap == 1) begin
        counter <= 0;
        for (int i = 0; i < CHANNELS; i++) begin
          active[i] <= duty[i];
        end
      end
      else begin
        counter <= counter + 1;
      end
      if (control[0] == 1 && wrap == 1) begin
        flag <= 1;
      end
      for (int i = 0; i < CHANNELS; i++) begin
        pwm_o[i] <= control[0] & (counter < active[i]);
      end
      ack   <= request;
      rdata <= 0;
      if (request == 1) begin
        if (wb_in.adr[4] == 1) begin
          rdata <= duty[wb_in.adr[3:2]];
          if (write == 1) duty[wb_in.adr[3:2]] <= wb_in.dat;
        end
        else begin
          case (wb_in.adr[3:2])
            2'b00: begin
              rdata <= {30'b0, control};
              if (write == 1) control <= wb_in.dat[1:0];
            end
            2'b01: begin
              rdata <= period;
              if (write == 1) period <= wb_in.dat;
            end
            2'b10: begin
              rdata <= {31'b0, flag};
              if (write == 1 && wb_in.dat[0] == 1) flag <= 0;
            end
            2'b11: rdata <= counter;
          endcase
        end
      end
    end
  end

  assign wb_out.ack   = ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = rdata;

  assign pwm_irq = control[1] & flag;

endmodule
