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

        ; Frame marker and restore all 32 attributes to blue.
        LD      A,3
        OUT     ($FE),A
        ; Write attributes in display order: left column to right column.
        ; 32 absolute stores take 416 T; six NOPs make the block 447 T.
        LD      A,1
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A
        LD      ($5804),A
        LD      ($5805),A
        LD      ($5806),A
        LD      ($5807),A
        LD      ($5808),A
        LD      ($5809),A
        LD      ($580A),A
        LD      ($580B),A
        LD      ($580C),A
        LD      ($580D),A
        LD      ($580E),A
        LD      ($580F),A
        LD      ($5810),A
        LD      ($5811),A
        LD      ($5812),A
        LD      ($5813),A
        LD      ($5814),A
        LD      ($5815),A
        LD      ($5816),A
        LD      ($5817),A
        LD      ($5818),A
        LD      ($5819),A
        LD      ($581A),A
        LD      ($581B),A
        LD      ($581C),A
        LD      ($581D),A
        LD      ($581E),A
        LD      ($581F),A
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP

        ; Compensate for the additional 387 T-states versus the former
        ; four-cell reset: reduce the calibrated delay from 686 to 671.
        LD      BC,671
PurpleDelay:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,PurpleDelay

        ; Border marker at the calibrated display boundary.
        LD      A,4
        OUT     ($FE),A

        ; MC 2x8 full-width direction test. Each update writes columns 0..31,
        ; matching the left-to-right display order. 32 stores = 416 T;
        ; six NOPs give a 447 T interval, close to two 224-T raster lines.

        ; Fine phase adjustment: move the first attribute write 16 T-states
        ; later relative to the calibrated border marker.
        NOP
        NOP
        NOP
        NOP

        ; After two blue scanlines, fill the row with red.
        LD      A,2
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A
        LD      ($5804),A
        LD      ($5805),A
        LD      ($5806),A
        LD      ($5807),A
        LD      ($5808),A
        LD      ($5809),A
        LD      ($580A),A
        LD      ($580B),A
        LD      ($580C),A
        LD      ($580D),A
        LD      ($580E),A
        LD      ($580F),A
        LD      ($5810),A
        LD      ($5811),A
        LD      ($5812),A
        LD      ($5813),A
        LD      ($5814),A
        LD      ($5815),A
        LD      ($5816),A
        LD      ($5817),A
        LD      ($5818),A
        LD      ($5819),A
        LD      ($581A),A
        LD      ($581B),A
        LD      ($581C),A
        LD      ($581D),A
        LD      ($581E),A
        LD      ($581F),A
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP

        ; After two red scanlines, fill the row with magenta.
        LD      A,3
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A
        LD      ($5804),A
        LD      ($5805),A
        LD      ($5806),A
        LD      ($5807),A
        LD      ($5808),A
        LD      ($5809),A
        LD      ($580A),A
        LD      ($580B),A
        LD      ($580C),A
        LD      ($580D),A
        LD      ($580E),A
        LD      ($580F),A
        LD      ($5810),A
        LD      ($5811),A
        LD      ($5812),A
        LD      ($5813),A
        LD      ($5814),A
        LD      ($5815),A
        LD      ($5816),A
        LD      ($5817),A
        LD      ($5818),A
        LD      ($5819),A
        LD      ($581A),A
        LD      ($581B),A
        LD      ($581C),A
        LD      ($581D),A
        LD      ($581E),A
        LD      ($581F),A
        NOP
        NOP
        NOP
        NOP
        NOP
        NOP

        ; After two magenta scanlines, fill the row with green.
        LD      A,4
        LD      ($5800),A
        LD      ($5801),A
        LD      ($5802),A
        LD      ($5803),A
        LD      ($5804),A
        LD      ($5805),A
        LD      ($5806),A
        LD      ($5807),A
        LD      ($5808),A
        LD      ($5809),A
        LD      ($580A),A
        LD      ($580B),A
        LD      ($580C),A
        LD      ($580D),A
        LD      ($580E),A
        LD      ($580F),A
        LD      ($5810),A
        LD      ($5811),A
        LD      ($5812),A
        LD      ($5813),A
        LD      ($5814),A
        LD      ($5815),A
        LD      ($5816),A
        LD      ($5817),A
        LD      ($5818),A
        LD      ($5819),A
        LD      ($581A),A
        LD      ($581B),A
        LD      ($581C),A
        LD      ($581D),A
        LD      ($581E),A
        LD      ($581F),A

RasterTestDone:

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
