; =========================================================================
; PROJECT138 — PENTAGON 1024 RASTER POSITION TEST
; Target: ZX Spectrum Pentagon 1024.
;
; At each IM 2 interrupt the border becomes purple (color 3).
; After a fixed delay the border becomes green (color 4).
; This produces a narrow purple band at the top, followed by green.
; =========================================================================

        DEVICE  ZXSPECTRUM128
        EMPTYTRD "p138.trd"

        ORG     $8000

ProgramStart:
        DI
        LD      SP,$BFFF

        LD      A,4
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
        JR      InterruptWait

StartupMessage:
        DB      13,13
        DB      "PROJECT138",13
        DB      "PENTAGON 1024",13,13
        DB      "TR-DOS BOOT OK",13
        DB      "INT-TO-RASTER TEST",13
        DB      "PURPLE THEN GREEN",13
        DB      0

; IM 2 vector for I=$81 and interrupt bus byte FFh.
        ORG     $81FF
        DW      InterruptHandler

        ORG     $8201
InterruptHandler:
        PUSH    AF
        PUSH    BC
        PUSH    DE
        PUSH    HL

        ; Start the frame marker in purple.
        LD      A,3
        OUT     ($FE),A

        ; Variable delay. One loop iteration is approximately 26 T-states.
        LD      BC,(RasterDelay)
PurpleDelay:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,PurpleDelay

        ; Continue with green for the rest of the frame.
        LD      A,4
        OUT     ($FE),A

        ; Advance by 8 counts. Keep the incremented value intact
        ; unless it reaches the upper limit (750).
        LD      HL,(RasterDelay)
        LD      DE,8
        ADD     HL,DE
        LD      A,H
        CP      2
        JP      NZ,StoreRasterDelay
        LD      A,L
        CP      $EE             ; 750 decimal
        JP      C,StoreRasterDelay
        LD      HL,686

StoreRasterDelay:
        LD      (RasterDelay),HL

        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RETI

RasterDelay:
        DW      686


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