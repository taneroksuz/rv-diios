package functions;
  timeunit 1ns;
  timeprecision 1ps;

  function [31:0] multiplexer;
    input [31:0] data0;
    input [31:0] data1;
    input [0:0] sel;
    begin
      if (sel == 0) multiplexer = data0;
      else multiplexer = data1;
    end
  endfunction

  function [31:0] store_data;
    input [31:0] sdata;
    input [0:0] sb;
    input [0:0] sh;
    input [0:0] sw;
    begin
      if (sb == 1) store_data = {sdata[7:0], sdata[7:0], sdata[7:0], sdata[7:0]};
      else if (sh == 1) store_data = {sdata[15:0], sdata[15:0]};
      else if (sw == 1) store_data = sdata;
      else store_data = 0;
    end
  endfunction

  function automatic [31:0] bit_rev1;
    input [31:0] rs1;
    logic [31:0] res;
    begin
      for (int i = 0; i < 32; i = i + 1) res[i] = rs1[31-i];
      bit_rev1 = res;
    end
  endfunction

  function automatic [31:0] bit_cpop;
    input [31:0] rs1;
    logic [1:0] l1 [0:15];
    logic [2:0] l2 [ 0:7];
    logic [3:0] l3 [ 0:3];
    logic [4:0] l4 [ 0:1];
    logic [5:0] l5;
    begin
      for (int i = 0; i < 16; i = i + 1) l1[i] = 2'(rs1[2*i]) + 2'(rs1[2*i+1]);
      for (int i = 0; i < 8; i = i + 1) l2[i] = 3'(l1[2*i]) + 3'(l1[2*i+1]);
      for (int i = 0; i < 4; i = i + 1) l3[i] = 4'(l2[2*i]) + 4'(l2[2*i+1]);
      for (int i = 0; i < 2; i = i + 1) l4[i] = 5'(l3[2*i]) + 5'(l3[2*i+1]);
      l5       = 6'(l4[0]) + 6'(l4[1]);
      bit_cpop = {26'h0, l5};
    end
  endfunction

  function automatic [31:0] bit_ctz;
    input [31:0] rs1;
    logic [5:0] res;
    begin
      res = 6'd32;
      for (int i = 31; i >= 0; i = i - 1) begin
        if (rs1[i] == 1) res = 6'(i);
      end
      bit_ctz = {26'h0, res};
    end
  endfunction

  function [31:0] bit_orcb;
    input [31:0] rs1;
    logic   [31:0] res;
    integer        i;
    begin
      res = 0;
      for (i = 0; i < 32; i = i + 8) begin
        if (|(rs1[i+:8]) == 1) begin
          res[i+:8] = 8'hFF;
        end
      end
      bit_orcb = res;
    end
  endfunction

  function [31:0] bit_rev8;
    input [31:0] rs1;
    logic   [31:0] res;
    integer        i;
    begin
      res = 0;
      for (i = 0; i < 32; i = i + 8) begin
        res[i+:8] = rs1[(24-i)+:8];
      end
      bit_rev8 = res;
    end
  endfunction

  function [31:0] bit_sextb;
    input [31:0] rs1;
    begin
      bit_sextb = {{24{rs1[7]}}, rs1[7:0]};
    end
  endfunction

  function [31:0] bit_sexth;
    input [31:0] rs1;
    begin
      bit_sexth = {{16{rs1[15]}}, rs1[15:0]};
    end
  endfunction

  function [31:0] bit_zexth;
    input [31:0] rs1;
    begin
      bit_zexth = {16'h0, rs1[15:0]};
    end
  endfunction

endpackage
