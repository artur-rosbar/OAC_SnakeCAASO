# Snake CAASO — Processador ICMC

Projeto prático desenvolvido para a disciplina **SSC0513 - Organização e Arquitetura de Computadores** (BSI — ICMC/USP), ministrada pelo Prof. Dr. Eduardo do Valle Simões.

- **Autor:** Artur Rossoni Baraldi - NUSP: 16983730

---

## Vídeo de Apresentação

> **Link do vídeo explicando o projeto:** [INSIRA AQUI O LINK DO YOUTUBE OU GOOGLE DRIVE]

---

## Sobre o Projeto

O trabalho é composto por duas frentes integradas à arquitetura RISC de 16 bits do **Processador ICMC**:

1. **Jogo em Assembly (`jogo.asm`):** uma releitura temática do clássico *Snake*, onde cada fruta coletada acrescenta uma nova letra ao corpo da cobra até formar a frase completa **`CHUPA-FEDERUPA-SOMOS-CAASO`**.
2. **Implementação do Processador no Simple Simulator (`simple_simulator_template.c`):** implementação em linguagem C dos sinais de controle, multiplexadores e transições de estados da unidade de controle do Processador ICMC.

---

## Funcionamento e Mecânicas do Jogo

### 1. Menu Inicial e Seletor de Dificuldade
Ao iniciar a execução na matriz de vídeo `40x30` (`1200` posições), o jogador escolhe um dos três níveis de dificuldade pelo teclado numérico:

| Índice | Dificuldade | Base do `Delay` | Comportamento da Velocidade |
| :---: | :--- | :---: | :--- |
| `1` | **UFSCAR** | `80` | Velocidade inicial reduzida e ganho suave de velocidade por fruta comida |
| `2` | **MODERADO** | `50` | Velocidade inicial equilibrada e aceleração moderada a cada fruta |
| `3` | **DIFICIL** | `30` | Alta velocidade inicial e aceleração acentuada a cada fruta coletada |

A temporização entre quadros calcula o limite externo do laço de espera como `dificuldade - pontuacaoAtual`. Assim, cada letra comida reduz diretamente o atraso do frame: quanto maior a dificuldade selecionada, menor a margem inicial do contador e mais perceptível é o ganho proporcional de velocidade por fruta.

### 2. Controles
| Tecla | Ação |
| :---: | :--- |
| `w` | Move a cobra para cima (`-40` posições) |
| `a` | Move a cobra para a esquerda (`-1` posição) |
| `s` | Move a cobra para baixo (`+40` posições) |
| `d` | Move a cobra para a direita (`+1` posição) |

- **Trava anti-reversão:** assim que a cobra possui ao menos uma letra no corpo (`pontuacaoAtual > 0`), comandos na direção imediatamente oposta à atual (`w`/`s` ou `a`/`d`) são ignorados para impedir auto-colisão instantânea por inversão de 180°.

### 3. Crescimento, Cores e Semente Pseudoaleatória
- A cabeça da cobra é representada pelo caractere `!` e as frutas surgem na arena na cor **verde**.
- Conforme as letras são coletadas, o rastro da cobra exibe a frase **`CHUPA-FEDERUPA-SOMOS-CAASO`** da cauda até a cabeça, destacando os trechos centrais e finais em **vermelho** e **amarelo**.
- Para evitar padrões fixos entre partidas, o loop principal incrementa continuamente um contador de passos (`R5`), utilizado como semente dinâmica no cálculo modular da próxima posição da fruta. A rotina de sorteio valida a posição gerada para garantir que nenhuma letra apareça sobre as bordas ou sobre o próprio corpo da cobra.

### 4. Condições de Vitória e Game Over
- **Vitória:** ao coletar todos os **26 caracteres** da frase `CHUPA-FEDERUPA-SOMOS-CAASO`, o jogo preserva a cobra inteira formada na arena e finaliza a execução (`HALT`).
- **Game Over (Bordas):** caso a cabeça atinja qualquer parede (`X`) das extremidades da tela, o ponto exato da batida é pintado com um `X` **vermelho** e o processador executa `HALT`.
- **Game Over (Próprio Corpo):** caso a cabeça avance sobre qualquer segmento ocupado pelo corpo, a posição atingida é marcada com `@` **marrom** e o processador executa `HALT`.

---

## Implementação do Simple Simulator

No arquivo `simple_simulator_template.c`, foi implementada a máquina de estados da unidade de controle do Processador ICMC (`STATE_RESET`, `STATE_FETCH`, `STATE_DECODE`, `STATE_EXECUTE` e `STATE_EXECUTE2`), acionando os seletores dos multiplexadores (`M1` a `M6`), sinais de carga dos registradores (`LoadReg`, `LoadPC`, `IncPC`, `LoadIR`, `LoadMAR`, `LoadSP`, `IncSP`, `DecSP`, `LoadFR`), leitura/escrita de memória (`RW`) e operações da `ULA` para o conjunto de instruções:

- **Transferência de dados:** `LOADN`, `LOAD`, `STORE`, `LOADI`, `STOREI`, `MOV` (`RX, RY`, `RX, SP` e `SP, RX`)
- **Aritméticas e Lógicas:** `ADD`/`ADDC`, `SUB`/`SUBC`, `MULT`, `DIV`, `LMOD`, `LAND`, `LOR`, `LXOR`, `LNOT`, `INC`/`DEC`, `CMP`, `SHIFT`/`ROTL`/`ROTR`, `SETC`
- **Controle de fluxo e Pilha:** `JMP` (incondicional e condicionais via `FR`), `CALL` (incondicional e condicionais), `RTS`, `PUSH` (`RX` e `FR`), `POP` (`RX` e `FR`)
- **Entrada/Saída e Controle:** `INCHAR`, `OUTCHAR`, `NOP`, `BREAKP`, `HALT`

---

## Estrutura do Repositório

- `jogo.asm` — Código-fonte completo e comentado do jogo Snake em Assembly do Processador ICMC.
- `charmap.mif` — Mapa de caracteres utilizado pelo simulador de vídeo.
- `simple_simulator_template.c` — Código-fonte completo do Simple Simulator em C com o processador implementado.

---

## Como Compilar e Executar

### Executando o Jogo (`jogo.asm`)

#### No Linux (Montador + Simulador Gráfico)
```bash
./montador jogo.asm jogo.mif
./sim jogo.mif charmap.mif
```

#### No Simulador Web
1. Acesse [https://proc.giroto.dev/](https://proc.giroto.dev/).
2. Cole o conteúdo de `jogo.asm`, monte o código e inicie a execução (certifique-se de deixar o `CAPS LOCK` desativado para utilizar `w`, `a`, `s`, `d`).

### Compilando e Testando o Simple Simulator (`simple_simulator_template.c`)

Certifique-se de que o arquivo de memória `cpuram.mif` (como o `TesteCPU.mif` montado) esteja no mesmo diretório e execute:

```bash
gcc simple_simulator_template.c -O3 -march=native -o simulador -Wall -lm
./simulador
```

Durante o `HALT`, pressione `r` + `Enter` para reiniciar a execução ou `q` + `Enter` para encerrar o simulador.
