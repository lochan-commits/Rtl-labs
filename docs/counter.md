1. Purpose. A W-bit counter (default W = 4) that counts up or down, can be loaded, and flags the cycle before it wraps, so two counters can be chained.
2. Interface
Port	Dir	Width	Meaning
clk	in	1	clock, rising edge
rst_n	in	1	asynchronous reset, active low
load	in	1	load d at the next edge
en	in	1	count at the next edge
up	in	1	1 = count up, 0 = count down
d	in	W	value to load
q	out	W	count, from flops
wrap	out	1	combinational flag, see 4
3. Priority
Priority	Condition	q becomes
1	rst_n = 0	0 at once, no edge needed
2	load = 1	d, at the next rising edge
3	en = 1	q + 1 if up, else q - 1, modulo 2^W, at the next rising edge
4	otherwise	q (holds)
4. Wrap flag. wrap = 1 means: if the inputs stay as they are, the next rising edge wraps the counter. That is en = 1, load = 0, and q all ones while counting up, or q = 0 while counting down. It is high during the last count, before the wrap edge, so it can drive en of a second counter on the same clock.
5. Reset. rst_n clears q to 0 asynchronously. Release must be synchronised outside this block. During reset wrap is not defined for use.
6. Verification and synthesis. tb/tb_counter.v compares q and wrap with an integer reference model on every falling edge: 1 check in reset, 8 directed steps (load, both wraps, load beats enable, hold, async reset), 2 more in reset and 200 random steps. Result: PASS, 211 checks, 0 errors. It was shown to fail on a planted priority bug. Yosys synth: 4 flops, 0 latches, as predicted 
