; =========================================================================
; PROJECT138 — PENTAGON 1024 MC 2x8 FOUR-CELL TEST
; Target: ZX Spectrum Pentagon 1024.
;
; Four adjacent attribute cells are prepared as a solid 32x8 pixel block.
; At each IM 2 interrupt all four attributes are restored to blue (INK=1).
; Around the top of the active display, the border changes to green.
; The 32x8 pixel block is divided into four two-scanline bands: blue, red,
; magenta and green. All four cells change together every 448 T-states.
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

; Draw a solid 32x8 pixel block: four adjacent character cells.
; The eight bitmap scanlines are separated by 100h in Spectrum layout.
PrepareAttributeCell:
        LD      HL,$4000
        LD      DE,$00FC
        LD      B,8
FillAttributeRow:
        LD      (HL),$FF
        INC     HL
        LD      (HL),$FF
        INC     HL
        LD      (HL),$FF
        INC     HL
        LD      (HL),$FF
        INC     HL
        ADD     HL,DE
        DJNZ    FillAttributeRow

        ; Initialize four adjacent attributes to blue (INK=1).
        LD      HL,$5800
        LD      B,4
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
        DB      "MC 2X8 FOUR-CELL TEST",13
        DB      "32 PIXELS WIDE",13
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

        ; Frame marker and restore all four attributes to blue.
        LD      A,3
        OUT     ($FE),A
        LD      A,1
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A

        ; Calibrated INT-to-display delay (686 iterations).
        LD      BC,686
PurpleDelay:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,PurpleDelay

        ; Border marker at the calibrated display boundary.
        LD      A,4
        OUT     ($FE),A

        ; MC 2x8: each band update is calibrated to 448 T-states.
        ; 14-loop delay = 359 T, LD BC = 10 T, five NOPs = 20 T,
        ; LD A,n = 7 T, four absolute attribute writes = 52 T.
        ; Total: 448 T per two raster lines.

        ; After two blue scanlines, switch the four cells to red.
        LD      BC,14
RasterOffset:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterOffset
        NOP
        NOP
        NOP
        NOP
        NOP
        LD      A,2
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A

        ; Two red scanlines, then magenta.
        LD      BC,14
RasterBand3:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterBand3
        NOP
        NOP
        NOP
        NOP
        NOP
        LD      A,3
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A

        ; Two magenta scanlines, then green.
        LD      BC,14
RasterBand4:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterBand4
        NOP
        NOP
        NOP
        NOP
        NOP
        LD      A,4
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A

        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RETI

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
