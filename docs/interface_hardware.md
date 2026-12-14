# Interface com o hardware externo

Este documento descreve **o que o Verilog espera** nos dois pinos externos. O dimensionamento do circuito analógico (LM35 + LM358 e chave transistorizada da ventoinha) fica na documentação da parte de hardware da equipe.

## Pinagem usada (header JP1 da DE10-Lite)

| Sinal | GPIO | Pino FPGA | Pino JP1 | Direção |
|---|---|---|---|---|
| `GPIO_SENSOR` | GPIO[0] | PIN_V10 | 1 | entrada |
| `GPIO_CONTROLE` | GPIO[1] | PIN_W10 | 2 | saída |
| GND | — | — | 12 ou 30 | — |
| 3,3 V | — | — | 29 | — |
| 5 V | — | — | 11 | — |

> Confira a pinagem no *DE10-Lite User Manual* (seção do header 2x20) antes de ligar qualquer fio.

## Entrada `GPIO_SENSOR`

- Nível lógico **3,3 V LVTTL**. **Não aplicar 5 V** (observação do roteiro).
- Lógica padrão: **1 = temperatura acima do limiar** (ventoinha deve ligar). Se o comparador for montado invertido, troque o parâmetro `SENSOR_ACTIVE_HIGH` para `0` em `drive_temperatura_top.v`. Não é preciso mexer no hardware.
- Pontos de atenção para quem monta o comparador:
  - Com o LM358 alimentado em 5 V, a saída em nível alto fica perto de 3,5 V, acima do limite do GPIO. Use um divisor resistivo na saída, ou um transistor em coletor aberto com pull-up para 3,3 V. No caso do coletor aberto, a lógica fica invertida: use `SENSOR_ACTIVE_HIGH = 0` e, se quiser, ative o pull-up interno no `.qsf`.
  - Uma pequena histerese (realimentação positiva) evita oscilação perto do limiar. O Verilog ainda filtra pulsos menores que 20 ms (`DEBOUNCE_MS`).

## Saída `GPIO_CONTROLE`

- **3,3 V quando ligado**, 0 V quando desligado (`CONTROLE_ACTIVE_HIGH = 1`).
- Corrente de saída configurada para 8 mA no `.qsf`. O pino **não** alimenta a ventoinha: ele só comanda a base/gate da chave transistorizada.
- O terra da FPGA precisa ser **comum** ao do circuito da ventoinha.
- Se o drive escolhido for ativo em 0 (ex.: PNP), troque `CONTROLE_ACTIVE_HIGH` para `0`.

## Teste sem o circuito analógico

Com **SW9 = 1**, o pino do sensor é ignorado e **SW8** faz o papel do sensor. Assim dá para demonstrar a FSM só com a placa, e o `LEDR0` mostra o estado do `CONTROLE`.
