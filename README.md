# Drive_Temperatura_FPGA

Projeto 01 do **Roteiro de Laboratório 02 – Modelagem de Sistemas Digitais com HDL e FPGA** (THR 2026/2, EST/UEA).

Sistema digital baseado em **máquina de estados finitos (FSM)**, escrito em Verilog, para a placa **Terasic DE10-Lite (Intel MAX 10)**. Um sensor de temperatura **LM35**, condicionado por um **LM358** em modo comparador, aciona uma **ventoinha** através de uma chave transistorizada. Quando a temperatura volta ao normal, a ventoinha continua ligada por **20 s ou 10 s**, com contagem regressiva nos displays.

## Funcionamento

| Entrada | Efeito |
|---|---|
| `SENSOR = 1` | `CONTROLE = 1` (ventoinha ligada) |
| `SENSOR` passa para 0 | `CONTROLE` continua em 1 por 20 s (`SW0 = 1`) ou 10 s (`SW0 = 0`), com contagem decrescente em `HEX1 HEX0` |
| Fim da contagem | a FSM verifica o sensor de novo e o ciclo se repete |
| `KEY0` pressionado | display `00`, `CONTROLE = 0` |

Detalhes da FSM em [`docs/fsm.md`](docs/fsm.md). Os níveis lógicos esperados nos pinos externos estão em [`docs/interface_hardware.md`](docs/interface_hardware.md).

## Mapeamento na DE10-Lite

| Recurso | Função |
|---|---|
| `MAX10_CLK1_50` | clock de 50 MHz (o roteiro cita 27 MHz da DE2-115; aqui a base de tempo é parametrizada) |
| `KEY0` | reset (ativo em 0) |
| `SW0` | Sel_Tempo (1 = 20 s, 0 = 10 s) |
| `SW9` / `SW8` | modo teste / sensor manual |
| `GPIO[0]` (JP1 pino 1) | entrada do sensor (saída do comparador, 3,3 V) |
| `GPIO[1]` (JP1 pino 2) | saída CONTROLE para o drive da ventoinha |
| `HEX1 HEX0` | contagem regressiva |
| `LEDR0` | CONTROLE |
| `LEDR1` | sensor (após sincronização e filtro) |
| `LEDR2` | Sel_Tempo |
| `LEDR3` | modo teste ativo |
| `LEDR4` | pisca a cada segundo durante a contagem |
| `LEDR9..8` | estado da FSM |

## Estrutura

```
Drive_Temperatura_FPGA/
├── rtl/                         # Verilog sintetizável
│   ├── drive_temperatura_top.v  # top-level (pinos da DE10-Lite)
│   ├── fsm_controle.v           # máquina de estados
│   ├── tick_gen.v               # base de tempo de 1 s
│   ├── sync_2ff.v               # sincronizador de 2 flip-flops
│   ├── debounce.v               # filtro do sensor
│   └── hex7seg.v                # decodificador 7 segmentos (ativo em 0)
├── sim/
│   ├── tb_drive_temperatura.v   # testbench autoverificável
│   ├── run_modelsim.do          # script ModelSim/Questa
│   └── Makefile                 # Icarus Verilog (Linux/WSL)
├── quartus/
│   ├── Drive_Temperatura_FPGA.qpf
│   ├── Drive_Temperatura_FPGA.qsf   # dispositivo + pinos
│   └── drive_temperatura.sdc        # restrição de clock 50 MHz
└── docs/
    ├── fsm.md
    └── interface_hardware.md
```

## Como compilar e gravar

1. Abra `quartus/Drive_Temperatura_FPGA.qpf` no Quartus Prime Lite (versão 18.1 ou mais recente).
2. Rode **Processing → Start Compilation**.
3. Confira os pinos em **Assignments → Pin Planner**.
4. Grave `quartus/output_files/Drive_Temperatura_FPGA.sof` com o **Programmer** (USB-Blaster).

## Simulação

O testbench usa constantes reduzidas (`CLK_HZ = 1000`, ou seja, 1 s = 1000 ciclos) e verifica sozinho: reset, filtro de glitch, as contagens de 20 s e 10 s, o retorno ao estado ATIVO, o reset no meio da contagem e o modo teste.

**ModelSim / Questa:**
```tcl
cd sim
do run_modelsim.do
```

**Icarus Verilog (Linux/WSL):**
```bash
cd sim
make          # imprime "RESULTADO: PASSOU (22 verificacoes)"
make wave     # abre no GTKWave
```

## Parâmetros do top-level

| Parâmetro | Padrão | Descrição |
|---|---|---|
| `CLK_HZ` | 50 000 000 | frequência do clock da placa |
| `DEBOUNCE_MS` | 20 | filtro do sensor |
| `T_LONGO` / `T_CURTO` | 20 / 10 | tempos em segundos |
| `RETRIGGER` | 0 | 1 = sensor volta durante a contagem e reinicia |
| `SENSOR_ACTIVE_HIGH` | 1 | 0 se o comparador for invertido |
| `CONTROLE_ACTIVE_HIGH` | 1 | 0 se o drive da ventoinha for ativo em 0 |

## Itens da apresentação

- [ ] Simulação no ModelSim (`sim/run_modelsim.do`)
- [ ] Relatório de síntese: elementos lógicos e pinos (Compilation Report → Flow Summary)
- [ ] Demonstração na placa, primeiro em modo teste (SW9) e depois com o LM35
- [ ] Circuitos analógicos e dimensionamento (parte de hardware da equipe)

## Equipe

| Integrante | Responsabilidade |
|---|---|
| Diogo de Mello Silva | Verilog / firmware |
| _a preencher_ | |
