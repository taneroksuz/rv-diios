import configure::*;
import wires::*;
import wishbone::*;

module testbench ();

  timeunit 1ns;
  timeprecision 1ps;

  logic        reset;
  logic        clock;
  logic        uart0_tx;
  logic        uart1_tx;
  logic        spi_sclk;
  logic        spi_mosi;
  logic        spi_ss;
  logic        i2c_scl_oe;
  logic        i2c_sda_oe;
  logic [31:0] gpio_o;
  logic [31:0] gpio_oe;
  logic [ 3:0] pwm_o;
  logic [ 1:0] clear;

  wb_in_type  ram_in;
  wb_out_type ram_out;

  logic [31:0] host[0:0];

  logic [31:0] stoptime = 10000000;
  logic [31:0] counter = 0;

  integer reg_file;
  integer csr_file;
  integer mem_file;

  initial begin
    $readmemh("host.dat", host);
  end

  initial begin
    string filename;
    if ($value$plusargs("FILENAME=%s", filename)) begin
      $dumpfile(filename);
      $dumpvars(0, testbench);
    end
  end

  initial begin
    string maxtime;
    if ($value$plusargs("MAXTIME=%s", maxtime)) begin
      stoptime = maxtime.atoi();
    end
  end

  initial begin
    reset = 0;
    clock = 1;
  end

  initial begin
    #10 reset = 1;
  end

  always #0.5 clock = ~clock;

  initial begin
    string filename;
    if ($value$plusargs("REGFILE=%s", filename)) begin
      reg_file = $fopen(filename, "w");
      for (int i = 0; i < stoptime; i = i + 1) begin
        @(posedge clock);
        if (testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.op.wren == 1) begin
          $fwrite(reg_file, "PERIOD = %t ;\t", $time);
          $fwrite(reg_file, "PC = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.pc);
          $fwrite(reg_file, "WADDR = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.waddr);
          $fwrite(reg_file, "WDATA = %x ;\n", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.wdata);
        end
        if (testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.op.wren == 1) begin
          $fwrite(reg_file, "PERIOD = %t ;\t", $time);
          $fwrite(reg_file, "PC = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.pc);
          $fwrite(reg_file, "WADDR = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.waddr);
          $fwrite(reg_file, "WDATA = %x ;\n", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.wdata);
        end
      end
      $fclose(reg_file);
    end
  end

  initial begin
    string filename;
    if ($value$plusargs("CSRFILE=%s", filename)) begin
      csr_file = $fopen(filename, "w");
      for (int i = 0; i < stoptime; i = i + 1) begin
        @(posedge clock);
        if (testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.op.cwren == 1) begin
          $fwrite(csr_file, "PERIOD = %t ;\t", $time);
          $fwrite(csr_file, "PC = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.pc);
          $fwrite(csr_file, "WADDR = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.caddr);
          $fwrite(csr_file, "WDATA = %x ;\n", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.cwdata);
        end
        if (testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.op.cwren == 1) begin
          $fwrite(csr_file, "PERIOD = %t ;\t", $time);
          $fwrite(csr_file, "PC = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.pc);
          $fwrite(csr_file, "WADDR = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.caddr);
          $fwrite(csr_file, "WDATA = %x ;\n", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.cwdata);
        end
      end
      $fclose(csr_file);
    end
  end

  initial begin
    string filename;
    if ($value$plusargs("MEMFILE=%s", filename)) begin
      mem_file = $fopen(filename, "w");
      for (int i = 0; i < stoptime; i = i + 1) begin
        @(posedge clock);
        if (testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.op.store == 1) begin
          if (|testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.byteenable == 1) begin
            $fwrite(mem_file, "PERIOD = %t ;\t", $time);
            $fwrite(mem_file, "PC = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.pc);
            $fwrite(mem_file, "WADDR = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.address);
            $fwrite(mem_file, "WSTRB = %b ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.byteenable);
            $fwrite(mem_file, "WDATA = %x ;\n", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc0.sdata);
          end
        end
        if (testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.op.store == 1) begin
          if (|testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.byteenable == 1) begin
            $fwrite(mem_file, "PERIOD = %t ;\t", $time);
            $fwrite(mem_file, "PC = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.pc);
            $fwrite(mem_file, "WADDR = %x ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.address);
            $fwrite(mem_file, "WSTRB = %b ;\t", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.byteenable);
            $fwrite(mem_file, "WDATA = %x ;\n", testbench.soc_comp.cpu_comp.memory_stage_comp.d.m.calc1.sdata);
          end
        end
      end
      $fclose(mem_file);
    end
  end

  always_ff @(posedge clock) begin
    if (counter == stoptime) begin
      $finish;
    end
    else begin
      counter <= counter + 1;
    end
  end

  always_ff @(posedge clock) begin
    if (testbench.soc_comp.cpu_comp.memory_stage_comp.dmem0_in.mem_valid == 1) begin
      if (testbench.soc_comp.cpu_comp.memory_stage_comp.dmem0_in.mem_addr[31:3] == host[0][31:3]) begin
        if (|testbench.soc_comp.cpu_comp.memory_stage_comp.dmem0_in.mem_wstrb == 1) begin
          $display("%d", testbench.soc_comp.cpu_comp.memory_stage_comp.dmem0_in.mem_wdata[31:0]);
          $finish;
        end
      end
    end
    if (testbench.soc_comp.cpu_comp.memory_stage_comp.dmem1_in.mem_valid == 1) begin
      if (testbench.soc_comp.cpu_comp.memory_stage_comp.dmem1_in.mem_addr[31:3] == host[0][31:3]) begin
        if (|testbench.soc_comp.cpu_comp.memory_stage_comp.dmem1_in.mem_wstrb == 1) begin
          $display("%d", testbench.soc_comp.cpu_comp.memory_stage_comp.dmem1_in.mem_wdata[31:0]);
          $finish;
        end
      end
    end
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      clear <= 2'b11;
    end
    else begin
      clear <= {1'b0, clear[1]};
    end
  end

  soc soc_comp (
    .reset     (reset),
    .clear     (clear[0]),
    .clock     (clock),
    .boot      (1'b1),
    .uart0_rx  (1'b1),
    .uart0_tx  (uart0_tx),
    .uart1_rx  (1'b1),
    .uart1_tx  (uart1_tx),
    .spi_sclk  (spi_sclk),
    .spi_mosi  (spi_mosi),
    .spi_miso  (spi_mosi),
    .spi_ss    (spi_ss),
    .i2c_scl_i (~i2c_scl_oe),
    .i2c_sda_i (~i2c_sda_oe),
    .i2c_scl_oe(i2c_scl_oe),
    .i2c_sda_oe(i2c_sda_oe),
    .gpio_i    (gpio_o),
    .gpio_o    (gpio_o),
    .gpio_oe   (gpio_oe),
    .pwm_o     (pwm_o),
    .jtag_tck  (1'b0),
    .jtag_tms  (1'b1),
    .jtag_tdi  (1'b0),
    .jtag_tdo  (),
    .ram_in    (ram_in),
    .ram_out   (ram_out)
  );

  ram ram_comp (
    .reset  (reset),
    .clock  (clock),
    .ram_in (ram_in),
    .ram_out(ram_out)
  );

endmodule
