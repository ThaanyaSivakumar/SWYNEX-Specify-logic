#!/usr/bin/env bash
# Reproduce everything: input CSV -> checked vectors -> simulation -> logs
set -u
cd "$(dirname "$0")"
mkdir -p output evidence
python3 scripts/check_input.py input/practice-data.csv output/vectors.mem | tee evidence/T01_input_check.log
[ "${PIPESTATUS[0]}" -eq 0 ] || exit 1
iverilog -Wall -o output/sim.out src/specify_logic.v tb/tb_specify_logic.v || exit 1
vvp output/sim.out | tee evidence/T01_simulation.log
grep -q "TOTAL FAILURES: 0" evidence/T01_simulation.log || exit 1
for t in "T02 missing_input" "T03 reset_violation"; do
  set -- $t
  python3 scripts/check_input.py "tests/synthetic_$2.csv" > "evidence/$1_$2.log"
  echo "exit code: $?" >> "evidence/$1_$2.log"
  cat "evidence/$1_$2.log"
done
