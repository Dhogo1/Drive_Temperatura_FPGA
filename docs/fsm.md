# Máquina de estados — Projeto 01

## Diagrama

```mermaid
stateDiagram-v2
    [*] --> IDLE : KEY0 = 0 (reset)
    IDLE --> ATIVO : sensor = 1
    ATIVO --> CONTAGEM : sensor = 0 / carrega 20 ou 10
    CONTAGEM --> CONTAGEM : tick 1 s / tempo - 1
    CONTAGEM --> VERIFICA : tempo chega a 0
    VERIFICA --> ATIVO : sensor = 1
    VERIFICA --> IDLE : sensor = 0
```

## Tabela de estados

| Código (LEDR9..8) | Estado | CONTROLE | Display | Transição |
|---|---|---|---|---|
| `00` | IDLE | 0 | `00` | sensor = 1 → ATIVO |
| `01` | ATIVO | 1 | tempo selecionado (`20` ou `10`) | sensor = 0 → CONTAGEM |
| `10` | CONTAGEM | 1 | decrescente, 1 por segundo | tempo = 0 → VERIFICA |
| `11` | VERIFICA | 1 → 0 ou 1 | `00` | sensor = 1 → ATIVO; sensor = 0 → IDLE |

`KEY0` (ativo em 0) leva a FSM para IDLE a qualquer momento: display `00` e `CONTROLE = 0`.

## Decisões de projeto

- **Sel_Tempo é lido na saída de ATIVO.** Mudar `SW0` durante a contagem não altera a contagem em andamento; vale para o próximo ciclo.
- **Sensor ignorado durante a contagem** (`RETRIGGER = 0`), conforme o roteiro: "ao término do tempo, a FSM verifica novamente o sensor". Com `RETRIGGER = 1` no top, o sensor voltando a 1 interrompe a contagem e volta para ATIVO.
- **Base de tempo realinhada** (`tick_restart`) no instante em que o sensor desliga, para que o primeiro segundo tenha duração completa.
- **Saídas registradas** (Moore): `CONTROLE` não tem glitches combinacionais.

## Cadeia de entrada do sensor

```
GPIO_SENSOR ──► polaridade ──► mux modo teste (SW9/SW8) ──► 2 FFs ──► debounce 20 ms ──► FSM
```

Latência total ≈ 2 ciclos + 20 ms (desprezível frente à constante térmica do LM35).
