# Clock de 50 MHz da DE10-Lite
create_clock -name MAX10_CLK1_50 -period 20.000 [get_ports {MAX10_CLK1_50}]

derive_clock_uncertainty

# Entradas assincronas (chaves, botoes, sensor) passam por sincronizadores:
# nao ha requisito de timing de I/O para elas.
set_false_path -from [get_ports {KEY[*] SW[*] GPIO_SENSOR}]

# Saidas lentas (LEDs, displays, sinal da ventoinha)
set_false_path -to [get_ports {LEDR[*] HEX0[*] HEX1[*] HEX2[*] HEX3[*] HEX4[*] HEX5[*] GPIO_CONTROLE}]
