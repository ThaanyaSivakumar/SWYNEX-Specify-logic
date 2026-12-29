# VLSI Design Internship, Task 01: Specify logic

A simulated digital controller (fictional practice case). The output is 1 only when
reset is off, enable is on and both inputs are 1:

    y = ~reset & enable & input_a & input_b

**Project files:** [open the project folder](SWYNEX-Specify-logic%20%283%29/SWYNEX-Specify-logic/)

## Objective
Write the truth table and clock/reset assumptions for the logic, and show evidence that it works.

## Signals
| Signal | Direction | Meaning |
|---|---|---|
| `clk` | input | clock (added by assumption, used for `q`) |
| `reset` | input | active high; forces `y` to 0 at once, clears `q` on the clock edge |
| `enable` | input | active high; allows the output to be 1 |
| `input_a`, `input_b` | input | data bits |
| `y` | output | combinational result |
| `q` | output | registered result |

## Truth table
| Case | reset | enable | input_a | input_b | output |
|:---:|:---:|:---:|:---:|:---:|:---:|
| T01 | 0 | 0 | 0 | 0 | 0 |
| T02 | 0 | 0 | 0 | 1 | 0 |
| T03 | 0 | 0 | 1 | 0 | 0 |
| T04 | 0 | 0 | 1 | 1 | 0 |
| T05 | 0 | 1 | 0 | 0 | 0 |
| T06 | 0 | 1 | 0 | 1 | 0 |
| T07 | 0 | 1 | 1 | 0 | 0 |
| **T08** | **0** | **1** | **1** | **1** | **1** |
| T09 | 1 | 0 | 0 | 0 | 0 |
| T10 | 1 | 0 | 0 | 1 | 0 |
| T11 | 1 | 0 | 1 | 0 | 0 |
| T12 | 1 | 0 | 1 | 1 | 0 |
| T13 | 1 | 1 | 0 | 0 | 0 |
| T14 | 1 | 1 | 0 | 1 | 0 |
| T15 | 1 | 1 | 1 | 0 | 0 |
| T16 | 1 | 1 | 1 | 1 | 0 |

## Clock and reset assumptions
The supplied data has no clock column and does not define timing. These are my design assumptions:

1. Single clock `clk`; `q` updates on the rising edge.
2. `reset` is active high, **synchronous** for `q`, and takes priority over all other inputs.
3. After a clock edge with reset on, `q = 0`. Before the first clock edge `q` is unknown.
4. `enable` is active high. When `enable = 0`, `q` is cleared to 0 at the next edge.
5. Inputs are synchronous to `clk` and stable around the rising edge.
6. `y` is the truth-table value; `q` takes that value at the next rising edge.

## Design decisions
- **Synchronous reset:** sampled only on the clock edge, so it is simple to simulate and time.
- **Both `y` and `q`:** `y` shows the truth table; `q` shows the clock and reset behaviour.
- **Reject bad input:** missing or non-binary values stop the check, so nothing is guessed.
- **Icarus Verilog:** free and runs from one script.

## Input constraints
- Columns: `case_id, reset, enable, input_a, input_b, expected_output`.
- `case_id` is unique text; all other fields are single bits (0 or 1).
- Blank values are rejected, never filled in.
- `expected_output` must agree with the equation above.

## Workflow (original to output)
1. `input/practice-data.csv`: original, unchanged.
2. `scripts/check_input.py`: validates it and writes `output/vectors.mem`.
3. `tb/tb_specify_logic.v`: drives `src/specify_logic.v` with those vectors.
4. Logs go to `evidence/`; the summary is in `output/validation-results.csv`.

## Reproduce
Needs Python 3 and Icarus Verilog (tested with Python 3.13.18, Icarus 12.0).
From the project folder:

    sudo apt-get install iverilog
    bash run.sh

Expected: `TOTAL FAILURES: 0`; the two invalid examples are rejected with exit code 1.

## Validation
| Test | Case | Expected | Observed | Result |
|:---:|---|---|---|:---:|
| T01 | Normal input | All 16 rows match | 16 of 16 match, 0 failures | PASS |
| T02 | Missing input | Rejected | `input_b: missing value` | PASS |
| T03 | Constraint violation | Rejected | expected 1, specification gives 0 | PASS |

Evidence: [logs](SWYNEX-Specify-logic%20%283%29/SWYNEX-Specify-logic/evidence/)

## Waveform
![Simulation waveform](waveform.png)

- 80-90 ns: row T08, so `y = 1`; `q` follows at the 85 ns clock edge.
- 90-170 ns: reset rows, so the output stays 0.
- 170-186 ns: synchronous reset check. `y` drops when `reset` rises (180 ns);
  `q` clears at the next clock edge (185 ns).

## Limitations
- Simulation only: no synthesis, timing analysis or hardware test.
- No metastability handling or input synchronisers.
- Unknown (X/Z) hardware inputs are not tested.
- The testbench expects exactly 16 rows.
- The equation is derived from the practice table, not from a real controller requirement.
