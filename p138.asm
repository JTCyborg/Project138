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

        ; Initialize the visible screen (bank 5) bitmap and attributes.
        LD      HL,$5800
        LD      B,32
FillAttributeAttrs:
        LD      (HL),1
        INC     HL
        DJNZ    FillAttributeAttrs

        ; Map RAM bank 7 at C000 and prepare the shadow screen bitmap.
        LD      BC,32765
        LD      A,7
        OUT     (C),A
        LD      HL,$C000
        LD      DE,$00E0
        LD      C,8
FillShadowRow:
        LD      B,32
FillShadowPixelRow:
        LD      (HL),$FF
        INC     HL
        DJNZ    FillShadowPixelRow
        ADD     HL,DE
        DEC     C
        JR      NZ,FillShadowRow

        ; Initialize all 32 shadow-screen attributes to blue.
        LD      HL,$D800
        LD      B,32
FillShadowAttrs:
        LD      (HL),1
        INC     HL
        DJNZ    FillShadowAttrs

        ; Return to RAM bank 0 at C000 and select the normal screen.
        LD      BC,32765
        XOR     A
        OUT     (C),A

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
        LD      (SavedSP),SP

        ; Border marker, then position the POP-LD stream for the raster.
        LD      A,3
        OUT     ($FE),A
        LD      BC,32765
        LD      D,31
        LD      E,23
        LD      SP,MCData

        ; Pentagon calibration: the former 206T setup is now 34T.
        ; 685 iterations compensate by approximately the same 172T.
        LD      HL,685
PurpleDelay:
        DEC     HL
        LD      A,H
        OR      L
        JR      NZ,PurpleDelay

        LD      A,4
        OUT     ($FE),A

        ; Each 448T slot: page switch (12T), NOP (4T),
        ; sixteen POP/LD(nn),HL pairs (416T), four NOPs (16T).
        ; This updates all 32 attributes from left to right in one page.
        OUT     (C),D
        NOP
        POP     HL
        LD      ($5800),HL
        POP     HL
        LD      ($5802),HL
        POP     HL
        LD      ($5804),HL
        POP     HL
        LD      ($5806),HL
        POP     HL
        LD      ($5808),HL
        POP     HL
        LD      ($580A),HL
        POP     HL
        LD      ($580C),HL
        POP     HL
        LD      ($580E),HL
        POP     HL
        LD      ($5810),HL
        POP     HL
        LD      ($5812),HL
        POP     HL
        LD      ($5814),HL
        POP     HL
        LD      ($5816),HL
        POP     HL
        LD      ($5818),HL
        POP     HL
        LD      ($581A),HL
        POP     HL
        LD      ($581C),HL
        POP     HL
        LD      ($581E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D800),HL
        POP     HL
        LD      ($D802),HL
        POP     HL
        LD      ($D804),HL
        POP     HL
        LD      ($D806),HL
        POP     HL
        LD      ($D808),HL
        POP     HL
        LD      ($D80A),HL
        POP     HL
        LD      ($D80C),HL
        POP     HL
        LD      ($D80E),HL
        POP     HL
        LD      ($D810),HL
        POP     HL
        LD      ($D812),HL
        POP     HL
        LD      ($D814),HL
        POP     HL
        LD      ($D816),HL
        POP     HL
        LD      ($D818),HL
        POP     HL
        LD      ($D81A),HL
        POP     HL
        LD      ($D81C),HL
        POP     HL
        LD      ($D81E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5800),HL
        POP     HL
        LD      ($5802),HL
        POP     HL
        LD      ($5804),HL
        POP     HL
        LD      ($5806),HL
        POP     HL
        LD      ($5808),HL
        POP     HL
        LD      ($580A),HL
        POP     HL
        LD      ($580C),HL
        POP     HL
        LD      ($580E),HL
        POP     HL
        LD      ($5810),HL
        POP     HL
        LD      ($5812),HL
        POP     HL
        LD      ($5814),HL
        POP     HL
        LD      ($5816),HL
        POP     HL
        LD      ($5818),HL
        POP     HL
        LD      ($581A),HL
        POP     HL
        LD      ($581C),HL
        POP     HL
        LD      ($581E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D800),HL
        POP     HL
        LD      ($D802),HL
        POP     HL
        LD      ($D804),HL
        POP     HL
        LD      ($D806),HL
        POP     HL
        LD      ($D808),HL
        POP     HL
        LD      ($D80A),HL
        POP     HL
        LD      ($D80C),HL
        POP     HL
        LD      ($D80E),HL
        POP     HL
        LD      ($D810),HL
        POP     HL
        LD      ($D812),HL
        POP     HL
        LD      ($D814),HL
        POP     HL
        LD      ($D816),HL
        POP     HL
        LD      ($D818),HL
        POP     HL
        LD      ($D81A),HL
        POP     HL
        LD      ($D81C),HL
        POP     HL
        LD      ($D81E),HL
        NOP
        NOP
        NOP
        NOP

        ; Restore the interrupted stack and registers.
        LD      SP,(SavedSP)
        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RETI

SavedSP:
        DW      0

; Four 448T raster slots, each carrying all 32 attributes (16 words).
; Page 5 and page 7 alternate, producing two-scanline colour bands.
MCData:
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4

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
