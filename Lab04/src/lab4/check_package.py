#!/usr/bin/env python3
"""Static consistency validation; NOT Quartus compilation or Verilog simulation."""
from pathlib import Path
import re, csv, sys
r=Path(__file__).resolve().parent
qsf=(r/'quartus'/'lab4.qsf').read_text()
assert 'FAMILY "Cyclone II"' in qsf and 'DEVICE EP2C35F672C6' in qsf
assert not re.search(r'^set_global_assignment -name DEVICE EP4CE115',qsf,re.M)
assert 'TOP_LEVEL_ENTITY lab4_e1_top' in qsf or re.search(r'TOP_LEVEL_ENTITY lab4_e(10|[1-9])_top',qsf)
files = re.findall(r'^set_global_assignment -name VERILOG_FILE (.+)$',qsf,re.M)
assert len(files) == 23, (len(files),files)
for p in files:
    assert (r/'quartus'/p).resolve().is_file(), p
with (r/'board'/'DE2_pin_reference.csv').open(encoding='utf-8',newline='') as f:
    rows=list(csv.DictReader(f))
assert len(rows) == 106
assert rows[0] == {'Port':'CLOCK_50','Pin':'PIN_N2'}
assert next(x['Pin'] for x in rows if x['Port']=='SW[10]') == 'PIN_N1'
assert next(x['Pin'] for x in rows if x['Port']=='KEY[0]') == 'PIN_G26'
assert next(x['Pin'] for x in rows if x['Port']=='HEX0[0]') == 'PIN_AF10'
assert len(set(x['Port'] for x in rows)) == 106
assert len(set(x['Pin'] for x in rows)) == 106
for row in rows:
    assert ('-to '+row['Port']) in qsf
    assert ('set_location_assignment '+row['Pin']+' -to '+row['Port']) in qsf
assert (r/'quartus'/'lab4.qpf').exists()
assert (r/'board'/'lab4.sdc').exists()
prog=(r/'prog'/'lab4_prog.dat').read_text().splitlines()
assert len(prog) == 64, len(prog)
assert all(re.fullmatch('[0-9a-fA-F]{8}',word) for word in prog)
assert prog[:8] == ['20080020','20090037','01098024','01098025','ac100004','ac080008','01098820','01099022']
assert prog[31].lower() == '0800001f'
assert prog[40] == '00000000'
assert (r/'quartus'/'lab4_prog.dat').read_bytes() == (r/'prog'/'lab4_prog.dat').read_bytes()
for n in range(1,11):
    source=(r/'board'/f'lab4_e{n}_top.v').read_text()
    assert re.search(r'\bmodule\s+lab4_e'+str(n)+r'_top\b',source)
    assert all(port in source for port in ('CLOCK_50','KEY','SW','LEDR','LEDG','HEX0','HEX7'))
    assert (r/'sim'/'modelsim'/f'E{n}.do').exists()
for f in (r/'rtl').glob('*.v'):
    text=f.read_text()
    assert len(re.findall(r'^\s*module\b',text,re.M)) == len(re.findall(r'^\s*endmodule\b',text,re.M)), f
print('STATIC CHECK: PASS')
print('10 board top levels, 23 Quartus HDL files, 106 unique assigned physical pins.')
print('64 ROM words and copied Quartus data file: consistent.')
print('NOT a substitute for Quartus hardware compilation or ModelSim/Icarus simulation.')
