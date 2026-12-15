# Simulacao com Icarus Verilog (Linux / WSL / CI)
#   make        -> roda todos os testbenches; sai com erro se algum falhar
#   make wave   -> abre o GTKWave do testbench principal
#   make clean

RTL = ../rtl/sync_2ff.v ../rtl/debounce.v ../rtl/tick_gen.v \
      ../rtl/fsm_controle.v ../rtl/hex7seg.v ../rtl/drive_temperatura_top.v

TBS = tb_drive_temperatura tb_parametros

all: test

%.vvp: %.v $(RTL)
	iverilog -g2005 -Wall -Wno-timescale -o $@ $< $(RTL)

# Cada testbench imprime "RESULTADO: PASSOU"; qualquer outra coisa reprova.
test: $(addsuffix .vvp,$(TBS))
	@set -e; for tb in $(TBS); do \
	    echo "=== $$tb ==="; \
	    vvp -n $$tb.vvp | tee $$tb.log; \
	    grep -q "RESULTADO: PASSOU" $$tb.log || { echo "*** $$tb REPROVADO ***"; exit 1; }; \
	done; \
	echo "Todos os testbenches passaram."

wave: test
	gtkwave tb_drive_temperatura.vcd &

clean:
	rm -f *.vvp *.vcd *.log

.PHONY: all test wave clean
