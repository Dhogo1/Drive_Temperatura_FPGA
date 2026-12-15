# Hardware — circuitos analógicos

Pasta da equipe de hardware: **Luiz Felipe** e **Elian Lima**. A pontuação extra exige apresentar **o funcionamento dos circuitos analógicos e o dimensionamento dos componentes**.

## O que colocar aqui

| Arquivo | Conteúdo |
|---|---|
| `condicionamento_lm35.md` | LM35 + LM358: ganho ou limiar, histerese, adequação a 3,3 V |
| `drive_ventoinha.md` | chave transistorizada: R de base, transistor, diodo de roda-livre |
| `esquematicos/` | arquivos-fonte (KiCad `.kicad_sch`, LTspice `.asc`) e PDF exportado |
| `fotos/` | montagem na protoboard |

## Contrato com o Verilog

O que a FPGA espera em cada pino está descrito em [`../interface_hardware.md`](../interface_hardware.md). Se o circuito mudar a polaridade de algum sinal, avise o Diogo (Verilog) para trocar `SENSOR_ACTIVE_HIGH` ou `CONTROLE_ACTIVE_HIGH`.

## Boas práticas para os arquivos

- Guarde sempre o **arquivo-fonte** do esquemático, não só o PDF.
- Prefira imagens `.png` ou `.jpg` com menos de 2 MB.
- Use nomes sem espaços e sem acentos (ex.: `drive_ventoinha_v2.pdf`).
