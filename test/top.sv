`timescale 1ns/1ns
import fetch_pkg::*;

module top;

bit clk;
always #5 clk=~clk;

fetch_if intf(clk);
fetch    dut (intf.dut);
fetch_tb tb  (intf.tb,intf.mnt);

endmodule