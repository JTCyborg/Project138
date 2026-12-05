; =========================================================================
; PROJECT138 — PENTAGON 1024 SINGLE-CELL MULTICOLOR TIMING TEST
; Target: ZX Spectrum Pentagon 1024.
;
; The first attribute cell is prepared as a solid INK block.
; At each IM 2 interrupt its attribute is restored to blue (INK=1).
; Around the top of the active display, the border changes to green.
; Approximately one raster line later the attribute changes to red (INK=2).
; Expected result: the first scanline of the 8x8 cell is blue, the remaining
; scanlines are red. This is a timing probe, not a full-screen multicolor yet.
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

; Make the first 8x8 pixel cell solid INK.
; Spectrum bitmap scanlines for character row zero are 100h apart.
PrepareAttributeCell:
        LD      HL,$4000
        LD      DE,$0100
        LD      B,8
FillAttributeCell:
        LD      (HL),$FF
        ADD     HL,DE
        DJNZ    FillAttributeCell

        ; INK=1 (blue), PAPER=0 (black), normal brightness.
        LD      A,1
        LD      ($5800),A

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
        DB      "SINGLE-CELL MC TEST",13
        DB      "BLUE THEN RED",13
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

        ; Frame marker and restore the original attribute before active video.
        LD      A,3
        OUT     ($FE),A
        LD      A,1
        LD      ($5800),A

        ; Calibrated INT-to-top-of-display delay (686 iterations).
        LD      BC,686
PurpleDelay:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,PurpleDelay

        ; Border marker at the calibrated display boundary.
        LD      A,4
        OUT     ($FE),A

        ; Move approximately one raster line into the active display.
        LD      BC,8
RasterOffset:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterOffset

        ; The first scanline was blue; the next scanline starts red.
        LD      A,2
        LD      ($5800),A

        ; Change the attribute approximately once per 224-T raster line.
        ; 7 loop iterations (177 T) + setup (10 T) + four NOPs (16 T)
        ; + LD A,n (7 T) + LD (nn),A (13 T) = 223 T.

        LD      BC,7
RasterLine3:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterLine3
        NOP
        NOP
        NOP
        NOP
        LD      A,3              ; Magenta
        LD      ($5800),A

        LD      BC,7
RasterLine4:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterLine4
        NOP
        NOP
        NOP
        NOP
        LD      A,4              ; Green
        LD      ($5800),A

        LD      BC,7
RasterLine5:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterLine5
        NOP
        NOP
        NOP
        NOP
        LD      A,5              ; Cyan
        LD      ($5800),A

        LD      BC,7
RasterLine6:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterLine6
        NOP
        NOP
        NOP
        NOP
        LD      A,6              ; Yellow
        LD      ($5800),A

        LD      BC,7
RasterLine7:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterLine7
        NOP
        NOP
        NOP
        NOP
        LD      A,7              ; White
        LD      ($5800),A

        LD      BC,7
RasterLine8:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,RasterLine8
        NOP
        NOP
        NOP
        NOP
        LD      A,1              ; Blue
        LD      ($5800),A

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
