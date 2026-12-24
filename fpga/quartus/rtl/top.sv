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
  output        sdram_clk,
  output        sdram_cke,
  output [ 1:0] sdram_ba,
  output        sdram_cs_n,
  output        sdram_we_n,
  output        sdram_cas_n,
  output        sdram_ras_n,
  output [12:0] sdram_sa,
  output [ 3:0] sdram_dqm,
  inout  [31:0] sdram_dq
);

  timeunit 1ns;
  timeprecision 1ps;

  logic       clock_sdr;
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
  wb_in_type  sdram_in;
  wb_out_type sdram_out;

  assign gpio_i = {16'b0, gpio};

  for (genvar i = 0; i < 16; i++) begin : gen_gpio
    assign gpio[i] = gpio_oe[i] ? gpio_o[i] : 1'bz;
  end

  assign i2c_scl = i2c_scl_oe ? 1'b0 : 1'bz;
  assign i2c_sda = i2c_sda_oe ? 1'b0 : 1'bz;

  pll pll_cpu_comp (
    .refclk  (clock),
    .rst     (~reset),
    .outclk_0(clock_cpu),
    .outclk_1(clock_sdr),
    .locked  (locked)
  );

  assign reset_n = locked & reset;

  always_ff @(posedge clock_cpu) begin
    if (reset_n == 0) begin
      clear <= 2'b11;
    end
    else begin
      clear <= {1'b0, clear[1]};
    end
  end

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
    sdram_in <= ram_in;
    ram_out  <= sdram_out;
  end

  assign sdram_clk = clock_sdr;

  sdram sdram_comp (
    .reset      (reset_n),
    .clock      (clock_cpu),
    .sdram_in   (sdram_in),
    .sdram_out  (sdram_out),
    .sdram_clk  (clock_sdr),
    .sdram_cke  (sdram_cke),
    .sdram_ba   (sdram_ba),
    .sdram_cs_n (sdram_cs_n),
    .sdram_we_n (sdram_we_n),
    .sdram_cas_n(sdram_cas_n),
    .sdram_ras_n(sdram_ras_n),
    .sdram_sa   (sdram_sa),
    .sdram_dqm  (sdram_dqm),
    .sdram_dq   (sdram_dq)
  );

endmodule
