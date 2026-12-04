`timescale 1ns/1ns
import fetch_pkg::*;

interface fetch_if(input bit clk);
    
logic rst,tacken,read;
logic [15:0] target,pc,npc;
state_e state;


        clocking cbt @(posedge clk);
        default input #1ns output #1ns;   
        input read,pc,npc;
        output rst,tacken,target,state;
        endclocking
        
        clocking cbm @(posedge clk);
        default input #1ns output #1ns; 
        input rst,tacken,target;
        endclocking


modport dut(input clk,rst,tacken,state,target, output read,pc,npc);
modport tb (clocking cbt);
modport mnt(clocking cbm,input clk,read,pc,npc,state);

endinterface //fetch_if