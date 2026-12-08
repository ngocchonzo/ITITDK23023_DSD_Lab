# Lab08: Pipelined RISC-V processor on DE2

**Student:** Lê Đoàn Minh Ngọc (ITITDK23023)  
**Board:** Altera DE2, Cyclone II EP2C35F672C6

## Contents

- `src/ITITDK23023_DSD_Lab8_DE2/code/src/`: processor RTL.
- `src/ITITDK23023_DSD_Lab8_DE2/code/tb/`: Verilog testbenches. Testbench files stay beside `run_all.sh` because its relative paths depend on this layout.
- `src/ITITDK23023_DSD_Lab8_DE2/code/fpga/de2/`: Quartus DE2 projects, pin assignments, and timing settings.
- `src/ITITDK23023_DSD_Lab8_DE2/code/tests/`: assembly programs and test inputs.
- `simulation/code/logs/` and `simulation/code/sim/`: selected run logs, test data and waveforms.
- `evidence/code/fpga/de2/validation/SUMMARY.txt`: local validation summary.
- `report/`: report divided into parts to stay below GitHub's 100 MB file limit. Read in numeric order.

## Run

From `src/ITITDK23023_DSD_Lab8_DE2/code/`, run `bash run_all.sh` with Icarus Verilog installed. Quartus project files are in `fpga/de2/`; open the relevant `.qpf` to compile for DE2.

Generated Quartus databases, output files, executables, random test runs, and duplicate archives are omitted. The original complete PDF and editable DOCX remain in the local Lab8 folder.
