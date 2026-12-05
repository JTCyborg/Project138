; =========================================================================
; PROJECT138 — PENTAGON 1024 ULA BORDER OUTPUT TEST
; Target: ZX Spectrum Pentagon 1024.
;
; Alternates border colors 1 and 2 using direct OUT ($FE),A writes.
; No interrupt handler or raster synchronization is involved.
; =========================================================================

        DEVICE  ZXSPECTRUM128
        EMPTYTRD "p138.trd"

        ORG     $8000

ProgramStart:
        DI
        LD      SP,$BFFF

        LD      A,0
        LD      (BorderColor),A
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
        DB      "IM2 INTERRUPT TEST",13
        DB      "BORDER TOGGLE AT 50 HZ",13
        DB      0

; IM 2 vector for I=$81 and interrupt bus byte FFh.
        ORG     $81FF
        DW      InterruptHandler

        ORG     $8201
InterruptHandler:
        PUSH    AF
        LD      A,(BorderColor)
        XOR     1
        LD      (BorderColor),A
        OUT     ($FE),A
        POP     AF
        EI
        RETI

BorderColor:
        DB      0

ProgramEnd:

1454