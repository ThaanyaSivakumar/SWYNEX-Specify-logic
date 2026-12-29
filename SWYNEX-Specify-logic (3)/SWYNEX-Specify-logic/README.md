# VLSI Design Internship, Task 01: Specify logic

A simulated digital controller (fictional practice case). The output is 1 only when
reset is off, enable is on and both inputs are 1:

    y = ~reset & enable & input_a & input_b

**Deliverable:** [truth table](output/truth-table.md)

## Clock and reset assumptions
The supplied data has no clock column and does not define timing. These are my design assumptions:

1. Single clock `clk`; the registered output `q` updates on the rising edge.
2. `reset` is active high and **synchronous**. It takes priority over all other inputs.
3. After reset, `q = 0`. Before the first clock edge `q` is unknown.
4. `enable` is active high. When `enable = 0`, `q` is cleared to 0 at the next edge (it does not hold).
5. Inputs are synchronous to `clk` and stable around the rising edge.
6. `y` is the combinational truth-table value; `q` is `y` one clock edge later.

## Design decisions
- **Synchronous reset:** reset is sampled only on the clock edge, so it is simple to simulate and time.
- **Both `y` and `q`:** `y` shows the truth table directly; `q` demonstrates the clock and reset behaviour.
- **Reject bad input:** missing or non-binary values stop the check, so no value is silently guessed.
- **Icarus Verilog:** free and runs from one script.

## Input constraints
- Columns: `case_id, reset, enable, input_a, input_b, expected_output`.
- `case_id` is unique text; all other fields are single bits (0 or 1), no units.
- Blank values are rejected, never filled in.
- `expected_output` must agree with the equation above.

## Workflow (original to output)
1. `input/practice-data.csv`: original, unchanged.
2. `scripts/check_input.py`: validates it and writes `output/vectors.mem`.
3. `tb/tb_specify_logic.v`: drives `src/specify_logic.v` with those vectors.
4. Logs go to `evidence/`; the summary is in `output/validation-results.csv`.

What changed from the original: `case_id` is dropped and the five bit fields are joined per row
in `vectors.mem`. No values are altered.

## Reproduce
Needs Python 3 and Icarus Verilog (tested with Python 3.13.18, Icarus 12.0).

    sudo apt-get install iverilog
    bash run.sh

Expected: `TOTAL FAILURES: 0`; the two invalid examples are rejected with exit code 1.
The run also writes `evidence/waveform.vcd`, viewable in GTKWave.

## Validation
| Test | Case | Result |
|---|---|---|
| T01 | Normal input (all 16 rows + synchronous reset) | PASS |
| T02 | Missing input (synthetic) | PASS (rejected) |
| T03 | Reset-priority violation (synthetic) | PASS (rejected) |

## Limitations
- Simulation only: no synthesis, timing analysis or hardware test.
- No metastability handling or input synchronisers.
- Unknown (X/Z) hardware inputs are not tested.
- The testbench expects exactly 16 rows.
- The equation is derived from the practice table, not from a real controller requirement.
