# VLSI Design Internship - Task 3: Simulate Testbench

## Aim
Simulate testbench cases for the digital controller and compare expected and observed outputs.

## Design under test
The combinational controller uses:
`output_y = (~reset) & enable & input_a & input_b`

Reset is active-high. When `reset=1`, output_y must be 0 regardless of the other inputs.

## Files
- `rtl/digital_controller.v` - synthesizable controller RTL.
- `tb/tb_digital_controller.v` - self-checking Verilog testbench.
- `input/practice-data.csv` - 16-row synthetic baseline covering all binary input combinations.
- `input/data-dictionary.csv` - field meanings and constraints.
- `validation/validation-template.csv` - expected/observed validation records.
- `evidence/reference_validation.log` - reference-model checks; this is not a simulator transcript.
- `workflow/original-to-output.md` - input-to-output workflow.

## Inputs and assumptions
The original supplied `practice-data.csv` was not attached with this task message. Therefore, the included 16 records are a clearly labelled reconstructed synthetic baseline, not a copy of the original source. All signal values in the baseline are binary 0 or 1. The testbench also injects `x` and `z` values as synthetic robustness tests. The expected Boolean output is 1 only when reset=0 and enable=input_a=input_b=1.

## Run with Icarus Verilog
From the project root:
```bash
iverilog -g2012 -o sim.out rtl/digital_controller.v tb/tb_digital_controller.v
vvp sim.out
```
A successful run should finish with `RESULT: ALL TESTS PASSED`.

## Validation
See `validation/validation-template.csv`. The testbench checks normal operation, reset priority, disabled enable, unknown input, and high-impedance input. Expected and observed values are compared using case equality (`===`) so X/Z states are handled explicitly.

## Limitations
- The supplied original CSV was unavailable in this chat; the included CSV is reconstructed synthetic data.
- The testbench is self-checking but does not parse CSV files automatically; the CSV cases are documented separately and the Verilog testbench contains equivalent representative vectors.
- `x` and `z` are simulation-only four-state values and are not physical logic voltage levels.
- No FPGA/ASIC hardware measurement is included.
