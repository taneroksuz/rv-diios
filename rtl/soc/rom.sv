import wishbone::*;

module rom (
  input  logic       reset,
  input  logic       clock,
  input  wb_in_type  wb_in,
  output wb_out_type wb_out
);
  timeunit 1ns;
  timeprecision 1ps;

  logic [ 5:0] raddr;
  logic [31:0] rdata;
  logic [ 0:0] ack;

  assign raddr = wb_in.adr[7:2];

  always_ff @(posedge clock) begin
    case (raddr)
      6'd0:  rdata <= 32'h41014081;
      6'd1:  rdata <= 32'h42014181;
      6'd2:  rdata <= 32'h43014281;
      6'd3:  rdata <= 32'h44014381;
      6'd4:  rdata <= 32'h45014481;
      6'd5:  rdata <= 32'h46014581;
      6'd6:  rdata <= 32'h47014681;
      6'd7:  rdata <= 32'h48014781;
      6'd8:  rdata <= 32'h49014881;
      6'd9:  rdata <= 32'h4A014981;
      6'd10: rdata <= 32'h4B014A81;
      6'd11: rdata <= 32'h4C014B81;
      6'd12: rdata <= 32'h4D014C81;
      6'd13: rdata <= 32'h4E014D81;
      6'd14: rdata <= 32'h4F014E81;
      6'd15: rdata <= 32'h62F94F81;
      6'd16: rdata <= 32'h60028293;
      6'd17: rdata <= 32'h3002A073;
      6'd18: rdata <= 32'h030062B7;
      6'd19: rdata <= 32'hA28302C1;
      6'd20: rdata <= 32'hF2930002;
      6'd21: rdata <= 32'h91630062;
      6'd22: rdata <= 32'h02970A02;
      6'd23: rdata <= 32'h82930000;
      6'd24: rdata <= 32'h907303E2;
      6'd25: rdata <= 32'h04373052;
      6'd26: rdata <= 32'h44818000;
      6'd27: rdata <= 32'h09B74911;
      6'd28: rdata <= 32'h0A370201;
      6'd29: rdata <= 32'h12B70300;
      6'd30: rdata <= 32'h03130201;
      6'd31: rdata <= 32'hA0231000;
      6'd32: rdata <= 32'h42850062;
      6'd33: rdata <= 32'h005A2423;
      6'd34: rdata <= 32'h82936285;
      6'd35: rdata <= 32'hA0738002;
      6'd36: rdata <= 32'h60733042;
      6'd37: rdata <= 32'hA0013004;
      6'd38: rdata <= 32'h00C9A503;
      6'd39: rdata <= 32'h02054163;
      6'd40: rdata <= 32'h000A4583;
      6'd41: rdata <= 32'h00090763;
      6'd42: rdata <= 32'h05E280A1;
      6'd43: rdata <= 32'h197D8CCD;
      6'd44: rdata <= 32'h0023A029;
      6'd45: rdata <= 32'h040500B4;
      6'd46: rdata <= 32'hA62314FD;
      6'd47: rdata <= 32'h136300A9;
      6'd48: rdata <= 32'hC0990009;
      6'd49: rdata <= 32'h30200073;
      6'd50: rdata <= 32'h30047073;
      6'd51: rdata <= 32'h82936285;
      6'd52: rdata <= 32'hB0738002;
      6'd53: rdata <= 32'h24233042;
      6'd54: rdata <= 32'h12B7000A;
      6'd55: rdata <= 32'hA0230201;
      6'd56: rdata <= 32'h10730002;
      6'd57: rdata <= 32'h44013050;
      6'd58: rdata <= 32'h49014481;
      6'd59: rdata <= 32'h4A014981;
      6'd60: rdata <= 32'h45814501;
      6'd61: rdata <= 32'h0000100F;
      6'd62: rdata <= 32'h800002B7;
      6'd63: rdata <= 32'h00008282;
    endcase
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      ack <= 0;
    end
    else begin
      ack <= wb_in.cyc & wb_in.stb;
    end
  end

  assign wb_out.ack   = ack;
  assign wb_out.err   = 0;
  assign wb_out.stall = 0;
  assign wb_out.dat   = rdata;

endmodule
