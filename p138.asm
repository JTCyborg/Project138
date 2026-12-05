; =========================================================================
; PROJECT138 — PENTAGON 1024 FULL-WIDTH MC 2x8 TEST
; Target: ZX Spectrum Pentagon 1024.
;
; All 32 attribute cells in the first character row cover a solid 256x8 block.
; At each IM 2 interrupt all 32 attributes are restored to blue (INK=1).
; The full-width update order is left-to-right to match ULA display fetch order.
; This timing probe tests whether the transition becomes more orderly.
; This is a timing probe, not a full-screen multicolor yet.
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
        JR      Z,PrepareAttributeCell
        RST     $10
        INC     HL
        JR      PrintStartup

; Draw a solid 256x8 pixel block across the full Spectrum screen width.
; Each bitmap scanline is 32 consecutive bytes; scanlines are 100h apart.
PrepareAttributeCell:
        LD      HL,$4000
        LD      DE,$00E0
        LD      C,8
FillAttributeRow:
        LD      B,32
FillPixelRow:
        LD      (HL),$FF
        INC     HL
        DJNZ    FillPixelRow
        ADD     HL,DE
        DEC     C
        JR      NZ,FillAttributeRow

        ; Initialize all 32 attributes in the first character row to blue.
        LD      HL,$5800
        LD      B,32
FillAttributeAttrs:
        LD      (HL),1
        INC     HL
        DJNZ    FillAttributeAttrs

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
        DB      "FULL-WIDTH MC 2X8 TEST",13
        DB      "256 PIXELS WIDE",13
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

        ; Preserve the interrupted stack, then write the 32 blue attributes
        ; using 16 PUSH instructions. Each PUSH writes two adjacent cells.
        LD      (SavedSP),SP
        LD      A,3
        OUT     ($FE),A
        LD      SP,$5820
        LD      HL,$0101
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        LD      SP,$5820

        ; Calibrated delay to the upper edge of the active display.
        LD      BC,671
PurpleDelay:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,PurpleDelay

        LD      A,4
        OUT     ($FE),A

        ; Four T-states per NOP: retain the 16 T phase adjustment.
        NOP
        NOP
        NOP
        NOP

        ; Each colour block is 10 T (LD HL) + 176 T (16 PUSH) +
        ; 10 T (reset SP) = 196 T. The following 252 T delay makes
        ; the next block start exactly 448 T later (two raster lines).
        LD      HL,$0202
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        LD      SP,$5820
        LD      BC,9
RedToMagenta:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RedToMagenta
        LD      A,(SavedSP)      ; 13 T; delay block totals 252 T


        LD      HL,$0303
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        LD      SP,$5820
        LD      BC,9
MagentaToGreen:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,MagentaToGreen
        LD      A,(SavedSP)      ; 13 T; delay block totals 252 T


        LD      HL,$0404
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        PUSH    HL
        LD      SP,$5820

        ; Restore the interrupted stack before popping saved registers.
        LD      SP,(SavedSP)

RasterTestDone:

        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RETI

SavedSP:
        DW      0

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
