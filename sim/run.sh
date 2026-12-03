#!/bin/bash
#
# Simulates every program in build/riscv whose name starts with $PROGRAM.
#
#   sim/run.sh verilator|vsim|xsim
#
# Environment (exported by the Makefile): BASEDIR, PROGRAM, MAXTIME, DUMP,
# RISCV, PYTHON and the tool commands VERILATOR, VLIB, VLOG, VSIM, XVLOG,
# XELAB, XSIM.

set -e
set -o pipefail

TOOL=$1
case "$TOOL" in
  verilator|vsim|xsim) ;;
  *) echo "usage: $0 verilator|vsim|xsim" >&2; exit 2 ;;
esac

PROGRAM_DIR=$BASEDIR/build/riscv
WORK=$BASEDIR/build/sim/$TOOL/work
OUTPUT=$BASEDIR/build/sim/$TOOL/output

PROGRAMS=()
for FILE in "$PROGRAM_DIR"/*.riscv; do
  NAME=$(basename "$FILE" .riscv)
  if [[ "$NAME" == rom && "$PROGRAM" != rom* ]]; then
    continue
  fi
  if [[ -f "$FILE" && "$NAME" == "$PROGRAM"* ]]; then
    PROGRAMS+=("$NAME")
  fi
done

if [ ${#PROGRAMS[@]} -eq 0 ]; then
  echo "no program in $PROGRAM_DIR matches PROGRAM=$PROGRAM" >&2
  exit 1
fi

SOURCES=()
while read -r LINE; do
  LINE=${LINE%%#*}
  LINE=${LINE//[[:space:]]/}
  [ -n "$LINE" ] && SOURCES+=("$BASEDIR/$LINE")
done < "$BASEDIR/rtl/files.f"
SOURCES+=("$BASEDIR/tb/ram.sv" "$BASEDIR/tb/testbench.sv")

rm -rf "$WORK" "$OUTPUT"
mkdir -p "$WORK" "$OUTPUT"
cd "$WORK"

start=$(date +%s)

echo "building $TOOL model ..."
case "$TOOL" in
  verilator)
    TRACE=()
    if [ "$DUMP" = "1" ]; then
      TRACE=(--trace-fst --trace-structs)
    fi
    $VERILATOR --binary -j 0 --build-jobs 0 "${TRACE[@]}" --top-module testbench -Wno-UNOPTFLAT \
      "${SOURCES[@]}" > build.log 2>&1 || { cat build.log; exit 1; }
    ;;
  vsim)
    $VLIB . > build.log 2>&1
    $VLOG -quiet -sv -svinputport=relaxed +acc=npr "${SOURCES[@]}" >> build.log 2>&1 || { cat build.log; exit 1; }
    ;;
  xsim)
    $XVLOG -nolog --sv "${SOURCES[@]}" > build.log 2>&1 || { cat build.log; exit 1; }
    $XELAB -nolog -top testbench -snapshot testbench_snapshot >> build.log 2>&1 || { cat build.log; exit 1; }
    ;;
esac

simulate() {
  local OUT=$OUTPUT/$1
  case "$TOOL" in
    verilator)
      if [ "$DUMP" = "1" ]; then
        obj_dir/Vtestbench +MAXTIME=$MAXTIME +REGFILE=$OUT.reg +CSRFILE=$OUT.csr +MEMFILE=$OUT.mem +FILENAME=$OUT.fst
      else
        obj_dir/Vtestbench +MAXTIME=$MAXTIME
      fi
      ;;
    vsim)
      if [ "$DUMP" = "1" ]; then
        $VSIM -quiet -c testbench -do "add wave -recursive *; run -all" +MAXTIME=$MAXTIME \
          +REGFILE=$OUT.reg +CSRFILE=$OUT.csr +MEMFILE=$OUT.mem -wlf $OUT.wlf
      else
        $VSIM -quiet -c testbench -do "run -all" +MAXTIME=$MAXTIME
      fi
      ;;
    xsim)
      if [ "$DUMP" = "1" ]; then
        $XSIM testbench_snapshot -nolog -testplusarg "MAXTIME=$MAXTIME" -testplusarg "REGFILE=$OUT.reg" \
          -testplusarg "CSRFILE=$OUT.csr" -testplusarg "MEMFILE=$OUT.mem" \
          -tclbatch $BASEDIR/sim/xsim.tcl --wdb $OUT.wdb
      else
        $XSIM testbench_snapshot -nolog -R -testplusarg "MAXTIME=$MAXTIME"
      fi
      ;;
  esac
}

PASSED=()
FAILED=()

for NAME in "${PROGRAMS[@]}"; do
  OUT=$OUTPUT/$NAME
  echo "=== $NAME"

  cp "$PROGRAM_DIR/$NAME.riscv" "$OUT.riscv"
  ${RISCV}nm "$OUT.riscv" | awk '$3 == "tohost" { print $1 }' > "$OUT.host"
  ${RISCV}objcopy -O binary "$OUT.riscv" "$OUT.bin"
  $PYTHON "$BASEDIR/scripts/bin2dat.py" --input "$OUT.riscv" --address 0x0 --offset 0x100000 > /dev/null
  cp "$OUT.dat" ram.dat
  cp "$OUT.host" host.dat

  simulate "$NAME" 2>&1 | tee "$OUT.log"

  RESULT=$(grep -E '^[#[:space:]]*[0-9]+[[:space:]]*$' "$OUT.log" | tail -n 1 | tr -dc '0-9' || true)
  if [ "$RESULT" = "1" ]; then
    PASSED+=("$NAME")
  elif [ -z "$RESULT" ]; then
    FAILED+=("$NAME (no result before MAXTIME=$MAXTIME)")
  else
    FAILED+=("$NAME (tohost=$RESULT)")
  fi
done

end=$(date +%s)

echo
echo "=== summary: ${#PASSED[@]} passed, ${#FAILED[@]} failed, $((end - start)) seconds"
for ENTRY in "${FAILED[@]}"; do
  echo "FAIL $ENTRY"
done
echo "logs and traces: $OUTPUT"

[ ${#FAILED[@]} -eq 0 ]
