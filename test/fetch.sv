import fetch_pkg::*;

module fetch (fetch_if.dut path);

    wire [15:0] m1,m2,m3;
    reg  [15:0] reg_pc;

assign m1=(path.tacken)?   path.target:path.npc;
assign m2=(path.state==up_pc)? m1:reg_pc;
assign m3=(path.rst)?16'h3000:m2;
assign path.npc=reg_pc+1;
assign path.pc=  (path.state !=read && path.state !=ind_read && path.state !=write)?reg_pc:16'hzzzz;
assign path.read=(path.state !=read && path.state !=ind_read && path.state !=write)?1:1'bz;
   
always @(posedge path.clk) begin
    reg_pc<=m3;
end

endmodule