# Como contribuir

Guia rápido para todos da equipe trabalharem no mesmo padrão.

## 1. Configuração inicial (uma vez por máquina)

```bash
git clone https://github.com/Dhogo1/Drive_Temperatura_FPGA.git
cd Drive_Temperatura_FPGA

# Seu nome e e-mail (o mesmo e-mail da sua conta do GitHub)
git config user.name  "Seu Nome"
git config user.email "seu-email@exemplo.com"

# Windows / WSL: ignora diferença de permissão de arquivo
git config core.filemode false
```

O fim de linha já é tratado pelo arquivo `.gitattributes`, então não é preciso configurar `core.autocrlf`.

**Ferramentas usadas pela equipe**

| Ferramenta | Versão |
|---|---|
| Quartus Prime Lite | **25.1std** |
| ModelSim / Questa Starter | a que vem com o Quartus 25.1 |
| Icarus Verilog (opcional, Linux/WSL) | 11 ou mais recente |
| VS Code + extensão EditorConfig | recomendado |

> Abrir o projeto num Quartus de outra versão reescreve o `.qsf` e o `.qpf`. Se isso acontecer, **não faça commit** desses dois arquivos.

## 2. Fluxo de trabalho

1. Atualize a `main` com `git pull`.
2. Crie uma branch para a sua tarefa:
   ```bash
   git switch -c tipo/descricao-curta
   ```
   Tipos: `rtl/`, `tb/`, `hw/`, `docs/`, `fix/`. Exemplos: `hw/esquematico-lm358`, `fix/debounce-sensor`.
3. Faça commits pequenos, um assunto por commit.
4. Antes do push:
   - `make -C sim test` (Linux/WSL), ou o `do run_modelsim.do` no ModelSim;
   - compile no Quartus (`.\scripts\compilar.ps1`).
5. `git push -u origin tipo/descricao-curta` e abra um **Pull Request** para a `main`.
6. O check **Simulação** precisa ficar verde, e outra pessoa da equipe aprova antes do merge.

**Não faça push direto na `main`.**

## 3. Mensagens de commit

Formato: `tipo: descrição no imperativo`, em português, com até cerca de 70 caracteres.

| Tipo | Quando usar |
|---|---|
| `rtl` | mudança no Verilog sintetizável |
| `tb` | testbench e scripts de simulação |
| `quartus` | pinos, `.qsf`, `.sdc` |
| `hw` | esquemáticos, cálculos, fotos da montagem |
| `docs` | README e documentação |
| `fix` | correção de bug (em qualquer área) |
| `build` | scripts, CI, `.gitignore` |

Exemplos:
```
rtl: adiciona rearme opcional durante a contagem
hw: inclui esquemático do comparador LM358 com histerese
fix: corrige polaridade do sensor no modo teste
```

## 4. Onde cada coisa fica

| Pasta | Conteúdo | Quem mexe |
|---|---|---|
| `rtl/` | Verilog sintetizável | Verilog/firmware |
| `sim/` | testbenches e scripts | Verilog/firmware |
| `quartus/` | `.qpf`, `.qsf`, `.sdc` (só isso!) | Verilog/firmware |
| `docs/hardware/` | esquemáticos, cálculos, fotos | equipe de hardware |
| `docs/` | FSM, pinagem, interface | todos |
| `scripts/` | compilação e gravação | todos |

## 5. O que **nunca** vai para o Git

- `quartus/db/`, `quartus/incremental_db/`, `quartus/output_files/`;
- arquivos de simulação gerados: `work/`, `*.wlf`, `*.vcd`, `transcript`;
- arquivos `.bak` e `.qws`.

O `.gitignore` já cuida disso. Se `git status` mostrar algum desses arquivos, avise antes de fazer commit.

O **`.sof` da apresentação** vai como anexo de uma *Release* no GitHub (aba Releases → Draft a new release), não como commit.

## 6. Se o Quartus modificar o `.qsf`

O Quartus acrescenta linhas ao `.qsf` quando você salva o projeto ou muda uma configuração pela interface.

- **Você mudou um pino ou uma configuração de propósito:** faça commit, atualize `docs/pinagem.md` e explique a mudança no PR.
- **Só abriu e compilou:** rode `git diff quartus/`. Se a diferença for só de formatação, descarte com `git restore quartus/`.
