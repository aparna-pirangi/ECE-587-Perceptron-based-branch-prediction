#!/usr/bin/env bash
set -u
cd -- "$(dirname -- "$0")" || exit 1
ROOT=$PWD
SIM="$ROOT/ss3/sim-outorder"
[[ -x "$SIM" && -f Run.pl && -f bench.db ]] || { echo 'Place scripts in simulator/ and compile first.' >&2; exit 1; }
FASTFWD=1000000
MAXINST=1000000
BENCHMARKS=(gcc li perl go ijpeg)
fail=0
run() {
  local bench=$1 pred=$2 tag=$3; shift 3
  local name="${bench}_${pred}_${tag}" log="$OUT/${bench}_${pred}_${tag}.out"
  if [[ -e "$log" || -e "$OUT/$name" ]]; then echo "Existing run: $name (use a new output directory)"; fail=1; return; fi
  echo "Running $name"
  if ./Run.pl -db ./bench.db -dir "$OUT/$name" -benchmark "$bench" -sim "$SIM" -args "-fastfwd $FASTFWD -max:inst $MAXINST -bpred $pred $*" > "$log" 2>&1 &&
     awk -v n="$MAXINST" '$1=="sim_num_insn" {i=$2} $1=="sim_IPC" {p=$2} $1=="conditional_count" {c=$2} $1=="conditional_misses" {m=$2; seen=1} END {exit !(i>=n && i<=n+3 && p>0 && c>0 && seen && m>=0 && m<=c)}' "$log" &&
     ! grep -Eiq 'fatal:|panic:|segmentation fault' "$log"; then
    echo "PASS $name"
  else echo "FAIL $name: inspect $log" >&2; fail=1; fi
}
MODE=${1:-}
case "$MODE" in storage4|history|budgets) ;; *) echo 'Usage: bash run_experiment.sh {storage4|history|budgets} [output-directory]'; exit 2;; esac
OUT=${2:-results/exp_$MODE}; mkdir -p "$OUT" || exit 1
for b in "${BENCHMARKS[@]}"; do
 case "$MODE" in
 storage4)
  run "$b" bimod 4k -bpred:bimod 16384
  run "$b" 2lev 4k -bpred:2lev 1 8192 13 0
  run "$b" comb 4k -bpred:bimod 8192 -bpred:2lev 1 4096 12 0 -bpred:comb 2048
  run "$b" gshare 4k -research:kb 4 -research:gh 8
  run "$b" bimode 4k -research:kb 4 -research:gh 11
  run "$b" perceptron 4k -research:kb 4 -research:h 28
  run "$b" hybrid 4k -research:kb 4 -research:h 28 -research:gh 8 -research:chooser 8192
  ;;
 history)
  for h in 12 22 28 36 48 62; do
   run "$b" perceptron "4k_h$h" -research:kb 4 -research:h "$h"
   run "$b" hybrid "4k_h$h" -research:kb 4 -research:h "$h" -research:gh 8 -research:chooser 8192
  done ;;
 budgets)
  for k in 4 8 16 32; do
   run "$b" gshare "${k}k" -research:kb "$k" -research:gh 8
   run "$b" bimode "${k}k" -research:kb "$k" -research:gh 11
   run "$b" perceptron "${k}k" -research:kb "$k" -research:h 28
   run "$b" hybrid "${k}k" -research:kb "$k" -research:h 28 -research:gh 8 -research:chooser 8192
  done ;;
 esac
done
exit "$fail"
