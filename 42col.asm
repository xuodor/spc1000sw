KEYSEN: EQU     0D7AH
NEWCEK: EQU     0DBBH
SAMECK: EQU     0DD1H
NEWFLG: EQU     0DE1H
FLSHGT: EQU     0D3CH
OSRDCH: EQU     0C62H
OSWRCH: EQU     0864H
GMODEF: EQU     1C06H
ACCPRT: EQU     0864H
CURX:   EQU     11EDH
CURY:   EQU     11EEH
CR1:    EQU     0843H
CR2:    EQU     0823H
DISFLG: EQU     11EBH
CONTFG: EQU     2208H
AUTOBK: EQU     148BH
CTRLMQ: EQU     0902H
CURSEQ: EQU     092BH
DEPRT:  EQU     07F3H
LODVEC: EQU     149DH
CVTXIM: EQU     653AH
INPUTF: EQU     06A4H
ASCHL:  EQU     62A8H
GTSTED: EQU     3FC7H
LNOSER: EQU     3F8EH
VDFLNO: EQU     43DCH

CR:     EQU     0DH
LF:     EQU     0AH
BS:     EQU     08H
SPACE:  EQU     20H
CTRLA:  EQU     01H
CTRLE:  EQU     05H
CTRLK:  EQU     0BH
KLEFT:  EQU     1DH
KRIGHT: EQU     1CH

SCOLS:  EQU     42
SROWS:  EQU     24
KEYBUF: EQU     7A4FH

        ORG     0F000H
INIT:
;; GACPRT
        LD      HL,PRSCR
        LD      (08EBH),HL

;; SCREEN entry point
        LD      HL,SCREE
        LD      (2FEEH),HL
        LD      HL,CGINI
        LD      (1BB5H),HL
        LD      HL,LOCAT
        LD      (2FDAH),HL

;; Modify INPUTF
        LD      A,0C3H
        LD      (06A4H),A
        LD      HL,INPUTF42
        LD      (06A5H),HL
;; Modify ASCGET routine
        LD      HL,FLSHGT2
        LD      (0CA8H),HL
        LD      HL,CLS42
        LD      (2F92H),HL

;; OK -> prompt ] or }
        LD      A,0C3H
        LD      (1462H),A
        LD      HL,OK42
        LD      (1463H),HL

;; Always show prompt
        LD      HL,1462H
        LD      (1493H),HL

;; CTRLM?
        LD      A,0CDH
        LD      (CTRLMQ),A
        LD      HL,CTRLMQ42
        LD      (CTRLMQ+1),HL

        LD      HL,EDIT42
        LD      (2F8CH),HL

;; Prevent text mode
        LD      A,6
        LD      (1484H),A
        RET

;;; Returns the VRAM address in
;;; 40x24 mode
ADRCAL42:
        LD      L,0
        LD      A,(CURY)
        LD      H,A
        LD      A,(CURX)
        LD      BC,XDATA
        PUSH    HL
        LD      H,0
        LD      L,A
        ADD     HL,BC
        LD      B,H
        LD      C,L
        POP     HL
        LD      A,(BC)
        LD      B,0
        LD      C,A
        ADD     HL,BC
        LD      B,H
        LD      C,L
        RET

;;; Inverse the char at cur pos
INVCH:
        CALL    ADRCAL42
        LD      A,(CURX)
        AND     3
        OR      A
        JR      NZ,.INVCH1
        LD      E,9

.INVCL0:
        DEC     E
        RET     Z
        IN      A,(C)
        XOR     0FCH
        OUT     (C),A
        CALL    OUTAD
        JR      .INVCL0
.INVCH1:
        CP      1
        JR      NZ,.INVCH2
        LD      E,9
.INVCL1:
        DEC     E
        RET     Z
        IN      A,(C)
        XOR     3
        OUT     (C),A
        INC     BC
        IN      A,(C)
        XOR     0F0H
        OUT     (C),A
        DEC     BC
        CALL    OUTAD
        JR      .INVCL1

.INVCH2:
        CP      2
        JR      NZ,.INVCH3
        LD      E,9
.INVCL2:
        DEC     E
        RET     Z
        IN      A,(C)
        XOR     0FH
        OUT     (C),A
        INC     BC
        IN      A,(C)
        XOR     0C0H
        OUT     (C),A
        DEC     BC
        CALL    OUTAD
        JR      .INVCL2

.INVCH3:
        LD      E,9
.INVCL3:
        DEC     E
        RET     Z
        IN      A,(C)
        XOR     3FH
        OUT     (C),A
        CALL    OUTAD
        JR      .INVCL3

;;; New FLSHGT
FLSHGT2:
        LD      A,(GMODEF)
        CP      5
        JR      Z,.FLSHGT42
        PUSH    DE
        LD      DE,0D57H
        LD      (0CCCH),DE
        POP     DE
        JP      FLSHGT

.FLSHGT42:
        PUSH    BC
        PUSH    DE
        PUSH    HL
        LD      DE,.REPETF
        LD      (0CCCH),DE

        CALL    INVCH
.FLGTLP:
        CALL    KEYSEN
        JR      Z,.FLSHL3
        CALL    NEWCEK
        LD      A,0
        JR      NZ,.FLSHRT
        CALL    SAMECK
        JR      NZ,.FLGTLP
        DEFB    21H
;; Key repeat detect
.REPETF:
        DEFW    200
        DEC     HL
        LD      (.REPETF),HL
        LD      A,H
        OR      L
        JR      NZ,.FLGTLP
        LD      A,1
        JR      .FLSHRT
.FLSHL3:
        CALL    NEWFLG
.FLGTL2:
        CALL    KEYSEN
        JR      Z,.FLGTL2
        XOR     A
.FLSHRT:
        PUSH    AF
        CALL    INVCH
        POP     AF

        POP     HL
        POP     DE
        POP     BC
        RET

;;; New ACCPRT
PRACC:
        PUSH    HL
        PUSH    DE
        PUSH    BC
        PUSH    AF
        CALL    ADRCAL42
        POP     AF
        CP      80H
        JP      NC,RETDA
        SUB     20H
        LD      H,0
        LD      L,A
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,HL
        LD      DE,CHARDAT
        ADD     HL,DE
        LD      A,(CURX)
        AND     3
        CP      1
        JR      Z,.ACCO1
        CP      2
        JP      Z,.ACCO2
        CP      3
        JP      Z,.ACCO3

.ACCO0:
        LD      E,9

.A0LOP:
        DEC     E
        JP      Z,ADDXY
        LD      A,(HL)
        OR      3
        LD      D,A
        IN      A,(C)
        OR      0FCH
        AND     D
        OUT     (C),A
        CALL    OUTAD
        JR      .A0LOP

.ACCO1:
        LD      A,9
.A1LOP:
        DEC     A
        JP      Z,ADDXY
        PUSH    AF
        LD      D,0
        LD      A,(HL)
        LD      E,A
        OR      A
        RL      E
        RL      D
        OR      A
        RL      E
        RL      D
        LD      A,0FCH
        OR      D
        LD      D,A
        LD      A,0FH
        OR      E
        LD      E,A
        PUSH    DE
        IN      D,(C)
        INC     BC
        IN      E,(C)
        DEC     BC
        PUSH    HL
        LD      HL,DATBUF
        LD      (HL),E
        INC     HL
        LD      (HL),D
        POP     HL
        POP     DE
        PUSH    HL
        LD      HL,DATBUF
        LD      A,0F0H
        OR      (HL)
        AND     E
        LD      E,A
        LD      A,3
        INC     HL
        OR      (HL)
        AND     D
        LD      D,A
        POP     HL
        OUT     (C),D
        INC     BC
        OUT     (C),E
        DEC     BC
        CALL    OUTAD
        POP     AF
        JR      .A1LOP
.ACCO2:
        LD      A,9
.A2LOP:
        DEC     A
        JR      Z,ADDXY
        PUSH    AF
        LD      D,0
        LD      E,(HL)
        PUSH    BC
        LD      B,4
.A2RO4:
        OR      A
        RL      E
        RL      D
        DJNZ    .A2RO4
        POP     BC
        LD      A,0F0H
        OR      D
        LD      D,A
        LD      A,3FH
        OR      E
        LD      E,A
        PUSH    DE
        IN      D,(C)
        INC     BC
        IN      E,(C)
        DEC     BC
        PUSH    HL
        LD      HL,DATBUF
        LD      (HL),E
        INC     HL
        LD      (HL),D
        POP     HL
        POP     DE
        PUSH    HL
        LD      HL,DATBUF
        LD      A,0C0H
        OR      (HL)
        AND     E
        LD      E,A
        LD      A,0FH
        INC     HL
        OR      (HL)
        AND     D
        LD      D,A
        POP     HL
        OUT     (C),D
        INC     BC
        OUT     (C),E
        DEC     BC
        CALL    OUTAD
        POP     AF
        JR      .A2LOP
.ACCO3:
        LD      E,9
.A3LOP:
        DEC     E
        JR      Z,ADDXY
        LD      A,(HL)
        OR      A
        RR      A
        RR      A
        OR      0C0H
        LD      D,A
        IN      A,(C)
        OR      3FH
        AND     D
        OUT     (C),A
        CALL    OUTAD
        JR      .A3LOP
OUTAD:
        PUSH    HL
        LD      HL,20H
        ADD     HL,BC
        PUSH    HL
        POP     BC
        POP     HL
        INC     HL
        RET
ADDXY:
        LD      A,(CURX)
        INC     A
        CP      42
        JR      NC,INCYV
        LD      (CURX),A
        JR      RETDA
INCYV:
        XOR     A
        LD      (CURX),A
        LD      A,(CURY)
        INC     A
        CP      18H
        JR      NC,DECYP
        LD      (CURY),A
        JR      RETDA

DECYP:
        XOR     A
        LD      (CURX),A
        LD      A,(STRTY)
        OR      A
        JR      Z, RETDA
        DEC     A
        LD      (STRTY),A
        CALL    UPSCR

RETDA:
        POP     BC
        POP     DE
        POP     HL
        RET

PRSCR:
        CP      5
        JR      Z,REPRA
        CALL    COL32
        CALL    094FH
        RET

REPRA:
        CALL    COL42
        LD      A,B
        CALL    PRACC
        POP     AF
        RET

COL42:
        PUSH    AF
        LD      A,42
        LD      (1C31H),A
        LD      (08FCH),A
        LD      (0B71H),A
        LD      A,24
        LD      (1C3CH),A
        LD      (0B79H),A
        POP     AF
        RET

COL32:
        PUSH    AF
        LD      A,32
        LD      (1C31H),A
        LD      (08FCH),A
        LD      (0B71H),A
        LD      A,16
        LD      (1C3CH),A
        LD      (0B79H),A
        POP     AF
        RET

CTRLM42:
        LD      A,(GMODEF)
        CP      5
        JP      NZ,0B62H
        LD      A,(CURY)
        INC     A
        CP      24
        JR      .CTRLM42N
        CALL    UPSCR
        DEC     A
        LD      (CURY),A
.CTRLM42N:
        XOR     A
        LD      (CURX),A
        RET

CTRLMQ42:
        LD      A,(GMODEF)
        CP      5
        LD      A,H
        JR      Z,.CTRLMS
        CP      16
        RET
.CTRLMS:
        CP      24
        RET     C
;; Forget return
        POP     HL
        CALL    UPSCR
        XOR     A
        LD      (CURX),A
        RET

CLS42:
        LD      A,(GMODEF)
        CP      2
        LD      A,12
        JP      C,ACCPRT
        LD      BC,1800H
        LD      D,0
.CLS42P:
        DEC     BC
        OUT     (C),D
        LD      A,B
        OR      C
        JR      NZ,.CLS42P
        LD      DE,0000H
        LD      (CURX),DE
        RET

OK42:
;; Prompt either ] or }
        CALL    CR1
        LD      A,1
        LD      (DISFLG),A
        LD      B, 5DH
        LD      A,(CONTFG)
        OR      A
        JR      Z,.CONTDS
        LD      B,7DH
.CONTDS:
        LD      A,B
        CALL    ACCPRT
        JP      AUTOBK

SCROL:
        LD      BC,0100H
.SCLO1:
        IN      A,(C)
        DEC     B
        OUT     (C),A
        INC     B
        INC     BC
        LD      A,B
        CP      18H
        JR      NZ,.SCLO1
        LD      BC,17FFH
        LD      A,0
.SCLO2:
        OUT     (C),A
        DEC     C
        JR      NZ,.SCLO2
        OUT     (C),A
        RET

UPSCR:
        LD      A,(GMODEF)
        CP      4
        JP      Z,0991H
        CALL    SCROL
        RET
RETUR:
        LD      A,(GMODEF)
        CP      4
        JP      Z,0B62H
        XOR     A
        LD      (CURX),A
        LD      A,(CURY)
        INC     A
        CP      24
        JR      NC,RETUP
        LD      (11EEH),A
        RET
RETUP:
        CALL    UPSCR
        RET

SCREE:
        PUSH    HL
        LD      HL,RETUR
        LD      (1159H),HL
        LD      HL,UPSCR
        LD      (1169H),HL      ;// SCROLUP in CTRLTB
        LD      HL,CTRLM42
        LD      (1159H),HL      ;// CTRLM
;;; Should restore when back to text mode
        POP     HL
        JP      1B59H

CGINI:
        PUSH    HL
        LD      HL,0B62H
        LD      (1159H),HL
        LD      HL,0991H
        LD      (1169H),HL
        POP     HL
        JP      1BEAH

LOCAT:
        PUSH    AF
        CALL    COL32
        LD      A,(GMODEF)
        CP      5
        CALL    Z,COL42
        POP     AF
        JP      1C25H

;; Print line num
;; A <- # of digits
FIVEPR42:
        PUSH    DE
        LD      DE,KEYBUF
        CALL    ASCHL
        LD      B,5
        LD      H,D
        LD      L,E
.FIVERZ:
        LD      A,(HL)
        CP      30H
        JR      NZ, .FIVEN
        INC     HL
        DJNZ    .FIVERZ
.FIVEN:
        PUSH    BC
        LD      C,B
        LD      B,0
        LDIR
        POP     BC
        LD      A,B
        POP     DE
        RET

;;; New EDIT
EDIT42:
        CALL    GTSTED
        PUSH    DE
        EX      DE,HL
        CALL    LNOSER
        JP      C,VDFLNO
        EX      DE,HL
        POP     HL

        XOR     A
        LD      (DISFLG),A
        LD      (STRTX), A
        LD      A, (CURY)
        LD      (STRTY), A

        CALL    FIVEPR42
        EX      DE,HL
        LD      DE,4
        ADD     HL,DE

        LD      B,A
        LD      DE,KEYBUF
.EDITBF:
        INC     DE
        DJNZ    .EDITBF

        PUSH    AF
;; Space after line num
        LD      A,20H
        LD      (DE),A
        INC     DE
        POP     AF
        INC     A
        LD      (LNPOS),A
        LD      B,A
        CALL    CVTXIM
.EDITLP:
        LD      A,(DE)
        OR      A
        JR      Z,.EDITC
        INC     DE
        INC     B
        JR      .EDITLP
.EDITC:
        LD      A,B
        LD      (LNLEN),A
        LD      DE,KEYBUF
        CALL    DEPRT
        LD      A,(LNPOS)
        CALL    MVCSRP
        JP      AUTOBK

;;; New INPUTF
INPUTF42:
        LD      A, (LNLEN)
        OR      A
;; Check pre-filled buf
        JR      NZ, .INPUTFSK
        LD      A, (CURX)
        LD      (STRTX), A
        LD      A, (CURY)
        LD      (STRTY), A
.INPUTFSK:
        LD      (BUFST), DE
        LD      A, 254
        LD      (LNMAX), A

        PUSH    DE
        PUSH    HL
        LD      H,D
        LD      L,E

.LOOP:
        CALL    OSRDCH
        CP      CR
        JP      Z, .ON_CR
        CP      CTRLA
        JP      Z, .BUFBEG
        CP      CTRLE
        JP      Z, .BUFEND
        CP      CTRLK
        JP      Z, .DELTEND
        CP      KLEFT
        JR      Z, .ON_LEFT
        CP      KRIGHT
        JR      Z, .ON_RIGHT
        CP      BS
        JP      Z, .ON_BS
        CP      SPACE
        JR      C, .LOOP

;; Insert char at LNPOS
        PUSH    AF
        LD      A, (LNLEN)
        LD      B, A
        LD      A, (LNMAX)
        CP      B
;; Buffer full?
        JP      Z, .LOOP
        JP      C, .LOOP

;; Shift buffer
        LD      HL, (BUFST)
        LD      E, B
        LD      D, 0
        ADD     HL, DE
        DEC     HL

        LD      A, (LNPOS)
        LD      C, A
        LD      A, B
        SUB     C
        JP      Z, .WRINS

        LD      B, A
.SRIGHT:
        LD      A, (HL)
        INC     HL
        LD      (HL), A
        DEC     HL
        DEC     HL
        DJNZ    .SRIGHT

.WRINS:
        LD      HL, (BUFST)
        LD      A, (LNPOS)
        LD      E, A
        LD      D, 0
        ADD     HL, DE
        POP     AF
        LD      (HL), A

        LD      A, (LNLEN)
        INC     A
        LD      (LNLEN), A

        LD      A, (LNPOS)
        LD      C, A
        INC     A
        LD      (LNPOS), A

        XOR     A
        LD      (ERLAST),A
        CALL    REDRWC
        JP      .LOOP

.ON_LEFT:
        LD      A, (LNPOS)
        OR      A
;; Already at the start
        JR      Z, .LOOP
        DEC     A
        LD      (LNPOS), A
        CALL    MVCSRP
        JP      .LOOP

.ON_RIGHT:
        LD      A, (LNPOS)
        LD      B, A
        LD      A, (LNLEN)
        CP      B
;; Already at the end
        JP      Z, .LOOP
        JP      C, .LOOP
        LD      A, B
        INC     A
        LD      (LNPOS), A
        CALL    MVCSRP
        JP      .LOOP

.BUFBEG:
        XOR     A
        LD      (LNPOS), A
        CALL    MVCSRP
        JP      .LOOP

.BUFEND:
        LD      A, (LNLEN)
        LD      (LNPOS), A
        CALL    MVCSRP
        JP      .LOOP

.DELTEND:
        LD      A, (LNPOS)
        LD      B, A
        LD      A, (LNLEN)
        CP      B
        JP      C, .LOOP
        JP      Z, .LOOP

        SUB     B
        LD      D, A

        LD      A, B
        LD      (LNLEN), A

        LD      A, (LNPOS)
        CALL    MVCSRP

        LD      B, D
.ERLOP:
        LD      A, SPACE
        CALL    OSWRCH
        DJNZ    .ERLOP

;; Return cursor to LNPOS
        LD      A, (LNPOS)
        CALL    MVCSRP
        JP      .LOOP

.ON_BS:
        LD      A, (LNPOS)
        OR      A
        JP      Z, .LOOP

        DEC     A
        LD      (LNPOS), A
        LD      C, A

;; Shift buf left
        LD      HL, (BUFST)
        LD      E, C
        LD      D, 0
        ADD     HL, DE

        LD      A, (LNLEN)
        DEC     A
        LD      (LNLEN), A
        SUB     C
        JR      Z, .BS_REDRAW

        LD      B, A
.SHIFT_LEFT:
        INC     HL
        LD      A, (HL)
        DEC     HL
        LD      (HL), A
        INC     HL
        DJNZ    .SHIFT_LEFT

.BS_REDRAW:
        LD      A,1
        LD      (ERLAST),A
        CALL    REDRWC
        JP      .LOOP

.ON_CR:
;; Put 0DH, 00H
        LD      HL, (BUFST)
        LD      A, (LNLEN)
        LD      E, A
        LD      D, 0
        ADD     HL, DE
        LD      (HL), CR
;; Move cursor to the end
        LD      A, (LNLEN)
        CALL    MVCSRP
        LD      A, CR
        CALL    OSWRCH

        XOR     A
        LD      (LNPOS), A
        LD      (LNLEN), A

        POP     HL
        POP     DE
        RET

;;; Move cursor to cur pos
MVCSRP:
        PUSH    AF
        PUSH    BC
        PUSH    DE
        PUSH    HL

        LD      L, A
        LD      H, 0
        LD      A, (STRTX)
        LD      E, A
        LD      D, 0
        ADD     HL, DE

        LD      D, 0
        LD      BC, SCOLS

.DVLP:
        OR      A
        SBC     HL, BC
        JR      C, .REMBC
        INC     D
        JR      .DVLP

.REMBC:
        ADD     HL, BC
        LD      A, L
        LD      (CURX), A

        LD      A, (STRTY)
        ADD     A, D
        CP      SROWS
        JR      C, .MVSETY
        LD      A, SROWS - 1
.MVSETY:
        LD      (CURY), A

        POP     HL
        POP     DE
        POP     BC
        POP     AF
        RET

REDRWC:
        LD      A, C
        CALL    MVCSRP

        LD      A, (LNLEN)
        SUB     C
        JR      C, .DTAIL
        JR      Z, .ERLCH
        LD      B, A

        LD      HL, (BUFST)
        LD      E, C
        LD      D, 0
        ADD     HL, DE

.PRLOP:
        LD      A, (HL)
        CALL    OSWRCH
        INC     HL
        DJNZ    .PRLOP

.ERLCH:
        LD      A, (ERLAST)
        OR      A
        JR      Z, .DTAIL
        LD      A, SPACE
        CALL    OSWRCH

.DTAIL:
        LD      A, (LNPOS)
        CALL    MVCSRP
        RET

BUFST:  DEFW    0
LNMAX:  DEFB    0
LNLEN:  DEFB    0
LNPOS:  DEFB    0
STRTX:  DEFB    0
STRTY:  DEFB    0
ERLAST: DEFB    0
DATBUF: DEFW    0

;; Xoffset per column
XDATA:
        DEFB    0,0,1,2,3,3,4,5
        DEFB    6,6,7,8,9,9,10
        DEFB    11,12,12,13
        DEFB    14,15,15,16
        DEFB    17,18,18,19
        DEFB    20,21,21,22
        DEFB    23,24,24,25
        DEFB    26,27,27,28
        DEFB    29,30,30
;;; Font
CHARDAT:
        DEFB    00H, 00H, 00H, 00H, 00H, 00H, 00H, 00H
        DEFB    10H, 10H, 10H, 10H, 10H, 00H, 10H, 00H
        DEFB    28H, 28H, 28H, 00H, 00H, 00H, 00H, 00H
        DEFB    00H, 28H, 7CH, 28H, 7CH, 28H, 00H, 00H
        DEFB    10H, 3CH, 50H, 38H, 14H, 78H, 10H, 00H
        DEFB    64H, 64H, 08H, 10H, 20H, 4CH, 4CH, 00H
        DEFB    20H, 50H, 50H, 20H, 54H, 48H, 34H, 00H
        DEFB    10H, 10H, 20H, 00H, 00H, 00H, 00H, 00H
        DEFB    08H, 10H, 20H, 20H, 20H, 10H, 08H, 00H
        DEFB    40H, 20H, 10H, 10H, 10H, 20H, 40H, 00H
        DEFB    00H, 10H, 54H, 38H, 54H, 10H, 00H, 00H
        DEFB    00H, 10H, 10H, 7CH, 10H, 10H, 00H, 00H
        DEFB    00H, 00H, 00H, 00H, 10H, 10H, 20H, 00H
        DEFB    00H, 00H, 00H, 7CH, 00H, 00H, 00H, 00H
        DEFB    00H, 00H, 00H, 00H, 00H, 00H, 20H, 00H
        DEFB    04H, 08H, 08H, 10H, 20H, 20H, 40H, 00H
        DEFB    38H, 44H, 4CH, 54H, 64H, 44H, 38H, 00H
        DEFB    10H, 30H, 10H, 10H, 10H, 10H, 38H, 00H
        DEFB    38H, 44H, 04H, 08H, 10H, 20H, 7CH, 00H
        DEFB    38H, 44H, 04H, 38H, 04H, 44H, 38H, 00H
        DEFB    08H, 18H, 28H, 48H, 7CH, 08H, 08H, 00H
        DEFB    7CH, 40H, 78H, 04H, 04H, 04H, 78H, 00H
        DEFB    38H, 44H, 40H, 78H, 44H, 44H, 38H, 00H
        DEFB    7CH, 44H, 04H, 08H, 10H, 10H, 10H, 00H
        DEFB    38H, 44H, 44H, 38H, 44H, 44H, 38H, 00H
        DEFB    38H, 44H, 44H, 3CH, 04H, 44H, 38H, 00H
        DEFB    00H, 00H, 10H, 00H, 00H, 10H, 00H, 00H
        DEFB    00H, 00H, 10H, 00H, 00H, 10H, 20H, 00H
        DEFB    04H, 08H, 10H, 20H, 10H, 08H, 04H, 00H
        DEFB    00H, 00H, 7CH, 00H, 7CH, 00H, 00H, 00H
        DEFB    40H, 20H, 10H, 08H, 10H, 20H, 40H, 00H
        DEFB    38H, 44H, 04H, 08H, 10H, 00H, 10H, 00H
        DEFB    38H, 44H, 54H, 54H, 58H, 40H, 3CH, 00H
        DEFB    10H, 28H, 44H, 7CH, 44H, 44H, 44H, 00H
        DEFB    78H, 44H, 44H, 78H, 44H, 44H, 78H, 00H
        DEFB    38H, 44H, 40H, 40H, 40H, 44H, 38H, 00H
        DEFB    78H, 44H, 44H, 44H, 44H, 44H, 78H, 00H
        DEFB    7CH, 40H, 40H, 78H, 40H, 40H, 7CH, 00H
        DEFB    7CH, 40H, 40H, 78H, 40H, 40H, 40H, 00H
        DEFB    38H, 44H, 40H, 4CH, 44H, 44H, 38H, 00H
        DEFB    44H, 44H, 44H, 7CH, 44H, 44H, 44H, 00H
        DEFB    38H, 10H, 10H, 10H, 10H, 10H, 38H, 00H
        DEFB    1CH, 08H, 08H, 08H, 08H, 48H, 30H, 00H
        DEFB    44H, 48H, 50H, 60H, 50H, 48H, 44H, 00H
        DEFB    40H, 40H, 40H, 40H, 40H, 40H, 7CH, 00H
        DEFB    44H, 6CH, 54H, 54H, 44H, 44H, 44H, 00H
        DEFB    44H, 64H, 64H, 54H, 4CH, 4CH, 44H, 00H
        DEFB    38H, 44H, 44H, 44H, 44H, 44H, 38H, 00H
        DEFB    78H, 44H, 44H, 78H, 40H, 40H, 40H, 00H
        DEFB    38H, 44H, 44H, 44H, 54H, 48H, 34H, 00H
        DEFB    78H, 44H, 44H, 78H, 50H, 48H, 44H, 00H
        DEFB    38H, 44H, 40H, 38H, 04H, 44H, 38H, 00H
        DEFB    7CH, 10H, 10H, 10H, 10H, 10H, 10H, 00H
        DEFB    44H, 44H, 44H, 44H, 44H, 44H, 38H, 00H
        DEFB    44H, 44H, 44H, 44H, 44H, 28H, 10H, 00H
        DEFB    44H, 44H, 44H, 54H, 54H, 54H, 28H, 00H
        DEFB    44H, 44H, 28H, 10H, 28H, 44H, 44H, 00H
        DEFB    44H, 44H, 28H, 10H, 10H, 10H, 10H, 00H
        DEFB    7CH, 04H, 08H, 10H, 20H, 40H, 7CH, 00H
        DEFB    38H, 20H, 20H, 20H, 20H, 20H, 38H, 00H
        DEFB    40H, 20H, 20H, 10H, 08H, 08H, 04H, 00H
        DEFB    70H, 10H, 10H, 10H, 10H, 10H, 70H, 00H
        DEFB    10H, 38H, 54H, 10H, 10H, 10H, 10H, 00H
        DEFB    00H, 10H, 20H, 7CH, 20H, 10H, 00H, 00H
        DEFB    20H, 10H, 08H, 00H, 00H, 00H, 00H, 00H
        DEFB    00H, 00H, 70H, 08H, 38H, 48H, 3CH, 00H
        DEFB    40H, 40H, 40H, 78H, 44H, 44H, 78H, 00H
        DEFB    00H, 00H, 38H, 44H, 40H, 44H, 38H, 00H
        DEFB    04H, 04H, 04H, 3CH, 44H, 44H, 3CH, 00H
        DEFB    00H, 00H, 38H, 44H, 7CH, 40H, 3CH, 00H
        DEFB    18H, 20H, 20H, 70H, 20H, 20H, 20H, 00H
        DEFB    00H, 00H, 38H, 44H, 44H, 3CH, 04H, 78H
        DEFB    40H, 40H, 40H, 78H, 44H, 44H, 44H, 00H
        DEFB    00H, 10H, 00H, 10H, 10H, 10H, 10H, 00H
        DEFB    00H, 08H, 00H, 08H, 08H, 08H, 48H, 30H
        DEFB    40H, 40H, 48H, 50H, 60H, 50H, 48H, 00H
        DEFB    20H, 20H, 20H, 20H, 20H, 20H, 20H, 00H
        DEFB    00H, 00H, 68H, 54H, 54H, 54H, 54H, 00H
        DEFB    00H, 00H, 70H, 48H, 48H, 48H, 48H, 00H
        DEFB    00H, 00H, 38H, 44H, 44H, 44H, 38H, 00H
        DEFB    00H, 00H, 70H, 48H, 48H, 70H, 40H, 40H
        DEFB    00H, 00H, 38H, 48H, 48H, 38H, 08H, 08H
        DEFB    00H, 00H, 58H, 60H, 40H, 40H, 40H, 00H
        DEFB    00H, 00H, 3CH, 40H, 38H, 04H, 78H, 00H
        DEFB    00H, 20H, 20H, 70H, 20H, 24H, 18H, 00H
        DEFB    00H, 00H, 44H, 44H, 44H, 4CH, 34H, 00H
        DEFB    00H, 00H, 44H, 44H, 44H, 28H, 10H, 00H
        DEFB    00H, 00H, 54H, 54H, 54H, 54H, 28H, 00H
        DEFB    00H, 00H, 44H, 28H, 10H, 28H, 44H, 00H
        DEFB    00H, 00H, 44H, 44H, 44H, 3CH, 04H, 78H
        DEFB    00H, 00H, 7CH, 08H, 10H, 20H, 7CH, 00H
        DEFB    18H, 20H, 20H, 40H, 20H, 20H, 18H, 00H
        DEFB    00H, 00H, 54H, 7CH, 54H, 28H, 00H, 00H
        DEFB    60H, 10H, 10H, 08H, 10H, 10H, 60H, 00H
        DEFB    00H, 00H, 00H, 30H, 4CH, 00H, 00H, 00H
        DEFB    00H, 00H, 7CH, 28H, 28H, 28H, 00H, 00H

        END
