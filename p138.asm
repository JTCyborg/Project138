; =========================================================================
; PROJECT138 — PENTAGON 1024 FULL-SCREEN MC 2x8 TEST
; Target: ZX Spectrum Pentagon 1024.
;
; Full 256x192 bitmap, with 32 attributes updated for every 2 raster lines.
; Screen banks 5 and 7 alternate every 448 T-states using POP-LD.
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

PrepareAttributeCell:
; Fill the complete visible screen bitmap and attribute area (bank 5).
        LD      HL,$4000
        LD      DE,$4001
        LD      BC,$17FF
        LD      (HL),$FF
        LDIR

        LD      HL,$5800
        LD      DE,$5801
        LD      BC,767
        LD      (HL),1
        LDIR

        ; Map RAM bank 7 at C000 and prepare its complete shadow screen.
        LD      BC,32765
        LD      A,7
        OUT     (C),A

        LD      HL,$C000
        LD      DE,$C001
        LD      BC,$17FF
        LD      (HL),$FF
        LDIR

        LD      HL,$D800
        LD      DE,$D801
        LD      BC,767
        LD      (HL),1
        LDIR

        ; Return to bank 0 at C000 and select screen bank 5.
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
        DB      "FULL-SCREEN MC 2X8 TEST",13
        DB      "256 X 192 PIXELS",13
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

        ; Start raster synchronisation and prepare the POP-LD stream.
        LD      A,3
        OUT     ($FE),A
        LD      BC,32765
        LD      D,31
        LD      E,23
        LD      SP,MCData

        ; Pentagon upper-border calibration; preserve BC for port 7FFD.
        LD      HL,685
PurpleDelay:
        DEC     HL
        LD      A,H
        OR      L
        JR      NZ,PurpleDelay

        LD      A,4
        OUT     ($FE),A

        ; 96 slots x 448 T-states = 192 raster lines.
        ; Each slot switches the displayed page and updates its 32 attributes.
        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

        OUT     (C),D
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

        OUT     (C),E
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

; 96 two-scanline colour bands, cycling through the eight INK colours.
MCData:
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        DB      1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
        DB      2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
        DB      3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
        DB      4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
        DB      5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
        DB      6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
        DB      7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7
        DB      0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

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
