# Pinagem — DE10-Lite (10M50DAF484C7G)

Fonte única da pinagem do projeto, espelho do `quartus/Drive_Temperatura_FPGA.qsf`. Quem alterar um pino no Quartus deve atualizar esta tabela no mesmo commit.

Todos os pinos usam **3,3-V LVTTL**, exceto os KEY, que usam *3.3 V Schmitt Trigger*.

## Sinais do projeto

| Sinal no Verilog | Pino FPGA | Recurso da placa | Função |
|---|---|---|---|
| `MAX10_CLK1_50` | PIN_P11 | oscilador 50 MHz | clock |
| `KEY[0]` | PIN_B8 | botão KEY0 | reset (ativo em 0) |
| `SW[0]` | PIN_C10 | chave SW0 | Sel_Tempo (1 = 20 s, 0 = 10 s) |
| `SW[8]` | PIN_B14 | chave SW8 | sensor manual (modo teste) |
| `SW[9]` | PIN_F15 | chave SW9 | habilita modo teste |
| `GPIO_SENSOR` | PIN_V10 | JP1 pino 1 (GPIO[0]) | entrada do comparador LM358 |
| `GPIO_CONTROLE` | PIN_W10 | JP1 pino 2 (GPIO[1]) | saída para o drive da ventoinha (8 mA) |
| `HEX0[7:0]` | C14, E15, C15, C16, E16, D17, C17, D15 | display HEX0 | unidade |
| `HEX1[7:0]` | C18, D18, E18, B16, A17, A18, B17, A16 | display HEX1 | dezena |
| `LEDR[0]` | PIN_A8 | LEDR0 | controle |
| `LEDR[1]` | PIN_A9 | LEDR1 | sensor filtrado |
| `LEDR[2]` | PIN_A10 | LEDR2 | Sel_Tempo |
| `LEDR[3]` | PIN_B10 | LEDR3 | modo teste ativo |
| `LEDR[4]` | PIN_D13 | LEDR4 | pisca 1 Hz na contagem |
| `LEDR[9:8]` | PIN_B11, PIN_A11 | LEDR9..8 | estado da FSM |

Também estão atribuídos, sem uso: `KEY[1]`, `SW[7:1]`, `LEDR[7:5]`, `HEX2` a `HEX5` (apagados).

## Header JP1 — alimentação

| Pino JP1 | Sinal |
|---|---|
| 11 | 5 V |
| 12, 30 | GND |
| 29 | 3,3 V |

> **Nunca** aplique 5 V em `GPIO_SENSOR`. Confira no *DE10-Lite User Manual* antes de ligar fios.
