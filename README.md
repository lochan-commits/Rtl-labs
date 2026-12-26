# rtl-lab

Small RTL blocks in Verilog. Each block has a one-page spec, a self-checking
testbench and a Yosys synthesis result.
Personal study project, written from scratch

## Folders

| Folder | What is in it |
|---    |.            ---|
| rtl/  | synthesizable RTL; one module per file; file name = module name |
| tb/   | self-checking testbenches, tb_<module>.v; never synthesized |
| syn/  | Yosys scripts, <module>.ys |
| docs/ | one-page spec per block, <module>.md |

## Blocks

| Block | What it is | Testbench result |
|---|---|---|
| counter | W-bit up/down counter: async reset, load, enable, wrap flag | PASS: 211 checks, 0 errors |

## Synthesis results (Yosys `synth`, generic cells, no real area)

| Block | Flops predicted | Flops in stat | Latches | Logic cells | Note |
|---|---|---|---|---|---|
| counter (W = 4) | 4 | to fill | to fill | to fill | |

## How to run

Everything runs in a browser.

1. Simulate: open the block's EDA Playground link, choose Icarus Verilog, Run.
   The last line of the log must start with PASS.
   - counter: (paste your saved EDA Playground link here)
2. Synthesize: in EDA Playground choose Yosys with only the RTL file in the
   Design pane. Or, in Google Colab, install Yosys and run `yosys -s syn/counter.ys`
   from the repo root.
3. On a Linux machine with Icarus and Yosys, from the repo root:
   `iverilog -o sim rtl/counter.v tb/tb_counter.v && vvp sim`
   and `yosys -s syn/counter.ys`.

## What a testbench here must do

Each testbench has a reference model written in a different style from the RTL.
It compares every output on every cycle, counts errors and prints one PASS or
FAIL line. Each one is also shown to fail on a planted bug before it is trusted. 
