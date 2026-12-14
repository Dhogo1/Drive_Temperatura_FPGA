# Simulacao com Icarus Verilog (Linux / WSL)
#   make        -> compila e roda o testbench
#   make wave   -> abre o GTKWave
#   make clean

RTL = ../rtl/sync_2ff.v ../rtl/debounce.v ../rtl/tick_gen.v \
      ../rtl/fsm_controle.v ../rtl/hex7seg.v ../rtl/drive_temperatura_top.v
TB  = tb_drive_temperatura.v

all: sim

tb.vvp: $(RTL) $(TB)
	iverilog -g2005 -Wall -o $@ $(TB) $(RTL)

sim: tb.vvp
	vvp -n tb.vvp

wave: sim
	gtkwave tb_drive_temperatura.vcd &

clean:
	rm -f tb.vvp *.vcd

.PHONY: all sim wave clean
