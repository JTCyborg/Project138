; =========================================================================
; PROJECT138 — PENTAGON 1024 INTERRUPT / FRAME-PHASE TEST
; TR-DOS boot.B loads P138MAIN.C to 8000h and starts it.
; Target: ZX Spectrum Pentagon 1024.
;
; Test purpose:
;   - install a private IM 2 interrupt handler;
;   - count frame interrupts;
;   - change the border every 25 interrupts (nominally twice per second).
;
; IM 2 assumes the interrupt data bus supplies FFh, as on the conventional
; Spectrum/Pentagon setup. This is an explicit hardware assumption to verify.
; =========================================================================

        DEVICE  ZXSPECTRUM128
        EMPTYTRD "p138.trd"

FrameCounter    EQU     $8100
BorderColor     EQU     $8101
IM2Vector       EQU     $81FF

        ORG     $8000

ProgramStart:
        DI
        LD      SP,$BFFF

        LD      A,1
        OUT     ($FE),A

        LD      HL,StartupMessage
PrintStartup:
        LD      A,(HL)
        OR      A
        JR      Z,InstallInterrupt
        RST     $10
        INC     HL
        JR      PrintStartup

InstallInterrupt:
        XOR     A
        LD      (FrameCounter),A
        LD      (BorderColor),A

        ; IM 2 vector for bus byte FFh is stored at I:FF and I:00+1.
        LD      HL,InterruptHandler
        LD      (IM2Vector),HL
        LD      A,$81
        LD      I,A
        IM      2

        LD      D,0             ; last observed frame counter
        LD      E,0             ; frames in current border interval
        EI

WaitFrame:
        LD      A,(FrameCounter)
        CP      D
        JR      Z,WaitFrame
        LD      D,A

        INC     E
        LD      A,E
        CP      25
        JR      C,WaitFrame

        LD      E,0
        LD      A,(BorderColor)
        XOR     1
        LD      (BorderColor),A
        OUT     ($FE),A
        JR      WaitFrame

StartupMessage:
        DB      13,13
        DB      "PROJECT138",13
        DB      "PENTAGON 1024",13,13
        DB      "TR-DOS BOOT OK",13
        DB      "RASTER INT TEST",13
        DB      "BORDER CHANGE: 2 HZ",13
        DB      "IM2 / 50 HZ FRAME COUNT",13
        DB      0

; Reserve the IM 2 vector bytes at 81FFh/8200h in the loaded image.
        ORG     $81FF
        DB      0,0

        ORG     $8201
InterruptHandler:
        PUSH    AF
        LD      A,(FrameCounter)
        INC     A
        LD      (FrameCounter),A
        POP     AF
        EI
        RETI

ProgramEnd:

; =========================================================================
; TR-DOS BASIC autostart loader.
; =========================================================================
        ORG     $B000
CLEAR       EQU     $FD
RANDOMIZE   EQU     $F9
USR         EQU     $C0
REM         EQU     $EA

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
