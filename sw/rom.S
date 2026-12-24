#include "encoding.h"

#define CLIC_BASE 0x02010000
#define CLIC_CLAIM 0x0C
#define CLIC_INT 0x1000
#define UART0_BASE 0x03000000
#define UART_DATA 0x0
#define UART_CTRL 0x8
#define WDT_STATUS 0x03006010
#define WDT_RESTART 0x6
#define RAM_BASE 0x80000000

  .global _start
_start:
  li  x1, 0
  li  x2, 0
  li  x3, 0
  li  x4, 0
  li  x5, 0
  li  x6, 0
  li  x7, 0
  li  x8, 0
  li  x9, 0
  li  x10,0
  li  x11,0
  li  x12,0
  li  x13,0
  li  x14,0
  li  x15,0
  li  x16,0
  li  x17,0
  li  x18,0
  li  x19,0
  li  x20,0
  li  x21,0
  li  x22,0
  li  x23,0
  li  x24,0
  li  x25,0
  li  x26,0
  li  x27,0
  li  x28,0
  li  x29,0
  li  x30,0
  li  x31,0

  li t0, MSTATUS_FS | MSTATUS_XS | MSTATUS_VS
  csrs mstatus, t0

  li t0, WDT_STATUS
  lw t0, 0(t0)
  andi t0, t0, WDT_RESTART
  bnez t0, start

  la t0, trap
  csrw mtvec, t0

  li s0, RAM_BASE
  li s1, 0
  li s2, 4
  li s3, CLIC_BASE
  li s4, UART0_BASE

  li t0, CLIC_BASE + CLIC_INT
  li t1, 0x100
  sw t1, 0(t0)

  li t0, 1
  sw t0, UART_CTRL(s4)

  li t0, MIP_MEIP
  csrs mie, t0
  csrsi mstatus, MSTATUS_MIE

loop:
  j loop

  .align 2
trap:
  lw a0, CLIC_CLAIM(s3)
  bltz a0, check
  lbu a1, UART_DATA(s4)
  beqz s2, payload
  srli s1, s1, 8
  slli a1, a1, 24
  or s1, s1, a1
  addi s2, s2, -1
  j complete
payload:
  sb a1, 0(s0)
  addi s0, s0, 1
  addi s1, s1, -1
complete:
  sw a0, CLIC_CLAIM(s3)
check:
  bnez s2, return
  beqz s1, finish
return:
  mret

finish:
  csrci mstatus, MSTATUS_MIE
  li t0, MIP_MEIP
  csrc mie, t0
  sw zero, UART_CTRL(s4)
  li t0, CLIC_BASE + CLIC_INT
  sw zero, 0(t0)
  csrw mtvec, zero
  li s0, 0
  li s1, 0
  li s2, 0
  li s3, 0
  li s4, 0
  li a0, 0
  li a1, 0
  fence.i
start:
  li t0, RAM_BASE
  jr t0
