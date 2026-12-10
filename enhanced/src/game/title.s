; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Title sequence: palettes, step table, copper bands, sparkles
; $02a1a-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; Palette - 16 black colours: the starting palette of the title,
; and a source of zeros (TStep_ClearBox).
;-----------------------------------------------------------------------------
Palette:
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $02a1a
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $02a2a

;-----------------------------------------------------------------------------
; PaletteFadeSource - colours the sparkle colour cycle starts from.
;-----------------------------------------------------------------------------
PaletteFadeSource:
		dc.w	$0000,$0600,$0800,$0a00,$0c00,$0e00,$0000,$0fff ; $02a3a
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $02a4a

;-----------------------------------------------------------------------------
; PaletteWork - the 16 colours the title VBlank loads each frame;
; the fades and colour cycles write here.
;-----------------------------------------------------------------------------
PaletteWork:
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $02a5a
PaletteWorkHi:
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $02a6a

;-----------------------------------------------------------------------------
; ResetTitle - title step 0, flags clear; PaletteWork = Palette (black).
;-----------------------------------------------------------------------------
; Called from GS8_Attract
ResetTitle:
		clr.w   (TitleStep).w                             ; $02a7a
		clr.w   (TitleStepDone).w                         ; $02a7e
		clr.w   (TitleFinished).w                         ; $02a82
		clr.w   (EchoesOn).w                              ; $02a86
		movem.l (Palette).w,d0-d7                         ; $02a8a
		movem.l d0-d7,(PaletteWork).w                     ; $02a90
		rts                                               ; $02a96

;-----------------------------------------------------------------------------
; TitleSequenceTick - steps through TitleStepTable (33 routines):
; palette fades (16-colour tables between the steps), picture reveal.
;-----------------------------------------------------------------------------
; Called from VBlankTitle
TitleSequenceTick:
		addq.w  #$1,(TitleStepFrames).w                   ; $02a98
		movem.l (Palette).w,d0-d7                         ; $02a9c
		tst.w   (TitleStep).w                             ; $02aa2
		beq.w   TitleTick_SetColours                      ; $02aa6
		movem.l (PaletteWork).w,d0-d7                     ; $02aaa
TitleTick_SetColours:
		movem.l d0-d7,(CUSTOM+COLOR00).l                  ; $02ab0
		tst.w   (TitleStepDone).w                         ; $02ab8
		beq.w   TitleTick_RunStep                         ; $02abc
		tst.w   (TitleFinished).w                         ; $02ac0
		bne.w   TitleSequenceTick_Exit                    ; $02ac4
		clr.w   (TitleStepDone).w                         ; $02ac8
		addq.w  #$1,(TitleStep).w                         ; $02acc
		clr.w   (TitleStepFrames).w                       ; $02ad0
TitleTick_RunStep:
		move.w  (TitleStep).w,d0                          ; $02ad4
		asl.w   #$2,d0                                    ; $02ad8
		cmpi.w  #$80,d0                                   ; $02ada
		blt.w   TitleTick_Call                            ; $02ade
		move.w  #$1,(TitleFinished).w                     ; $02ae2
		bra.w   TitleSequenceTick_Exit                    ; $02ae8
TitleTick_Call:
		lea.l   (TitleStepTable).l,a0                     ; $02aec
		movea.l (a0,d0.w),a0                              ; $02af2
		tst.w   (PauseFlag).w                             ; $02af6
		bne.w   TitleSequenceTick_Exit                    ; $02afa
		jsr     (a0)                                      ; $02afe
TitleSequenceTick_Exit:
		rts                                               ; $02b00

;-----------------------------------------------------------------------------
; TitleStepTable - one routine per title step (TitleStep 0-32).
;-----------------------------------------------------------------------------
TitleStepTable:
		dc.l	TStepNone		; $02b02
		dc.l	TStep01_CopperSetup		; $02b06
		dc.l	TStep02_RevealLogo		; $02b0a
		dc.l	TStep03_Sparkles		; $02b0e
		dc.l	TStep04_FadeToSparkles		; $02b12
		dc.l	TStep05_FadeOut		; $02b16
		dc.l	TStep06_ClearScreen		; $02b1a
		dc.l	TStep07_DrawLogo		; $02b1e
		dc.l	TStep08_DrawCredits		; $02b22
		dc.l	TStep09_DrawMusicCredit		; $02b26
		dc.l	TStep10_Fade		; $02b2a
		dc.l	TStep11_Fade		; $02b2e
		dc.l	TStep12_Fade		; $02b32
		dc.l	TStep13_FadeIn		; $02b36
		dc.l	TStep14_Hold		; $02b3a
		dc.l	TStep15_Fade		; $02b3e
		dc.l	TStep16_FadeLogo		; $02b42
		dc.l	TStep17_CreditsOnly		; $02b46
		dc.l	TStep18_Hold		; $02b4a
		dc.l	TStep19_Fade		; $02b4e
		dc.l	TStep_ClearBox		; $02b52
		dc.l	TStep21_Wait		; $02b56
		dc.l	TStep22_SetupTiles		; $02b5a
		dc.l	TStep23_TileReveal		; $02b5e
		dc.l	TStep24_PanelEffects		; $02b62
		dc.l	TStep25_Hold		; $02b66
		dc.l	TStep26_SetupSplit		; $02b6a
		dc.l	TStep27_SplitPanel		; $02b6e
		dc.l	TStep_ClearBox		; $02b72
		dc.l	TStep29_Wait		; $02b76
		dc.l	TStep30_DrawHelpPage		; $02b7a
		dc.l	TStep31_HelpColours		; $02b7e
		dc.l	TStepNone		; $02b82

;-----------------------------------------------------------------------------
; TStepNone - step 0 and the step after the last: nothing.
;-----------------------------------------------------------------------------
TStepNone:
		rts                                               ; $02b86
CopperBandLine:
		dc.w	$0000                                        ; $02b88
SparkleColourIndex:
		dc.w	$0000                                        ; $02b8a

;-----------------------------------------------------------------------------
; Step 1 - the copper bands start at line $23 (SetCopperBands);
; sparkle colour cycle from the start.
;-----------------------------------------------------------------------------
TStep01_CopperSetup:
		move.w  #$23,(CopperBandLine).w                   ; $02b8c
		jsr     (SetCopperBands).l                        ; $02b92
		clr.w   (SparkleColourIndex).w                    ; $02b98
		move.w  #$1,(TitleStepDone).w                     ; $02b9c
		rts                                               ; $02ba2

;-----------------------------------------------------------------------------
; Step 2 - the IK+ logo appears: copper bands (SetCopperBands)
; slide down the screen changing the logo colours, while 300
; sparkles bounce over it (MoveSparkles, plane 3) and colour 13
; cycles through SparkleColours. After 300 frames the logo
; shimmers (LogoShimmer1/2) and the sparkles are re-aimed
; (ShuffleSparkles). Ends after 450 frames.
;-----------------------------------------------------------------------------
TStep02_RevealLogo:
		cmpi.w  #$1c2,(TitleStepFrames).w                 ; $02ba4
		bgt.w   RevealLogo_Done                           ; $02baa
		jsr     (CopperTitleOn).l                         ; $02bae
		movem.w (PaletteFadeSource).w,d0-d7               ; $02bb4
		movem.w d0-d7,(PaletteWork).w                     ; $02bba
		movem.w d0-d7,(PaletteWorkHi).w                   ; $02bc0
		jsr     (MoveSparkles).l                          ; $02bc6
		move.w  (SparkleColourIndex).w,d7                 ; $02bcc
		lsr.w   #$1,d7                                    ; $02bd0
		add.w   d7,d7                                     ; $02bd2
		lea.l   (SparkleColours).l,a0                     ; $02bd4
		move.w  (a0,d7.w),d6                              ; $02bda
		beq.w   RevealLogo_MoveBands                      ; $02bde
		addq.w  #$1,(SparkleColourIndex).w                ; $02be2
		move.w  d6,(CUSTOM+COLOR13).l                     ; $02be6
		move.w  d6,(PaletteWorkHi+10).w                   ; $02bec
RevealLogo_MoveBands:
		btst.b  #$0,(FrameCounter).w                      ; $02bf0
		beq.w   RevealLogo_Shimmer                        ; $02bf6
		cmpi.w  #$a0,(CopperBandLine).w                   ; $02bfa
		bgt.w   RevealLogo_Shimmer                        ; $02c00
		addq.w  #$1,(CopperBandLine).w                    ; $02c04
		bra.w   TStep02_RevealLogo_Exit                   ; $02c08
RevealLogo_Shimmer:
		cmpi.w  #$12c,(TitleStepFrames).w                 ; $02c0c
		blt.w   TStep02_RevealLogo_Exit                   ; $02c12
		bne.w   RevealLogo_Shimmer1                       ; $02c16
		jsr     (ShuffleSparkles).l                       ; $02c1a
RevealLogo_Shimmer1:
		movem.l (LogoShimmer1).l,d0-d3                    ; $02c20
		cmpi.w  #$186,(TitleStepFrames).w                 ; $02c28
		blt.w   RevealLogo_SetShimmer                     ; $02c2e
		movem.l (LogoShimmer2).l,d0-d3                    ; $02c32
RevealLogo_SetShimmer:
		movem.l d0-d3,(PaletteWorkHi).w                   ; $02c3a
		movem.l d0-d3,(CUSTOM+COLOR08).l                  ; $02c40
		bra.w   TStep02_RevealLogo_Exit                   ; $02c48
RevealLogo_Done:
		move.w  #$1,(TitleStepDone).w                     ; $02c4c
TStep02_RevealLogo_Exit:
		rts                                               ; $02c52

;-----------------------------------------------------------------------------
; LogoShimmer1 - logo colours 0-7 for the shimmer at the start of step 2.
;-----------------------------------------------------------------------------
LogoShimmer1:
		dc.w	$0000,$0600,$0800,$0a00,$0c00,$0aa0,$0000,$0e0e ; $02c54

;-----------------------------------------------------------------------------
; LogoShimmer2 - the second set of shimmer colours.
;-----------------------------------------------------------------------------
LogoShimmer2:
		dc.w	$0000,$0440,$0660,$0880,$0aa0,$0cc0,$0000,$0aaa ; $02c64

;-----------------------------------------------------------------------------
; SparkleColours - the cycle of colours for colour 13 (the sparkles on
; the logo), one a frame.
;-----------------------------------------------------------------------------
SparkleColours:
		dc.w	$0eee,$0eee,$0ee0,$0ee0,$0ee0,$00e0,$00e0,$00e0 ; $02c74
		dc.w	$00e0,$000e,$000e,$000e,$0e0e,$0e0e,$0e0e,$0e0e ; $02c84
		dc.w	$0e2e,$0e4e,$0e6e,$0e8e,$0c8c,$00e0,$00e0,$02e0 ; $02c94
		dc.w	$04c0,$06a0,$0880,$0a80,$0a60,$0c40,$0e20,$0e40 ; $02ca4
		dc.w	$0000,$0000                                  ; $02cb4

;-----------------------------------------------------------------------------
; CopperTitleOn - step 2 only: point the copper at CopperLogoBands (with
; the band lines updated) and restart it with COPJMP1, after the VBlank
; has set CopperTitle.
;-----------------------------------------------------------------------------
; Called from TStep02_RevealLogo
CopperTitleOn:
		jsr     (SetCopperBands).l                        ; $02cb8
		move.l  #CopperLogoBands,(CUSTOM+COP1LCH).l       ; $02cbe
		tst.w   (CUSTOM+COPJMP1).l                        ; $02cc8
		rts                                               ; $02cce

;-----------------------------------------------------------------------------
; SetCopperBands - write the ten band WAIT lines of CopperLogoBands from
; CopperBandLine + $34, one line apart. The first value is written to
; CopperLogoBands+$2c twice, so every band ends up one line lower
; than intended (no visible difference).
;-----------------------------------------------------------------------------
; Called from CopperTitleOn, TStep01_CopperSetup
SetCopperBands:
		move.w  (CopperBandLine).w,d0                     ; $02cd0
		lsl.w   #$8,d0                                    ; $02cd4
		addi.w  #$3401,d0                                 ; $02cd6
		move.w  d0,(CopperLogoBands+$2c).l                ; $02cda
		addi.w  #$100,d0                                  ; $02ce0
		move.w  d0,(CopperLogoBands+$2c).l                ; $02ce4
		addi.w  #$100,d0                                  ; $02cea
		move.w  d0,(CopperLogoBands+$50).l                ; $02cee
		addi.w  #$100,d0                                  ; $02cf4
		move.w  d0,(CopperLogoBands+$74).l                ; $02cf8
		addi.w  #$100,d0                                  ; $02cfe
		move.w  d0,(CopperLogoBands+$98).l                ; $02d02
		addi.w  #$100,d0                                  ; $02d08
		move.w  d0,(CopperLogoBands+$bc).l                ; $02d0c
		addi.w  #$100,d0                                  ; $02d12
		move.w  d0,(CopperLogoBands+$e0).l                ; $02d16
		addi.w  #$100,d0                                  ; $02d1c
		move.w  d0,(CopperLogoBands+$104).l               ; $02d20
		addi.w  #$100,d0                                  ; $02d26
		move.w  d0,(CopperLogoBands+$128).l               ; $02d2a
		addi.w  #$100,d0                                  ; $02d30
		move.w  d0,(CopperLogoBands+$14c).l               ; $02d34
		rts                                               ; $02d3a
CopperLogoBands:
		dc.w	BPL1PTH,$0007                                ; $02d3c
		dc.w	BPL1PTL,$0000                                ; $02d40
		dc.w	BPL2PTH,$0007                                ; $02d44
		dc.w	BPL2PTL,$0028                                ; $02d48
		dc.w	BPL3PTH,$0007                                ; $02d4c
		dc.w	BPL3PTL,$0050                                ; $02d50
		dc.w	BPL4PTH,$0007                                ; $02d54
		dc.w	BPL4PTL,$0078                                ; $02d58
		dc.w	BPLCON0,$4200                                ; $02d5c
		dc.w	DIWSTRT,$3481                                ; $02d60
		dc.w	DIWSTOP,$fcc1                                ; $02d64
		dc.w	$3501,$ff00                                  ; $02d68  wait for line $35 (53)
		dc.w	COLOR00,$0000                                ; $02d6c
		dc.w	COLOR01,$0600                                ; $02d70
		dc.w	COLOR02,$0800                                ; $02d74
		dc.w	COLOR03,$0a00                                ; $02d78
		dc.w	COLOR04,$0c00                                ; $02d7c
		dc.w	COLOR05,$0e00                                ; $02d80
		dc.w	COLOR06,$0000                                ; $02d84
		dc.w	COLOR07,$0ccc                                ; $02d88
		dc.w	$3601,$ff00                                  ; $02d8c  wait for line $36 (54)
		dc.w	COLOR00,$0000                                ; $02d90
		dc.w	COLOR01,$0500                                ; $02d94
		dc.w	COLOR02,$0700                                ; $02d98
		dc.w	COLOR03,$0800                                ; $02d9c
		dc.w	COLOR04,$0a00                                ; $02da0
		dc.w	COLOR05,$0c00                                ; $02da4
		dc.w	COLOR06,$0000                                ; $02da8
		dc.w	COLOR07,$0ccc                                ; $02dac
		dc.w	$3701,$ff00                                  ; $02db0  wait for line $37 (55)
		dc.w	COLOR00,$0000                                ; $02db4
		dc.w	COLOR01,$0400                                ; $02db8
		dc.w	COLOR02,$0600                                ; $02dbc
		dc.w	COLOR03,$0700                                ; $02dc0
		dc.w	COLOR04,$0800                                ; $02dc4
		dc.w	COLOR05,$0a00                                ; $02dc8
		dc.w	COLOR06,$0000                                ; $02dcc
		dc.w	COLOR07,$0aaa                                ; $02dd0
		dc.w	$3801,$ff00                                  ; $02dd4  wait for line $38 (56)
		dc.w	COLOR00,$0000                                ; $02dd8
		dc.w	COLOR01,$0300                                ; $02ddc
		dc.w	COLOR02,$0500                                ; $02de0
		dc.w	COLOR03,$0600                                ; $02de4
		dc.w	COLOR04,$0600                                ; $02de8
		dc.w	COLOR05,$0800                                ; $02dec
		dc.w	COLOR06,$0000                                ; $02df0
		dc.w	COLOR07,$0888                                ; $02df4
		dc.w	$3901,$ff00                                  ; $02df8  wait for line $39 (57)
		dc.w	COLOR00,$0000                                ; $02dfc
		dc.w	COLOR01,$0200                                ; $02e00
		dc.w	COLOR02,$0400                                ; $02e04
		dc.w	COLOR03,$0400                                ; $02e08
		dc.w	COLOR04,$0400                                ; $02e0c
		dc.w	COLOR05,$0600                                ; $02e10
		dc.w	COLOR06,$0000                                ; $02e14
		dc.w	COLOR07,$0666                                ; $02e18
		dc.w	$3a01,$ff00                                  ; $02e1c  wait for line $3a (58)
		dc.w	COLOR00,$0000                                ; $02e20
		dc.w	COLOR01,$0100                                ; $02e24
		dc.w	COLOR02,$0300                                ; $02e28
		dc.w	COLOR03,$0200                                ; $02e2c
		dc.w	COLOR04,$0200                                ; $02e30
		dc.w	COLOR05,$0400                                ; $02e34
		dc.w	COLOR06,$0000                                ; $02e38
		dc.w	COLOR07,$0444                                ; $02e3c
		dc.w	$3b01,$ff00                                  ; $02e40  wait for line $3b (59)
		dc.w	COLOR00,$0000                                ; $02e44
		dc.w	COLOR01,$0000                                ; $02e48
		dc.w	COLOR02,$0200                                ; $02e4c
		dc.w	COLOR03,$0100                                ; $02e50
		dc.w	COLOR04,$0000                                ; $02e54
		dc.w	COLOR05,$0200                                ; $02e58
		dc.w	COLOR06,$0000                                ; $02e5c
		dc.w	COLOR07,$0222                                ; $02e60
		dc.w	$3c01,$ff00                                  ; $02e64  wait for line $3c (60)
		dc.w	COLOR00,$0000                                ; $02e68
		dc.w	COLOR01,$0000                                ; $02e6c
		dc.w	COLOR02,$0000                                ; $02e70
		dc.w	COLOR03,$0000                                ; $02e74
		dc.w	COLOR04,$0000                                ; $02e78
		dc.w	COLOR05,$0000                                ; $02e7c
		dc.w	COLOR06,$0000                                ; $02e80
		dc.w	COLOR07,$0000                                ; $02e84
		dc.w	$3d01,$ff00                                  ; $02e88  wait for line $3d (61)
		dc.w	$ffff,$fffe                                  ; $02e8c  end of the list (wait for a line that never comes)
OldSeed1:
		dc.w	$0000                                        ; $02e90
OldSeed2:
		dc.w	$0000                                        ; $02e92

;-----------------------------------------------------------------------------
; SparkleRandom - RandomWord. SparkleRandomOld (unused) is an older
; generator that mixed bytes of the sound samples
;-----------------------------------------------------------------------------
; Called from InitSparkles
SparkleRandom:
		jsr     (RandomWord).l                            ; $02e94
		rts                                               ; $02e9a

;-----------------------------------------------------------------------------
; SparkleRandomOld - never called: an older random-number routine,
; two counters (OldSeed1/2) mixed with bytes of the sound samples
; and FrameCounter.
;-----------------------------------------------------------------------------
SparkleRandomOld:
		movem.l d3/a0,-(a7)                               ; $02e9c
		addq.w  #$1,(OldSeed1).w                          ; $02ea0
		move.w  (OldSeed1).w,d0                           ; $02ea4
		add.w   d0,(OldSeed2).w                           ; $02ea8
		add.b   (FrameCounter).w,d0                       ; $02eac
		mulu.w  (OldSeed2).w,d0                           ; $02eb0
		move.w  (OldSeed2).w,d3                           ; $02eb4
		lea.l   (SfxSamples).l,a0                         ; $02eb8
		move.b  (a0,d0.w),d0                              ; $02ebe
		move.b  (a0,d3.w),d3                              ; $02ec2
		eor.w   d3,d0                                     ; $02ec6
		move.b  (FrameCounter).w,d3                       ; $02ec8
		eor.b   d3,d0                                     ; $02ecc
		add.w   (OldSeed1).w,d0                           ; $02ece
		or.w    (OldSeed2).w,d0                           ; $02ed2
		movem.l (a7)+,d3/a0                               ; $02ed6
		rts                                               ; $02eda

;-----------------------------------------------------------------------------
; SparkleStartsA - start positions and speeds of the sparkles: three sets
; (A, B, C), picked in turn by SparkleRound via SparkleStarts.
;-----------------------------------------------------------------------------
SparkleStartsA:
		dc.w	$1c00,$2800,$35c0,$2800,$1900,$1900,$1900,$1900 ; $02edc
SparkleStartsB:
		dc.w	$2800,$2800,$2800,$2800,$1900,$1900,$1900,$1900 ; $02eec
SparkleStartsC:
		dc.w	$1900,$3480,$3480,$1900,$1400,$1400,$2440,$2440 ; $02efc
SparkleStarts:
		dc.l	SparkleStartsB		; $02f0c
		dc.l	SparkleStartsC		; $02f10
		dc.l	SparkleStartsA		; $02f14
		dc.l	SparkleStartsB		; $02f18
SparkleRound:
		dc.w	$0000                                        ; $02f1c

;-----------------------------------------------------------------------------
; InitSparkles - 300 sparkles (WorkBuffers, 12 bytes each): X, Y
; (10.6 fixed point), random speeds, last plot address and bit
;-----------------------------------------------------------------------------
; Called from GS8_Attract
InitSparkles:
		lea.l   (WorkBuffers).l,a0                        ; $02f1e
		move.w  (SparkleRound).w,d0                       ; $02f24
		addq.w  #$1,(SparkleRound).w                      ; $02f28
		lsl.w   #$2,d0                                    ; $02f2c
		andi.w  #$c,d0                                    ; $02f2e
		lea.l   (SparkleStarts).w,a1                      ; $02f32
		movea.l (a1,d0.w),a1                              ; $02f36
		move.w  #$12b,d7                                  ; $02f3a
InitSparkles_Next:
		move.w  d7,d0                                     ; $02f3e
		andi.w  #$6,d0                                    ; $02f40
		move.w  (a1,d0.w),(a0)+                           ; $02f44
		move.w  $8(a1,d0.w),(a0)+                         ; $02f48
InitSparkles_Speed:
		clr.w   d6                                        ; $02f4c
		jsr     (SparkleRandom).w                         ; $02f4e
		tst.w   d0                                        ; $02f52
		bmi.w   InitSparkles_NegX                         ; $02f54
		andi.w  #$ff,d0                                   ; $02f58
		move.w  d0,d4                                     ; $02f5c
		move.w  d4,d1                                     ; $02f5e
		or.w    d4,d6                                     ; $02f60
		bra.w   InitSparkles_SpeedY                       ; $02f62
InitSparkles_NegX:
		ori.w   #$ff00,d0                                 ; $02f66
		move.w  d0,d4                                     ; $02f6a
		neg.w   d4                                        ; $02f6c
		or.w    d4,d6                                     ; $02f6e
		move.w  d4,d1                                     ; $02f70
		neg.w   d4                                        ; $02f72
InitSparkles_SpeedY:
		jsr     (SparkleRandom).w                         ; $02f74
		tst.w   d0                                        ; $02f78
		bmi.w   InitSparkles_NegY                         ; $02f7a
		andi.w  #$ff,d0                                   ; $02f7e
		move.w  d0,d5                                     ; $02f82
		move.w  d5,d2                                     ; $02f84
		or.w    d5,d6                                     ; $02f86
		bra.w   InitSparkles_Check                        ; $02f88
InitSparkles_NegY:
		ori.w   #$ff00,d0                                 ; $02f8c
		move.w  d0,d5                                     ; $02f90
		neg.w   d5                                        ; $02f92
		move.w  d5,d2                                     ; $02f94
		or.w    d5,d6                                     ; $02f96
		neg.w   d5                                        ; $02f98
InitSparkles_Check:
		cmpi.w  #$20,d6                                   ; $02f9a
		blt.b   InitSparkles_Speed                        ; $02f9e
		mulu.w  d1,d2                                     ; $02fa0
		cmpi.w  #$2000,d2                                 ; $02fa2
		bgt.b   InitSparkles_Speed                        ; $02fa6
		asr.w   #$1,d4                                    ; $02fa8
		asr.w   #$1,d5                                    ; $02faa
		move.w  d4,(a0)+                                  ; $02fac
		move.w  d5,(a0)+                                  ; $02fae
		clr.w   (a0)+                                     ; $02fb0
		clr.w   (a0)+                                     ; $02fb2
		dbra    d7,InitSparkles_Next                      ; $02fb4
		rts                                               ; $02fb8

;-----------------------------------------------------------------------------
; SparkleAimsA - new x/y speeds for ShuffleSparkles (signed 8.8).
;-----------------------------------------------------------------------------
SparkleAimsA:
		dc.w	64,64,-64,-64,-64,64,64,-64                  ; $02fba
SparkleAimsB:
		dc.w	64,0,-64,0,0,64,64,0                         ; $02fca
SparkleAims:
		dc.l	SparkleAimsA		; $02fda
		dc.l	SparkleAimsB		; $02fde

;-----------------------------------------------------------------------------
; ShuffleSparkles - at frame 300 of step 2: re-aim the first 25 sparkles,
; either at speeds from SparkleAimsA/B or at new random speeds that keep
; their directions.
;-----------------------------------------------------------------------------
; Called from TStep02_RevealLogo
ShuffleSparkles:
		jsr     (Random).l                                ; $02fe2
		tst.b   d0                                        ; $02fe8
		bmi.w   ShuffleSparkles_Speeds                    ; $02fea
		andi.w  #$4,d0                                    ; $02fee
		lea.l   (SparkleAims).w,a2                        ; $02ff2
		movea.l (a2,d0.w),a0                              ; $02ff6
		lea.l   (WorkBuffers).l,a1                        ; $02ffa
		move.w  #$18,d7                                   ; $03000
ShuffleSparkles_Loop:
		jsr     (Random).l                                ; $03004
		andi.w  #$c,d0                                    ; $0300a
		move.w  (a0,d0.w),$4(a1)                          ; $0300e
		move.w  $2(a0,d0.w),$6(a1)                        ; $03014
		lea.l   $c(a1),a1                                 ; $0301a
		dbra    d7,ShuffleSparkles_Loop                   ; $0301e
		rts                                               ; $03022
ShuffleSparkles_Speeds:
		lea.l   (WorkBuffers).l,a1                        ; $03024
		move.w  #$18,d7                                   ; $0302a
ShuffleSparkles_Loop2:
		jsr     (Random).l                                ; $0302e
		andi.w  #$7f,d0                                   ; $03034
		ori.w   #$20,d0                                   ; $03038
		tst.w   $4(a1)                                    ; $0303c
		bpl.w   ShuffleSparkles_SetX                      ; $03040
		neg.w   d0                                        ; $03044
ShuffleSparkles_SetX:
		move.w  d0,$4(a1)                                 ; $03046
		jsr     (Random).l                                ; $0304a
		andi.w  #$7f,d0                                   ; $03050
		tst.w   $6(a1)                                    ; $03054
		bpl.w   ShuffleSparkles_SetY                      ; $03058
		neg.w   d0                                        ; $0305c
ShuffleSparkles_SetY:
		move.w  d0,$6(a1)                                 ; $0305e
		lea.l   $c(a1),a1                                 ; $03062
		dbra    d7,ShuffleSparkles_Loop2                  ; $03066
		rts                                               ; $0306a
		dc.b	$00,$00	; $0306c  not used

;-----------------------------------------------------------------------------
; PixelBits - one bit per pixel position in a word, for plotting
; single pixels (MoveSparkles).
;-----------------------------------------------------------------------------
PixelBits:
		dc.w	$8000,$4000,$2000,$1000,$0800,$0400,$0200,$0100 ; $0306e
		dc.w	$0080,$0040,$0020,$0010,$0008,$0004,$0002,$0001 ; $0307e

;-----------------------------------------------------------------------------
; MoveSparkles - erase, move (bouncing inside a box), replot each
; sparkle as one pixel in plane 3 of the front screen. The erase uses
; the saved byte and bit, never the old position. Only plane 3 is
; set, so a sparkle takes 8 + the logo colour under it: invisible
; on the background (colour 8 is black), and colour 13 (cycling) on
; most of the logo. From frame 300 only the first 25 move; from 390
; the old pixel is put back instead of cleared, leaving trails.
;-----------------------------------------------------------------------------
; Called from TStep02_RevealLogo, TStep03_Sparkles, TStep04_FadeToSparkles, TStep05_FadeOut
MoveSparkles:
		lea.l   (WorkBuffers).l,a0                        ; $0308e
		lea.l   $70078.l,a1                               ; $03094
		lea.l   (PixelBits).w,a2                          ; $0309a
		move.w  #$12b,d7                                  ; $0309e
MoveSparkles_Next:
		movem.w (a0),d0-d5                                ; $030a2
		not.w   d4                                        ; $030a6
		and.w   d4,(a1,d5.w)                              ; $030a8
		cmpi.w  #$12c,(TitleStepFrames).w                 ; $030ac
		blt.w   MoveSparkles_MoveX                        ; $030b2
		cmpi.w  #$113,d7                                  ; $030b6
		blt.w   MoveSparkles_Skip                         ; $030ba
		cmpi.w  #$186,(TitleStepFrames).w                 ; $030be
		blt.w   MoveSparkles_MoveX                        ; $030c4
		not.w   d4                                        ; $030c8
		or.w    d4,(a1,d5.w)                              ; $030ca
MoveSparkles_MoveX:
		add.w   d2,d0                                     ; $030ce
		cmpi.w  #$1540,d0                                 ; $030d0
		bge.w   MoveSparkles_CheckRight                   ; $030d4
MoveSparkles_BounceX:
		neg.w   d2                                        ; $030d8
		bra.b   MoveSparkles_MoveX                        ; $030da
MoveSparkles_CheckRight:
		cmpi.w  #$3980,d0                                 ; $030dc
		bge.b   MoveSparkles_BounceX                      ; $030e0
MoveSparkles_MoveY:
		add.w   d3,d1                                     ; $030e2
		cmpi.w  #$b40,d1                                  ; $030e4
		bge.w   MoveSparkles_CheckBottom                  ; $030e8
MoveSparkles_BounceY:
		neg.w   d3                                        ; $030ec
		bra.b   MoveSparkles_MoveY                        ; $030ee
MoveSparkles_CheckBottom:
		cmpi.w  #$2580,d1                                 ; $030f0
		bge.b   MoveSparkles_BounceY                      ; $030f4
		movem.w d0-d3,(a0)                                ; $030f6
		lsr.w   #$6,d0                                    ; $030fa
		move.w  d0,d4                                     ; $030fc
		andi.w  #$f,d4                                    ; $030fe
		add.w   d4,d4                                     ; $03102
		move.w  (a2,d4.w),d4                              ; $03104
		andi.w  #$1f0,d0                                  ; $03108
		lsr.w   #$3,d0                                    ; $0310c
		lsr.w   #$6,d1                                    ; $0310e
		mulu.w  #$a0,d1                                   ; $03110
		add.w   d0,d1                                     ; $03114
		or.w    d4,(a1,d1.w)                              ; $03116
		move.w  d4,$8(a0)                                 ; $0311a
		move.w  d1,$a(a0)                                 ; $0311e
MoveSparkles_Skip:
		lea.l   $c(a0),a0                                 ; $03122
		dbra    d7,MoveSparkles_Next                      ; $03126
		rts                                               ; $0312a
