module dtm (
  input  logic        reset,
  input  logic        clock,
  input  logic        tck,
  input  logic        tms,
  input  logic        tdi,
  output logic        tdo,
  output logic [ 0:0] dmi_valid,
  output logic [ 0:0] dmi_write,
  output logic [ 6:0] dmi_addr,
  output logic [31:0] dmi_wdata,
  input  logic [31:0] dmi_rdata
);
  timeunit 1ns;
  timeprecision 1ps;

  localparam logic [31:0] IDCODE = 32'h00010001;

  localparam [3:0] test_logic_reset = 4'h0;
  localparam [3:0] run_test_idle    = 4'h1;
  localparam [3:0] select_dr        = 4'h2;
  localparam [3:0] capture_dr       = 4'h3;
  localparam [3:0] shift_dr         = 4'h4;
  localparam [3:0] exit1_dr         = 4'h5;
  localparam [3:0] pause_dr         = 4'h6;
  localparam [3:0] exit2_dr         = 4'h7;
  localparam [3:0] update_dr        = 4'h8;
  localparam [3:0] select_ir        = 4'h9;
  localparam [3:0] capture_ir       = 4'hA;
  localparam [3:0] shift_ir         = 4'hB;
  localparam [3:0] exit1_ir         = 4'hC;
  localparam [3:0] pause_ir         = 4'hD;
  localparam [3:0] exit2_ir         = 4'hE;
  localparam [3:0] update_ir        = 4'hF;

  localparam [4:0] ir_idcode = 5'h01;
  localparam [4:0] ir_dtmcs  = 5'h10;
  localparam [4:0] ir_dmi    = 5'h11;

  logic [ 2:0] tck_sync;
  logic [ 1:0] tms_sync;
  logic [ 1:0] tdi_sync;
  logic [ 3:0] state;
  logic [ 4:0] ir;
  logic [ 4:0] ir_shift;
  logic [40:0] dr;
  logic [31:0] rdata;
  logic [ 6:0] addr;
  logic [ 0:0] rise;
  logic [ 0:0] fall;
  logic [ 3:0] next;

  assign rise = tck_sync[1] & ~tck_sync[2];
  assign fall = ~tck_sync[1] & tck_sync[2];

  always_comb begin
    case (state)
      test_logic_reset: next = tms_sync[1] ? test_logic_reset : run_test_idle;
      run_test_idle:    next = tms_sync[1] ? select_dr : run_test_idle;
      select_dr:        next = tms_sync[1] ? select_ir : capture_dr;
      capture_dr:       next = tms_sync[1] ? exit1_dr : shift_dr;
      shift_dr:         next = tms_sync[1] ? exit1_dr : shift_dr;
      exit1_dr:         next = tms_sync[1] ? update_dr : pause_dr;
      pause_dr:         next = tms_sync[1] ? exit2_dr : pause_dr;
      exit2_dr:         next = tms_sync[1] ? update_dr : shift_dr;
      update_dr:        next = tms_sync[1] ? select_dr : run_test_idle;
      select_ir:        next = tms_sync[1] ? test_logic_reset : capture_ir;
      capture_ir:       next = tms_sync[1] ? exit1_ir : shift_ir;
      shift_ir:         next = tms_sync[1] ? exit1_ir : shift_ir;
      exit1_ir:         next = tms_sync[1] ? update_ir : pause_ir;
      pause_ir:         next = tms_sync[1] ? exit2_ir : pause_ir;
      exit2_ir:         next = tms_sync[1] ? update_ir : shift_ir;
      default:          next = tms_sync[1] ? select_dr : run_test_idle;
    endcase
  end

  always_ff @(posedge clock) begin
    if (reset == 0) begin
      tck_sync  <= 0;
      tms_sync  <= 2'b11;
      tdi_sync  <= 0;
      state     <= test_logic_reset;
      ir        <= ir_idcode;
      ir_shift  <= 0;
      dr        <= 0;
      rdata     <= 0;
      addr      <= 0;
      tdo       <= 0;
      dmi_valid <= 0;
      dmi_write <= 0;
      dmi_addr  <= 0;
      dmi_wdata <= 0;
    end
    else begin
      tck_sync  <= {tck_sync[1:0], tck};
      tms_sync  <= {tms_sync[0], tms};
      tdi_sync  <= {tdi_sync[0], tdi};
      dmi_valid <= 0;
      if (dmi_valid == 1) begin
        rdata <= dmi_rdata;
      end
      if (rise == 1) begin
        case (state)
          test_logic_reset: ir <= ir_idcode;
          capture_dr: begin
            case (ir)
              ir_idcode: dr <= {9'b0, IDCODE};
              ir_dtmcs:  dr <= {9'b0, 17'b0, 3'd1, 2'b0, 6'd7, 4'd1};
              ir_dmi:    dr <= {addr, rdata, 2'b00};
              default:   dr <= 0;
            endcase
          end
          shift_dr: begin
            case (ir)
              ir_dmi:              dr <= {tdi_sync[1], dr[40:1]};
              ir_idcode, ir_dtmcs: dr <= {9'b0, tdi_sync[1], dr[31:1]};
              default:             dr <= {40'b0, tdi_sync[1]};
            endcase
          end
          update_dr: begin
            if (ir == ir_dmi && (dr[1:0] == 2'b01 || dr[1:0] == 2'b10)) begin
              dmi_valid <= 1;
              dmi_write <= dr[1];
              dmi_addr  <= dr[40:34];
              dmi_wdata <= dr[33:2];
              addr      <= dr[40:34];
            end
          end
          capture_ir:       ir_shift <= 5'b00001;
          shift_ir:         ir_shift <= {tdi_sync[1], ir_shift[4:1]};
          update_ir:        ir <= ir_shift;
          default:          ;
        endcase
        state <= next;
      end
      if (fall == 1) begin
        tdo <= state == shift_ir ? ir_shift[0] : dr[0];
      end
    end
  end

endmodule
