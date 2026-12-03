import fetch_pkg::*;

module fetch_tb (fetch_if.tb tb_if,fetch_if.mnt mnt_if);

initial forever @(mnt_if.cbm)
$display("@%0t ns: state = %0s ,pc=%0h, npc=%0h, r=%0b" , $realtime,
         mnt_if.cbm.state,mnt_if.cbm.pc,mnt_if.cbm.npc,mnt_if.cbm.read);

property p_npc_check;
  @(mnt_if.cbm)
  (!(mnt_if.cbm.state inside {read, ind_read, write}) && !$isunknown(mnt_if.cbm.pc)) |-> 
    (mnt_if.cbm.npc == (mnt_if.cbm.pc + 16'h0001));
endproperty
ast_npc: assert property (p_npc_check)
  else $error("@%0t ns: NPC mismatch! pc=%0h, npc=%0h", $realtime, mnt_if.cbm.pc, mnt_if.cbm.npc);

property p_read_check;
  @(mnt_if.cbm)
  if (mnt_if.cbm.state inside {read, ind_read, write})
    (mnt_if.cbm.read === 1'bz)
  else
    (mnt_if.cbm.read === 1'b1);
endproperty
ast_read: assert property (p_read_check)
  else $error("@%0t ns: READ signal error! state=%0s, r=%0b", $realtime, mnt_if.cbm.state.name(), mnt_if.cbm.read);

initial begin
 state_e temp;
$display("@%0t ns:initialization&&test_reset",$realtime);
tb_if.cbt.rst<=1;                       //from 6  ns out
tb_if.cbt.state<=up_pc;                 //from 6  ns out
tb_if.cbt.tacken<=0;                    //from 6  ns out
tb_if.cbt.target<=16'h3456;             //from 6  ns out
repeat(3) @(tb_if.cbt);                 /*at 5 at 15 at 25*/
rst: assert(tb_if.cbt.pc==16'h3000);    //from 24 ns in ?! needed input at 15 from dut read rst at 15 

@(tb_if.cbt);                           /*at 35*/
tb_if.cbt.rst<=0;                       //from 36 ns out
repeat(2) @(tb_if.cbt); //pc+2          /*at 45 at 55*/

$display("@%0t ns:test_tacken",$realtime);
tb_if.cbt.state<=up_pc;                 //from 56 ns 
tb_if.cbt.tacken<=1;                    //from 56 ns
tb_if.cbt.target<=16'h3456;             //from 56 ns
repeat(2) @(tb_if.cbt);                 /*at 65 at 75*/
tacken: assert(tb_if.cbt.pc==16'h3456);//from 74 ns in ?! needed input at 65 from dut read rst at 65 

$display("@%0t ns:test_inc_pc",$realtime);
tb_if.cbt.state<=up_pc;                 //from 76 ns
tb_if.cbt.tacken<=0;                    //from 76 ns
tb_if.cbt.target<=16'h3456;             //from 76 ns
repeat(3) @(tb_if.cbt);                 /*at 85 at 95 at 105*/
inc_pc: assert(tb_if.cbt.pc== 16'h3456 + 16'h0002);//from 94 ns +1 then 104 ns +1?! needed input at 85 from dut read signals at 85 

$display("@%0t ns:test1_noneffictive_states",$realtime);
for (int i = f;i <= calc_mem;i++) begin
$cast(temp,i);
tb_if.cbt.state<=temp;                 //from 106 ns
tb_if.cbt.tacken<=0;                   //from 106 ns
tb_if.cbt.target<=16'habcd;            //from 106 ns
repeat(2) @(tb_if.cbt);                /*at 115 at 125 +2*10*num.of.etrations (last one at 225 ns)*/
fixed_pc1: assert(tb_if.cbt.pc== 16'h3456 + 16'h0002 + 16'h0001);//from last test +1 at 114 ns?! needed input at 115 from dut read state at 115 
end

$display("@%0t ns:test2_noneffictive_states",$realtime);
for (int i = f;i <= calc_mem;i++) begin
$cast(temp,i);
tb_if.cbt.state<=temp;                 //from 226 ns
tb_if.cbt.tacken<=1;                   //from 226 ns
tb_if.cbt.target<=16'habcd;            //from 226 ns
repeat(2) @(tb_if.cbt);                /*at 235 at 245 +2*10*num.of.etrations (last one at 345 ns)*/
fixed_pc2: assert(tb_if.cbt.pc== 16'h3456 + 16'h0002 + 16'h0001);//from 244 ns in ?! needed input at 235 from dut read tacken at 235 
end

$display("@%0t ns:test_effictive_states",$realtime);

tb_if.cbt.state<=read;                 //from 346 ns
tb_if.cbt.tacken<=0;                   //from 346 ns
tb_if.cbt.target<=16'habcd;            //from 346 ns
repeat(2) @(tb_if.cbt);                /*at 255 at 265*/
imp_state1: assert(tb_if.cbt.pc=== 16'hzzzz && tb_if.cbt.read=== 1'bz);//from 264 ns in ?! needed input at 255 from dut read state at 255 

tb_if.cbt.state<=ind_read;             //from 266 ns
tb_if.cbt.tacken<=0;                   //from 266 ns
tb_if.cbt.target<=16'habcd;            //from 266 ns
repeat(2) @(tb_if.cbt);                /*at 275 at 285*/
imp_state2: assert(tb_if.cbt.pc=== 16'hzzzz && tb_if.cbt.read=== 1'bz);//from 284 ns in ?! needed input at 275 from dut read state at 275 


tb_if.cbt.state<=write;                //from 286 ns
tb_if.cbt.tacken<=0;                   //from 286 ns
tb_if.cbt.target<=16'habcd;            //from 286 ns
repeat(2) @(tb_if.cbt);                /*at 295 at 305*/
imp_state3: assert(tb_if.cbt.pc=== 16'hzzzz && tb_if.cbt.read=== 1'bz);//from 304 ns in ?! needed input at 295 from dut read state at 295 

$display("@%0t ns:test_mid_reset & 1st periority", $realtime);
  tb_if.cbt.state<=up_pc;              //from 306 ns
  tb_if.cbt.rst    <= 1;               //from 306 ns
  tb_if.cbt.tacken <= 1;               //from 306 ns
  tb_if.cbt.target <= 16'h5555;        //from 306 ns 
  repeat(2) @(tb_if.cbt);              /*at 315 at 325*/
  mid_rst: assert(tb_if.cbt.pc == 16'h3000);//from 324 ns in ?! needed input at 315 from dut read state at 315 


repeat(30) @(tb_if.cbt);
$stop;

end

endmodule