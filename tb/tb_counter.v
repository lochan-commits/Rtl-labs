module tb_counter;
  parameter  W   = 4;
  localparam MAX = (1 << W) - 1;
  reg clk, rst_n, load, en, up, exp_wrap;
  reg  [W-1:0] d;
  wire [W-1:0] q;
  wire wrap;
  integer m, checks, errors, i;          // m is the reference model
  counter #(.W(W)) dut (.clk(clk), .rst_n(rst_n), .load(load), .en(en),
                        .up(up), .d(d), .q(q), .wrap(wrap));
  always #5 clk = ~clk;                  // rising at 5, 15, 25 ...

  always @(posedge clk or negedge rst_n) // reference model
    if (!rst_n)     m <= 0;
    else if (load)  m <= d;
    else if (en) begin
      if (up) m <= (m == MAX) ? 0   : m + 1;
      else    m <= (m == 0)   ? MAX : m - 1;
    end
  task check; begin                      // compare, never change inputs
    checks = checks + 1;
    if (q !== m[W-1:0]) begin
      errors = errors + 1;
      if (errors < 9) $display("ERROR t=%0d: q=%0d, model=%0d", $time, q, m);
    end
    exp_wrap = en && !load && (up ? (m == MAX) : (m == 0));
    if (rst_n && (wrap !== exp_wrap)) begin
      errors = errors + 1;
      if (errors < 9) $display("ERROR t=%0d: wrap=%b, expect %b, q=%0d", $time, wrap, exp_wrap, q);
    end
  end endtask
  task step(input l, input e, input u, input [W-1:0] v); begin
    load = l; en = e; up = u; d = v;     // we are just after a falling edge
    @(negedge clk) check;                // one rising edge later: compare
  end endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_counter);
    checks = 0; errors = 0;
    clk = 0; rst_n = 0; load = 0; en = 0; up = 1; d = 0;
    @(negedge clk) check;                // t=10: in reset
    rst_n = 1;
    step(1,0,1,MAX-1);                   // t=20: load 14
    step(0,1,1,0); step(0,1,1,0);        // t=30, 40: 15, then wrap up to 0
    step(1,1,0,1);                       // t=50: load beats en: 1
    step(0,1,0,0); step(0,1,0,0);        // t=60, 70: 0, then wrap down to 15
    step(0,0,1,0);                       // t=80: hold 15, wrap stays 0
    step(1,1,1,MAX);                     // t=90: load 15, wrap stays 0
    #2 rst_n = 0; #1 check;              // t=93: reset with no clock edge
    @(negedge clk) check;                // t=100: reset beats load
    rst_n = 1;
    for (i = 0; i < 200; i = i + 1)      // random: load 1 in 8, en 3 in 4
      step(($random % 8) == 0, ($random % 4) != 0, $random, $random);
    if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
    else             $display("FAIL: %0d errors in %0d checks", errors, checks);
    $finish;
  end
endmodule
