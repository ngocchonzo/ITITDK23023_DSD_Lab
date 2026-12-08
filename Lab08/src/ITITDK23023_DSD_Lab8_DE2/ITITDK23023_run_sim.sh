#!/usr/bin/env bash
set -euo pipefail

project_dir=${1:-'/mnt/d/UNIVERSITY/DSD Lab/ITITDK22137_DSD_Lab8/ITITDK22137_DSD_Lab8_DE2/code'}
cd -- "$project_dir"

if [[ ! -f run_all.sh || ! -f tb/tb_top.v || ! -f tests/riscvtest.s ]]; then
    printf 'Lab 8 code directory expected: %s\n' "$project_dir" >&2
    exit 1
fi

for tool in iverilog vvp python3 riscv64-unknown-elf-as riscv64-unknown-elf-ld riscv64-unknown-elf-objcopy; do
    if ! command -v "$tool" >/dev/null; then
        printf 'Missing command: %s\n' "$tool" >&2
        exit 1
    fi
done

mkdir -p logs sim
stamp=$(date +%Y%m%d_%H%M%S)
regression_log="run_all_ITITDK22137_$stamp.log"

sh run_all.sh 2>&1 | tee "$regression_log"
if ! grep -Fxq '=== summary: 26 PASS, 0 FAIL ===' "$regression_log"; then
    printf 'Regression result needs review. See %s/%s\n' "$PWD" "$regression_log" >&2
    exit 1
fi

sh tools/asm.sh tests/riscvtest.s logs/ITITDK22137_riscvtest.hex
diff -i tests/riscvtest.txt logs/ITITDK22137_riscvtest.hex

trace() {
    local step=$1 program=$2
    local log_file="logs/ITITDK22137_${step}_${program}.log"
    vvp -n "sim/tb_$step" "+dir=sim/$program" +trace +vcd >"$log_file" 2>&1
    grep -m1 '^PASS ' "$log_file"
    test -s "sim/$program/wave.vcd"
}

trace step6 riscvtest_nops
trace step7 riscvtest_fwd
trace step8 t2_lwstall
test -s sim/riscvtest/wave.vcd

if [[ -f tb/de2_sources.f && -f tb/tb_top_de2.v ]]; then
    source_list=$(mktemp)
    trap 'rm -f -- "$source_list"' EXIT
    tr -d '\r' <tb/de2_sources.f >"$source_list"
    iverilog -g2005 -s tb_top_de2 -f "$source_list" -o sim/ITITDK22137_tb_top_de2 tb/tb_top_de2.v
    vvp -n sim/ITITDK22137_tb_top_de2 >logs/ITITDK22137_tb_top_de2.log 2>&1
    grep -m1 '^PASS tb_top_de2' logs/ITITDK22137_tb_top_de2.log
fi

printf '\nOutput directory: %s\n' "$PWD"
printf '%s\n' "$regression_log" 'logs/  (testbench logs, VCDs and assembler output)' 'sim/   (compiled testbenches, generated data and pipeline VCDs)'
