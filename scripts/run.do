vlib work
vlog ../test/fetch_pkg.sv ../test/*.sv

vsim work.top

add wave /top/intf/*
run -all

#vsim -c -do ../scripts/run.do