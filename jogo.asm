;******************************************************************************
;                    JOGO SNAKE - CHUPA FEDERUPA SOMOS CAASO
;             SSC0513 - Organizacao e Arquitetura de Computadores
;                         Processador ICMC (16 bits)
;******************************************************************************
;
; Estrutura Geral do Programa:
;   1. MenuInicial / Avancar:
;      Exibe as opcoes de dificuldade na tela (40x30 = 1200 posicoes, de 0 a 1199)
;      e define o parametro base do Delay conforme a escolha do jogador:
;        - '1' (UFSCAR)   -> dificuldade = 80 (mais lento, aceleracao suave)
;        - '2' (MODERADO) -> dificuldade = 50 (velocidade intermediaria)
;        - '3' (DIFICIL)  -> dificuldade = 30 (mais rapido, aceleracao intensa)
;   2. IniciarJogo:
;      Limpa a tela, desenha as bordas ('X'), posiciona a cabeca da cobra ('!')
;      no centro (pos 621), sorteia/desenha a primeira letra da frase ('C')
;      na posicao 247 e zera a pontuacao e a semente pseudoaleatoria (R5).
;   3. LoopJogo:
;      Le o teclado ('w', 'a', 's', 'd') sem bloquear (255 = sem tecla), impede
;      inversao de 180 graus quando a cobra ja possui corpo, movimenta a cobra,
;      incrementa o contador de passos (R5) usado como semente aleatoria,
;      desenha o corpo formando a frase "CHUPA-FEDERUPA-SOMOS-CAASO", aplica o
;      Delay dinamico (dificuldade - pontuacaoAtual) e encerra ao atingir 26 letras.
;   4. Sub-rotinas:
;      Movimentacao nas 4 direcoes, verificacao de colisao com bordas e com o
;      proprio corpo, GameOver, Pontuacao, SpawnAleatorioLetra, Delay,
;      AtualizaCorpo, PrintCorpo e desenho de cenario (ApagaTela/DesenhaBorda).
;
; Tabela de Cores Utilizada (somada ao codigo ASCII no OUTCHAR):
;   0    = Branco   (0000 0000) - Cabeca, bordas e trechos padrao
;   256  = Marrom   (0001 0000) - Marcacao '@' de colisao no proprio corpo
;   512  = Verde    (0010 0000) - Letras (frutas) spawnadas na arena
;   2304 = Vermelho (1001 0000) - Destaque em "FEDERUPA" e 'X' de GameOver na borda
;   2816 = Amarelo  (1011 0000) - Destaque final em "CAASO"
;******************************************************************************


;********************************************************
;                     MENU INICIAL
;********************************************************
MenuInicial:
	; Imprime o titulo "Selecione uma dificuldade pelo indice" a partir da pos 162 (linha 4, col 2)
	LOADN R1, #0					; R1 = indice do caractere atual na string (0..36)
	LOADN R3, #162					; R3 = posicao inicial na tela (162 ate 198)
	LoopPrintDificuldade:
	LOADN R0, #dificuldadeFrase		; R0 = endereco base da frase de cabecalho
	ADD R0, R0, R1					; R0 = &dificuldadeFrase[R1]
	LOADI R2, R0					; R2 = caractere lido da memoria
	OUTCHAR R2, R3					; Desenha o caractere na posicao R3 da tela
	INC R3							; Avanca para a proxima coluna na tela
	INC R1							; Avanca para o proximo caractere da string
	LOADN R2, #199					; Posicao limite de parada (162 + 37 caracteres = 199)
	CMP R2, R3
	JNE LoopPrintDificuldade		; Continua ate imprimir toda a string
	
	; Imprime a opcao "1 - UFSCAR" a partir da pos 282 (linha 7, col 2)
	LOADN R1, #0					; Reinicia o indice da string
	LOADN R3, #282					; R3 = posicao inicial na tela (282 ate 291)
	LoopPrintUfscar:
	LOADN R0, #ufscar				; R0 = endereco base da string "1 - UFSCAR"
	ADD R0, R0, R1					; Desloca ponteiro para o caractere atual
	LOADI R2, R0					; Carrega o caractere em R2
	OUTCHAR R2, R3					; Imprime na tela
	INC R3
	INC R1
	LOADN R2, #292					; Criterio de parada (282 + 10 caracteres = 292)
	CMP R2, R3
	JNE LoopPrintUfscar
	
	; Imprime a opcao "2 - MODERADO" a partir da pos 362 (linha 9, col 2)
	LOADN R1, #0					; Reinicia o indice da string
	LOADN R3, #362					; R3 = posicao inicial na tela (362 ate 373)
	LoopPrintMedio:
	LOADN R0, #medio				; R0 = endereco base da string "2 - MODERADO"
	ADD R0, R0, R1					; Desloca ponteiro para o caractere atual
	LOADI R2, R0					; Carrega o caractere em R2
	OUTCHAR R2, R3					; Imprime na tela
	INC R3
	INC R1
	LOADN R2, #374					; Criterio de parada (362 + 12 caracteres = 374)
	CMP R2, R3
	JNE LoopPrintMedio
	
	; Imprime a opcao "3 - DIFICIL" a partir da pos 442 (linha 11, col 2)
	LOADN R1, #0					; Reinicia o indice da string
	LOADN R3, #442					; R3 = posicao inicial na tela (442 ate 452)
	LoopPrintDificil:
	LOADN R0, #dificil				; R0 = endereco base da string "3 - DIFICIL"
	ADD R0, R0, R1					; Desloca ponteiro para o caractere atual
	LOADI R2, R0					; Carrega o caractere em R2
	OUTCHAR R2, R3					; Imprime na tela
	INC R3
	INC R1
	LOADN R2, #453					; Criterio de parada (442 + 11 caracteres = 453)
	CMP R2, R3
	JNE LoopPrintDificil
	
	; Aguarda o jogador selecionar uma tecla valida ('1', '2' ou '3')
	LoopSeletorDificuldade:
	INCHAR R0						; Le tecla pressionada (255 se nenhuma)
	LOADN R1, #'1'
	CMP R0, R1
	JEQ Avancar						; Se digitou '1', configura dificuldade facil
	LOADN R1, #'2'
	CMP R0, R1
	JEQ Avancar						; Se digitou '2', configura dificuldade moderada
	LOADN R1, #'3'
	CMP R0, R1
	JEQ Avancar						; Se digitou '3', configura dificuldade dificil
	JMP LoopSeletorDificuldade		; Repete leitura enquanto nao for '1', '2' ou '3'
	
;--------------------------------------------------------
; Configuracao do valor base de Delay conforme dificuldade
; Quanto menor o valor salvo em 'dificuldade', menor o
; atraso entre frames e maior o impacto percentual de cada
; fruta comida (pois Delay usa: dificuldade - pontuacaoAtual)
;--------------------------------------------------------
Avancar:
	LOADN R1, #'1'
	CMP R0, R1
	JNE Avancar2
	LOADN R0, #80					; Nivel 1 (UFSCAR): base do loop externo de delay = 80
	STORE dificuldade, R0
	JEQ IniciarJogo
	Avancar2:
	LOADN R1, #'2'
	CMP R0, R1
	JNE Avancar3
	LOADN R0, #50					; Nivel 2 (MODERADO): base do loop externo de delay = 50
	STORE dificuldade, R0
	JEQ IniciarJogo
	Avancar3:
	LOADN R1, #'3'
	CMP R0, R1
	LOADN R0, #30					; Nivel 3 (DIFICIL): base do loop externo de delay = 30
	STORE dificuldade, R0
	

;********************************************************
;                INICIALIZACAO DA PARTIDA
;********************************************************
IniciarJogo:
CALL ApagaTela						; Limpa as Mensagens do Menu Inicial
CALL DesenhaBorda					; Desenha as paredes 'X' ao redor da tela 40x30
LOADN R0, #2304						; Codigo de cor vermelha (2304)
STORE corVermelha, R0
LOADN R0, #2816						; Codigo de cor amarela (2816)
STORE corAmarela, R0
LOADN R0, #'!'						; Caractere que representa a cabeca da cobra
LOADN R1, #621						; Posicao inicial da cabeca no centro da tela (linha 15, col 21)
STORE caractereCabeca, R0
STORE posicaoCadaLetra, R1			; posicaoCadaLetra[0] guarda sempre a posicao da cabeca
OUTCHAR R0, R1						; Desenha a cabeca da cobra na arena
LOADN R1, #frase					; Ponteiro para o inicio de "CHUPA-FEDERUPA-SOMOS-CAASO"
LOADI R0, R1						; Carrega a primeira letra ('C') em R0
LOADN R1, #247						; Posicao fixa da primeira fruta na tela (linha 6, col 7)
LOADN R2, #512						; Codigo de cor verde (512) para destacar a fruta
ADD R0, R0, R2						; Aplica a cor verde ao caractere 'C'
OUTCHAR R0, R1						; Imprime a primeira fruta na tela
STORE posicaoFrutaInicial, R1		; Armazena a posicao atual da fruta ativa
LOADN R0, #0
STORE pontuacaoAtual, R0 ; GUARDA A PONTUACAO
LOADN R5, #0						; Inicializa R5 = 0 (contador de passos / semente aleatoria)


;********************************************************
;                LOOP PRINCIPAL DO JOGO
;********************************************************
LoopJogo:
    INCHAR R1						; Leitura nao-bloqueante do teclado
    LOADN R2, #255					; 255 indica que nenhuma tecla foi pressionada neste ciclo
    CMP R1, R2
    JEQ Pulo						; Mantem a direcao anterior caso nada tenha sido digitado
        
    ; --- Tratamento da tecla 'w' (Cima) ---
    LOADN R6, #'w'
    CMP R1, R6
    JNE PuloSeg1
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaCima					; Se pontuacao == 0 (so tem cabeca), permite virar livremente
    LOAD R3, teclaPressionada		; Caso ja tenha corpo, verifica direcao atual
    LOADN R6, #'s'
    CMP R3, R6
    JEQ Pulo						; Impede reversao direta de Baixo ('s') para Cima ('w')
    TravaCima:
    STORE teclaPressionada, R1		; Atualiza direcao valida para 'w'
    JMP Pulo
    
    ; --- Tratamento da tecla 's' (Baixo) ---
    PuloSeg1:
    LOADN R6, #'s'
    CMP R1, R6
    JNE PuloSeg2
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaBaixo					; Sem corpo, permite mudar para 's' livremente
    LOAD R3, teclaPressionada
    LOADN R6, #'w'
    CMP R3, R6
    JEQ Pulo						; Impede reversao direta de Cima ('w') para Baixo ('s')
    TravaBaixo:
    STORE teclaPressionada, R1		; Atualiza direcao valida para 's'
    JMP Pulo
    
    ; --- Tratamento da tecla 'd' (Direita) ---
    PuloSeg2:
    LOADN R6, #'d'
    CMP R1, R6
    JNE PuloSeg3
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaDir					; Sem corpo, permite mudar para 'd' livremente
    LOAD R3, teclaPressionada
    LOADN R6, #'a'
    CMP R3, R6
    JEQ Pulo						; Impede reversao direta de Esquerda ('a') para Direita ('d')
    TravaDir:
    STORE teclaPressionada, R1		; Atualiza direcao valida para 'd'
    JMP Pulo
    
    ; --- Tratamento da tecla 'a' (Esquerda) ---
    PuloSeg3:
    LOADN R6, #'a'
    CMP R1, R6
    JNE Pulo						; Ignora qualquer outra tecla fora de w/a/s/d
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaEsq					; Sem corpo, permite mudar para 'a' livremente
    LOAD R3, teclaPressionada
    LOADN R6, #'d'
    CMP R3, R6
    JEQ Pulo						; Impede reversao direta de Direita ('d') para Esquerda ('a')
    TravaEsq:
    STORE teclaPressionada, R1		; Atualiza direcao valida para 'a'
    JMP Pulo
    
    ; --- Execucao do Movimento, Renderizacao e Controle de Tempo ---
    Pulo:
    
    LOAD R7, teclaPressionada		; Carrega direcao ativa da cobra
    LOADN R6, #'w'
    CMP R7, R6
    CEQ MoveCobraCima				; Move 1 linha para cima (-40)
    LOADN R6, #'a'
    CMP R7, R6
    CEQ MoveCobraEsq				; Move 1 coluna para a esquerda (-1)
    LOADN R6, #'s'
    CMP R7, R6
    CEQ MoveCobraBaixo				; Move 1 linha para baixo (+40)
    LOADN R6, #'d'
    CMP R7, R6
    CEQ MoveCobraDir				; Move 1 coluna para a direita (+1)
    
    ; Atualiza a semente pseudoaleatoria (R5) a cada passo dado pelo jogador
    LOADN R6, #1118
    MOD R5, R5, R6					; Mantem R5 limitado no intervalo [0..1117]
    INC R5							; Incrementa a semente (varia conforme o caminho feito)
    CALL PrintCorpo					; Desenha as letras ja coletadas no rastro da cobra
    CALL Delay						; Aguarda o tempo do frame (acelera a cada fruta comida)
    LOAD R0, pontuacaoAtual
    LOADN R3, #26					; Total de caracteres de "CHUPA-FEDERUPA-SOMOS-CAASO" = 26
    CMP R0, R3
    JNE LoopJogo					; Continua o jogo enquanto nao completar toda a frase

; --- Encerramento do Programa (Vitoria ou GameOver) ---
Fim:
HALT								; Congela o processador mantendo o estado final na tela


;********************************************************
;              SUB-ROTINAS DE MOVIMENTACAO
;********************************************************

; Move a cabeca uma linha para cima (posicao - 40)
MoveCobraCima:
    PUSH R0
    PUSH R2
    PUSH R1
    
    CALL AtualizaCorpo				; Desloca o historico de posicoes no vetor posicaoCadaLetra
    LOADN R0, #'w'					; Informa a direcao 'w' para o verificador de colisoes
    CALL ConferirColisao			; Checa borda superior, proprio corpo e coleta de fruta
    LOAD R0, caractereCabeca
    LOADN R2, #40					; Deslocamento vertical de 1 linha na matriz 40x30
    LOAD R1, posicaoCadaLetra		; Posicao atual da cabeca
    SUB R1, R1, R2					; Nova posicao = posicao - 40
    OUTCHAR R0, R1					; Desenha a cabeca '!' na nova posicao
    STORE posicaoCadaLetra, R1		; Salva nova posicao em posicaoCadaLetra[0]
    LOADN R0, #' '
    ADD R1, R1, R2					; Recupera a posicao antiga da cabeca
    OUTCHAR R0, R1					; Apaga a cabeca antiga (PrintCorpo desenhara corpo se houver)
    LOADN R1, #'w'
    STORE teclaPressionada, R1
    LOAD R7, teclaPressionada
    
    FinalMoveCobraCima:
    POP R1
    POP R2
    POP R0
    RTS

; Move a cabeca uma linha para baixo (posicao + 40)
MoveCobraBaixo:
    PUSH R0
    PUSH R1
    PUSH R2
    CALL AtualizaCorpo				; Desloca o historico de posicoes do corpo
    LOADN R0, #'s'					; Informa a direcao 's' para ConferirColisao
    CALL ConferirColisao			; Checa borda inferior, proprio corpo e fruta
    LOAD R0, caractereCabeca
    LOADN R2, #40
    LOAD R1, posicaoCadaLetra
    ADD R1, R1, R2					; Nova posicao = posicao + 40
    OUTCHAR R0, R1					; Desenha a cabeca na nova posicao
    STORE posicaoCadaLetra, R1		; Atualiza posicaoCadaLetra[0]
    LOADN R0, #' '
    SUB R1, R1, R2					; Posicao anterior da cabeca
    OUTCHAR R0, R1					; Limpa rastro imediato da cabeca
    POP R2
    POP R1
    POP R0
    RTS

; Move a cabeca uma coluna para a direita (posicao + 1)
MoveCobraDir:
    PUSH R0
    PUSH R1
    CALL AtualizaCorpo				; Desloca o historico de posicoes do corpo
    LOADN R0, #'d'					; Informa a direcao 'd' para ConferirColisao
    CALL ConferirColisao			; Checa borda direita, proprio corpo e fruta
    LOAD R0, caractereCabeca
    LOAD R1, posicaoCadaLetra
    INC R1							; Nova posicao = posicao + 1
    OUTCHAR R0, R1					; Desenha a cabeca na nova posicao
    STORE posicaoCadaLetra, R1		; Atualiza posicaoCadaLetra[0]
    LOADN R0, #' '
    DEC R1							; Posicao anterior da cabeca
    OUTCHAR R0, R1					; Limpa rastro imediato da cabeca
    POP R1
    POP R0
    RTS

; Move a cabeca uma coluna para a esquerda (posicao - 1)
MoveCobraEsq:
    PUSH R0
    PUSH R1
    CALL AtualizaCorpo				; Desloca o historico de posicoes do corpo
    LOADN R0, #'a'					; Informa a direcao 'a' para ConferirColisao
    CALL ConferirColisao			; Checa borda esquerda, proprio corpo e fruta
    LOAD R0, caractereCabeca
    LOAD R1, posicaoCadaLetra
    DEC R1							; Nova posicao = posicao - 1
    OUTCHAR R0, R1					; Desenha a cabeca na nova posicao
    STORE posicaoCadaLetra, R1		; Atualiza posicaoCadaLetra[0]
    LOADN R0, #' '
    INC R1							; Posicao anterior da cabeca
    OUTCHAR R0, R1					; Limpa rastro imediato da cabeca
    POP R1
    POP R0
    RTS


;********************************************************
;          VERIFICACAO DE COLISOES E FRUTAS
;   Entrada: R0 = direcao do movimento ('w','a','s','d')
;********************************************************
ConferirColisao:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    PUSH R4
    PUSH R5
    PUSH R6
    PUSH R7
	
	LOADN R1, #'w'
	LOADN R2, #'a'
	LOADN R3, #'s'
	LOADN R4, #'d'
	
	; Seleciona a rotina de checagem correspondente a direcao pretendida
	CMP R0, R1
	JEQ ColisaoCima
	CMP R0, R2
	JEQ ColisaoEsq
	CMP R0, R3
	JEQ ColisaoBaixo
	CMP R0, R4
	JEQ ColisaoDir
	
	; --- Checagem ao mover para Cima ---
	ColisaoCima:
	    LOAD R1, posicaoCadaLetra
  	  	LOADN R2, #40
    	SUB R1, R1, R2				; R1 = posicao destino (uma linha acima)
    	CMP R1, R2
   		
    	CLE GameOver				; Se destino <= 40, atingiu a borda superior -> GameOver
    	CALL ColisaoProprioCorpo	; Verifica se o destino bate em algum segmento do corpo
    	LOAD R1, posicaoCadaLetra
    	LOAD R2, posicaoFrutaInicial
    	LOADN R3, #40
    	SUB R1, R1, R3
    	CMP R1, R2
    	CEQ Pontuacao    			; Se destino == posicao da fruta, contabiliza ponto e spawna proxima
    	JMP FinalColisoes
	
	; --- Checagem ao mover para a Esquerda ---
	ColisaoEsq:
		LOAD R1, posicaoCadaLetra
    	LOADN R2, #1
    	SUB R1, R1, R2				; R1 = posicao destino (uma coluna a esquerda)
    	LOADN R2, #40
    	MOD R1, R1, R2				; R1 = coluna do destino (posicao mod 40)
    	LOADN R2, #0
    	CMP R1, R2
    	
    	CEQ GameOver				; Se coluna == 0, atingiu a borda esquerda -> GameOver
    	CALL ColisaoProprioCorpo	; Verifica colisao com o proprio corpo
    	LOAD R1, posicaoCadaLetra
    	LOAD R2, posicaoFrutaInicial
    	DEC R1
    	CMP R1, R2
    	CEQ Pontuacao				; Verifica se comeu a fruta
    	JMP FinalColisoes
	
	; --- Checagem ao mover para Baixo ---
	ColisaoBaixo:
		LOAD R1, posicaoCadaLetra
		LOADN R2, #40
		ADD R1, R1, R2				; R1 = posicao destino (uma linha abaixo)
		LOADN R2, #1160				; Linha 29 (borda inferior) vai de 1160 a 1199
		CMP R1, R2
		
		CGR GameOver				; Se destino > 1160, atingiu a borda inferior -> GameOver
		CALL ColisaoProprioCorpo	; Verifica colisao com o proprio corpo
		LOAD R1, posicaoCadaLetra
		LOAD R2, posicaoFrutaInicial
		LOADN R3, #40
		ADD R1, R1, R3
		CMP R1, R2
		CEQ Pontuacao				; Verifica se comeu a fruta
    	JMP FinalColisoes
	
	; --- Checagem ao mover para a Direita ---
	ColisaoDir:
		LOAD R1, posicaoCadaLetra
		LOADN R2, #1
		ADD R1, R1, R2				; R1 = posicao destino (uma coluna a direita)
		LOADN R2, #40
		MOD R1, R1, R2				; R1 = coluna do destino (posicao mod 40)
		LOADN R2, #39
		CMP R1, R2
		
		CEQ GameOver				; Se coluna == 39, atingiu a borda direita -> GameOver
		CALL ColisaoProprioCorpo	; Verifica colisao com o proprio corpo
		LOAD R1, posicaoCadaLetra
		LOAD R2, posicaoFrutaInicial
		INC R1
		CMP R1, R2
		CEQ Pontuacao				; Verifica se comeu a fruta
    	JMP FinalColisoes
	
FinalColisoes:
    POP R7
    POP R6
    POP R5
    POP R4
    POP R3
    POP R2
    POP R1
    POP R0
    RTS


;********************************************************
;             GAME OVER (COLISAO NA BORDA)
;   Pinta em vermelho o 'X' da borda onde ocorreu a batida
;   e salta para Fim (HALT).
;********************************************************
GameOver:
    PUSH R0
    PUSH R1
    PUSH R2
    JMP CondicoesGameOver
    CimaGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #40
        SUB R1, R1, R0				; Calcula celula da borda superior atingida
        LOADN R0, #'X'
        LOADN R2, #2304				; Soma 2304 (cor vermelha) ao 'X'
        ADD R0, R0, R2
        OUTCHAR R0, R1				; Marca o ponto da colisao em vermelho
        JMP SaidaGameOver
    BaixoGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #40
        ADD R1, R1, R0				; Calcula celula da borda inferior atingida
        LOADN R0, #'X'
        LOADN R2, #2304
        ADD R0, R0, R2
        OUTCHAR R0, R1				; Marca o ponto da colisao em vermelho
        JMP SaidaGameOver
    EsqGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #1
        SUB R1, R1, R0				; Calcula celula da borda esquerda atingida
        LOADN R0, #'X'
        LOADN R2, #2304
        ADD R0, R0, R2
        OUTCHAR R0, R1				; Marca o ponto da colisao em vermelho
        JMP SaidaGameOver
    DirGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #1
        ADD R1, R1, R0				; Calcula celula da borda direita atingida
        LOADN R0, #'X'
        LOADN R2, #2304
        ADD R0, R0, R2
        OUTCHAR R0, R1				; Marca o ponto da colisao em vermelho
        JMP SaidaGameOver
    CondicoesGameOver:
        ; Identifica em qual direcao (R0) ocorreu o impacto
        LOADN R1, #'w'
        CMP R0, R1
        JEQ CimaGameOver
        LOADN R1, #'a'
        CMP R0, R1
        JEQ EsqGameOver
        LOADN R1, #'s'
        CMP R0, R1
        JEQ BaixoGameOver
        LOADN R1, #'d'
        CMP R0, R1
        JEQ DirGameOver
    SaidaGameOver:
    POP R2
    POP R1
    POP R0
    JMP Fim							; Encerra a execucao em HALT
    RTS


;********************************************************
;          PONTUACAO E SPAWN ALEATORIO DE FRUTA
;********************************************************
Pontuacao:
    PUSH R0
    PUSH R1
    LOAD R0, pontuacaoAtual
    INC R0							; Incrementa o numero de letras coletadas
    STORE pontuacaoAtual, R0
    LOADN R1, #26					; Verifica se ja coletou todas as 26 letras da frase
    CMP R0, R1
    CNE SpawnAleatorioLetra			; Se ainda faltam letras (< 26), gera a proxima na arena
    POP R1
    POP R0
    RTS
    
; Sorteia uma nova posicao livre dentro da arena para a proxima letra da frase
SpawnAleatorioLetra:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    PUSH R4
    PUSH R6
    
    LOADN R0, #frase
    LOAD R1, pontuacaoAtual
    ADD R0, R0, R1					; Aponta para frase[pontuacaoAtual] (proxima letra a comer)
    STORE pontuacaoAtual, R1
    LOADI R1, R0					; Carrega o caractere da proxima letra
    LOADN R2, #512					; Adiciona cor verde (512) a letra-fruta
    ADD R0, R1, R2					; R0 = caractere verde pronto para OUTCHAR
    LOAD R1, posicaoFrutaInicial	; Parte da posicao da fruta anterior
Aleatoriedade:LOADN R2, #1153		; Limite superior abaixo da borda inferior (1160..1199)
    ADD R1, R1, R5					; Soma a semente dinamica R5 (passos acumulados da cobra)
    MOD R1, R1, R2					; Garante posicao candidata no intervalo [0..1158]
    LOADN R2, #40
    CMP R1, R2
    JLE Aleatoriedade				; Rejeita se cair na borda superior (posicoes 0..40)
    LOADN R2, #40
    MOD R3, R1, R2
    LOADN R2, #0
    CMP R2, R3
    JEQ Aleatoriedade				; Rejeita se cair na borda esquerda (coluna 0)
    LOADN R2, #40
    MOD R3, R1, R2
    LOADN R2, #39
    CMP R2, R3
    JEQ Aleatoriedade				; Rejeita se cair na borda direita (coluna 39)
    
    ; Verifica se a posicao sorteada nao coincide com a cabeca nem com o corpo da cobra
    LOAD R4, pontuacaoAtual
    LOADN R2, #0
    CMP R4, R2
    JEQ PularLoopCorpo
    LOADN R3, #posicaoCadaLetra		; Ponteiro para o vetor de posicoes ocupadas pela cobra
    INC R4
    LOAD R6, posicaoFrutaInicial
    CMP R6, R1
    JEQ Aleatoriedade
    LoopLoopLoop:
    DEC R4
    LOADI R6, R3					; Carrega posicao ocupada por um segmento da cobra
    CMP R6, R1
    JEQ Aleatoriedade				; Se colidir com a cobra, sorteia novamente
    INC R3
    CMP R2, R4
    JNE LoopLoopLoop 
    
    PularLoopCorpo:
    OUTCHAR R0, R1					; Desenha a nova letra verde na posicao validada
    STORE posicaoFrutaInicial, R1	; Atualiza a posicao da fruta atual na memoria
    POP R6
    POP R4
    POP R3
    POP R2
    POP R1
    POP R0
    RTS
    

;********************************************************
;                    DELAY DINAMICO
;   Controla a velocidade da cobra: a cada letra comida,
;   pontuacaoAtual aumenta e reduz o limite R4 do loop
;   externo (R4 = dificuldade - pontuacaoAtual).
;********************************************************
Delay:
	PUSH R7
    PUSH R6
    PUSH R2
    PUSH R4
    LOAD R2, pontuacaoAtual
    LOAD R4, dificuldade			; Carrega valor base da dificuldade escolhida (80, 50 ou 30)
    SUB R4, R4, R2					; Diminui o atraso conforme a pontuacao cresce (acelera a cobra)
    LOADN R2, #60000				; Constante do loop interno de espera
    LOADN R7, #0
    LoopExternoDelay: LOADN R6, #0
    LoopInternoDelay:INC R6
    CMP R6, R2
    JNE LoopInternoDelay			; Executa 60000 iteracoes internas
    INC R7
    CMP R7, R4
    JNE LoopExternoDelay			; Repete R4 vezes o loop interno
    POP R4
    POP R2
    POP R6
    POP R7
    RTS


;********************************************************
;           ATUALIZACAO E DESENHO DO CORPO
;********************************************************

; Faz o shift para a direita no vetor posicaoCadaLetra (indices 26 ate 1):
; posicaoCadaLetra[i] = posicaoCadaLetra[i - 1], propagando o rastro da cabeca
AtualizaCorpo:
	PUSH R0
	PUSH R1
	PUSH R2
	PUSH R3
	PUSH R4
	PUSH R6
	
	LOADN R4, #0
	LOADN R0, #26					; Comeca da ultima posicao possivel do vetor (indice 26)
	LoopPosicoes:
	LOADN R1, #posicaoCadaLetra
	ADD R6, R1, R0 ; Somei 26 no vetor, agora R1 está no final do vetor
	DEC R0
	ADD R2, R1, R0 ; Somei 25 no vetor, agora R2 está na posição anterior ao final
	LOADI R3, R2					; Le posicaoCadaLetra[i - 1]
	STOREI R6, R3					; Copia para posicaoCadaLetra[i]
	CMP R0, R4
	JNE LoopPosicoes				; Repete ate copiar posicaoCadaLetra[0] para posicaoCadaLetra[1]
	
	POP R6
	POP R4
	POP R3
	POP R2
	POP R1
	POP R0
	RTS
	
; Desenha as letras coletadas de "CHUPA-FEDERUPA-SOMOS-CAASO" no corpo da cobra
; Da cauda ate o pescoco le-se a frase na ordem correta, aplicando cores por trecho
PrintCorpo:
	PUSH R0
	PUSH R1
	PUSH R2
	PUSH R3
	PUSH R4
	PUSH R6

	LOAD R0, pontuacaoAtual
	LOADN R1, #0
	CMP R1, R0
	JEQ FinalPrintCorpo				; Se pontuacao == 0, a cobra ainda nao possui corpo
	
	LoopPrintCorpo:
	LOAD R4, pontuacaoAtual
	LOADN R2, #posicaoCadaLetra
	LOADN R3, #frase
	ADD R2, R2, R0 ; R2 é um endereço que guarda a poição de uma letra i
	DEC R0
	ADD R3, R3, R1 ; R3 é um endereço que guarda a letra i
	LOADI R2, R2 ; R2 agora guarda o conteúdo que estava no endereço que guardava
	LOADI R3, R3 ; R3 agora guarda o conteúdo que estava no endereço que guardava
	
	; Selecao de cores por faixa de caracteres da frase:
	; Indices 0..6 ("CHUPA-F"): branco padrao
	LOADN R6, #6
	CMP R1, R6
	JLE OutcharCorpo
	; Indices 7..13 ("EDERUPA"): vermelho (soma 2304)
	LOADN R6, #13
	CMP R1, R6
	JGR CompararComCAASO
	LOAD R6, corVermelha
	ADD R3, R3, R6
	
	
	CompararComCAASO:
	; Indices 14..21 ("-SOMOS-C"): branco padrao
	LOADN R6, #21
	CMP R1, R6
	JLE OutcharCorpo
	; Indices 22..25 ("AASO"): amarelo (soma 2816)
	LOAD R6, corAmarela
	ADD R3, R3, R6
	
	OutcharCorpo:
	INC R1
	OUTCHAR R3, R2					; Imprime a letra colorida na respectiva posicao do corpo
	CMP R1, R4
	JNE LoopPrintCorpo				; Repete para todas as letras ja coletadas
	
	; Apaga o rastro deixado pela ponta da cauda (posicaoCadaLetra[pontuacaoAtual + 1])
	LOADN R0, #26
	CMP R0, R4
	JEQ FinalPrintCorpo				; Ao atingir 26 pontos (vitoria), preserva toda a frase na tela
	LOADN R1, #' '
	LOADN R2, #posicaoCadaLetra
	ADD R2, R2, R4
	INC R2							; Endereco logo apos o ultimo segmento ativo da cauda
	LOADI R2, R2
	OUTCHAR R1, R2					; Limpa a celula antiga da cauda com espaco em branco
	
	FinalPrintCorpo:	
	POP R6
	POP R4
	POP R3
	POP R2
	POP R1
	POP R0
	RTS
	

;********************************************************
;          COLISAO COM O PROPRIO CORPO
;   Compara a proxima posicao da cabeca com todos os
;   segmentos ativos do corpo (1..pontuacaoAtual).
;********************************************************
ColisaoProprioCorpo:
	PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    PUSH R4
	
	LOADN R1, #'w'
	LOADN R2, #'a'
	LOADN R3, #'s'
	LOADN R4, #'d'
	
	CMP R0, R1
	JEQ ColisaoCobraCima
	CMP R0, R2
	JEQ ColisaoCobraEsq
	CMP R0, R3
	JEQ ColisaoCobraBaixo
	CMP R0, R4
	JEQ ColisaoCobraDir

	; --- Verifica auto-colisao movendo para Cima ---
	ColisaoCobraCima:
		LOAD R1, posicaoCadaLetra
		LOADN R4, #40
		SUB R1, R1, R4				; R1 = futura posicao da cabeca (pos - 40)
		LOADN R3, #0
		LOAD R0, pontuacaoAtual
		CMP R3, R0
		JEQ ColisaoProprioCorpoFinal ; Se tamanho do corpo == 0, nao ha auto-colisao
		LOADN R2, #0
		LoopConferirColisaoCorpoCima:
		LOADN R4, #posicaoCadaLetra
		INC R3
		INC R2
		ADD R4, R4, R2				; Aponta para posicaoCadaLetra[R2]
		LOADI R4, R4				; R4 = posicao do segmento R2 do corpo
		CMP R4, R1
		CEQ PintarColisaoCorpo		; Se futura cabeca == segmento, pinta '@' e finaliza o jogo
		CMP R3, R0
		JNE LoopConferirColisaoCorpoCima
		JMP ColisaoProprioCorpoFinal
		
	; --- Verifica auto-colisao movendo para a Esquerda ---
	ColisaoCobraEsq:
		LOAD R1, posicaoCadaLetra
		DEC R1						; R1 = futura posicao da cabeca (pos - 1)
		LOADN R3, #0
		LOAD R0, pontuacaoAtual
		CMP R3, R0
		JEQ ColisaoProprioCorpoFinal
		LOADN R2, #0
		LoopConferirColisaoCorpoEsq:
		LOADN R4, #posicaoCadaLetra
		INC R3
		INC R2
		ADD R4, R4, R2
		LOADI R4, R4
		CMP R4, R1
		CEQ PintarColisaoCorpo		; Colidiu com o proprio corpo -> Game Over
		CMP R3, R0
		JNE LoopConferirColisaoCorpoEsq
		JMP ColisaoProprioCorpoFinal
		
	; --- Verifica auto-colisao movendo para Baixo ---
	ColisaoCobraBaixo:
		LOAD R1, posicaoCadaLetra
		LOADN R4, #40
		ADD R1, R1, R4				; R1 = futura posicao da cabeca (pos + 40)
		LOADN R3, #0
		LOAD R0, pontuacaoAtual
		CMP R3, R0
		JEQ ColisaoProprioCorpoFinal
		LOADN R2, #0
		LoopConferirColisaoCorpoBaixo:
		LOADN R4, #posicaoCadaLetra
		INC R3
		INC R2
		ADD R4, R4, R2
		LOADI R4, R4
		CMP R4, R1
		CEQ PintarColisaoCorpo		; Colidiu com o proprio corpo -> Game Over
		CMP R3, R0
		JNE LoopConferirColisaoCorpoBaixo
		JMP ColisaoProprioCorpoFinal
		
	; --- Verifica auto-colisao movendo para a Direita ---
	ColisaoCobraDir:
		LOAD R1, posicaoCadaLetra
		INC R1						; R1 = futura posicao da cabeca (pos + 1)
		LOADN R3, #0
		LOAD R0, pontuacaoAtual
		CMP R3, R0
		JEQ ColisaoProprioCorpoFinal
		LOADN R2, #0
		LoopConferirColisaoCorpoDir:
		LOADN R4, #posicaoCadaLetra
		INC R3
		INC R2
		ADD R4, R4, R2
		LOADI R4, R4
		CMP R4, R1
		CEQ PintarColisaoCorpo		; Colidiu com o proprio corpo -> Game Over
		CMP R3, R0
		JNE LoopConferirColisaoCorpoDir
		JMP ColisaoProprioCorpoFinal
			
	ColisaoProprioCorpoFinal:
	POP R4
	POP R3
	POP R2
	POP R1
	POP R0
	RTS
	
; Destaca o local exato onde a cobra mordeu o proprio corpo com '@' marrom e encerra
PintarColisaoCorpo:
	PUSH R0
	PUSH R1
	PUSH R2
	PUSH R3
	PUSH R4
		
	LOADN R0, #'@'
	LOADN R2, #256					; Soma 256 (cor marrom) ao caractere '@'
	ADD R0, R0, R2
	OUTCHAR R0, R1					; Imprime '@' na posicao R1 do impacto
	POP R2
	POP R1
	POP R0
	JMP Fim							; Salta para HALT encerrando a partida
	RTS    
    

;********************************************************
;        ROTINAS GRAFICAS DE TELA E CENARIO
;********************************************************

; Preenche todas as 1200 posicoes de video (0 a 1199) com espaco em branco
ApagaTela:
    PUSH R0
    PUSH R1
    PUSH R2
    
    LOADN R0, #' '
    LOADN R1, #0					; Posicao inicial da tela
    LOADN R2, #1200					; Total de celulas da tela (40 x 30)
    
    LoopApagarTela:
    OUTCHAR R0, R1
    INC R1
    CMP R1, R2
    JNE LoopApagarTela
    
    
    
    POP R2
    POP R1
    POP R0
    RTS
    
; Desenha as quatro bordas da arena usando o caractere 'X'
DesenhaBorda:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    LOADN R0, #'X'					; Caractere da parede
    LOADN R1, #0					; Borda esquerda: de 0 ate 1160 pulando de 40 em 40
    LOADN R2, #1160
    LOADN R3, #40
    CALL DesenhaVertical
    LOADN R2, #39					; Borda superior: de 0 ate 39 de 1 em 1
    CALL DesenhaHorizontal
    LOADN R1, #39					; Borda direita: de 39 ate 1199 pulando de 40 em 40
    LOADN R2, #1199
    CALL DesenhaVertical
    LOADN R1, #1160					; Borda inferior: de 1160 ate 1199 de 1 em 1
    LOADN R2, #1199
    CALL DesenhaHorizontal
    POP R3
    POP R2
    POP R1
    POP R0
    RTS

; Sub-rotina auxiliar: desenha coluna vertical de R1 ate R2 somando passo R3 (40)
DesenhaVertical:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    ComecoDesenhaVertical: OUTCHAR R0, R1
    ADD R1, R1, R3
    CMP R1, R2
    JEL ComecoDesenhaVertical		; Continua enquanto R1 <= R2
    POP R3
    POP R2
    POP R1
    POP R0
    RTS

; Sub-rotina auxiliar: desenha linha horizontal de R1 ate R2 somando 1
DesenhaHorizontal:
    PUSH R0
    PUSH R1
    PUSH R2
    ComecoDesenhaHorizontal: OUTCHAR R0, R1
    INC R1
    CMP R1, R2
    JEL ComecoDesenhaHorizontal	; Continua enquanto R1 <= R2
    POP R2
    POP R1
    POP R0
    RTS
    

;********************************************************
;         DECLARACAO DE VARIAVEIS E STRINGS
;********************************************************
frase: string "CHUPA-FEDERUPA-SOMOS-CAASO"			; Frase-alvo de 26 caracteres que forma o corpo da cobra
posicaoFrutaInicial: var #1					; Posicao atual da letra (fruta) ativa na tela
teclaPressionada : var #1					; Ultima direcao valida ('w', 'a', 's' ou 'd')
pontuacaoAtual : var #1						; Quantidade de letras comidas (0 a 26)
corAmarela : var #1						; Armazena offset da cor amarela (2816)
corVermelha : var #1						; Armazena offset da cor vermelha (2304)
dificuldade : var #1						; Fator base do Delay (80, 50 ou 30)
caractereCabeca : var #1					; Caractere da cabeca da cobra ('!')
posicaoCadaLetra : var #27					; Vetor de posicoes: [0] = cabeca, [1..26] = corpo
dificuldadeFrase : string "Selecione uma dificuldade pelo indice"
ufscar : string "1 - UFSCAR"
medio : string "2 - MODERADO"
dificil : string "3 - DIFICIL"
