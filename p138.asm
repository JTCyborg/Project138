; =========================================================================
; PROJECT138 — PENTAGON 1024 STARTUP / RASTER TEST SKELETON
; TR-DOS boot.B loads P138MAIN.C to 8000h and starts it.
; Target: ZX Spectrum Pentagon 1024.
; =========================================================================

        DEVICE  ZXSPECTRUM128
        EMPTYTRD "p138.trd"

        ORG     $8000

ProgramStart:
        DI
        LD      SP,$BFFF

        ; A visible startup marker, without relying on Pentagon-specific ports.
        LD      A,2
        OUT     ($FE),A

        LD      HL,StartupMessage
PrintStartup:
        LD      A,(HL)
        OR      A
        JR      Z,StartupIdle
        RST     $10
        INC     HL
        JR      PrintStartup

StartupIdle:
        EI
        HALT
        JR      StartupIdle

StartupMessage:
        DB      13,13
        DB      "PROJECT138",13
        DB      "PENTAGON 1024",13,13
        DB      "TR-DOS BOOT OK",13
        DB      "RASTER ENGINE: NOT STARTED",13
        DB      0

ProgramEnd:

; =========================================================================
; TR-DOS BASIC autostart loader.
; boot.B is the TR-DOS type-B autostart file. It loads the separate
; machine-code file and transfers control to 8000h.
; =========================================================================
        ORG     $B000
CLEAR       EQU     $FD
LOAD        EQU     $EF
CODE        EQU     $AF
REM         EQU     $EA
RANDOMIZE   EQU     $F9
USR         EQU     $C0

basic_loader:
        DB      0,10
        DW      line10_len
line10:
        DB      CLEAR,"32767"
        DB      $0E,$00,$00,$7F,$FF,$00
        DB      $0D
line10_len EQU $-line10

        DB      0,20
        DW      line20_len
line20:
        DB      RANDOMIZE,USR,"15619"
        DB      $0E,$00,$00
        DW      15619
        DB      $3A,REM,$3A
        DB      "LOAD ",34,"P138MAIN",34," CODE 32768"
        DB      $0D
line20_len EQU $-line20

        DB      0,30
        DW      line30_len
line30:
        DB      RANDOMIZE,USR,"32768"
        DB      $0E,$00,$00
        DW      32768
        DB      $0D
line30_len EQU $-line30

        DB      $80
basic_loader_end:

        SAVETRD "p138.trd","boot.B",basic_loader,basic_loader_end-basic_loader,10
        SAVETRD "p138.trd","P138MAIN.C",$8000,ProgramEnd-$8000
