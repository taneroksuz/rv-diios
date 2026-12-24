import configure::*;
import wishbone::*;

module top (
  input         clock,
  input         reset,
  input         uart0_rx,
  output        uart0_tx,
  input         uart1_rx,
  output        uart1_tx,
  output        spi_sclk,
  output        spi_mosi,
  input         spi_miso,
  output        spi_ss,
  inout         i2c_scl,
  inout         i2c_sda,
  inout  [15:0] gpio,
  output [ 3:0] pwm_o,
  input         jtag_tck,
  input         jtag_tms,
  input         jtag_tdi,
  output        jtag_tdo,
  output        ddr2_complete,
  output [12:0] ddr2_addr,
  output [ 2:0] ddr2_ba,
  output        ddr2_ras_n,
  output        ddr2_cas_n,
  output        ddr2_we_n,
  output        ddr2_ck_p,
  output        ddr2_ck_n,
  output        ddr2_cke,
  output        ddr2_cs_n,
  output [ 1:0] ddr2_dm,
  output        ddr2_odt,
  inout  [15:0] ddr2_dq,
  inout  [ 1:0] ddr2_dqs_p,
  inout  [ 1:0] ddr2_dqs_n
);

  timeunit 1ns;
  timeprecision 1ps;

  logic       clock_ddr;
  logic       clock_cpu;
  logic       locked;
  logic       reset_n;
  logic [1:0] clear;

  logic        i2c_scl_oe;
  logic        i2c_sda_oe;
  logic [31:0] gpio_i;
  logic [31:0] gpio_o;
  logic [31:0] gpio_oe;

  wb_in_type  ram_in;
  wb_out_type ram_out;
  wb_in_type  dram_in;
  wb_out_type dram_out;

  assign gpio_i = {16'b0, gpio};

  for (genvar i = 0; i < 16; i++) begin : gen_gpio
    assign gpio[i] = gpio_oe[i] ? gpio_o[i] : 1'bz;
  end

  assign i2c_scl = i2c_scl_oe ? 1'b0 : 1'bz;
  assign i2c_sda = i2c_sda_oe ? 1'b0 : 1'bz;

  pll pll_cpu_comp (
    .clk_in1 (clock),
    .resetn  (reset),
    .clk_out1(clock_cpu),
    .clk_out2(clock_ddr),
    .locked  (locked)
  );

  always_ff @(posedge clock_cpu) begin
    if (reset_n == 0) begin
      clear <= 2'b11;
    end
    else begin
      clear <= {1'b0, clear[1]};
    end
  end

  assign reset_n = locked & reset;

  soc soc_comp (
    .reset     (reset_n),
    .clear     (clear[0]),
    .clock     (clock_cpu),
    .boot      (1'b0),
    .uart0_rx  (uart0_rx),
    .uart0_tx  (uart0_tx),
    .uart1_rx  (uart1_rx),
    .uart1_tx  (uart1_tx),
    .spi_sclk  (spi_sclk),
    .spi_mosi  (spi_mosi),
    .spi_miso  (spi_miso),
    .spi_ss    (spi_ss),
    .i2c_scl_i (i2c_scl),
    .i2c_sda_i (i2c_sda),
    .i2c_scl_oe(i2c_scl_oe),
    .i2c_sda_oe(i2c_sda_oe),
    .gpio_i    (gpio_i),
    .gpio_o    (gpio_o),
    .gpio_oe   (gpio_oe),
    .pwm_o     (pwm_o),
    .jtag_tck  (jtag_tck),
    .jtag_tms  (jtag_tms),
    .jtag_tdi  (jtag_tdi),
    .jtag_tdo  (jtag_tdo),
    .ram_in    (ram_in),
    .ram_out   (ram_out)
  );

  always_ff @(posedge clock_cpu) begin
    dram_in <= ram_in;
    ram_out <= dram_out;
  end

  ddr2 dram_comp (
    .reset_cpu    (reset_n),
    .clock_cpu    (clock_cpu),
    .clock_ddr    (clock_ddr),
    .ddr2_in      (dram_in),
    .ddr2_out     (dram_out),
    .ddr2_addr    (ddr2_addr),
    .ddr2_ba      (ddr2_ba),
    .ddr2_ras_n   (ddr2_ras_n),
    .ddr2_cas_n   (ddr2_cas_n),
    .ddr2_we_n    (ddr2_we_n),
    .ddr2_ck_p    (ddr2_ck_p),
    .ddr2_ck_n    (ddr2_ck_n),
    .ddr2_cke     (ddr2_cke),
    .ddr2_cs_n    (ddr2_cs_n),
    .ddr2_dm      (ddr2_dm),
    .ddr2_odt     (ddr2_odt),
    .ddr2_dq      (ddr2_dq),
    .ddr2_dqs_p   (ddr2_dqs_p),
    .ddr2_dqs_n   (ddr2_dqs_n),
    .ddr2_complete(ddr2_complete)
  );

endmodule
