; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Keyboard and joysticks
; $01a48-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; ReadKeyboard - CIA-A serial data, translated through KeyMap
;-----------------------------------------------------------------------------
; Called from VBlank
ReadKeyboard:
		move.w  (CUSTOM+INTREQR).l,d0                     ; $01a48
		andi.w  #$8,d0                                    ; $01a4e
		beq.w   ReadKeyboard_Ack                          ; $01a52
		moveq   #0,d0                                     ; $01a56
		move.b  (CIAA+CIASDR).l,d0                        ; $01a58
		ror.b   #$1,d0                                    ; $01a5e
		not.b   d0                                        ; $01a60
		cmp.w   (LastRawKey).w,d0                         ; $01a62
		beq.w   ReadKeyboard_Ack                          ; $01a66
		move.w  d0,(LastRawKey).w                         ; $01a6a
		lea.l   (KeyMap).l,a1                             ; $01a6e
		move.b  d0,d1                                     ; $01a74
		move.b  d1,d2                                     ; $01a76
		andi.w  #$80,d2                                   ; $01a78
		andi.w  #$7f,d1                                   ; $01a7c
		move.b  (a1,d1.w),d0                              ; $01a80
		or.w    d2,d0                                     ; $01a84
		lea.l   (LastKey).w,a0                            ; $01a86
		btst.l  #$7,d0                                    ; $01a8a
		bne.w   ReadKeyboard_Store                        ; $01a8e
		move.w  #$3,d1                                    ; $01a92
ReadKeyboard_Loop:
		move.b  (a0,d1.w),$1(a0,d1.w)                     ; $01a96
		dbra    d1,ReadKeyboard_Loop                      ; $01a9c
ReadKeyboard_Store:
		move.b  d0,(a0)                                   ; $01aa0
ReadKeyboard_Ack:
		move.b  #$40,(CIAA+CIACRA).l                      ; $01aa2  KDAT low: the keyboard handshake starts
		jsr     (ReadJoysticks).l                         ; $01aaa
		move.w  #$7ffe,d0                                 ; $01ab0  delay: ~110 us on a 7 MHz 68000, ~35 us on an A1200 (85 needed)
		move.w  d0,d1                                     ; $01ab4
		mulu.w  d1,d0                                     ; $01ab6
		mulu.w  d1,d0                                     ; $01ab8
		mulu.w  d1,d0                                     ; $01aba
		mulu.w  d1,d0                                     ; $01abc
		mulu.w  d1,d0                                     ; $01abe
		mulu.w  d1,d0                                     ; $01ac0
		mulu.w  d1,d0                                     ; $01ac2
		mulu.w  d1,d0                                     ; $01ac4
		mulu.w  d1,d0                                     ; $01ac6
		mulu.w  d1,d0                                     ; $01ac8
		mulu.w  d1,d0                                     ; $01aca
		mulu.w  d1,d0                                     ; $01acc
		clr.b   (CIAA+CIACRA).l                           ; $01ace  KDAT released: handshake over
		move.w  #$809,(CUSTOM+INTREQ).l                   ; $01ad4
		rts                                               ; $01adc

;-----------------------------------------------------------------------------
; KeyMap - raw Amiga key code -> the game's key code (ST/PC scan
; codes); $FF = ignored. docs/KEYS.md.
;-----------------------------------------------------------------------------
KeyMap:
		dc.b	$ff,$02,$03,$04,$05,$06,$07,$08,$09,$0a,$0b,$0c,$0d,$29,$ff,$70 ; $01ade
		dc.b	$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1a,$1b,$ff,$6d,$6e,$6f ; $01aee
		dc.b	$1e,$1f,$20,$21,$22,$23,$24,$25,$26,$27,$28,$ff,$ff,$6a,$6b,$6c ; $01afe
		dc.b	$ff,$2c,$2d,$2e,$2f,$30,$31,$32,$33,$34,$35,$ff,$6f,$67,$68,$69 ; $01b0e
		dc.b	$39,$0e,$0f,$72,$1c,$01,$53,$ff,$ff,$ff,$4a,$ff,$48,$50,$4d,$4b ; $01b1e
		dc.b	$3b,$3c,$3d,$3e,$3f,$40,$41,$42,$43,$44,$63,$64,$65,$66,$4e,$62 ; $01b2e
		dc.b	$2a,$36,$3a,$1d,$38,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff ; $01b3e
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff ; $01b4e

;-----------------------------------------------------------------------------
; ReadJoysticks - JOY0DAT/JOY1DAT + fire buttons (CIA-A PRA)
;-----------------------------------------------------------------------------
; Called from ReadKeyboard
ReadJoysticks:
		move.w  (CUSTOM+JOY0DAT).l,d0                     ; $01b5e
		move.b  (CIAA+CIAPRA).l,d7                        ; $01b64
		lsl.w   #$1,d7                                    ; $01b6a
		jsr     (DecodeJoystick).l                        ; $01b6c
		move.b  d0,(Joy0State).w                          ; $01b72
		move.w  (CUSTOM+JOY1DAT).l,d0                     ; $01b76
		move.b  (CIAA+CIAPRA).l,d7                        ; $01b7c
		jsr     (DecodeJoystick).l                        ; $01b82
		move.b  d0,(Joy1State).w                          ; $01b88
		rts                                               ; $01b8c

;-----------------------------------------------------------------------------
; DecodeJoystick - d0 = JOYxDAT: turn the counter bits into the
; game's direction bits (up, down, left, right; 0 = pressed)
;-----------------------------------------------------------------------------
; Called from ReadJoysticks
DecodeJoystick:
		move.w  d0,d1                                     ; $01b8e
		move.w  d0,d2                                     ; $01b90
		move.w  d0,d3                                     ; $01b92
		andi.w  #$2,d0                                    ; $01b94
		andi.w  #$200,d1                                  ; $01b98
		andi.w  #$1,d2                                    ; $01b9c
		andi.w  #$100,d3                                  ; $01ba0
		lsl.w   #$1,d2                                    ; $01ba4
		eor.w   d0,d2                                     ; $01ba6
		lsl.w   #$1,d3                                    ; $01ba8
		eor.w   d1,d3                                     ; $01baa
		lsr.w   #$8,d3                                    ; $01bac
		lsr.w   #$1,d3                                    ; $01bae
		lsr.w   #$7,d1                                    ; $01bb0
		lsl.w   #$2,d0                                    ; $01bb2
		or.w    d3,d0                                     ; $01bb4
		or.w    d2,d0                                     ; $01bb6
		or.w    d1,d0                                     ; $01bb8
		andi.w  #$80,d7                                   ; $01bba
		lsr.w   #$3,d7                                    ; $01bbe
		or.w    d7,d0                                     ; $01bc0
		eori.w  #$1f,d0                                   ; $01bc2
		rts                                               ; $01bc6
PicturesConverted:
		dc.w	$0000                                        ; $01bc8
