MenuInicial:
	LOADN R1, #0
	LOADN R3, #162
	LoopPrintDificuldade:
	LOADN R0, #dificuldadeFrase
	ADD R0, R0, R1
	LOADI R2, R0
	OUTCHAR R2, R3
	INC R3
	INC R1
	LOADN R2, #199
	CMP R2, R3
	JNE LoopPrintDificuldade
	
	LOADN R1, #0
	LOADN R3, #282
	LoopPrintUfscar:
	LOADN R0, #ufscar
	ADD R0, R0, R1
	LOADI R2, R0
	OUTCHAR R2, R3
	INC R3
	INC R1
	LOADN R2, #292
	CMP R2, R3
	JNE LoopPrintUfscar
	
	LOADN R1, #0
	LOADN R3, #362
	LoopPrintMedio:
	LOADN R0, #medio
	ADD R0, R0, R1
	LOADI R2, R0
	OUTCHAR R2, R3
	INC R3
	INC R1
	LOADN R2, #374
	CMP R2, R3
	JNE LoopPrintMedio
	
	LOADN R1, #0
	LOADN R3, #442
	LoopPrintDificil:
	LOADN R0, #dificil
	ADD R0, R0, R1
	LOADI R2, R0
	OUTCHAR R2, R3
	INC R3
	INC R1
	LOADN R2, #453
	CMP R2, R3
	JNE LoopPrintDificil
	
	LoopSeletorDificuldade:
	INCHAR R0
	LOADN R1, #'1'
	CMP R0, R1
	JEQ Avancar
	LOADN R1, #'2'
	CMP R0, R1
	JEQ Avancar
	LOADN R1, #'3'
	CMP R0, R1
	JEQ Avancar
	JMP LoopSeletorDificuldade
	
Avancar:
	LOADN R1, #'1'
	CMP R0, R1
	JNE Avancar2
	LOADN R0, #80
	STORE dificuldade, R0
	JEQ IniciarJogo
	Avancar2:
	LOADN R1, #'2'
	CMP R0, R1
	JNE Avancar3
	LOADN R0, #50
	STORE dificuldade, R0
	JEQ IniciarJogo
	Avancar3:
	LOADN R1, #'3'
	CMP R0, R1
	LOADN R0, #30
	STORE dificuldade, R0
	
IniciarJogo:
CALL ApagaTela
CALL DesenhaBorda
LOADN R0, #2304
STORE corVermelha, R0
LOADN R0, #2816
STORE corAmarela, R0
LOADN R0, #'!'
LOADN R1, #621
STORE caractereCabeca, R0
STORE posicaoCadaLetra, R1
OUTCHAR R0, R1
LOADN R1, #frase
LOADI R0, R1
LOADN R1, #247
LOADN R2, #512
ADD R0, R0, R2
OUTCHAR R0, R1
STORE posicaoFrutaInicial, R1
LOADN R0, #0
STORE pontuacaoAtual, R0 ; GUARDA A PONTUACAO
LOADN R5, #0


LoopJogo:
    INCHAR R1
    LOADN R2, #255
    CMP R1, R2
    JEQ Pulo
        
    LOADN R6, #'w'
    CMP R1, R6
    JNE PuloSeg1
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaCima
    LOAD R3, teclaPressionada
    LOADN R6, #'s'
    CMP R3, R6
    JEQ Pulo
    TravaCima:
    STORE teclaPressionada, R1
    JMP Pulo
    
    PuloSeg1:
    LOADN R6, #'s'
    CMP R1, R6
    JNE PuloSeg2
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaBaixo
    LOAD R3, teclaPressionada
    LOADN R6, #'w'
    CMP R3, R6
    JEQ Pulo
    TravaBaixo:
    STORE teclaPressionada, R1
    JMP Pulo
    
    PuloSeg2:
    LOADN R6, #'d'
    CMP R1, R6
    JNE PuloSeg3
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaDir
    LOAD R3, teclaPressionada
    LOADN R6, #'a'
    CMP R3, R6
    JEQ Pulo
    TravaDir:
    STORE teclaPressionada, R1
    JMP Pulo
    
    PuloSeg3:
    LOADN R6, #'a'
    CMP R1, R6
    JNE Pulo
    LOAD R6, pontuacaoAtual
    LOADN R3, #0
    CMP R3, R6
    JEQ TravaEsq
    LOAD R3, teclaPressionada
    LOADN R6, #'d'
    CMP R3, R6
    JEQ Pulo
    TravaEsq:
    STORE teclaPressionada, R1
    JMP Pulo
    
    Pulo:
    
    LOAD R7, teclaPressionada
    LOADN R6, #'w'
    CMP R7, R6
    CEQ MoveCobraCima
    LOADN R6, #'a'
    CMP R7, R6
    CEQ MoveCobraEsq
    LOADN R6, #'s'
    CMP R7, R6
    CEQ MoveCobraBaixo
    LOADN R6, #'d'
    CMP R7, R6
    CEQ MoveCobraDir
    
    LOADN R6, #1118
    MOD R5, R5, R6
    INC R5
    CALL PrintCorpo
    CALL Delay
    LOAD R0, pontuacaoAtual
    LOADN R3, #26
    CMP R0, R3
    JNE LoopJogo
Fim:
HALT
MoveCobraCima:
    PUSH R0
    PUSH R2
    PUSH R1
    
    CALL AtualizaCorpo
    LOADN R0, #'w'
    CALL ConferirColisao
    LOAD R0, caractereCabeca
    LOADN R2, #40
    LOAD R1, posicaoCadaLetra
    SUB R1, R1, R2
    OUTCHAR R0, R1
    STORE posicaoCadaLetra, R1
    LOADN R0, #' '
    ADD R1, R1, R2
    OUTCHAR R0, R1
    LOADN R1, #'w'
    STORE teclaPressionada, R1
    LOAD R7, teclaPressionada
    
    FinalMoveCobraCima:
    POP R1
    POP R2
    POP R0
    RTS
MoveCobraBaixo:
    PUSH R0
    PUSH R1
    PUSH R2
    CALL AtualizaCorpo
    LOADN R0, #'s'
    CALL ConferirColisao
    LOAD R0, caractereCabeca
    LOADN R2, #40
    LOAD R1, posicaoCadaLetra
    ADD R1, R1, R2
    OUTCHAR R0, R1
    STORE posicaoCadaLetra, R1
    LOADN R0, #' '
    SUB R1, R1, R2
    OUTCHAR R0, R1
    POP R2
    POP R1
    POP R0
    RTS
MoveCobraDir:
    PUSH R0
    PUSH R1
    CALL AtualizaCorpo
    LOADN R0, #'d'
    CALL ConferirColisao
    LOAD R0, caractereCabeca
    LOAD R1, posicaoCadaLetra
    INC R1
    OUTCHAR R0, R1
    STORE posicaoCadaLetra, R1
    LOADN R0, #' '
    DEC R1
    OUTCHAR R0, R1
    POP R1
    POP R0
    RTS
MoveCobraEsq:
    PUSH R0
    PUSH R1
    CALL AtualizaCorpo
    LOADN R0, #'a'
    CALL ConferirColisao
    LOAD R0, caractereCabeca
    LOAD R1, posicaoCadaLetra
    DEC R1
    OUTCHAR R0, R1
    STORE posicaoCadaLetra, R1
    LOADN R0, #' '
    INC R1
    OUTCHAR R0, R1
    POP R1
    POP R0
    RTS

ConferirColisao:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    PUSH R4
    PUSH R6
    PUSH R6
    PUSH R7
	
	LOADN R1, #'w'
	LOADN R2, #'a'
	LOADN R3, #'s'
	LOADN R4, #'d'
	
	CMP R0, R1
	JEQ ColisaoCima
	CMP R0, R2
	JEQ ColisaoEsq
	CMP R0, R3
	JEQ ColisaoBaixo
	CMP R0, R4
	JEQ ColisaoDir
	
	ColisaoCima:
	    LOAD R1, posicaoCadaLetra
  	  	LOADN R2, #40
    	SUB R1, R1, R2
    	CMP R1, R2
   		
    	CLE GameOver
    	CALL ColisaoProprioCorpo
    	LOAD R1, posicaoCadaLetra
    	LOAD R2, posicaoFrutaInicial
    	LOADN R3, #40
    	SUB R1, R1, R3
    	CMP R1, R2
    	CEQ Pontuacao    	
    	JMP FinalColisoes
	
	ColisaoEsq:
		LOAD R1, posicaoCadaLetra
    	LOADN R2, #1
    	SUB R1, R1, R2
    	LOADN R2, #40
    	MOD R1, R1, R2
    	LOADN R2, #0
    	CMP R1, R2
    	
    	CEQ GameOver
    	CALL ColisaoProprioCorpo
    	LOAD R1, posicaoCadaLetra
    	LOAD R2, posicaoFrutaInicial
    	DEC R1
    	CMP R1, R2
    	CEQ Pontuacao
    	JMP FinalColisoes
	
	ColisaoBaixo:
		LOAD R1, posicaoCadaLetra
		LOADN R2, #40
		ADD R1, R1, R2
		LOADN R2, #1160
		CMP R1, R2
		
		CGR GameOver
		CALL ColisaoProprioCorpo
		LOAD R1, posicaoCadaLetra
		LOAD R2, posicaoFrutaInicial
		LOADN R3, #40
		ADD R1, R1, R3
		CMP R1, R2
		CEQ Pontuacao
    	JMP FinalColisoes
	
	ColisaoDir:
		LOAD R1, posicaoCadaLetra
		LOADN R2, #1
		ADD R1, R1, R2
		LOADN R2, #40
		MOD R1, R1, R2
		LOADN R2, #39
		CMP R1, R2
		
		CEQ GameOver
		CALL ColisaoProprioCorpo
		LOAD R1, posicaoCadaLetra
		LOAD R2, posicaoFrutaInicial
		INC R1
		CMP R1, R2
		CEQ Pontuacao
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

GameOver:
    PUSH R0
    PUSH R1
    PUSH R2
    JMP CondicoesGameOver
    CimaGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #40
        SUB R1, R1, R0
        LOADN R0, #'X'
        LOADN R2, #2304
        ADD R0, R0, R2
        OUTCHAR R0, R1
        JMP SaidaGameOver
    BaixoGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #40
        ADD R1, R1, R0
        LOADN R0, #'X'
        LOADN R2, #2304
        ADD R0, R0, R2
        OUTCHAR R0, R1
        JMP SaidaGameOver
    EsqGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #1
        SUB R1, R1, R0
        LOADN R0, #'X'
        LOADN R2, #2304
        ADD R0, R0, R2
        OUTCHAR R0, R1
        JMP SaidaGameOver
    DirGameOver:
        LOAD R1, posicaoCadaLetra
        LOADN R0, #1
        ADD R1, R1, R0
        LOADN R0, #'X'
        LOADN R2, #2304
        ADD R0, R0, R2
        OUTCHAR R0, R1
        JMP SaidaGameOver
    CondicoesGameOver:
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
    JMP Fim
    RTS
Pontuacao:
    PUSH R0
    PUSH R1
    LOAD R0, pontuacaoAtual
    INC R0
    STORE pontuacaoAtual, R0
    LOADN R1, #26
    CMP R0, R1
    CNE SpawnAleatorioLetra
    POP R1
    POP R0
    RTS
    
SpawnAleatorioLetra:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    PUSH R4
    PUSH R6
    
    LOADN R0, #frase
    LOAD R1, pontuacaoAtual
    ADD R0, R0, R1
    STORE pontuacaoAtual, R1
    LOADI R1, R0
    LOADN R2, #512
    ADD R0, R1, R2
    LOAD R1, posicaoFrutaInicial
Aleatoriedade:LOADN R2, #1159
    ADD R1, R1, R5
    MOD R1, R1, R2
    LOADN R2, #40
    CMP R1, R2
    JLE Aleatoriedade
    LOADN R2, #40
    MOD R3, R1, R2
    LOADN R2, #0
    CMP R2, R3
    JEQ Aleatoriedade
    LOADN R2, #40
    MOD R3, R1, R2
    LOADN R2, #39
    CMP R2, R3
    JEQ Aleatoriedade
    
    LOAD R4, pontuacaoAtual
    LOADN R2, #0
    CMP R4, R2
    JEQ PularLoopCorpo
    LOADN R3, #posicaoCadaLetra
    LoopLoopLoop:
    DEC R4
    LOADI R6, R3
    CMP R6, R1
    JEQ Aleatoriedade
    INC R3
    CMP R2, R4
    JNE LoopLoopLoop 
    
    PularLoopCorpo:
    OUTCHAR R0, R1
    STORE posicaoFrutaInicial, R1
    POP R6
    POP R4
    POP R3
    POP R2
    POP R1
    POP R0
    RTS
    
Delay:
	PUSH R7
    PUSH R6
    PUSH R2
    PUSH R4
    LOAD R2, pontuacaoAtual
    LOAD R4, dificuldade
    SUB R4, R4, R2
    LOADN R2, #60000
    LOADN R7, #0
    LoopExternoDelay: LOADN R6, #0
    LoopInternoDelay:INC R6
    CMP R6, R2
    JNE LoopInternoDelay
    INC R7
    CMP R7, R4
    JNE LoopExternoDelay
    POP R4
    POP R2
    POP R6
    POP R7
    RTS

AtualizaCorpo:
	PUSH R0
	PUSH R1
	PUSH R2
	PUSH R3
	PUSH R4
	PUSH R6
	
	LOADN R4, #0
	LOADN R0, #26
	LoopPosicoes:
	LOADN R1, #posicaoCadaLetra
	ADD R6, R1, R0 ; Somei 26 no vetor, agora R1 está no final do vetor
	DEC R0
	ADD R2, R1, R0 ; Somei 25 no vetor, agora R2 está na posição anterior ao final
	LOADI R3, R2
	STOREI R6, R3
	CMP R0, R4
	JNE LoopPosicoes
	
	POP R6
	POP R4
	POP R3
	POP R2
	POP R1
	POP R0
	RTS
	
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
	JEQ FinalPrintCorpo
	
	LoopPrintCorpo:
	LOAD R4, pontuacaoAtual
	LOADN R2, #posicaoCadaLetra
	LOADN R3, #frase
	ADD R2, R2, R0 ; R2 é um endereço que guarda a poição de uma letra i
	DEC R0
	ADD R3, R3, R1 ; R3 é um endereço que guarda a letra i
	LOADI R2, R2 ; R2 agora guarda o conteúdo que estava no endereço que guardava
	LOADI R3, R3 ; R3 agora guarda o conteúdo que estava no endereço que guardava
	
	LOADN R6, #6
	CMP R1, R6
	JLE OutcharCorpo
	LOADN R6, #13
	CMP R1, R6
	JGR CompararComCAASO
	LOAD R6, corVermelha
	ADD R3, R3, R6
	
	
	CompararComCAASO:
	LOADN R6, #21
	CMP R1, R6
	JLE OutcharCorpo
	LOAD R6, corAmarela
	ADD R3, R3, R6
	
	OutcharCorpo:
	INC R1
	OUTCHAR R3, R2
	CMP R1, R4
	JNE LoopPrintCorpo
	
	LOADN R0, #26
	CMP R0, R4
	JEQ FinalPrintCorpo
	LOADN R1, #' '
	LOADN R2, #posicaoCadaLetra
	ADD R2, R2, R4
	INC R2
	LOADI R2, R2
	OUTCHAR R1, R2
	
	FinalPrintCorpo:	
	POP R6
	POP R4
	POP R3
	POP R2
	POP R1
	POP R0
	RTS
	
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

	ColisaoCobraCima:
		LOAD R1, posicaoCadaLetra
		LOADN R4, #40
		SUB R1, R1, R4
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
		CEQ PintarColisaoCorpo
		CMP R3, R0
		JNE LoopConferirColisaoCorpoEsq
		JMP ColisaoProprioCorpoFinal
		
	ColisaoCobraEsq:
		LOAD R1, posicaoCadaLetra
		DEC R1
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
		CEQ PintarColisaoCorpo
		CMP R3, R0
		JNE LoopConferirColisaoCorpoEsq
		JMP ColisaoProprioCorpoFinal
		
	ColisaoCobraBaixo:
		LOAD R1, posicaoCadaLetra
		LOADN R4, #40
		ADD R1, R1, R4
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
		CEQ PintarColisaoCorpo
		CMP R3, R0
		JNE LoopConferirColisaoCorpoEsq
		JMP ColisaoProprioCorpoFinal
		
	ColisaoCobraDir:
		LOAD R1, posicaoCadaLetra
		INC R1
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
		CEQ PintarColisaoCorpo
		CMP R3, R0
		JNE LoopConferirColisaoCorpoEsq
		JMP ColisaoProprioCorpoFinal
			
	ColisaoProprioCorpoFinal:
	POP R4
	POP R3
	POP R2
	POP R1
	POP R0
	RTS
	
PintarColisaoCorpo:
	PUSH R0
	PUSH R1
	PUSH R2
	PUSH R3
	PUSH R4
		
	LOADN R0, #'@'
	LOADN R2, #256
	ADD R0, R0, R2
	OUTCHAR R0, R1
	POP R2
	POP R1
	POP R0
	JMP Fim
	RTS    
    
ApagaTela:
    PUSH R0
    PUSH R1
    PUSH R2
    
    LOADN R0, #' '
    LOADN R1, #0
    LOADN R2, #1200
    
    LoopApagarTela:
    OUTCHAR R0, R1
    INC R1
    CMP R1, R2
    JNE LoopApagarTela
    
    
    
    POP R2
    POP R1
    POP R0
    RTS
    
DesenhaBorda:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    LOADN R0, #'X'
    LOADN R1, #0
    LOADN R2, #1160
    LOADN R3, #40
    CALL DesenhaVertical
    LOADN R2, #39
    CALL DesenhaHorizontal
    LOADN R1, #39
    LOADN R2, #1199
    CALL DesenhaVertical
    LOADN R1, #1160
    LOADN R2, #1199
    CALL DesenhaHorizontal
    POP R3
    POP R2
    POP R1
    POP R0
    RTS
DesenhaVertical:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    ComecoDesenhaVertical: OUTCHAR R0, R1
    ADD R1, R1, R3
    CMP R1, R2
    JEL ComecoDesenhaVertical
    POP R3
    POP R2
    POP R1
    POP R0
    RTS
DesenhaHorizontal:
    PUSH R0
    PUSH R1
    PUSH R2
    ComecoDesenhaHorizontal: OUTCHAR R0, R1
    INC R1
    CMP R1, R2
    JEL ComecoDesenhaHorizontal
    POP R2
    POP R1
    POP R0
    RTS
    

frase: string "CHUPA-FEDERUPA-SOMOS-CAASO"
posicaoFrutaInicial: var #1
teclaPressionada : var #1
pontuacaoAtual : var #1
corAmarela : var #1
corVermelha : var #1
dificuldade : var #1
caractereCabeca : var #1
posicaoCadaLetra : var #27
dificuldadeFrase : string "Selecione uma dificuldade pelo indice"
ufscar : string "1 - UFSCAR"
medio : string "2 - MODERADO"
dificil : string "3 - DIFICIL"
