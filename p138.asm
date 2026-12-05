; =========================================================================
; PROJECT138 — PENTAGON 1024 RASTER POSITION TEST
; Target: ZX Spectrum Pentagon 1024.
;
; IM 2 resets the border to color 0 at each frame interrupt.
; The main loop then emits four fixed border-color markers.
; =========================================================================

        DEVICE  ZXSPECTRUM128
        EMPTYTRD "p138.trd"

        ORG     $8000

ProgramStart:
        DI
        LD      SP,$BFFF

        LD      A,0
        LD      (BorderColor),A
        OUT     ($FE),A

        LD      HL,StartupMessage
PrintStartup:
        LD      A,(HL)
        OR      A
        JR      Z,InstallIM2
        RST     $10
        INC     HL
        JR      PrintStartup

InstallIM2:
        LD      HL,InterruptHandler
        LD      ($81FF),HL
        LD      A,$81
        LD      I,A
        IM      2
        EI

InterruptWait:
        HALT

; Four fixed raster markers, spaced by approximately 16 scanlines.
; The interrupt handler resets the border to color 0 once per frame.
RasterSequence:
        CALL    Delay16Lines
        LD      A,1
        OUT     ($FE),A

        CALL    Delay16Lines
        LD      A,2
        OUT     ($FE),A

        CALL    Delay16Lines
        LD      A,3
        OUT     ($FE),A

        CALL    Delay16Lines
        LD      A,4
        OUT     ($FE),A

        JR      InterruptWait

; Approx. 3567 T-states (about 16 Pentagon scanlines).
; The CALL/RET and following OUT add their own execution time, so
; the four visible bands are nominally, not exactly, 16 lines apart.
Delay16Lines:
        LD      BC,137
Delay16Loop:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,Delay16Loop
        RET

StartupMessage:
        DB      13,13
        DB      "PROJECT138",13
        DB      "PENTAGON 1024",13,13
        DB      "TR-DOS BOOT OK",13
        DB      "IM2 INTERRUPT TEST",13
        DB      "BORDER TOGGLE AT 50 HZ",13
        DB      0

; IM 2 vector for I=$81 and interrupt bus byte FFh.
        ORG     $81FF
        DW      InterruptHandler

        ORG     $8201
InterruptHandler:
        PUSH    AF
        XOR     A
        OUT     ($FE),A
        POP     AF
        EI
        RETI

BorderColor:
        DB      0

ProgramEnd:

; =========================================================================
; TR-DOS BASIC autostart loader.
; Loads P138MAIN.C at 8000h and starts it.
; Keep the disk filename exactly "boot.B" (uppercase extension).
; =========================================================================
        ORG     $B000
CLEAR       EQU $FD
LOAD        EQU $EF
CODE        EQU $AF
REM         EQU $EA
RANDOMIZE   EQU $F9
USR         EQU $C0

basic_loader:
        DB      0,10
        DW      l10_len
l10:    DB      CLEAR, "32767", $0E, $00, $00, $7F, $FF, $00, $0D
l10_len EQU     $-l10

        DB      0,20
        DW      l20_len
l20:    DB      RANDOMIZE, USR, "15619", $0E, $00, $00
        DW      15619
        DB      0, $3A, REM, $3A, "LOAD ", 34, "P138MAIN", 34, " CODE 32768", $0D
l20_len EQU     $-l20

        DB      0,30
        DW      l30_len
l30:    DB      RANDOMIZE, USR, "32768", $0E, $00, $00
        DW      32768
        DB      $0D
l30_len EQU     $-l30

        DB      $80
basic_loader_end:

        SAVETRD "p138.trd","boot.B",basic_loader,basic_loader_end-basic_loader,10
        SAVETRD "p138.trd","P138MAIN.C",$8000,ProgramEnd-$8000

1454