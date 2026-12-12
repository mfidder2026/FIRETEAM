// hoog.asm — kaarten buiten het gewone geheugen (tools/maps.py: maps_hoog.asm, maps_hoogd.asm)
//   $d000-$dfff  RAM onder de I/O: staat in het spelbestand op $c000 en gaat bij de start hierheen
//   $e000-$fff9  RAM onder de KERNAL: het bestand DATA, dat de lader na het spel laadt
// Alleen loadMission leest ze, met $01 = $34 (alles RAM) en zonder interrupts.

// bij de start (met sei): $c000-$cfff naar $d000-$dfff; daarna is $c000 de kaartbuffer
hiInit:
        lda #$34
        sta $01
        ldx #0
!:      .for (var p = 0; p < 16; p++) {
                lda $c000 + p * $100, x
                sta $d000 + p * $100, x
        }
        inx
        bne !-
        lda #$36
        sta $01
#if AUTOTEST
!:      lda hiReady                 // de testopstelling zet DATA zelf in het geheugen en dan hier $a5
        cmp #$a5
        bne !-
#endif
        rts

// kaart uitpakken (ptr) en de tekenbank laden, met alle RAM zichtbaar
loadMission:
        lda #<nmiRti                // een NMI (RESTORE) gaat zolang via de RAM-vector
        sta $fffa
        lda #>nmiRti
        sta $fffb
        php
        sei
        lda #$34
        sta $01
        jsr unpackMap
        jsr loadBank
        lda #$36
        sta $01
        plp
        rts
nmiRti: rti

#if AUTOTEST
hiReady: .byte 0
#endif
