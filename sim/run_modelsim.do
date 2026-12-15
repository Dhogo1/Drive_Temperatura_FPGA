# -----------------------------------------------------------------------------
# run_modelsim.do  -  ModelSim / Questa Intel FPGA Starter Edition
# Uso: no console do ModelSim/Questa, entre na pasta sim/ e rode:
#        do run_modelsim.do                 (testbench principal, com ondas)
#        do run_modelsim.do tb_parametros   (variacoes de parametro)
# -----------------------------------------------------------------------------
if {[file exists work]} { vdel -lib work -all }
vlib work
vmap work work

vlog -work work ../rtl/sync_2ff.v
vlog -work work ../rtl/debounce.v
vlog -work work ../rtl/tick_gen.v
vlog -work work ../rtl/fsm_controle.v
vlog -work work ../rtl/hex7seg.v
vlog -work work ../rtl/drive_temperatura_top.v
vlog -work work tb_drive_temperatura.v
vlog -work work tb_parametros.v

if {$argc >= 1} { set TB $1 } else { set TB tb_drive_temperatura }

vsim -voptargs=+acc work.$TB

if {$TB ne "tb_drive_temperatura"} { run -all; return }

# Sinais principais para a apresentacao
add wave -divider "Entradas"
add wave -label KEY0       sim:/tb_drive_temperatura/KEY(0)
add wave -label Sel_Tempo  sim:/tb_drive_temperatura/SW(0)
add wave -label SENSOR     sim:/tb_drive_temperatura/sensor
add wave -divider "Internos"
add wave -label sensor_filtrado sim:/tb_drive_temperatura/dut/sensor_clean
add wave -label tick_1hz        sim:/tb_drive_temperatura/dut/tick_1hz
add wave -label estado -radix unsigned sim:/tb_drive_temperatura/dut/estado
add wave -label tempo  -radix unsigned sim:/tb_drive_temperatura/dut/tempo
add wave -divider "Saidas"
add wave -label CONTROLE   sim:/tb_drive_temperatura/controle
add wave -label HEX1 -radix binary sim:/tb_drive_temperatura/HEX1
add wave -label HEX0 -radix binary sim:/tb_drive_temperatura/HEX0

run -all
wave zoom full
