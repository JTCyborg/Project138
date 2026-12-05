; =========================================================================
; PROJECT138 — PENTAGON 1024 RASTER PHASE SWEEP
; Target: ZX Spectrum Pentagon 1024.
;
; Each frame:
;   - IM 2 handler resets the border to color 1;
;   - mainline waits for the interrupt, delays by N * 26 T-states;
;   - border changes to color 2;
;   - N increases by one, sweeping the border transition through the frame.
;
; The delay is measured from the return of the IM 2 handler, not directly
; from the electrical INT edge. The sweep is a visual calibration tool;
; it does not yet write screen attributes.
; =========================================================================

        DEVICE  ZXSPECTRUM128
        EMPTYTRD "p138.trd"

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
        ; With I=$81 and interrupt bus byte FFh, IM 2 reads vector at 81FFh.
        LD      HL,InterruptHandler
        LD      (IM2Vector),HL
        LD      A,$81
        LD      I,A
        IM      2
        EI

RasterWait:
        HALT

        ; Fixed phase: approximately 32 scanlines after the INT handler.
        ; 276 * 26 = 7176 T-states, plus loop setup and OUT overhead.
        LD      BC,276
DelayLoop:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,DelayLoop

        LD      A,2
        OUT     ($FE),A
        JR      RasterWait

StartupMessage:
        DB      13,13
        DB      "PROJECT138",13
        DB      "PENTAGON 1024",13,13
        DB      "TR-DOS BOOT OK",13
        DB      "FIXED RASTER PHASE",13
        DB      "BORDER SPLIT SHOULD BE STABLE",13
        DB      "DELAY: 276 X 26 T-STATES",13
        DB      0

        ; IM 2 vector occupies 81FFh-8200h.
        ORG     $81FF
        DW      InterruptHandler

        ORG     $8201
InterruptHandler:
        PUSH    AF
        LD      A,1
        OUT     ($FE),A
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
