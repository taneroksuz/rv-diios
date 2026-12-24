#!/bin/bash
#
# Sends a program to the boot loader of the programmed FPGA board over the
# boot UART (UART0) and, with --console, prints what the board writes to its
# console UART (UART1). Runs from any directory and needs neither the RISC-V
# toolchain nor Python: the segments of the ELF file inside the RAM are
# converted to the same flat binary as "objcopy -O binary".
#
#   fpga/upload.sh [--program coremark] [--serial /dev/ttyUSB0]
#                  [--console /dev/ttyUSB1] [--sram-size 0x80000] [--timeout 120]
#
# --program is the name of build/riscv/<name>.riscv, compiled beforehand with
# "make programs". Segments in the first --sram-size bytes (hexadecimal) of
# the RAM at 0x80000000 are sent, preceded by their length as a 32-bit
# little-endian number. The console is printed until it has been silent for
# --timeout seconds.

set -e
set -o pipefail

usage() {
  echo "usage: $0 [--program NAME] [--serial PORT] [--console PORT] [--sram-size BYTES] [--timeout SECONDS]" >&2
  exit 2
}

PROGRAM=coremark
SERIAL=/dev/ttyUSB0
CONSOLE=
SRAM_SIZE=0x80000
TIMEOUT=120

while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || usage
  case "$1" in
    --program) PROGRAM=$2 ;;
    --serial) SERIAL=$2 ;;
    --console) CONSOLE=$2 ;;
    --sram-size) SRAM_SIZE=$2 ;;
    --timeout) TIMEOUT=$2 ;;
    *) usage ;;
  esac
  shift 2
done

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ELF=$ROOT/build/riscv/$PROGRAM.riscv
BIN=$ROOT/build/upload/$PROGRAM.bin

if [ ! -f "$ELF" ]; then
  echo "$ELF does not exist, compile the programs first with 'make programs'" >&2
  exit 1
fi
for PORT in "$SERIAL" $CONSOLE; do
  if [ ! -c "$PORT" ]; then
    echo "$PORT is not a serial port, available: $(ls /dev/ttyUSB* /dev/ttyACM* 2> /dev/null | tr '\n' ' ')" >&2
    exit 1
  fi
done

RAM_BASE=$((0x80000000))
SIZE=$((16#${SRAM_SIZE#0[xX]}))

read_uint() {
  od -An -t "u$2" -j "$1" -N "$2" "$ELF" | tr -d ' '
}

elf_to_binary() {
  if [ "$(od -An -c -N 4 "$ELF" | tr -d ' ')" != '177ELF' ]; then
    echo "$ELF is not an ELF file" >&2
    exit 1
  fi
  if [ "$(read_uint 4 1)" != 1 ] || [ "$(read_uint 5 1)" != 1 ]; then
    echo "$ELF is not a 32-bit little-endian ELF file" >&2
    exit 1
  fi
  local phoff phentsize phnum header i
  local offsets=() addresses=() sizes=()
  phoff=$(read_uint 28 4)
  phentsize=$(read_uint 42 2)
  phnum=$(read_uint 44 2)
  for ((i = 0; i < phnum; i++)); do
    header=$((phoff + i * phentsize))
    local address
    address=$(read_uint $((header + 12)) 4)
    if [ "$(read_uint "$header" 4)" = 1 ] && [ "$(read_uint $((header + 16)) 4)" -gt 0 ] &&
      ((address >= RAM_BASE && address < RAM_BASE + SIZE)); then
      offsets+=("$(read_uint $((header + 4)) 4)")
      addresses+=("$address")
      sizes+=("$(read_uint $((header + 16)) 4)")
    fi
  done
  if [ ${#offsets[@]} -eq 0 ]; then
    echo "$ELF has no loadable segment in the RAM" >&2
    exit 1
  fi
  local low=${addresses[0]} high=0
  for i in "${!offsets[@]}"; do
    if ((addresses[i] < low)); then low=${addresses[i]}; fi
    if ((addresses[i] + sizes[i] > high)); then high=$((addresses[i] + sizes[i])); fi
  done
  mkdir -p "$(dirname "$BIN")"
  rm -f "$BIN"
  truncate -s $((high - low)) "$BIN"
  for i in "${!offsets[@]}"; do
    dd if="$ELF" of="$BIN" bs=64K iflag=skip_bytes,count_bytes oflag=seek_bytes conv=notrunc status=none \
      skip="${offsets[i]}" seek=$((addresses[i] - low)) count="${sizes[i]}"
  done
}

now_us() {
  echo $((${EPOCHREALTIME/./}))
}

progress() {
  local done=$1 total=$2 start=$3 width=40
  local permille filled elapsed rate eta bar rest
  if ((total > 0)); then permille=$((done * 1000 / total)); else permille=1000; fi
  filled=$((width * permille / 1000))
  elapsed=$(($(now_us) - start))
  if ((elapsed > 0)); then rate=$((done * 1000000 / elapsed)); else rate=0; fi
  if ((rate > 0)); then eta=$(((total - done + rate / 2) / rate)); else eta=0; fi
  printf -v bar '%*s' "$filled" ''
  bar=${bar// /=}
  printf -v rest '%*s' $((width - filled)) ''
  bar+=${rest// /-}
  printf '\r[%s] %6s%% %d/%d B %7d B/s ETA %3ds' \
    "$bar" "$((permille / 10)).$((permille % 10))" "$done" "$total" "$rate" "$eta"
}

elf_to_binary

LENGTH=$(stat -c %s "$BIN")
if ((SIZE > LENGTH)); then SIZE=$LENGTH; fi

for PORT in "$SERIAL" $CONSOLE; do
  stty -F "$PORT" 115200 cs8 -cstopb -parenb clocal -crtscts -ixon -ixoff raw -echo min 0 time 10
done
exec 3<> "$SERIAL"
if [ -n "$CONSOLE" ]; then
  exec 5< "$CONSOLE"
  dd bs=4096 count=1 status=none <&5 > /dev/null || true
fi
exec 4>&1

printf "$(printf '\\x%02x\\x%02x\\x%02x\\x%02x' $((SIZE & 255)) $((SIZE >> 8 & 255)) $((SIZE >> 16 & 255)) $((SIZE >> 24 & 255)))" >&3

CHUNK=256
START=$(now_us)
SENT=0
progress $SENT $SIZE $START
while ((SENT < SIZE)); do
  COUNT=$((SIZE - SENT < CHUNK ? SIZE - SENT : CHUNK))
  dd if="$BIN" bs=$CHUNK iflag=skip_bytes,count_bytes skip=$SENT count=$COUNT status=none >&3
  SENT=$((SENT + COUNT))
  progress $SENT $SIZE $START
done
echo

if [ -n "$CONSOLE" ]; then
  IDLE=0
  while ((IDLE < TIMEOUT)); do
    if (($(dd bs=4096 count=1 status=none <&5 | tee /dev/fd/4 | wc -c) > 0)); then
      IDLE=0
    else
      IDLE=$((IDLE + 1))
    fi
  done
  exec 5<&-
fi

exec 3>&- 4>&-
