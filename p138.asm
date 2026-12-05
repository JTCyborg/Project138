; =========================================================================
; PROJECT138 — PENTAGON 1024 EIGHT-COLOUR RASTER BASELINE
; Target: ZX Spectrum Pentagon 1024.
;
; Stable 8-colour baseline: eight vertical ink-colour bands across 256x192.
; Both screen pages receive the same 32 attributes on every 2-line slot.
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
        ; SPACE advances one stage. Wait for key release to avoid repeats.
        LD      BC,$7FFE
        IN      A,(C)
        BIT     0,A
        JR      NZ,InterruptWait
WaitSpaceRelease:
        LD      BC,$7FFE
        IN      A,(C)
        BIT     0,A
        JR      Z,WaitSpaceRelease

        LD      A,(Mode16Flag)
        OR      A
        JR      NZ,SwitchTo32Colours

        ; Stage 2: 16 attribute entries (normal + BRIGHT).
        LD      A,1
        LD      (Mode16Flag),A
        DI
        LD      DE,MCData
        LD      B,96
Fill16ColourRows:
        PUSH    BC
        LD      HL,MCData16Pattern
        LD      BC,32
        LDIR
        POP     BC
        DJNZ    Fill16ColourRows
        EI
        JR      InterruptWait

SwitchTo32Colours:
        LD      A,(Mode32Flag)
        OR      A
        JR      NZ,InterruptWait

        ; Stage 3: prepare both colour pages for the full-screen MC 2x8
        ; raster engine. The handler switches screens during the raster.
        DI
        LD      A,1
        LD      (Mode32Flag),A
        ; Replace the active raster stream with the dedicated 32-pair test.
        LD      HL,MCData32Stream
        LD      DE,MCData
        LD      BC,3072
        LDIR

        ; Build a shared 4x4 checker bitmap so INK and PAPER are both
        ; visible in every attribute cell.
        LD      HL,$4000
        CALL    FillCheckerBitmap

        ; Screen 7 receives the identical checker bitmap.
        LD      BC,32765
        LD      A,7
        OUT     (C),A
        LD      HL,$C000
        CALL    FillCheckerBitmap

        ; Fill all 24 attribute rows on screen 7.
        LD      DE,$D800
        LD      B,24
Fill32PageB:
        PUSH    BC
        LD      HL,MCData32PatternB
        LD      BC,32
        LDIR
        POP     BC
        DJNZ    Fill32PageB

        ; Fill all 24 attribute rows on screen 5.
        LD      DE,$5800
        LD      B,24
Fill32PageA:
        PUSH    BC
        LD      HL,MCData32PatternA
        LD      BC,32
        LDIR
        POP     BC
        DJNZ    Fill32PageA

        ; Start from screen 5; both pages remain mapped to bank 7 at C000.
        LD      BC,32765
        LD      A,23
        OUT     (C),A
        EI
        JP      InterruptWait

; Fill a 256x192 4x4 checker in Spectrum's non-linear bitmap layout.
; Each table entry contains the byte offset of a pixel scanline and its
; first byte pattern. CPL alternates F0/0F across the 32 bytes of that line.
FillCheckerBitmap:
        PUSH    IX
        PUSH    IY
        PUSH    HL
        POP     IY
        LD      IX,CheckerLineTable
        LD      B,192
FillCheckerLine:
        PUSH    BC
        LD      L,(IX+0)
        LD      H,(IX+1)
        LD      A,(IX+2)
        INC     IX
        INC     IX
        INC     IX
        PUSH    IY
        POP     DE
        ADD     HL,DE
        LD      B,32
FillCheckerByte:
        LD      (HL),A
        INC     HL
        CPL
        DJNZ    FillCheckerByte
        POP     BC
        DJNZ    FillCheckerLine
        POP     IY
        POP     IX
        RET


StartupMessage:
        DB      13,13
        DB      "PROJECT138",13
        DB      "PENTAGON 1024",13,13
        DB      "TR-DOS BOOT OK",13
        DB      "8 COLOUR RASTER TEST",13
        DB      "SPACE: 16, THEN FULL-SCREEN MC 2X8",13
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

        ; All stages use the classic full-screen MC 2x8 raster engine.
        ; The screen pages are switched every two raster lines below.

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
        ; D=31 displays bank 7, so POP-LD updates hidden bank 5 at $5800.
        ; E=23 displays bank 5, so POP-LD updates hidden bank 7 at $D800.
        ; Each attribute row is revisited twice per page: D,E,D,E.
        ; Advance both destination rows by 32 bytes after each group of 4 slots.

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

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5820),HL
        POP     HL
        LD      ($5822),HL
        POP     HL
        LD      ($5824),HL
        POP     HL
        LD      ($5826),HL
        POP     HL
        LD      ($5828),HL
        POP     HL
        LD      ($582A),HL
        POP     HL
        LD      ($582C),HL
        POP     HL
        LD      ($582E),HL
        POP     HL
        LD      ($5830),HL
        POP     HL
        LD      ($5832),HL
        POP     HL
        LD      ($5834),HL
        POP     HL
        LD      ($5836),HL
        POP     HL
        LD      ($5838),HL
        POP     HL
        LD      ($583A),HL
        POP     HL
        LD      ($583C),HL
        POP     HL
        LD      ($583E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D820),HL
        POP     HL
        LD      ($D822),HL
        POP     HL
        LD      ($D824),HL
        POP     HL
        LD      ($D826),HL
        POP     HL
        LD      ($D828),HL
        POP     HL
        LD      ($D82A),HL
        POP     HL
        LD      ($D82C),HL
        POP     HL
        LD      ($D82E),HL
        POP     HL
        LD      ($D830),HL
        POP     HL
        LD      ($D832),HL
        POP     HL
        LD      ($D834),HL
        POP     HL
        LD      ($D836),HL
        POP     HL
        LD      ($D838),HL
        POP     HL
        LD      ($D83A),HL
        POP     HL
        LD      ($D83C),HL
        POP     HL
        LD      ($D83E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5820),HL
        POP     HL
        LD      ($5822),HL
        POP     HL
        LD      ($5824),HL
        POP     HL
        LD      ($5826),HL
        POP     HL
        LD      ($5828),HL
        POP     HL
        LD      ($582A),HL
        POP     HL
        LD      ($582C),HL
        POP     HL
        LD      ($582E),HL
        POP     HL
        LD      ($5830),HL
        POP     HL
        LD      ($5832),HL
        POP     HL
        LD      ($5834),HL
        POP     HL
        LD      ($5836),HL
        POP     HL
        LD      ($5838),HL
        POP     HL
        LD      ($583A),HL
        POP     HL
        LD      ($583C),HL
        POP     HL
        LD      ($583E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D820),HL
        POP     HL
        LD      ($D822),HL
        POP     HL
        LD      ($D824),HL
        POP     HL
        LD      ($D826),HL
        POP     HL
        LD      ($D828),HL
        POP     HL
        LD      ($D82A),HL
        POP     HL
        LD      ($D82C),HL
        POP     HL
        LD      ($D82E),HL
        POP     HL
        LD      ($D830),HL
        POP     HL
        LD      ($D832),HL
        POP     HL
        LD      ($D834),HL
        POP     HL
        LD      ($D836),HL
        POP     HL
        LD      ($D838),HL
        POP     HL
        LD      ($D83A),HL
        POP     HL
        LD      ($D83C),HL
        POP     HL
        LD      ($D83E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5840),HL
        POP     HL
        LD      ($5842),HL
        POP     HL
        LD      ($5844),HL
        POP     HL
        LD      ($5846),HL
        POP     HL
        LD      ($5848),HL
        POP     HL
        LD      ($584A),HL
        POP     HL
        LD      ($584C),HL
        POP     HL
        LD      ($584E),HL
        POP     HL
        LD      ($5850),HL
        POP     HL
        LD      ($5852),HL
        POP     HL
        LD      ($5854),HL
        POP     HL
        LD      ($5856),HL
        POP     HL
        LD      ($5858),HL
        POP     HL
        LD      ($585A),HL
        POP     HL
        LD      ($585C),HL
        POP     HL
        LD      ($585E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D840),HL
        POP     HL
        LD      ($D842),HL
        POP     HL
        LD      ($D844),HL
        POP     HL
        LD      ($D846),HL
        POP     HL
        LD      ($D848),HL
        POP     HL
        LD      ($D84A),HL
        POP     HL
        LD      ($D84C),HL
        POP     HL
        LD      ($D84E),HL
        POP     HL
        LD      ($D850),HL
        POP     HL
        LD      ($D852),HL
        POP     HL
        LD      ($D854),HL
        POP     HL
        LD      ($D856),HL
        POP     HL
        LD      ($D858),HL
        POP     HL
        LD      ($D85A),HL
        POP     HL
        LD      ($D85C),HL
        POP     HL
        LD      ($D85E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5840),HL
        POP     HL
        LD      ($5842),HL
        POP     HL
        LD      ($5844),HL
        POP     HL
        LD      ($5846),HL
        POP     HL
        LD      ($5848),HL
        POP     HL
        LD      ($584A),HL
        POP     HL
        LD      ($584C),HL
        POP     HL
        LD      ($584E),HL
        POP     HL
        LD      ($5850),HL
        POP     HL
        LD      ($5852),HL
        POP     HL
        LD      ($5854),HL
        POP     HL
        LD      ($5856),HL
        POP     HL
        LD      ($5858),HL
        POP     HL
        LD      ($585A),HL
        POP     HL
        LD      ($585C),HL
        POP     HL
        LD      ($585E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D840),HL
        POP     HL
        LD      ($D842),HL
        POP     HL
        LD      ($D844),HL
        POP     HL
        LD      ($D846),HL
        POP     HL
        LD      ($D848),HL
        POP     HL
        LD      ($D84A),HL
        POP     HL
        LD      ($D84C),HL
        POP     HL
        LD      ($D84E),HL
        POP     HL
        LD      ($D850),HL
        POP     HL
        LD      ($D852),HL
        POP     HL
        LD      ($D854),HL
        POP     HL
        LD      ($D856),HL
        POP     HL
        LD      ($D858),HL
        POP     HL
        LD      ($D85A),HL
        POP     HL
        LD      ($D85C),HL
        POP     HL
        LD      ($D85E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5860),HL
        POP     HL
        LD      ($5862),HL
        POP     HL
        LD      ($5864),HL
        POP     HL
        LD      ($5866),HL
        POP     HL
        LD      ($5868),HL
        POP     HL
        LD      ($586A),HL
        POP     HL
        LD      ($586C),HL
        POP     HL
        LD      ($586E),HL
        POP     HL
        LD      ($5870),HL
        POP     HL
        LD      ($5872),HL
        POP     HL
        LD      ($5874),HL
        POP     HL
        LD      ($5876),HL
        POP     HL
        LD      ($5878),HL
        POP     HL
        LD      ($587A),HL
        POP     HL
        LD      ($587C),HL
        POP     HL
        LD      ($587E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D860),HL
        POP     HL
        LD      ($D862),HL
        POP     HL
        LD      ($D864),HL
        POP     HL
        LD      ($D866),HL
        POP     HL
        LD      ($D868),HL
        POP     HL
        LD      ($D86A),HL
        POP     HL
        LD      ($D86C),HL
        POP     HL
        LD      ($D86E),HL
        POP     HL
        LD      ($D870),HL
        POP     HL
        LD      ($D872),HL
        POP     HL
        LD      ($D874),HL
        POP     HL
        LD      ($D876),HL
        POP     HL
        LD      ($D878),HL
        POP     HL
        LD      ($D87A),HL
        POP     HL
        LD      ($D87C),HL
        POP     HL
        LD      ($D87E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5860),HL
        POP     HL
        LD      ($5862),HL
        POP     HL
        LD      ($5864),HL
        POP     HL
        LD      ($5866),HL
        POP     HL
        LD      ($5868),HL
        POP     HL
        LD      ($586A),HL
        POP     HL
        LD      ($586C),HL
        POP     HL
        LD      ($586E),HL
        POP     HL
        LD      ($5870),HL
        POP     HL
        LD      ($5872),HL
        POP     HL
        LD      ($5874),HL
        POP     HL
        LD      ($5876),HL
        POP     HL
        LD      ($5878),HL
        POP     HL
        LD      ($587A),HL
        POP     HL
        LD      ($587C),HL
        POP     HL
        LD      ($587E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D860),HL
        POP     HL
        LD      ($D862),HL
        POP     HL
        LD      ($D864),HL
        POP     HL
        LD      ($D866),HL
        POP     HL
        LD      ($D868),HL
        POP     HL
        LD      ($D86A),HL
        POP     HL
        LD      ($D86C),HL
        POP     HL
        LD      ($D86E),HL
        POP     HL
        LD      ($D870),HL
        POP     HL
        LD      ($D872),HL
        POP     HL
        LD      ($D874),HL
        POP     HL
        LD      ($D876),HL
        POP     HL
        LD      ($D878),HL
        POP     HL
        LD      ($D87A),HL
        POP     HL
        LD      ($D87C),HL
        POP     HL
        LD      ($D87E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5880),HL
        POP     HL
        LD      ($5882),HL
        POP     HL
        LD      ($5884),HL
        POP     HL
        LD      ($5886),HL
        POP     HL
        LD      ($5888),HL
        POP     HL
        LD      ($588A),HL
        POP     HL
        LD      ($588C),HL
        POP     HL
        LD      ($588E),HL
        POP     HL
        LD      ($5890),HL
        POP     HL
        LD      ($5892),HL
        POP     HL
        LD      ($5894),HL
        POP     HL
        LD      ($5896),HL
        POP     HL
        LD      ($5898),HL
        POP     HL
        LD      ($589A),HL
        POP     HL
        LD      ($589C),HL
        POP     HL
        LD      ($589E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D880),HL
        POP     HL
        LD      ($D882),HL
        POP     HL
        LD      ($D884),HL
        POP     HL
        LD      ($D886),HL
        POP     HL
        LD      ($D888),HL
        POP     HL
        LD      ($D88A),HL
        POP     HL
        LD      ($D88C),HL
        POP     HL
        LD      ($D88E),HL
        POP     HL
        LD      ($D890),HL
        POP     HL
        LD      ($D892),HL
        POP     HL
        LD      ($D894),HL
        POP     HL
        LD      ($D896),HL
        POP     HL
        LD      ($D898),HL
        POP     HL
        LD      ($D89A),HL
        POP     HL
        LD      ($D89C),HL
        POP     HL
        LD      ($D89E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5880),HL
        POP     HL
        LD      ($5882),HL
        POP     HL
        LD      ($5884),HL
        POP     HL
        LD      ($5886),HL
        POP     HL
        LD      ($5888),HL
        POP     HL
        LD      ($588A),HL
        POP     HL
        LD      ($588C),HL
        POP     HL
        LD      ($588E),HL
        POP     HL
        LD      ($5890),HL
        POP     HL
        LD      ($5892),HL
        POP     HL
        LD      ($5894),HL
        POP     HL
        LD      ($5896),HL
        POP     HL
        LD      ($5898),HL
        POP     HL
        LD      ($589A),HL
        POP     HL
        LD      ($589C),HL
        POP     HL
        LD      ($589E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D880),HL
        POP     HL
        LD      ($D882),HL
        POP     HL
        LD      ($D884),HL
        POP     HL
        LD      ($D886),HL
        POP     HL
        LD      ($D888),HL
        POP     HL
        LD      ($D88A),HL
        POP     HL
        LD      ($D88C),HL
        POP     HL
        LD      ($D88E),HL
        POP     HL
        LD      ($D890),HL
        POP     HL
        LD      ($D892),HL
        POP     HL
        LD      ($D894),HL
        POP     HL
        LD      ($D896),HL
        POP     HL
        LD      ($D898),HL
        POP     HL
        LD      ($D89A),HL
        POP     HL
        LD      ($D89C),HL
        POP     HL
        LD      ($D89E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($58A0),HL
        POP     HL
        LD      ($58A2),HL
        POP     HL
        LD      ($58A4),HL
        POP     HL
        LD      ($58A6),HL
        POP     HL
        LD      ($58A8),HL
        POP     HL
        LD      ($58AA),HL
        POP     HL
        LD      ($58AC),HL
        POP     HL
        LD      ($58AE),HL
        POP     HL
        LD      ($58B0),HL
        POP     HL
        LD      ($58B2),HL
        POP     HL
        LD      ($58B4),HL
        POP     HL
        LD      ($58B6),HL
        POP     HL
        LD      ($58B8),HL
        POP     HL
        LD      ($58BA),HL
        POP     HL
        LD      ($58BC),HL
        POP     HL
        LD      ($58BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D8A0),HL
        POP     HL
        LD      ($D8A2),HL
        POP     HL
        LD      ($D8A4),HL
        POP     HL
        LD      ($D8A6),HL
        POP     HL
        LD      ($D8A8),HL
        POP     HL
        LD      ($D8AA),HL
        POP     HL
        LD      ($D8AC),HL
        POP     HL
        LD      ($D8AE),HL
        POP     HL
        LD      ($D8B0),HL
        POP     HL
        LD      ($D8B2),HL
        POP     HL
        LD      ($D8B4),HL
        POP     HL
        LD      ($D8B6),HL
        POP     HL
        LD      ($D8B8),HL
        POP     HL
        LD      ($D8BA),HL
        POP     HL
        LD      ($D8BC),HL
        POP     HL
        LD      ($D8BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($58A0),HL
        POP     HL
        LD      ($58A2),HL
        POP     HL
        LD      ($58A4),HL
        POP     HL
        LD      ($58A6),HL
        POP     HL
        LD      ($58A8),HL
        POP     HL
        LD      ($58AA),HL
        POP     HL
        LD      ($58AC),HL
        POP     HL
        LD      ($58AE),HL
        POP     HL
        LD      ($58B0),HL
        POP     HL
        LD      ($58B2),HL
        POP     HL
        LD      ($58B4),HL
        POP     HL
        LD      ($58B6),HL
        POP     HL
        LD      ($58B8),HL
        POP     HL
        LD      ($58BA),HL
        POP     HL
        LD      ($58BC),HL
        POP     HL
        LD      ($58BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D8A0),HL
        POP     HL
        LD      ($D8A2),HL
        POP     HL
        LD      ($D8A4),HL
        POP     HL
        LD      ($D8A6),HL
        POP     HL
        LD      ($D8A8),HL
        POP     HL
        LD      ($D8AA),HL
        POP     HL
        LD      ($D8AC),HL
        POP     HL
        LD      ($D8AE),HL
        POP     HL
        LD      ($D8B0),HL
        POP     HL
        LD      ($D8B2),HL
        POP     HL
        LD      ($D8B4),HL
        POP     HL
        LD      ($D8B6),HL
        POP     HL
        LD      ($D8B8),HL
        POP     HL
        LD      ($D8BA),HL
        POP     HL
        LD      ($D8BC),HL
        POP     HL
        LD      ($D8BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($58C0),HL
        POP     HL
        LD      ($58C2),HL
        POP     HL
        LD      ($58C4),HL
        POP     HL
        LD      ($58C6),HL
        POP     HL
        LD      ($58C8),HL
        POP     HL
        LD      ($58CA),HL
        POP     HL
        LD      ($58CC),HL
        POP     HL
        LD      ($58CE),HL
        POP     HL
        LD      ($58D0),HL
        POP     HL
        LD      ($58D2),HL
        POP     HL
        LD      ($58D4),HL
        POP     HL
        LD      ($58D6),HL
        POP     HL
        LD      ($58D8),HL
        POP     HL
        LD      ($58DA),HL
        POP     HL
        LD      ($58DC),HL
        POP     HL
        LD      ($58DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D8C0),HL
        POP     HL
        LD      ($D8C2),HL
        POP     HL
        LD      ($D8C4),HL
        POP     HL
        LD      ($D8C6),HL
        POP     HL
        LD      ($D8C8),HL
        POP     HL
        LD      ($D8CA),HL
        POP     HL
        LD      ($D8CC),HL
        POP     HL
        LD      ($D8CE),HL
        POP     HL
        LD      ($D8D0),HL
        POP     HL
        LD      ($D8D2),HL
        POP     HL
        LD      ($D8D4),HL
        POP     HL
        LD      ($D8D6),HL
        POP     HL
        LD      ($D8D8),HL
        POP     HL
        LD      ($D8DA),HL
        POP     HL
        LD      ($D8DC),HL
        POP     HL
        LD      ($D8DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($58C0),HL
        POP     HL
        LD      ($58C2),HL
        POP     HL
        LD      ($58C4),HL
        POP     HL
        LD      ($58C6),HL
        POP     HL
        LD      ($58C8),HL
        POP     HL
        LD      ($58CA),HL
        POP     HL
        LD      ($58CC),HL
        POP     HL
        LD      ($58CE),HL
        POP     HL
        LD      ($58D0),HL
        POP     HL
        LD      ($58D2),HL
        POP     HL
        LD      ($58D4),HL
        POP     HL
        LD      ($58D6),HL
        POP     HL
        LD      ($58D8),HL
        POP     HL
        LD      ($58DA),HL
        POP     HL
        LD      ($58DC),HL
        POP     HL
        LD      ($58DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D8C0),HL
        POP     HL
        LD      ($D8C2),HL
        POP     HL
        LD      ($D8C4),HL
        POP     HL
        LD      ($D8C6),HL
        POP     HL
        LD      ($D8C8),HL
        POP     HL
        LD      ($D8CA),HL
        POP     HL
        LD      ($D8CC),HL
        POP     HL
        LD      ($D8CE),HL
        POP     HL
        LD      ($D8D0),HL
        POP     HL
        LD      ($D8D2),HL
        POP     HL
        LD      ($D8D4),HL
        POP     HL
        LD      ($D8D6),HL
        POP     HL
        LD      ($D8D8),HL
        POP     HL
        LD      ($D8DA),HL
        POP     HL
        LD      ($D8DC),HL
        POP     HL
        LD      ($D8DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($58E0),HL
        POP     HL
        LD      ($58E2),HL
        POP     HL
        LD      ($58E4),HL
        POP     HL
        LD      ($58E6),HL
        POP     HL
        LD      ($58E8),HL
        POP     HL
        LD      ($58EA),HL
        POP     HL
        LD      ($58EC),HL
        POP     HL
        LD      ($58EE),HL
        POP     HL
        LD      ($58F0),HL
        POP     HL
        LD      ($58F2),HL
        POP     HL
        LD      ($58F4),HL
        POP     HL
        LD      ($58F6),HL
        POP     HL
        LD      ($58F8),HL
        POP     HL
        LD      ($58FA),HL
        POP     HL
        LD      ($58FC),HL
        POP     HL
        LD      ($58FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D8E0),HL
        POP     HL
        LD      ($D8E2),HL
        POP     HL
        LD      ($D8E4),HL
        POP     HL
        LD      ($D8E6),HL
        POP     HL
        LD      ($D8E8),HL
        POP     HL
        LD      ($D8EA),HL
        POP     HL
        LD      ($D8EC),HL
        POP     HL
        LD      ($D8EE),HL
        POP     HL
        LD      ($D8F0),HL
        POP     HL
        LD      ($D8F2),HL
        POP     HL
        LD      ($D8F4),HL
        POP     HL
        LD      ($D8F6),HL
        POP     HL
        LD      ($D8F8),HL
        POP     HL
        LD      ($D8FA),HL
        POP     HL
        LD      ($D8FC),HL
        POP     HL
        LD      ($D8FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($58E0),HL
        POP     HL
        LD      ($58E2),HL
        POP     HL
        LD      ($58E4),HL
        POP     HL
        LD      ($58E6),HL
        POP     HL
        LD      ($58E8),HL
        POP     HL
        LD      ($58EA),HL
        POP     HL
        LD      ($58EC),HL
        POP     HL
        LD      ($58EE),HL
        POP     HL
        LD      ($58F0),HL
        POP     HL
        LD      ($58F2),HL
        POP     HL
        LD      ($58F4),HL
        POP     HL
        LD      ($58F6),HL
        POP     HL
        LD      ($58F8),HL
        POP     HL
        LD      ($58FA),HL
        POP     HL
        LD      ($58FC),HL
        POP     HL
        LD      ($58FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D8E0),HL
        POP     HL
        LD      ($D8E2),HL
        POP     HL
        LD      ($D8E4),HL
        POP     HL
        LD      ($D8E6),HL
        POP     HL
        LD      ($D8E8),HL
        POP     HL
        LD      ($D8EA),HL
        POP     HL
        LD      ($D8EC),HL
        POP     HL
        LD      ($D8EE),HL
        POP     HL
        LD      ($D8F0),HL
        POP     HL
        LD      ($D8F2),HL
        POP     HL
        LD      ($D8F4),HL
        POP     HL
        LD      ($D8F6),HL
        POP     HL
        LD      ($D8F8),HL
        POP     HL
        LD      ($D8FA),HL
        POP     HL
        LD      ($D8FC),HL
        POP     HL
        LD      ($D8FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5900),HL
        POP     HL
        LD      ($5902),HL
        POP     HL
        LD      ($5904),HL
        POP     HL
        LD      ($5906),HL
        POP     HL
        LD      ($5908),HL
        POP     HL
        LD      ($590A),HL
        POP     HL
        LD      ($590C),HL
        POP     HL
        LD      ($590E),HL
        POP     HL
        LD      ($5910),HL
        POP     HL
        LD      ($5912),HL
        POP     HL
        LD      ($5914),HL
        POP     HL
        LD      ($5916),HL
        POP     HL
        LD      ($5918),HL
        POP     HL
        LD      ($591A),HL
        POP     HL
        LD      ($591C),HL
        POP     HL
        LD      ($591E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D900),HL
        POP     HL
        LD      ($D902),HL
        POP     HL
        LD      ($D904),HL
        POP     HL
        LD      ($D906),HL
        POP     HL
        LD      ($D908),HL
        POP     HL
        LD      ($D90A),HL
        POP     HL
        LD      ($D90C),HL
        POP     HL
        LD      ($D90E),HL
        POP     HL
        LD      ($D910),HL
        POP     HL
        LD      ($D912),HL
        POP     HL
        LD      ($D914),HL
        POP     HL
        LD      ($D916),HL
        POP     HL
        LD      ($D918),HL
        POP     HL
        LD      ($D91A),HL
        POP     HL
        LD      ($D91C),HL
        POP     HL
        LD      ($D91E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5900),HL
        POP     HL
        LD      ($5902),HL
        POP     HL
        LD      ($5904),HL
        POP     HL
        LD      ($5906),HL
        POP     HL
        LD      ($5908),HL
        POP     HL
        LD      ($590A),HL
        POP     HL
        LD      ($590C),HL
        POP     HL
        LD      ($590E),HL
        POP     HL
        LD      ($5910),HL
        POP     HL
        LD      ($5912),HL
        POP     HL
        LD      ($5914),HL
        POP     HL
        LD      ($5916),HL
        POP     HL
        LD      ($5918),HL
        POP     HL
        LD      ($591A),HL
        POP     HL
        LD      ($591C),HL
        POP     HL
        LD      ($591E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D900),HL
        POP     HL
        LD      ($D902),HL
        POP     HL
        LD      ($D904),HL
        POP     HL
        LD      ($D906),HL
        POP     HL
        LD      ($D908),HL
        POP     HL
        LD      ($D90A),HL
        POP     HL
        LD      ($D90C),HL
        POP     HL
        LD      ($D90E),HL
        POP     HL
        LD      ($D910),HL
        POP     HL
        LD      ($D912),HL
        POP     HL
        LD      ($D914),HL
        POP     HL
        LD      ($D916),HL
        POP     HL
        LD      ($D918),HL
        POP     HL
        LD      ($D91A),HL
        POP     HL
        LD      ($D91C),HL
        POP     HL
        LD      ($D91E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5920),HL
        POP     HL
        LD      ($5922),HL
        POP     HL
        LD      ($5924),HL
        POP     HL
        LD      ($5926),HL
        POP     HL
        LD      ($5928),HL
        POP     HL
        LD      ($592A),HL
        POP     HL
        LD      ($592C),HL
        POP     HL
        LD      ($592E),HL
        POP     HL
        LD      ($5930),HL
        POP     HL
        LD      ($5932),HL
        POP     HL
        LD      ($5934),HL
        POP     HL
        LD      ($5936),HL
        POP     HL
        LD      ($5938),HL
        POP     HL
        LD      ($593A),HL
        POP     HL
        LD      ($593C),HL
        POP     HL
        LD      ($593E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D920),HL
        POP     HL
        LD      ($D922),HL
        POP     HL
        LD      ($D924),HL
        POP     HL
        LD      ($D926),HL
        POP     HL
        LD      ($D928),HL
        POP     HL
        LD      ($D92A),HL
        POP     HL
        LD      ($D92C),HL
        POP     HL
        LD      ($D92E),HL
        POP     HL
        LD      ($D930),HL
        POP     HL
        LD      ($D932),HL
        POP     HL
        LD      ($D934),HL
        POP     HL
        LD      ($D936),HL
        POP     HL
        LD      ($D938),HL
        POP     HL
        LD      ($D93A),HL
        POP     HL
        LD      ($D93C),HL
        POP     HL
        LD      ($D93E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5920),HL
        POP     HL
        LD      ($5922),HL
        POP     HL
        LD      ($5924),HL
        POP     HL
        LD      ($5926),HL
        POP     HL
        LD      ($5928),HL
        POP     HL
        LD      ($592A),HL
        POP     HL
        LD      ($592C),HL
        POP     HL
        LD      ($592E),HL
        POP     HL
        LD      ($5930),HL
        POP     HL
        LD      ($5932),HL
        POP     HL
        LD      ($5934),HL
        POP     HL
        LD      ($5936),HL
        POP     HL
        LD      ($5938),HL
        POP     HL
        LD      ($593A),HL
        POP     HL
        LD      ($593C),HL
        POP     HL
        LD      ($593E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D920),HL
        POP     HL
        LD      ($D922),HL
        POP     HL
        LD      ($D924),HL
        POP     HL
        LD      ($D926),HL
        POP     HL
        LD      ($D928),HL
        POP     HL
        LD      ($D92A),HL
        POP     HL
        LD      ($D92C),HL
        POP     HL
        LD      ($D92E),HL
        POP     HL
        LD      ($D930),HL
        POP     HL
        LD      ($D932),HL
        POP     HL
        LD      ($D934),HL
        POP     HL
        LD      ($D936),HL
        POP     HL
        LD      ($D938),HL
        POP     HL
        LD      ($D93A),HL
        POP     HL
        LD      ($D93C),HL
        POP     HL
        LD      ($D93E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5940),HL
        POP     HL
        LD      ($5942),HL
        POP     HL
        LD      ($5944),HL
        POP     HL
        LD      ($5946),HL
        POP     HL
        LD      ($5948),HL
        POP     HL
        LD      ($594A),HL
        POP     HL
        LD      ($594C),HL
        POP     HL
        LD      ($594E),HL
        POP     HL
        LD      ($5950),HL
        POP     HL
        LD      ($5952),HL
        POP     HL
        LD      ($5954),HL
        POP     HL
        LD      ($5956),HL
        POP     HL
        LD      ($5958),HL
        POP     HL
        LD      ($595A),HL
        POP     HL
        LD      ($595C),HL
        POP     HL
        LD      ($595E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D940),HL
        POP     HL
        LD      ($D942),HL
        POP     HL
        LD      ($D944),HL
        POP     HL
        LD      ($D946),HL
        POP     HL
        LD      ($D948),HL
        POP     HL
        LD      ($D94A),HL
        POP     HL
        LD      ($D94C),HL
        POP     HL
        LD      ($D94E),HL
        POP     HL
        LD      ($D950),HL
        POP     HL
        LD      ($D952),HL
        POP     HL
        LD      ($D954),HL
        POP     HL
        LD      ($D956),HL
        POP     HL
        LD      ($D958),HL
        POP     HL
        LD      ($D95A),HL
        POP     HL
        LD      ($D95C),HL
        POP     HL
        LD      ($D95E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5940),HL
        POP     HL
        LD      ($5942),HL
        POP     HL
        LD      ($5944),HL
        POP     HL
        LD      ($5946),HL
        POP     HL
        LD      ($5948),HL
        POP     HL
        LD      ($594A),HL
        POP     HL
        LD      ($594C),HL
        POP     HL
        LD      ($594E),HL
        POP     HL
        LD      ($5950),HL
        POP     HL
        LD      ($5952),HL
        POP     HL
        LD      ($5954),HL
        POP     HL
        LD      ($5956),HL
        POP     HL
        LD      ($5958),HL
        POP     HL
        LD      ($595A),HL
        POP     HL
        LD      ($595C),HL
        POP     HL
        LD      ($595E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D940),HL
        POP     HL
        LD      ($D942),HL
        POP     HL
        LD      ($D944),HL
        POP     HL
        LD      ($D946),HL
        POP     HL
        LD      ($D948),HL
        POP     HL
        LD      ($D94A),HL
        POP     HL
        LD      ($D94C),HL
        POP     HL
        LD      ($D94E),HL
        POP     HL
        LD      ($D950),HL
        POP     HL
        LD      ($D952),HL
        POP     HL
        LD      ($D954),HL
        POP     HL
        LD      ($D956),HL
        POP     HL
        LD      ($D958),HL
        POP     HL
        LD      ($D95A),HL
        POP     HL
        LD      ($D95C),HL
        POP     HL
        LD      ($D95E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5960),HL
        POP     HL
        LD      ($5962),HL
        POP     HL
        LD      ($5964),HL
        POP     HL
        LD      ($5966),HL
        POP     HL
        LD      ($5968),HL
        POP     HL
        LD      ($596A),HL
        POP     HL
        LD      ($596C),HL
        POP     HL
        LD      ($596E),HL
        POP     HL
        LD      ($5970),HL
        POP     HL
        LD      ($5972),HL
        POP     HL
        LD      ($5974),HL
        POP     HL
        LD      ($5976),HL
        POP     HL
        LD      ($5978),HL
        POP     HL
        LD      ($597A),HL
        POP     HL
        LD      ($597C),HL
        POP     HL
        LD      ($597E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D960),HL
        POP     HL
        LD      ($D962),HL
        POP     HL
        LD      ($D964),HL
        POP     HL
        LD      ($D966),HL
        POP     HL
        LD      ($D968),HL
        POP     HL
        LD      ($D96A),HL
        POP     HL
        LD      ($D96C),HL
        POP     HL
        LD      ($D96E),HL
        POP     HL
        LD      ($D970),HL
        POP     HL
        LD      ($D972),HL
        POP     HL
        LD      ($D974),HL
        POP     HL
        LD      ($D976),HL
        POP     HL
        LD      ($D978),HL
        POP     HL
        LD      ($D97A),HL
        POP     HL
        LD      ($D97C),HL
        POP     HL
        LD      ($D97E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5960),HL
        POP     HL
        LD      ($5962),HL
        POP     HL
        LD      ($5964),HL
        POP     HL
        LD      ($5966),HL
        POP     HL
        LD      ($5968),HL
        POP     HL
        LD      ($596A),HL
        POP     HL
        LD      ($596C),HL
        POP     HL
        LD      ($596E),HL
        POP     HL
        LD      ($5970),HL
        POP     HL
        LD      ($5972),HL
        POP     HL
        LD      ($5974),HL
        POP     HL
        LD      ($5976),HL
        POP     HL
        LD      ($5978),HL
        POP     HL
        LD      ($597A),HL
        POP     HL
        LD      ($597C),HL
        POP     HL
        LD      ($597E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D960),HL
        POP     HL
        LD      ($D962),HL
        POP     HL
        LD      ($D964),HL
        POP     HL
        LD      ($D966),HL
        POP     HL
        LD      ($D968),HL
        POP     HL
        LD      ($D96A),HL
        POP     HL
        LD      ($D96C),HL
        POP     HL
        LD      ($D96E),HL
        POP     HL
        LD      ($D970),HL
        POP     HL
        LD      ($D972),HL
        POP     HL
        LD      ($D974),HL
        POP     HL
        LD      ($D976),HL
        POP     HL
        LD      ($D978),HL
        POP     HL
        LD      ($D97A),HL
        POP     HL
        LD      ($D97C),HL
        POP     HL
        LD      ($D97E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5980),HL
        POP     HL
        LD      ($5982),HL
        POP     HL
        LD      ($5984),HL
        POP     HL
        LD      ($5986),HL
        POP     HL
        LD      ($5988),HL
        POP     HL
        LD      ($598A),HL
        POP     HL
        LD      ($598C),HL
        POP     HL
        LD      ($598E),HL
        POP     HL
        LD      ($5990),HL
        POP     HL
        LD      ($5992),HL
        POP     HL
        LD      ($5994),HL
        POP     HL
        LD      ($5996),HL
        POP     HL
        LD      ($5998),HL
        POP     HL
        LD      ($599A),HL
        POP     HL
        LD      ($599C),HL
        POP     HL
        LD      ($599E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D980),HL
        POP     HL
        LD      ($D982),HL
        POP     HL
        LD      ($D984),HL
        POP     HL
        LD      ($D986),HL
        POP     HL
        LD      ($D988),HL
        POP     HL
        LD      ($D98A),HL
        POP     HL
        LD      ($D98C),HL
        POP     HL
        LD      ($D98E),HL
        POP     HL
        LD      ($D990),HL
        POP     HL
        LD      ($D992),HL
        POP     HL
        LD      ($D994),HL
        POP     HL
        LD      ($D996),HL
        POP     HL
        LD      ($D998),HL
        POP     HL
        LD      ($D99A),HL
        POP     HL
        LD      ($D99C),HL
        POP     HL
        LD      ($D99E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5980),HL
        POP     HL
        LD      ($5982),HL
        POP     HL
        LD      ($5984),HL
        POP     HL
        LD      ($5986),HL
        POP     HL
        LD      ($5988),HL
        POP     HL
        LD      ($598A),HL
        POP     HL
        LD      ($598C),HL
        POP     HL
        LD      ($598E),HL
        POP     HL
        LD      ($5990),HL
        POP     HL
        LD      ($5992),HL
        POP     HL
        LD      ($5994),HL
        POP     HL
        LD      ($5996),HL
        POP     HL
        LD      ($5998),HL
        POP     HL
        LD      ($599A),HL
        POP     HL
        LD      ($599C),HL
        POP     HL
        LD      ($599E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D980),HL
        POP     HL
        LD      ($D982),HL
        POP     HL
        LD      ($D984),HL
        POP     HL
        LD      ($D986),HL
        POP     HL
        LD      ($D988),HL
        POP     HL
        LD      ($D98A),HL
        POP     HL
        LD      ($D98C),HL
        POP     HL
        LD      ($D98E),HL
        POP     HL
        LD      ($D990),HL
        POP     HL
        LD      ($D992),HL
        POP     HL
        LD      ($D994),HL
        POP     HL
        LD      ($D996),HL
        POP     HL
        LD      ($D998),HL
        POP     HL
        LD      ($D99A),HL
        POP     HL
        LD      ($D99C),HL
        POP     HL
        LD      ($D99E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($59A0),HL
        POP     HL
        LD      ($59A2),HL
        POP     HL
        LD      ($59A4),HL
        POP     HL
        LD      ($59A6),HL
        POP     HL
        LD      ($59A8),HL
        POP     HL
        LD      ($59AA),HL
        POP     HL
        LD      ($59AC),HL
        POP     HL
        LD      ($59AE),HL
        POP     HL
        LD      ($59B0),HL
        POP     HL
        LD      ($59B2),HL
        POP     HL
        LD      ($59B4),HL
        POP     HL
        LD      ($59B6),HL
        POP     HL
        LD      ($59B8),HL
        POP     HL
        LD      ($59BA),HL
        POP     HL
        LD      ($59BC),HL
        POP     HL
        LD      ($59BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D9A0),HL
        POP     HL
        LD      ($D9A2),HL
        POP     HL
        LD      ($D9A4),HL
        POP     HL
        LD      ($D9A6),HL
        POP     HL
        LD      ($D9A8),HL
        POP     HL
        LD      ($D9AA),HL
        POP     HL
        LD      ($D9AC),HL
        POP     HL
        LD      ($D9AE),HL
        POP     HL
        LD      ($D9B0),HL
        POP     HL
        LD      ($D9B2),HL
        POP     HL
        LD      ($D9B4),HL
        POP     HL
        LD      ($D9B6),HL
        POP     HL
        LD      ($D9B8),HL
        POP     HL
        LD      ($D9BA),HL
        POP     HL
        LD      ($D9BC),HL
        POP     HL
        LD      ($D9BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($59A0),HL
        POP     HL
        LD      ($59A2),HL
        POP     HL
        LD      ($59A4),HL
        POP     HL
        LD      ($59A6),HL
        POP     HL
        LD      ($59A8),HL
        POP     HL
        LD      ($59AA),HL
        POP     HL
        LD      ($59AC),HL
        POP     HL
        LD      ($59AE),HL
        POP     HL
        LD      ($59B0),HL
        POP     HL
        LD      ($59B2),HL
        POP     HL
        LD      ($59B4),HL
        POP     HL
        LD      ($59B6),HL
        POP     HL
        LD      ($59B8),HL
        POP     HL
        LD      ($59BA),HL
        POP     HL
        LD      ($59BC),HL
        POP     HL
        LD      ($59BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D9A0),HL
        POP     HL
        LD      ($D9A2),HL
        POP     HL
        LD      ($D9A4),HL
        POP     HL
        LD      ($D9A6),HL
        POP     HL
        LD      ($D9A8),HL
        POP     HL
        LD      ($D9AA),HL
        POP     HL
        LD      ($D9AC),HL
        POP     HL
        LD      ($D9AE),HL
        POP     HL
        LD      ($D9B0),HL
        POP     HL
        LD      ($D9B2),HL
        POP     HL
        LD      ($D9B4),HL
        POP     HL
        LD      ($D9B6),HL
        POP     HL
        LD      ($D9B8),HL
        POP     HL
        LD      ($D9BA),HL
        POP     HL
        LD      ($D9BC),HL
        POP     HL
        LD      ($D9BE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($59C0),HL
        POP     HL
        LD      ($59C2),HL
        POP     HL
        LD      ($59C4),HL
        POP     HL
        LD      ($59C6),HL
        POP     HL
        LD      ($59C8),HL
        POP     HL
        LD      ($59CA),HL
        POP     HL
        LD      ($59CC),HL
        POP     HL
        LD      ($59CE),HL
        POP     HL
        LD      ($59D0),HL
        POP     HL
        LD      ($59D2),HL
        POP     HL
        LD      ($59D4),HL
        POP     HL
        LD      ($59D6),HL
        POP     HL
        LD      ($59D8),HL
        POP     HL
        LD      ($59DA),HL
        POP     HL
        LD      ($59DC),HL
        POP     HL
        LD      ($59DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D9C0),HL
        POP     HL
        LD      ($D9C2),HL
        POP     HL
        LD      ($D9C4),HL
        POP     HL
        LD      ($D9C6),HL
        POP     HL
        LD      ($D9C8),HL
        POP     HL
        LD      ($D9CA),HL
        POP     HL
        LD      ($D9CC),HL
        POP     HL
        LD      ($D9CE),HL
        POP     HL
        LD      ($D9D0),HL
        POP     HL
        LD      ($D9D2),HL
        POP     HL
        LD      ($D9D4),HL
        POP     HL
        LD      ($D9D6),HL
        POP     HL
        LD      ($D9D8),HL
        POP     HL
        LD      ($D9DA),HL
        POP     HL
        LD      ($D9DC),HL
        POP     HL
        LD      ($D9DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($59C0),HL
        POP     HL
        LD      ($59C2),HL
        POP     HL
        LD      ($59C4),HL
        POP     HL
        LD      ($59C6),HL
        POP     HL
        LD      ($59C8),HL
        POP     HL
        LD      ($59CA),HL
        POP     HL
        LD      ($59CC),HL
        POP     HL
        LD      ($59CE),HL
        POP     HL
        LD      ($59D0),HL
        POP     HL
        LD      ($59D2),HL
        POP     HL
        LD      ($59D4),HL
        POP     HL
        LD      ($59D6),HL
        POP     HL
        LD      ($59D8),HL
        POP     HL
        LD      ($59DA),HL
        POP     HL
        LD      ($59DC),HL
        POP     HL
        LD      ($59DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D9C0),HL
        POP     HL
        LD      ($D9C2),HL
        POP     HL
        LD      ($D9C4),HL
        POP     HL
        LD      ($D9C6),HL
        POP     HL
        LD      ($D9C8),HL
        POP     HL
        LD      ($D9CA),HL
        POP     HL
        LD      ($D9CC),HL
        POP     HL
        LD      ($D9CE),HL
        POP     HL
        LD      ($D9D0),HL
        POP     HL
        LD      ($D9D2),HL
        POP     HL
        LD      ($D9D4),HL
        POP     HL
        LD      ($D9D6),HL
        POP     HL
        LD      ($D9D8),HL
        POP     HL
        LD      ($D9DA),HL
        POP     HL
        LD      ($D9DC),HL
        POP     HL
        LD      ($D9DE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($59E0),HL
        POP     HL
        LD      ($59E2),HL
        POP     HL
        LD      ($59E4),HL
        POP     HL
        LD      ($59E6),HL
        POP     HL
        LD      ($59E8),HL
        POP     HL
        LD      ($59EA),HL
        POP     HL
        LD      ($59EC),HL
        POP     HL
        LD      ($59EE),HL
        POP     HL
        LD      ($59F0),HL
        POP     HL
        LD      ($59F2),HL
        POP     HL
        LD      ($59F4),HL
        POP     HL
        LD      ($59F6),HL
        POP     HL
        LD      ($59F8),HL
        POP     HL
        LD      ($59FA),HL
        POP     HL
        LD      ($59FC),HL
        POP     HL
        LD      ($59FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D9E0),HL
        POP     HL
        LD      ($D9E2),HL
        POP     HL
        LD      ($D9E4),HL
        POP     HL
        LD      ($D9E6),HL
        POP     HL
        LD      ($D9E8),HL
        POP     HL
        LD      ($D9EA),HL
        POP     HL
        LD      ($D9EC),HL
        POP     HL
        LD      ($D9EE),HL
        POP     HL
        LD      ($D9F0),HL
        POP     HL
        LD      ($D9F2),HL
        POP     HL
        LD      ($D9F4),HL
        POP     HL
        LD      ($D9F6),HL
        POP     HL
        LD      ($D9F8),HL
        POP     HL
        LD      ($D9FA),HL
        POP     HL
        LD      ($D9FC),HL
        POP     HL
        LD      ($D9FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($59E0),HL
        POP     HL
        LD      ($59E2),HL
        POP     HL
        LD      ($59E4),HL
        POP     HL
        LD      ($59E6),HL
        POP     HL
        LD      ($59E8),HL
        POP     HL
        LD      ($59EA),HL
        POP     HL
        LD      ($59EC),HL
        POP     HL
        LD      ($59EE),HL
        POP     HL
        LD      ($59F0),HL
        POP     HL
        LD      ($59F2),HL
        POP     HL
        LD      ($59F4),HL
        POP     HL
        LD      ($59F6),HL
        POP     HL
        LD      ($59F8),HL
        POP     HL
        LD      ($59FA),HL
        POP     HL
        LD      ($59FC),HL
        POP     HL
        LD      ($59FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($D9E0),HL
        POP     HL
        LD      ($D9E2),HL
        POP     HL
        LD      ($D9E4),HL
        POP     HL
        LD      ($D9E6),HL
        POP     HL
        LD      ($D9E8),HL
        POP     HL
        LD      ($D9EA),HL
        POP     HL
        LD      ($D9EC),HL
        POP     HL
        LD      ($D9EE),HL
        POP     HL
        LD      ($D9F0),HL
        POP     HL
        LD      ($D9F2),HL
        POP     HL
        LD      ($D9F4),HL
        POP     HL
        LD      ($D9F6),HL
        POP     HL
        LD      ($D9F8),HL
        POP     HL
        LD      ($D9FA),HL
        POP     HL
        LD      ($D9FC),HL
        POP     HL
        LD      ($D9FE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A00),HL
        POP     HL
        LD      ($5A02),HL
        POP     HL
        LD      ($5A04),HL
        POP     HL
        LD      ($5A06),HL
        POP     HL
        LD      ($5A08),HL
        POP     HL
        LD      ($5A0A),HL
        POP     HL
        LD      ($5A0C),HL
        POP     HL
        LD      ($5A0E),HL
        POP     HL
        LD      ($5A10),HL
        POP     HL
        LD      ($5A12),HL
        POP     HL
        LD      ($5A14),HL
        POP     HL
        LD      ($5A16),HL
        POP     HL
        LD      ($5A18),HL
        POP     HL
        LD      ($5A1A),HL
        POP     HL
        LD      ($5A1C),HL
        POP     HL
        LD      ($5A1E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA00),HL
        POP     HL
        LD      ($DA02),HL
        POP     HL
        LD      ($DA04),HL
        POP     HL
        LD      ($DA06),HL
        POP     HL
        LD      ($DA08),HL
        POP     HL
        LD      ($DA0A),HL
        POP     HL
        LD      ($DA0C),HL
        POP     HL
        LD      ($DA0E),HL
        POP     HL
        LD      ($DA10),HL
        POP     HL
        LD      ($DA12),HL
        POP     HL
        LD      ($DA14),HL
        POP     HL
        LD      ($DA16),HL
        POP     HL
        LD      ($DA18),HL
        POP     HL
        LD      ($DA1A),HL
        POP     HL
        LD      ($DA1C),HL
        POP     HL
        LD      ($DA1E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A00),HL
        POP     HL
        LD      ($5A02),HL
        POP     HL
        LD      ($5A04),HL
        POP     HL
        LD      ($5A06),HL
        POP     HL
        LD      ($5A08),HL
        POP     HL
        LD      ($5A0A),HL
        POP     HL
        LD      ($5A0C),HL
        POP     HL
        LD      ($5A0E),HL
        POP     HL
        LD      ($5A10),HL
        POP     HL
        LD      ($5A12),HL
        POP     HL
        LD      ($5A14),HL
        POP     HL
        LD      ($5A16),HL
        POP     HL
        LD      ($5A18),HL
        POP     HL
        LD      ($5A1A),HL
        POP     HL
        LD      ($5A1C),HL
        POP     HL
        LD      ($5A1E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA00),HL
        POP     HL
        LD      ($DA02),HL
        POP     HL
        LD      ($DA04),HL
        POP     HL
        LD      ($DA06),HL
        POP     HL
        LD      ($DA08),HL
        POP     HL
        LD      ($DA0A),HL
        POP     HL
        LD      ($DA0C),HL
        POP     HL
        LD      ($DA0E),HL
        POP     HL
        LD      ($DA10),HL
        POP     HL
        LD      ($DA12),HL
        POP     HL
        LD      ($DA14),HL
        POP     HL
        LD      ($DA16),HL
        POP     HL
        LD      ($DA18),HL
        POP     HL
        LD      ($DA1A),HL
        POP     HL
        LD      ($DA1C),HL
        POP     HL
        LD      ($DA1E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A20),HL
        POP     HL
        LD      ($5A22),HL
        POP     HL
        LD      ($5A24),HL
        POP     HL
        LD      ($5A26),HL
        POP     HL
        LD      ($5A28),HL
        POP     HL
        LD      ($5A2A),HL
        POP     HL
        LD      ($5A2C),HL
        POP     HL
        LD      ($5A2E),HL
        POP     HL
        LD      ($5A30),HL
        POP     HL
        LD      ($5A32),HL
        POP     HL
        LD      ($5A34),HL
        POP     HL
        LD      ($5A36),HL
        POP     HL
        LD      ($5A38),HL
        POP     HL
        LD      ($5A3A),HL
        POP     HL
        LD      ($5A3C),HL
        POP     HL
        LD      ($5A3E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA20),HL
        POP     HL
        LD      ($DA22),HL
        POP     HL
        LD      ($DA24),HL
        POP     HL
        LD      ($DA26),HL
        POP     HL
        LD      ($DA28),HL
        POP     HL
        LD      ($DA2A),HL
        POP     HL
        LD      ($DA2C),HL
        POP     HL
        LD      ($DA2E),HL
        POP     HL
        LD      ($DA30),HL
        POP     HL
        LD      ($DA32),HL
        POP     HL
        LD      ($DA34),HL
        POP     HL
        LD      ($DA36),HL
        POP     HL
        LD      ($DA38),HL
        POP     HL
        LD      ($DA3A),HL
        POP     HL
        LD      ($DA3C),HL
        POP     HL
        LD      ($DA3E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A20),HL
        POP     HL
        LD      ($5A22),HL
        POP     HL
        LD      ($5A24),HL
        POP     HL
        LD      ($5A26),HL
        POP     HL
        LD      ($5A28),HL
        POP     HL
        LD      ($5A2A),HL
        POP     HL
        LD      ($5A2C),HL
        POP     HL
        LD      ($5A2E),HL
        POP     HL
        LD      ($5A30),HL
        POP     HL
        LD      ($5A32),HL
        POP     HL
        LD      ($5A34),HL
        POP     HL
        LD      ($5A36),HL
        POP     HL
        LD      ($5A38),HL
        POP     HL
        LD      ($5A3A),HL
        POP     HL
        LD      ($5A3C),HL
        POP     HL
        LD      ($5A3E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA20),HL
        POP     HL
        LD      ($DA22),HL
        POP     HL
        LD      ($DA24),HL
        POP     HL
        LD      ($DA26),HL
        POP     HL
        LD      ($DA28),HL
        POP     HL
        LD      ($DA2A),HL
        POP     HL
        LD      ($DA2C),HL
        POP     HL
        LD      ($DA2E),HL
        POP     HL
        LD      ($DA30),HL
        POP     HL
        LD      ($DA32),HL
        POP     HL
        LD      ($DA34),HL
        POP     HL
        LD      ($DA36),HL
        POP     HL
        LD      ($DA38),HL
        POP     HL
        LD      ($DA3A),HL
        POP     HL
        LD      ($DA3C),HL
        POP     HL
        LD      ($DA3E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A40),HL
        POP     HL
        LD      ($5A42),HL
        POP     HL
        LD      ($5A44),HL
        POP     HL
        LD      ($5A46),HL
        POP     HL
        LD      ($5A48),HL
        POP     HL
        LD      ($5A4A),HL
        POP     HL
        LD      ($5A4C),HL
        POP     HL
        LD      ($5A4E),HL
        POP     HL
        LD      ($5A50),HL
        POP     HL
        LD      ($5A52),HL
        POP     HL
        LD      ($5A54),HL
        POP     HL
        LD      ($5A56),HL
        POP     HL
        LD      ($5A58),HL
        POP     HL
        LD      ($5A5A),HL
        POP     HL
        LD      ($5A5C),HL
        POP     HL
        LD      ($5A5E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA40),HL
        POP     HL
        LD      ($DA42),HL
        POP     HL
        LD      ($DA44),HL
        POP     HL
        LD      ($DA46),HL
        POP     HL
        LD      ($DA48),HL
        POP     HL
        LD      ($DA4A),HL
        POP     HL
        LD      ($DA4C),HL
        POP     HL
        LD      ($DA4E),HL
        POP     HL
        LD      ($DA50),HL
        POP     HL
        LD      ($DA52),HL
        POP     HL
        LD      ($DA54),HL
        POP     HL
        LD      ($DA56),HL
        POP     HL
        LD      ($DA58),HL
        POP     HL
        LD      ($DA5A),HL
        POP     HL
        LD      ($DA5C),HL
        POP     HL
        LD      ($DA5E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A40),HL
        POP     HL
        LD      ($5A42),HL
        POP     HL
        LD      ($5A44),HL
        POP     HL
        LD      ($5A46),HL
        POP     HL
        LD      ($5A48),HL
        POP     HL
        LD      ($5A4A),HL
        POP     HL
        LD      ($5A4C),HL
        POP     HL
        LD      ($5A4E),HL
        POP     HL
        LD      ($5A50),HL
        POP     HL
        LD      ($5A52),HL
        POP     HL
        LD      ($5A54),HL
        POP     HL
        LD      ($5A56),HL
        POP     HL
        LD      ($5A58),HL
        POP     HL
        LD      ($5A5A),HL
        POP     HL
        LD      ($5A5C),HL
        POP     HL
        LD      ($5A5E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA40),HL
        POP     HL
        LD      ($DA42),HL
        POP     HL
        LD      ($DA44),HL
        POP     HL
        LD      ($DA46),HL
        POP     HL
        LD      ($DA48),HL
        POP     HL
        LD      ($DA4A),HL
        POP     HL
        LD      ($DA4C),HL
        POP     HL
        LD      ($DA4E),HL
        POP     HL
        LD      ($DA50),HL
        POP     HL
        LD      ($DA52),HL
        POP     HL
        LD      ($DA54),HL
        POP     HL
        LD      ($DA56),HL
        POP     HL
        LD      ($DA58),HL
        POP     HL
        LD      ($DA5A),HL
        POP     HL
        LD      ($DA5C),HL
        POP     HL
        LD      ($DA5E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A60),HL
        POP     HL
        LD      ($5A62),HL
        POP     HL
        LD      ($5A64),HL
        POP     HL
        LD      ($5A66),HL
        POP     HL
        LD      ($5A68),HL
        POP     HL
        LD      ($5A6A),HL
        POP     HL
        LD      ($5A6C),HL
        POP     HL
        LD      ($5A6E),HL
        POP     HL
        LD      ($5A70),HL
        POP     HL
        LD      ($5A72),HL
        POP     HL
        LD      ($5A74),HL
        POP     HL
        LD      ($5A76),HL
        POP     HL
        LD      ($5A78),HL
        POP     HL
        LD      ($5A7A),HL
        POP     HL
        LD      ($5A7C),HL
        POP     HL
        LD      ($5A7E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA60),HL
        POP     HL
        LD      ($DA62),HL
        POP     HL
        LD      ($DA64),HL
        POP     HL
        LD      ($DA66),HL
        POP     HL
        LD      ($DA68),HL
        POP     HL
        LD      ($DA6A),HL
        POP     HL
        LD      ($DA6C),HL
        POP     HL
        LD      ($DA6E),HL
        POP     HL
        LD      ($DA70),HL
        POP     HL
        LD      ($DA72),HL
        POP     HL
        LD      ($DA74),HL
        POP     HL
        LD      ($DA76),HL
        POP     HL
        LD      ($DA78),HL
        POP     HL
        LD      ($DA7A),HL
        POP     HL
        LD      ($DA7C),HL
        POP     HL
        LD      ($DA7E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A60),HL
        POP     HL
        LD      ($5A62),HL
        POP     HL
        LD      ($5A64),HL
        POP     HL
        LD      ($5A66),HL
        POP     HL
        LD      ($5A68),HL
        POP     HL
        LD      ($5A6A),HL
        POP     HL
        LD      ($5A6C),HL
        POP     HL
        LD      ($5A6E),HL
        POP     HL
        LD      ($5A70),HL
        POP     HL
        LD      ($5A72),HL
        POP     HL
        LD      ($5A74),HL
        POP     HL
        LD      ($5A76),HL
        POP     HL
        LD      ($5A78),HL
        POP     HL
        LD      ($5A7A),HL
        POP     HL
        LD      ($5A7C),HL
        POP     HL
        LD      ($5A7E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA60),HL
        POP     HL
        LD      ($DA62),HL
        POP     HL
        LD      ($DA64),HL
        POP     HL
        LD      ($DA66),HL
        POP     HL
        LD      ($DA68),HL
        POP     HL
        LD      ($DA6A),HL
        POP     HL
        LD      ($DA6C),HL
        POP     HL
        LD      ($DA6E),HL
        POP     HL
        LD      ($DA70),HL
        POP     HL
        LD      ($DA72),HL
        POP     HL
        LD      ($DA74),HL
        POP     HL
        LD      ($DA76),HL
        POP     HL
        LD      ($DA78),HL
        POP     HL
        LD      ($DA7A),HL
        POP     HL
        LD      ($DA7C),HL
        POP     HL
        LD      ($DA7E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A80),HL
        POP     HL
        LD      ($5A82),HL
        POP     HL
        LD      ($5A84),HL
        POP     HL
        LD      ($5A86),HL
        POP     HL
        LD      ($5A88),HL
        POP     HL
        LD      ($5A8A),HL
        POP     HL
        LD      ($5A8C),HL
        POP     HL
        LD      ($5A8E),HL
        POP     HL
        LD      ($5A90),HL
        POP     HL
        LD      ($5A92),HL
        POP     HL
        LD      ($5A94),HL
        POP     HL
        LD      ($5A96),HL
        POP     HL
        LD      ($5A98),HL
        POP     HL
        LD      ($5A9A),HL
        POP     HL
        LD      ($5A9C),HL
        POP     HL
        LD      ($5A9E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA80),HL
        POP     HL
        LD      ($DA82),HL
        POP     HL
        LD      ($DA84),HL
        POP     HL
        LD      ($DA86),HL
        POP     HL
        LD      ($DA88),HL
        POP     HL
        LD      ($DA8A),HL
        POP     HL
        LD      ($DA8C),HL
        POP     HL
        LD      ($DA8E),HL
        POP     HL
        LD      ($DA90),HL
        POP     HL
        LD      ($DA92),HL
        POP     HL
        LD      ($DA94),HL
        POP     HL
        LD      ($DA96),HL
        POP     HL
        LD      ($DA98),HL
        POP     HL
        LD      ($DA9A),HL
        POP     HL
        LD      ($DA9C),HL
        POP     HL
        LD      ($DA9E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5A80),HL
        POP     HL
        LD      ($5A82),HL
        POP     HL
        LD      ($5A84),HL
        POP     HL
        LD      ($5A86),HL
        POP     HL
        LD      ($5A88),HL
        POP     HL
        LD      ($5A8A),HL
        POP     HL
        LD      ($5A8C),HL
        POP     HL
        LD      ($5A8E),HL
        POP     HL
        LD      ($5A90),HL
        POP     HL
        LD      ($5A92),HL
        POP     HL
        LD      ($5A94),HL
        POP     HL
        LD      ($5A96),HL
        POP     HL
        LD      ($5A98),HL
        POP     HL
        LD      ($5A9A),HL
        POP     HL
        LD      ($5A9C),HL
        POP     HL
        LD      ($5A9E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DA80),HL
        POP     HL
        LD      ($DA82),HL
        POP     HL
        LD      ($DA84),HL
        POP     HL
        LD      ($DA86),HL
        POP     HL
        LD      ($DA88),HL
        POP     HL
        LD      ($DA8A),HL
        POP     HL
        LD      ($DA8C),HL
        POP     HL
        LD      ($DA8E),HL
        POP     HL
        LD      ($DA90),HL
        POP     HL
        LD      ($DA92),HL
        POP     HL
        LD      ($DA94),HL
        POP     HL
        LD      ($DA96),HL
        POP     HL
        LD      ($DA98),HL
        POP     HL
        LD      ($DA9A),HL
        POP     HL
        LD      ($DA9C),HL
        POP     HL
        LD      ($DA9E),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5AA0),HL
        POP     HL
        LD      ($5AA2),HL
        POP     HL
        LD      ($5AA4),HL
        POP     HL
        LD      ($5AA6),HL
        POP     HL
        LD      ($5AA8),HL
        POP     HL
        LD      ($5AAA),HL
        POP     HL
        LD      ($5AAC),HL
        POP     HL
        LD      ($5AAE),HL
        POP     HL
        LD      ($5AB0),HL
        POP     HL
        LD      ($5AB2),HL
        POP     HL
        LD      ($5AB4),HL
        POP     HL
        LD      ($5AB6),HL
        POP     HL
        LD      ($5AB8),HL
        POP     HL
        LD      ($5ABA),HL
        POP     HL
        LD      ($5ABC),HL
        POP     HL
        LD      ($5ABE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DAA0),HL
        POP     HL
        LD      ($DAA2),HL
        POP     HL
        LD      ($DAA4),HL
        POP     HL
        LD      ($DAA6),HL
        POP     HL
        LD      ($DAA8),HL
        POP     HL
        LD      ($DAAA),HL
        POP     HL
        LD      ($DAAC),HL
        POP     HL
        LD      ($DAAE),HL
        POP     HL
        LD      ($DAB0),HL
        POP     HL
        LD      ($DAB2),HL
        POP     HL
        LD      ($DAB4),HL
        POP     HL
        LD      ($DAB6),HL
        POP     HL
        LD      ($DAB8),HL
        POP     HL
        LD      ($DABA),HL
        POP     HL
        LD      ($DABC),HL
        POP     HL
        LD      ($DABE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5AA0),HL
        POP     HL
        LD      ($5AA2),HL
        POP     HL
        LD      ($5AA4),HL
        POP     HL
        LD      ($5AA6),HL
        POP     HL
        LD      ($5AA8),HL
        POP     HL
        LD      ($5AAA),HL
        POP     HL
        LD      ($5AAC),HL
        POP     HL
        LD      ($5AAE),HL
        POP     HL
        LD      ($5AB0),HL
        POP     HL
        LD      ($5AB2),HL
        POP     HL
        LD      ($5AB4),HL
        POP     HL
        LD      ($5AB6),HL
        POP     HL
        LD      ($5AB8),HL
        POP     HL
        LD      ($5ABA),HL
        POP     HL
        LD      ($5ABC),HL
        POP     HL
        LD      ($5ABE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DAA0),HL
        POP     HL
        LD      ($DAA2),HL
        POP     HL
        LD      ($DAA4),HL
        POP     HL
        LD      ($DAA6),HL
        POP     HL
        LD      ($DAA8),HL
        POP     HL
        LD      ($DAAA),HL
        POP     HL
        LD      ($DAAC),HL
        POP     HL
        LD      ($DAAE),HL
        POP     HL
        LD      ($DAB0),HL
        POP     HL
        LD      ($DAB2),HL
        POP     HL
        LD      ($DAB4),HL
        POP     HL
        LD      ($DAB6),HL
        POP     HL
        LD      ($DAB8),HL
        POP     HL
        LD      ($DABA),HL
        POP     HL
        LD      ($DABC),HL
        POP     HL
        LD      ($DABE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5AC0),HL
        POP     HL
        LD      ($5AC2),HL
        POP     HL
        LD      ($5AC4),HL
        POP     HL
        LD      ($5AC6),HL
        POP     HL
        LD      ($5AC8),HL
        POP     HL
        LD      ($5ACA),HL
        POP     HL
        LD      ($5ACC),HL
        POP     HL
        LD      ($5ACE),HL
        POP     HL
        LD      ($5AD0),HL
        POP     HL
        LD      ($5AD2),HL
        POP     HL
        LD      ($5AD4),HL
        POP     HL
        LD      ($5AD6),HL
        POP     HL
        LD      ($5AD8),HL
        POP     HL
        LD      ($5ADA),HL
        POP     HL
        LD      ($5ADC),HL
        POP     HL
        LD      ($5ADE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DAC0),HL
        POP     HL
        LD      ($DAC2),HL
        POP     HL
        LD      ($DAC4),HL
        POP     HL
        LD      ($DAC6),HL
        POP     HL
        LD      ($DAC8),HL
        POP     HL
        LD      ($DACA),HL
        POP     HL
        LD      ($DACC),HL
        POP     HL
        LD      ($DACE),HL
        POP     HL
        LD      ($DAD0),HL
        POP     HL
        LD      ($DAD2),HL
        POP     HL
        LD      ($DAD4),HL
        POP     HL
        LD      ($DAD6),HL
        POP     HL
        LD      ($DAD8),HL
        POP     HL
        LD      ($DADA),HL
        POP     HL
        LD      ($DADC),HL
        POP     HL
        LD      ($DADE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5AC0),HL
        POP     HL
        LD      ($5AC2),HL
        POP     HL
        LD      ($5AC4),HL
        POP     HL
        LD      ($5AC6),HL
        POP     HL
        LD      ($5AC8),HL
        POP     HL
        LD      ($5ACA),HL
        POP     HL
        LD      ($5ACC),HL
        POP     HL
        LD      ($5ACE),HL
        POP     HL
        LD      ($5AD0),HL
        POP     HL
        LD      ($5AD2),HL
        POP     HL
        LD      ($5AD4),HL
        POP     HL
        LD      ($5AD6),HL
        POP     HL
        LD      ($5AD8),HL
        POP     HL
        LD      ($5ADA),HL
        POP     HL
        LD      ($5ADC),HL
        POP     HL
        LD      ($5ADE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DAC0),HL
        POP     HL
        LD      ($DAC2),HL
        POP     HL
        LD      ($DAC4),HL
        POP     HL
        LD      ($DAC6),HL
        POP     HL
        LD      ($DAC8),HL
        POP     HL
        LD      ($DACA),HL
        POP     HL
        LD      ($DACC),HL
        POP     HL
        LD      ($DACE),HL
        POP     HL
        LD      ($DAD0),HL
        POP     HL
        LD      ($DAD2),HL
        POP     HL
        LD      ($DAD4),HL
        POP     HL
        LD      ($DAD6),HL
        POP     HL
        LD      ($DAD8),HL
        POP     HL
        LD      ($DADA),HL
        POP     HL
        LD      ($DADC),HL
        POP     HL
        LD      ($DADE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5AE0),HL
        POP     HL
        LD      ($5AE2),HL
        POP     HL
        LD      ($5AE4),HL
        POP     HL
        LD      ($5AE6),HL
        POP     HL
        LD      ($5AE8),HL
        POP     HL
        LD      ($5AEA),HL
        POP     HL
        LD      ($5AEC),HL
        POP     HL
        LD      ($5AEE),HL
        POP     HL
        LD      ($5AF0),HL
        POP     HL
        LD      ($5AF2),HL
        POP     HL
        LD      ($5AF4),HL
        POP     HL
        LD      ($5AF6),HL
        POP     HL
        LD      ($5AF8),HL
        POP     HL
        LD      ($5AFA),HL
        POP     HL
        LD      ($5AFC),HL
        POP     HL
        LD      ($5AFE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DAE0),HL
        POP     HL
        LD      ($DAE2),HL
        POP     HL
        LD      ($DAE4),HL
        POP     HL
        LD      ($DAE6),HL
        POP     HL
        LD      ($DAE8),HL
        POP     HL
        LD      ($DAEA),HL
        POP     HL
        LD      ($DAEC),HL
        POP     HL
        LD      ($DAEE),HL
        POP     HL
        LD      ($DAF0),HL
        POP     HL
        LD      ($DAF2),HL
        POP     HL
        LD      ($DAF4),HL
        POP     HL
        LD      ($DAF6),HL
        POP     HL
        LD      ($DAF8),HL
        POP     HL
        LD      ($DAFA),HL
        POP     HL
        LD      ($DAFC),HL
        POP     HL
        LD      ($DAFE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),D
        NOP
        POP     HL
        LD      ($5AE0),HL
        POP     HL
        LD      ($5AE2),HL
        POP     HL
        LD      ($5AE4),HL
        POP     HL
        LD      ($5AE6),HL
        POP     HL
        LD      ($5AE8),HL
        POP     HL
        LD      ($5AEA),HL
        POP     HL
        LD      ($5AEC),HL
        POP     HL
        LD      ($5AEE),HL
        POP     HL
        LD      ($5AF0),HL
        POP     HL
        LD      ($5AF2),HL
        POP     HL
        LD      ($5AF4),HL
        POP     HL
        LD      ($5AF6),HL
        POP     HL
        LD      ($5AF8),HL
        POP     HL
        LD      ($5AFA),HL
        POP     HL
        LD      ($5AFC),HL
        POP     HL
        LD      ($5AFE),HL
        NOP
        NOP
        NOP
        NOP

        OUT     (C),E
        NOP
        POP     HL
        LD      ($DAE0),HL
        POP     HL
        LD      ($DAE2),HL
        POP     HL
        LD      ($DAE4),HL
        POP     HL
        LD      ($DAE6),HL
        POP     HL
        LD      ($DAE8),HL
        POP     HL
        LD      ($DAEA),HL
        POP     HL
        LD      ($DAEC),HL
        POP     HL
        LD      ($DAEE),HL
        POP     HL
        LD      ($DAF0),HL
        POP     HL
        LD      ($DAF2),HL
        POP     HL
        LD      ($DAF4),HL
        POP     HL
        LD      ($DAF6),HL
        POP     HL
        LD      ($DAF8),HL
        POP     HL
        LD      ($DAFA),HL
        POP     HL
        LD      ($DAFC),HL
        POP     HL
        LD      ($DAFE),HL
        NOP
        NOP
        NOP
        NOP

        ; The raster engine ends on screen 5. Restore the interrupted
        ; stack and registers; do not add a whole-frame page toggle.
        LD      SP,(SavedSP)
        POP     HL
        POP     DE
        POP     BC
        POP     AF
        EI
        RETI

SavedSP:
        DW      0
Mode16Flag:
        DB      0
Mode32Flag:
        DB      0
; Sixteen Spectrum attribute colour entries: normal 0-7, then bright 0-7.
; Each entry occupies two adjacent attribute cells (16 vertical bands).
; Bright black is included as an attribute entry, although it looks black.
MCData16Pattern:
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      64,64,65,65,66,66,67,67,68,68,69,69,70,70,71,71

; Colour data for the full-screen MC 2x8 raster engine. Screen 5 and
; screen 7 are alternated every two raster lines, not once per frame.
; Two complete 16-attribute palettes for the SAME bitmap.
; Both pages contain normal 0..7 and BRIGHT 0..7.
; Page B changes only the order of those same 16 attributes.
; Two full attribute tables for one shared checker-pattern bitmap.
; Each page uses all eight normal and all eight BRIGHT colours as INK/PAPER.
; Page B swaps INK and PAPER for each pair: same 16 colours, new attributes.
; The bitmap is $AA, so every cell visibly uses both attribute colours.
MCData32PatternA:
        DB      8,17,26,35,44,53,62,7
        DB      72,81,90,99,108,117,126,71
        DB      8,17,26,35,44,53,62,7
        DB      72,81,90,99,108,117,126,71
MCData32PatternB:
        DB      1,10,19,28,37,46,55,56
        DB      65,74,83,92,101,110,119,120
        DB      1,10,19,28,37,46,55,56
        DB      65,74,83,92,101,110,119,120

; 96 raster slots are divided into four 24-slot test bands.
; Each 8-pixel column shows a colour pair across the alternating screens:
;   bank 5 supplies the low three bits, bank 7 supplies the high three bits.
; The four bands contain 8, 16, 24 and 32 distinct colour pairs.
; The first band uses all eight base colours against white.
; One 32-attribute row: four character cells per each of the 8 colours.
; Repeated for all 96 raster slots (192 lines, two lines per slot).
; 96 raster slots: four 24-slot bands (8, 16, 24 and 32 distinct pairs).
; Each four-slot attribute-row group is D,E,D,E: screen 5 receives the
; first component and screen 7 the second. A permuted pair order avoids
; broad repeated vertical stripes; successive 2-line slots alternate pages.
; Stable 8-colour raster stream: both pages receive identical attributes.
MCData:
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7
        DB      0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7

; 32-colour-pair stream. Four slots per attribute row are D,E,D,E.
; Six rows per band: 8, 16, 24 and 32 distinct page-colour pairs.
; Screen 5 supplies pair bits 0..2; screen 7 supplies pair bits 3..4.
; 96 raster slots, four slots per attribute row: D,E,D,E.
; Six rows per band provide 8, 16, 24 and 32 distinct colour pairs.
; Screen 5 uses INK (bits 0..2); screen 7 uses PAPER (bits 3..5).
; Each colour pair occupies the widest possible run of adjacent cells.
; 32-colour temporal test: each page carries the same 16-colour set.
; Screen 5 uses normal/BRIGHT versions of INK 0..7 across 32 cells.
; Screen 7 keeps those same 16 colours but changes their cell attributes.
; The raster stream updates one hidden page per slot: D,E,D,E.
; Each attribute row is revisited four times per two scanlines.
; Raster source for two full attribute tables, not split INK/PAPER data.
; D slots write page 5's table A; E slots write page 7's table B.
; A and B contain exactly the same 16 attribute colours in different order.
; D,E,D,E repeats each page's complete 32-byte attribute row twice.
; The bitmap in both screen banks is identical.
; Four raster slots are D,E,D,E. Therefore the source order must be A,B,A,B:
; D writes A to hidden page 5 twice; E writes B to hidden page 7 twice.
; Each page keeps one stable complete 16-attribute row for both scanlines.
; 24 attribute rows x four 2-line raster slots (A,B,A,B).
; D updates the hidden screen-5 table; E updates the hidden screen-7 table.
; Repeating A and B on their respective second visit keeps each 8-line
; character row stable while the visible screen changes every two lines.
; 24 attribute rows x four 2-line raster slots (A,B,A,B).
; D updates the hidden screen-5 table; E updates the hidden screen-7 table.
; Repeating A and B on their respective second visit keeps each 8-line
; character row stable while the visible screen changes every two lines.
MCData32Stream:
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
        DB      8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71,8,17,26,35,44,53,62,7,72,81,90,99,108,117,126,71
        DB      1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120,1,10,19,28,37,46,55,56,65,74,83,92,101,110,119,120
; Per-scanline Spectrum bitmap offsets:
; ((y AND C0h)<<5) | ((y AND 07h)<<8) | ((y AND 38h)<<2).
CheckerLineTable:
        DW      $0000
        DB      $F0
        DW      $0100
        DB      $F0
        DW      $0200
        DB      $F0
        DW      $0300
        DB      $F0
        DW      $0400
        DB      $0F
        DW      $0500
        DB      $0F
        DW      $0600
        DB      $0F
        DW      $0700
        DB      $0F
        DW      $0020
        DB      $F0
        DW      $0120
        DB      $F0
        DW      $0220
        DB      $F0
        DW      $0320
        DB      $F0
        DW      $0420
        DB      $0F
        DW      $0520
        DB      $0F
        DW      $0620
        DB      $0F
        DW      $0720
        DB      $0F
        DW      $0040
        DB      $F0
        DW      $0140
        DB      $F0
        DW      $0240
        DB      $F0
        DW      $0340
        DB      $F0
        DW      $0440
        DB      $0F
        DW      $0540
        DB      $0F
        DW      $0640
        DB      $0F
        DW      $0740
        DB      $0F
        DW      $0060
        DB      $F0
        DW      $0160
        DB      $F0
        DW      $0260
        DB      $F0
        DW      $0360
        DB      $F0
        DW      $0460
        DB      $0F
        DW      $0560
        DB      $0F
        DW      $0660
        DB      $0F
        DW      $0760
        DB      $0F
        DW      $0080
        DB      $F0
        DW      $0180
        DB      $F0
        DW      $0280
        DB      $F0
        DW      $0380
        DB      $F0
        DW      $0480
        DB      $0F
        DW      $0580
        DB      $0F
        DW      $0680
        DB      $0F
        DW      $0780
        DB      $0F
        DW      $00A0
        DB      $F0
        DW      $01A0
        DB      $F0
        DW      $02A0
        DB      $F0
        DW      $03A0
        DB      $F0
        DW      $04A0
        DB      $0F
        DW      $05A0
        DB      $0F
        DW      $06A0
        DB      $0F
        DW      $07A0
        DB      $0F
        DW      $00C0
        DB      $F0
        DW      $01C0
        DB      $F0
        DW      $02C0
        DB      $F0
        DW      $03C0
        DB      $F0
        DW      $04C0
        DB      $0F
        DW      $05C0
        DB      $0F
        DW      $06C0
        DB      $0F
        DW      $07C0
        DB      $0F
        DW      $00E0
        DB      $F0
        DW      $01E0
        DB      $F0
        DW      $02E0
        DB      $F0
        DW      $03E0
        DB      $F0
        DW      $04E0
        DB      $0F
        DW      $05E0
        DB      $0F
        DW      $06E0
        DB      $0F
        DW      $07E0
        DB      $0F
        DW      $0800
        DB      $F0
        DW      $0900
        DB      $F0
        DW      $0A00
        DB      $F0
        DW      $0B00
        DB      $F0
        DW      $0C00
        DB      $0F
        DW      $0D00
        DB      $0F
        DW      $0E00
        DB      $0F
        DW      $0F00
        DB      $0F
        DW      $0820
        DB      $F0
        DW      $0920
        DB      $F0
        DW      $0A20
        DB      $F0
        DW      $0B20
        DB      $F0
        DW      $0C20
        DB      $0F
        DW      $0D20
        DB      $0F
        DW      $0E20
        DB      $0F
        DW      $0F20
        DB      $0F
        DW      $0840
        DB      $F0
        DW      $0940
        DB      $F0
        DW      $0A40
        DB      $F0
        DW      $0B40
        DB      $F0
        DW      $0C40
        DB      $0F
        DW      $0D40
        DB      $0F
        DW      $0E40
        DB      $0F
        DW      $0F40
        DB      $0F
        DW      $0860
        DB      $F0
        DW      $0960
        DB      $F0
        DW      $0A60
        DB      $F0
        DW      $0B60
        DB      $F0
        DW      $0C60
        DB      $0F
        DW      $0D60
        DB      $0F
        DW      $0E60
        DB      $0F
        DW      $0F60
        DB      $0F
        DW      $0880
        DB      $F0
        DW      $0980
        DB      $F0
        DW      $0A80
        DB      $F0
        DW      $0B80
        DB      $F0
        DW      $0C80
        DB      $0F
        DW      $0D80
        DB      $0F
        DW      $0E80
        DB      $0F
        DW      $0F80
        DB      $0F
        DW      $08A0
        DB      $F0
        DW      $09A0
        DB      $F0
        DW      $0AA0
        DB      $F0
        DW      $0BA0
        DB      $F0
        DW      $0CA0
        DB      $0F
        DW      $0DA0
        DB      $0F
        DW      $0EA0
        DB      $0F
        DW      $0FA0
        DB      $0F
        DW      $08C0
        DB      $F0
        DW      $09C0
        DB      $F0
        DW      $0AC0
        DB      $F0
        DW      $0BC0
        DB      $F0
        DW      $0CC0
        DB      $0F
        DW      $0DC0
        DB      $0F
        DW      $0EC0
        DB      $0F
        DW      $0FC0
        DB      $0F
        DW      $08E0
        DB      $F0
        DW      $09E0
        DB      $F0
        DW      $0AE0
        DB      $F0
        DW      $0BE0
        DB      $F0
        DW      $0CE0
        DB      $0F
        DW      $0DE0
        DB      $0F
        DW      $0EE0
        DB      $0F
        DW      $0FE0
        DB      $0F
        DW      $1000
        DB      $F0
        DW      $1100
        DB      $F0
        DW      $1200
        DB      $F0
        DW      $1300
        DB      $F0
        DW      $1400
        DB      $0F
        DW      $1500
        DB      $0F
        DW      $1600
        DB      $0F
        DW      $1700
        DB      $0F
        DW      $1020
        DB      $F0
        DW      $1120
        DB      $F0
        DW      $1220
        DB      $F0
        DW      $1320
        DB      $F0
        DW      $1420
        DB      $0F
        DW      $1520
        DB      $0F
        DW      $1620
        DB      $0F
        DW      $1720
        DB      $0F
        DW      $1040
        DB      $F0
        DW      $1140
        DB      $F0
        DW      $1240
        DB      $F0
        DW      $1340
        DB      $F0
        DW      $1440
        DB      $0F
        DW      $1540
        DB      $0F
        DW      $1640
        DB      $0F
        DW      $1740
        DB      $0F
        DW      $1060
        DB      $F0
        DW      $1160
        DB      $F0
        DW      $1260
        DB      $F0
        DW      $1360
        DB      $F0
        DW      $1460
        DB      $0F
        DW      $1560
        DB      $0F
        DW      $1660
        DB      $0F
        DW      $1760
        DB      $0F
        DW      $1080
        DB      $F0
        DW      $1180
        DB      $F0
        DW      $1280
        DB      $F0
        DW      $1380
        DB      $F0
        DW      $1480
        DB      $0F
        DW      $1580
        DB      $0F
        DW      $1680
        DB      $0F
        DW      $1780
        DB      $0F
        DW      $10A0
        DB      $F0
        DW      $11A0
        DB      $F0
        DW      $12A0
        DB      $F0
        DW      $13A0
        DB      $F0
        DW      $14A0
        DB      $0F
        DW      $15A0
        DB      $0F
        DW      $16A0
        DB      $0F
        DW      $17A0
        DB      $0F
        DW      $10C0
        DB      $F0
        DW      $11C0
        DB      $F0
        DW      $12C0
        DB      $F0
        DW      $13C0
        DB      $F0
        DW      $14C0
        DB      $0F
        DW      $15C0
        DB      $0F
        DW      $16C0
        DB      $0F
        DW      $17C0
        DB      $0F
        DW      $10E0
        DB      $F0
        DW      $11E0
        DB      $F0
        DW      $12E0
        DB      $F0
        DW      $13E0
        DB      $F0
        DW      $14E0
        DB      $0F
        DW      $15E0
        DB      $0F
        DW      $16E0
        DB      $0F
        DW      $17E0
        DB      $0F
CheckerLineTableEnd:

ProgramEnd:

; =========================================================================
; TR-DOS BASIC autostart loader.
; Loads P138MAIN.C at 8000h and starts it.
; Keep the disk filename exactly "boot.B" (uppercase extension).
; =========================================================================
        ORG     $6000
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
