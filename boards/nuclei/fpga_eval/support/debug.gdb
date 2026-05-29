# GDB script for quick download and run on Nuclei FPGA Evaluation Board
# Usage: riscv64-zephyr-elf-gdb build/zephyr/zephyr.elf -x boards/nuclei/fpga_eval/support/debug.gdb
#
# Modify 'target remote' below to match your OpenOCD host:port

target remote localhost:3333
monitor reset halt
load
thread apply all set $pc=__nuclei_start
monitor resume
quit
