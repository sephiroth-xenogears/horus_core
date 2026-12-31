@echo off
rem run_sys <name> : compile all parts + rtl\<name>.sv + tb\tb_<name>.sv, then simulate
rem   (run_sim compiles only one file; datapath and top need the parts too)
call C:\Xilinx\Vivado\2021.2\settings64.bat
cd /d C:\Work\horus_core
call xvlog -sv rtl\parts.sv rtl\alu.sv rtl\regfile.sv rtl\extend.sv rtl\mem.sv rtl\controller.sv rtl\%1.sv tb\tb_%1.sv || exit /b 1
call xelab -debug typical tb_%1 -s sim_%1 || exit /b 1
call xsim sim_%1 -R
