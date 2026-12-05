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

DelayCount      EQU     $8100
IM2Vector       EQU     $81FF
MAX_DELAY       EQU     2400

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
        LD      HL,1
        LD      (DelayCount),HL

        ; With I=$81 and interrupt bus byte FFh, IM 2 reads vector at 81FFh.
        LD      HL,InterruptHandler
        LD      (IM2Vector),HL
        LD      A,$81
        LD      I,A
        IM      2
        EI

RasterWait:
        HALT

        ; DEC BC / LD A,B / OR C / JR NZ = 26 T-states per iteration
        ; (last iteration is 5 T-states shorter).
        LD      BC,(DelayCount)
DelayLoop:
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,DelayLoop

        ; Marker color: the horizontal transition in the border is the
        ; measured raster phase for the current delay value.
        LD      A,2
        OUT     ($FE),A

        ; Increase delay by one iteration; sweep 1..MAX_DELAY, then restart at 1.
        LD      HL,(DelayCount)
        INC     HL
        LD      DE,MAX_DELAY
        OR      A
        SBC     HL,DE
        JR      C,StoreDelay
        LD      HL,1
StoreDelay:
        LD      (DelayCount),HL
        JR      RasterWait

StartupMessage:
        DB      13,13
        DB      "PROJECT138",13
        DB      "PENTAGON 1024",13,13
        DB      "TR-DOS BOOT OK",13
        DB      "RASTER PHASE SWEEP",13
        DB      "BORDER 1 -> 2 EACH FRAME",13
        DB      "DELAY STEP: 26 T-STATES",13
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
