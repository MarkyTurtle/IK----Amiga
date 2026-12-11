; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Copper lists, display set-up, VBlank, title VBlank
; $00bf0-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; CopperGame - in-game copper list
; Bitplane pointers ($78000, interleaved), BPLCON0=$4200 (4 planes lores),
; score-panel palette at line $21, main palette at line $43, then per-line
; colour changes: colour 2 = sunset sky gradient, colour 10/7 effects, and
; the fighter palette lower down. INTREQ=$8010 moves raise copper
; interrupts (CopperInterrupt) at chosen lines for sample timing.
;-----------------------------------------------------------------------------
CopperGame:
		dc.w	BPL1PTH,$0007                                ; $00bf0
		dc.w	BPL1PTL,$8000                                ; $00bf4
		dc.w	BPL2PTH,$0007                                ; $00bf8
		dc.w	BPL2PTL,$8028                                ; $00bfc
		dc.w	BPL3PTH,$0007                                ; $00c00
		dc.w	BPL3PTL,$8050                                ; $00c04
		dc.w	BPL4PTH,$0007                                ; $00c08
		dc.w	BPL4PTL,$8078                                ; $00c0c
		dc.w	BPLCON0,$4200                                ; $00c10
		dc.w	DIWSTRT,$3481                                ; $00c14
		dc.w	DIWSTOP,$fcc1                                ; $00c18
		dc.w	$2101,$ff00                                  ; $00c1c  wait for line $21 (33)
		dc.w	COLOR01,$0ccc                                ; $00c20
		dc.w	COLOR02,$0c88                                ; $00c24
		dc.w	COLOR03,$0666                                ; $00c28
		dc.w	COLOR04,$0e46                                ; $00c2c
		dc.w	COLOR05,$044e                                ; $00c30
		dc.w	COLOR06,$048e                                ; $00c34
		dc.w	COLOR07,$0008                                ; $00c38
		dc.w	COLOR08,$0060                                ; $00c3c
		dc.w	COLOR09,$0e00                                ; $00c40
		dc.w	COLOR10,$0a64                                ; $00c44
		dc.w	COLOR11,$0840                                ; $00c48
		dc.w	COLOR12,$0a0e                                ; $00c4c
		dc.w	COLOR13,$0868                                ; $00c50
		dc.w	COLOR14,$0ee0                                ; $00c54
		dc.w	COLOR15,$0000                                ; $00c58
		dc.w	$4301,$ff00                                  ; $00c5c  wait for line $43 (67)
		dc.w	COLOR01,$0eee                                ; $00c60
		dc.w	COLOR02,$0300                                ; $00c64
		dc.w	COLOR03,$0420                                ; $00c68
		dc.w	COLOR04,$0c68                                ; $00c6c
		dc.w	COLOR05,$00c0                                ; $00c70
		dc.w	COLOR06,$026e                                ; $00c74
		dc.w	COLOR07,$0cc0                                ; $00c78
		dc.w	COLOR08,$0a60                                ; $00c7c
		dc.w	COLOR09,$0840                                ; $00c80
		dc.w	COLOR10,$0c23                                ; $00c84
		dc.w	COLOR11,$0aaa                                ; $00c88
		dc.w	COLOR12,$0888                                ; $00c8c
		dc.w	COLOR13,$04e8                                ; $00c90
		dc.w	COLOR14,$0666                                ; $00c94
		dc.w	COLOR15,$0ccc                                ; $00c98
		dc.w	INTREQ,$8010                                 ; $00c9c  raise a copper interrupt (COPER)
		dc.w	$4501,$ff00                                  ; $00ca0  wait for line $45 (69)
		dc.w	COLOR02,$0400                                ; $00ca4
		dc.w	$4601,$ff00                                  ; $00ca8  wait for line $46 (70)
		dc.w	COLOR02,$0500                                ; $00cac
		dc.w	$4701,$ff00                                  ; $00cb0  wait for line $47 (71)
		dc.w	COLOR02,$0600                                ; $00cb4
		dc.w	$4801,$ff00                                  ; $00cb8  wait for line $48 (72)
		dc.w	COLOR02,$0700                                ; $00cbc
		dc.w	$4901,$ff00                                  ; $00cc0  wait for line $49 (73)
		dc.w	COLOR02,$0812                                ; $00cc4
		dc.w	$4a01,$ff00                                  ; $00cc8  wait for line $4a (74)
		dc.w	COLOR02,$0824                                ; $00ccc
		dc.w	$4c01,$ff00                                  ; $00cd0  wait for line $4c (76)
		dc.w	COLOR02,$0900                                ; $00cd4
		dc.w	$4d01,$ff00                                  ; $00cd8  wait for line $4d (77)
		dc.w	COLOR02,$0a00                                ; $00cdc
		dc.w	$4f01,$ff00                                  ; $00ce0  wait for line $4f (79)
		dc.w	COLOR02,$0b00                                ; $00ce4
		dc.w	$5201,$ff00                                  ; $00ce8  wait for line $52 (82)
		dc.w	COLOR02,$0c00                                ; $00cec
		dc.w	COLOR10,$0d23                                ; $00cf0
		dc.w	$5701,$ff00                                  ; $00cf4  wait for line $57 (87)
		dc.w	COLOR02,$0d00                                ; $00cf8
		dc.w	COLOR07,$0ee0                                ; $00cfc
		dc.w	INTREQ,$8010                                 ; $00d00  raise a copper interrupt (COPER)
		dc.w	$5c01,$ff00                                  ; $00d04  wait for line $5c (92)
		dc.w	COLOR02,$0e22                                ; $00d08
		dc.w	COLOR10,$0d35                                ; $00d0c
		dc.w	$6101,$ff00                                  ; $00d10  wait for line $61 (97)
		dc.w	COLOR02,$0e23                                ; $00d14
		dc.w	$6401,$ff00                                  ; $00d18  wait for line $64 (100)
		dc.w	COLOR02,$0e44                                ; $00d1c
		dc.w	COLOR10,$0e24                                ; $00d20
		dc.w	$6701,$ff00                                  ; $00d24  wait for line $67 (103)
		dc.w	COLOR10,$0e35                                ; $00d28
		dc.w	$6b01,$ff00                                  ; $00d2c  wait for line $6b (107)
		dc.w	COLOR07,$0ff0                                ; $00d30
		dc.w	COLOR10,$0e47                                ; $00d34
		dc.w	INTREQ,$8010                                 ; $00d38  raise a copper interrupt (COPER)
		dc.w	$7201,$ff00                                  ; $00d3c  wait for line $72 (114)
		dc.w	COLOR10,$0e57                                ; $00d40
		dc.w	$7701,$ff00                                  ; $00d44  wait for line $77 (119)
		dc.w	COLOR10,$0e57                                ; $00d48
		dc.w	$7801,$ff00                                  ; $00d4c  wait for line $78 (120)
		dc.w	COLOR10,$0e67                                ; $00d50
		dc.w	$7901,$ff00                                  ; $00d54  wait for line $79 (121)
		dc.w	COLOR10,$0e66                                ; $00d58
		dc.w	$7a01,$ff00                                  ; $00d5c  wait for line $7a (122)
		dc.w	COLOR10,$0e76                                ; $00d60
		dc.w	$7b01,$ff00                                  ; $00d64  wait for line $7b (123)
		dc.w	COLOR10,$0e86                                ; $00d68
		dc.w	$7c01,$ff00                                  ; $00d6c  wait for line $7c (124)
		dc.w	COLOR10,$0e97                                ; $00d70
		dc.w	$7d01,$ff00                                  ; $00d74  wait for line $7d (125)
		dc.w	COLOR10,$0ea8                                ; $00d78
		dc.w	$7e01,$ff00                                  ; $00d7c  wait for line $7e (126)
		dc.w	COLOR10,$0eb9                                ; $00d80
		dc.w	$7f01,$ff00                                  ; $00d84  wait for line $7f (127)
		dc.w	COLOR10,$0eca                                ; $00d88
		dc.w	$8001,$ff00                                  ; $00d8c  wait for line $80 (128)
		dc.w	COLOR10,$0fdb                                ; $00d90
		dc.w	$8101,$ff00                                  ; $00d94  wait for line $81 (129)
		dc.w	COLOR01,$0ccc                                ; $00d98
		dc.w	COLOR07,$078c                                ; $00d9c
		dc.w	COLOR02,$0dd0                                ; $00da0
		dc.w	COLOR04,$0aaa                                ; $00da4
		dc.w	COLOR10                                      ; $00da8
CopRipple:
		dc.w	$0c68                                        ; $00daa
		dc.w	$8201,$ff00                                  ; $00dac  wait for line $82 (130)
		dc.w	COLOR06,$014c                                ; $00db0
		dc.w	$8301,$ff00                                  ; $00db4  wait for line $83 (131)
		dc.w	COLOR06,$025e                                ; $00db8
		dc.w	$8401,$ff00                                  ; $00dbc  wait for line $84 (132)
		dc.w	COLOR06,$026e                                ; $00dc0
		dc.w	$8501,$ff00                                  ; $00dc4  wait for line $85 (133)
		dc.w	COLOR06,$026f                                ; $00dc8
		dc.w	$8601,$ff00                                  ; $00dcc  wait for line $86 (134)
		dc.w	COLOR06,$026f                                ; $00dd0
		dc.w	$8901,$ff00                                  ; $00dd4  wait for line $89 (137)
		dc.w	COLOR07,$077d                                ; $00dd8
		dc.w	$8b01,$ff00                                  ; $00ddc  wait for line $8b (139)
		dc.w	COLOR07,$078e                                ; $00de0
		dc.w	$8d01,$ff00                                  ; $00de4  wait for line $8d (141)
		dc.w	COLOR07,$079f                                ; $00de8
		dc.w	$8f01,$ff00                                  ; $00dec  wait for line $8f (143)
		dc.w	COLOR07,$089f                                ; $00df0
		dc.w	$9101,$ff00                                  ; $00df4  wait for line $91 (145)
		dc.w	COLOR07,$099f                                ; $00df8
		dc.w	$9401,$ff00                                  ; $00dfc  wait for line $94 (148)
		dc.w	COLOR07,$0aaf                                ; $00e00
		dc.w	$9901,$ff00                                  ; $00e04  wait for line $99 (153)
		dc.w	COLOR15,$0444                                ; $00e08
		dc.w	COLOR14,$0666                                ; $00e0c
		dc.w	COLOR11,$0080                                ; $00e10
		dc.w	$9c01,$ff00                                  ; $00e14  wait for line $9c (156)
		dc.w	COLOR06,$0888                                ; $00e18
		dc.w	$a701,$ff00                                  ; $00e1c  wait for line $a7 (167)
		dc.w	COLOR01                                      ; $00e20
CopFightColour1:
		dc.w	$000f                                        ; $00e22
		dc.w	COLOR02,$0c88                                ; $00e24
		dc.w	COLOR03,$0006                                ; $00e28
		dc.w	COLOR04,$0ccc                                ; $00e2c
		dc.w	COLOR05,$0c00                                ; $00e30
		dc.w	COLOR06,$0888                                ; $00e34
		dc.w	COLOR07,$0600                                ; $00e38
		dc.w	COLOR08,$0000                                ; $00e3c
		dc.w	COLOR09                                      ; $00e40
CopBeltBlue:
		dc.w	$0cc0                                        ; $00e42
		dc.w	COLOR10,$0a64                                ; $00e44
		dc.w	COLOR11,$0080                                ; $00e48
		dc.w	COLOR12                                      ; $00e4c
CopBeltWhite:
		dc.w	$0c00                                        ; $00e4e
		dc.w	COLOR13                                      ; $00e50
CopBeltRed:
		dc.w	$0c0c                                        ; $00e52
		dc.w	COLOR14,$0666                                ; $00e54
		dc.w	COLOR15,$0444                                ; $00e58
		dc.w	$f401,$ff00                                  ; $00e5c  wait for line $f4 (244)
		dc.w	COLOR15                                      ; $00e60
CopShadow:
		dc.w	$0222                                        ; $00e62
		dc.w	COLOR01,$0000                                ; $00e64
		dc.w	COLOR05,$0000                                ; $00e68
		dc.w	COLOR07,$0000                                ; $00e6c
		dc.w	$ffff,$fffe                                  ; $00e70  end of the list (wait for a line that never comes)

;-----------------------------------------------------------------------------
; CopperTitle - title screen copper list (bitplanes at $70000)
;-----------------------------------------------------------------------------
CopperTitle:
		dc.w	BPL1PTH,$0007                                ; $00e74
		dc.w	BPL1PTL,$0000                                ; $00e78
		dc.w	BPL2PTH,$0007                                ; $00e7c
		dc.w	BPL2PTL,$0028                                ; $00e80
		dc.w	BPL3PTH,$0007                                ; $00e84
		dc.w	BPL3PTL,$0050                                ; $00e88
		dc.w	BPL4PTH,$0007                                ; $00e8c
		dc.w	BPL4PTL,$0078                                ; $00e90
		dc.w	BPLCON0,$4200                                ; $00e94
		dc.w	DIWSTRT,$3481                                ; $00e98
		dc.w	DIWSTOP,$fcc1                                ; $00e9c
		dc.w	$4301,$ff00                                  ; $00ea0  wait for line $43 (67)
		dc.w	INTREQ,$8010                                 ; $00ea4  raise a copper interrupt (COPER)
		dc.w	$5701,$ff00                                  ; $00ea8  wait for line $57 (87)
		dc.w	INTREQ,$8010                                 ; $00eac  raise a copper interrupt (COPER)
		dc.w	$6b01,$ff00                                  ; $00eb0  wait for line $6b (107)
		dc.w	INTREQ,$8010                                 ; $00eb4  raise a copper interrupt (COPER)
		dc.w	$ffff,$fffe                                  ; $00eb8  end of the list (wait for a line that never comes)

;-----------------------------------------------------------------------------
; Ripple colours - the four sea-ripple colours that * or 8 cycles
; (RippleColour = 0, 2, 4, 6), written into the copper list
;-----------------------------------------------------------------------------
RippleColours:
		dc.b	$0c,$68,$02,$6e,$0e,$86,$04,$ae	; $00ebc

;-----------------------------------------------------------------------------
; UpdateCopperList - copy this frame's colours into the copper list:
; ripple, the three belts, FightColour1 and the shadow.
;-----------------------------------------------------------------------------
; Called from VBlank
UpdateCopperList:
		lea.l   (RippleColours).w,a0                      ; $00ec4
		clr.w   d0                                        ; $00ec8
		move.b  (RippleColour).w,d0                       ; $00eca
		move.w  (a0,d0.w),(CopRipple).w                   ; $00ece
		move.w  (BeltColourWhite).w,(CopBeltWhite).w      ; $00ed4
		move.w  (BeltColourRed).w,(CopBeltRed).w          ; $00eda
		move.w  (BeltColourBlue).w,(CopBeltBlue).w        ; $00ee0
		move.w  (FightColour1).w,(CopFightColour1).w      ; $00ee6
		move.w  (ShadowColour).w,(CopShadow).w            ; $00eec
		rts                                               ; $00ef2

;-----------------------------------------------------------------------------
; SetBitplanePointers - BPL1-4PT from ScreenFront, planes 40 bytes apart
; (interleaved: 4 x 40 bytes per line, modulo 120)
;-----------------------------------------------------------------------------
; Called from InitDisplay, StartDisplay, VBlank
SetBitplanePointers:
		move.l  (ScreenFront).w,d0                        ; $00ef4
		move.l  d0,(CUSTOM+BPL1PTH).l                     ; $00ef8
		addi.l  #$28,d0                                   ; $00efe
		move.l  d0,(CUSTOM+BPL2PTH).l                     ; $00f04
		addi.l  #$28,d0                                   ; $00f0a
		move.l  d0,(CUSTOM+BPL3PTH).l                     ; $00f10
		addi.l  #$28,d0                                   ; $00f16
		move.l  d0,(CUSTOM+BPL4PTH).l                     ; $00f1c
		rts                                               ; $00f22

;-----------------------------------------------------------------------------
; InitDisplay - 320x200 lores, 4 interleaved bitplanes at $78000
; DIW $3481-$fcc1, DDF $38-$d0, modulos $78.
;-----------------------------------------------------------------------------
; Called from StartDisplay
InitDisplay:
		move.l  #$78000,(ScreenFront).w                   ; $00f24
		jsr     (SetBitplanePointers).w                   ; $00f2c
		move.l  #CopperGame,(CUSTOM+COP1LCH).l            ; $00f30
		tst.w   (CUSTOM+COPJMP1).l                        ; $00f3a
		move.w  #$4200,(CUSTOM+BPLCON0).l                 ; $00f40  4 planes, colour
		move.w  #$0,(CUSTOM+BPLCON1).l                    ; $00f48
		move.w  #$0,(CUSTOM+BPLCON2).l                    ; $00f50
		move.w  #$3481,(CUSTOM+DIWSTRT).l                 ; $00f58
		move.w  #$fcc1,(CUSTOM+DIWSTOP).l                 ; $00f60
		move.w  #$38,(CUSTOM+DDFSTRT).l                   ; $00f68  standard 320-pixel lores fetch
		move.w  #$d0,(CUSTOM+DDFSTOP).l                   ; $00f70
		move.w  #$78,(CUSTOM+BPL1MOD).l                   ; $00f78  3 x 40: interleaved planes
		move.w  #$78,(CUSTOM+BPL2MOD).l                   ; $00f80
		rts                                               ; $00f88

;-----------------------------------------------------------------------------
; PauseSpin - pause mode: the VBlank swaps the interrupted PC for this
; loop, so the foreground stops until the real PC (PausedPC) is put
; back.
;-----------------------------------------------------------------------------
PauseSpin:
		nop                                               ; $00f8a
		bra.b   PauseSpin                                 ; $00f8c

;-----------------------------------------------------------------------------
; VBlank - level 3 VERTB: the game's heartbeat (50 Hz)
; Sound-effect queue, music, bitplanes, copper values, keyboard, timers,
; second code block tick, fighters and effects.
; Pause: when PauseFlag is set the interrupted PC (on the stack at $3e(a7))
; is saved in PausedPC and replaced by PauseSpin, freezing the foreground
; until it is restored.
;-----------------------------------------------------------------------------
VBlank:
		movem.l d0-d7/a0-a6,-(a7)                         ; $00f8e
		move.w  #$20,(CUSTOM+INTREQ).l                    ; $00f92
		move.w  #$2200,sr                                 ; $00f9a
		clr.w   (CopperIntCount).l                        ; $00f9e
		move.b  #$1,(InVBlank).w                          ; $00fa4
		addq.b  #$1,(FrameCounter).w                      ; $00faa
		bne.w   VBlank_Message                            ; $00fae
		addq.b  #$1,(SlowTimer).w                         ; $00fb2
VBlank_Message:
		tst.b   (MessageTimer).w                          ; $00fb6
		beq.w   VBlank_Common                             ; $00fba
		subq.b  #$1,(MessageTimer).w                      ; $00fbe
VBlank_Common:
		jsr     (SfxStartQueued).l                        ; $00fc2
		jsr     (MusicTick).l                             ; $00fc8
		jsr     (SetBitplanePointers).w                   ; $00fce
		move.l  (ScreenFront).w,(VBlankScreen).w          ; $00fd2
		jsr     (UpdateCopperList).w                      ; $00fd8
		jsr     (ReadKeyboard).l                          ; $00fdc
		tst.w   (TitleDisplay).w                          ; $00fe2
		beq.w   VBlank_Keys                               ; $00fe6
		move.l  #CopperTitle,(CUSTOM+COP1LCH).l           ; $00fea
		tst.w   (CUSTOM+COPJMP1).l                        ; $00ff4
		movem.l (Palette).l,d0-d7                         ; $00ffa
		movem.l d0-d7,(CUSTOM+COLOR00).l                  ; $01002
		bra.w   VBlank_Exit                               ; $0100a
VBlank_Keys:
		nop                                               ; $0100e
		tst.w   (PauseFlag).w                             ; $01010
		beq.w   VBlank_NotPaused                          ; $01014
		jsr     (KeyCommands).l                           ; $01018
		tst.w   (PauseFlag).w                             ; $0101e
		bne.w   VBlank_StartKeys                          ; $01022
		move.l  (PausedPC).w,$3e(a7)                      ; $01026  resume the paused foreground
		bra.w   VBlank_StartKeys                          ; $0102c
VBlank_NotPaused:
		jsr     (KeyCommands).l                           ; $01030
		tst.w   (PauseFlag).w                             ; $01036
		beq.w   VBlank_StartKeys                          ; $0103a
		move.l  $3e(a7),(PausedPC).w                      ; $0103e
		move.l  #PauseSpin,$3e(a7)                        ; $01044  freeze the foreground (pause)
VBlank_StartKeys:
		nop                                               ; $0104c
		tst.b   (StartFromKeys).w                         ; $0104e
		beq.w   VBlank_State                              ; $01052
		cmpi.b  #$8,(GameState).w                         ; $01056
		bne.w   VBlank_Restart                            ; $0105c
		move.l  #CopperTitle,(CUSTOM+COP1LCH).l           ; $01060
		tst.w   (CUSTOM+COPJMP1).l                        ; $0106a
		movem.l (Palette).l,d0-d7                         ; $01070
		movem.l d0-d7,(CUSTOM+COLOR00).l                  ; $01078
		move.w  #$1,(TitleDisplay).w                      ; $01080
		bra.w   VBlank_RestartGo                          ; $01086
VBlank_Restart:
		nop                                               ; $0108a
VBlank_RestartGo:
		move.b  #$0,(InVBlank).w                          ; $0108c
		movea.l #$500,a7                                  ; $01092
	; ENHANCED: the original pushed a 68000 frame (PC, then SR $2000) and did rte.
	; A 68010 or later also reads a format word, which came from whatever was at
	; $500. Setting SR and jumping does the same on every CPU: supervisor mode,
	; interrupts open again, and on to SoftRestart with the stack at $500.
		move.w  #$2000,sr
		jmp     (SoftRestart).l
VBlank_State:
		cmpi.b  #$8,(GameState).w                         ; $010a4
		bne.w   VBlank_Game                               ; $010aa
		move.l  #CopperTitle,(CUSTOM+COP1LCH).l           ; $010ae
		tst.w   (CUSTOM+COPJMP1).l                        ; $010b8
		jsr     (VBlankTitle).l                           ; $010be
		bra.w   VBlank_Exit                               ; $010c4
VBlank_Game:
		nop                                               ; $010c8
		tst.w   (TitleDisplay).w                          ; $010ca
		bne.w   VBlank_Exit                               ; $010ce
		move.l  #CopperGame,(CUSTOM+COP1LCH).l            ; $010d2
		nop                                               ; $010dc
		tst.w   (PauseFlag).w                             ; $010de
		bne.w   VBlank_Exit                               ; $010e2
		tst.b   (PauseKeyDelay).w                         ; $010e6
		beq.w   VBlank_Counters                           ; $010ea
		subq.b  #$1,(PauseKeyDelay).w                     ; $010ee
VBlank_Counters:
		addq.b  #$1,(FramesElapsed).w                     ; $010f2
		addq.b  #$1,(VBlankCount).w                       ; $010f6
		addq.b  #$1,(EntryRepeat).w                       ; $010fa
		lea.l   (PopupTimer).w,a0                         ; $010fe
		move.w  #$2,d1                                    ; $01102
VBlank_Timers:
		tst.b   (a0)                                      ; $01106
		beq.w   VBlank_TimerB                             ; $01108
		subq.b  #$1,(a0)                                  ; $0110c
VBlank_TimerB:
		tst.b   DownTimer-PopupTimer(a0)                  ; $0110e
		beq.w   VBlank_TimerC                             ; $01112
		subq.b  #$1,DownTimer-PopupTimer(a0)              ; $01116
		bra.b   VBlank_NextTimer                          ; $0111a
VBlank_TimerC:
		tst.b   RecoverTimer-PopupTimer(a0)               ; $0111c
		beq.w   VBlank_NextTimer                          ; $01120
		subq.b  #$1,RecoverTimer-PopupTimer(a0)           ; $01124
VBlank_NextTimer:
		lea.l   $1(a0),a0                                 ; $01128
		dbra    d1,VBlank_Timers                          ; $0112c
		clr.w   d1                                        ; $01130
		tst.b   (BallHitSfxHold).w                        ; $01132
		beq.w   VBlank_BounceHold                         ; $01136
		subq.b  #$1,(BallHitSfxHold).w                    ; $0113a
VBlank_BounceHold:
		tst.b   (BounceSfxHold).w                         ; $0113e
		beq.w   VBlank_DelayedSfx                         ; $01142
		subq.b  #$1,(BounceSfxHold).w                     ; $01146
VBlank_DelayedSfx:
		tst.b   (DelayedSfxTimer).w                       ; $0114a
		beq.w   VBlank_Scenery                            ; $0114e
		subq.b  #$1,(DelayedSfxTimer).w                   ; $01152
		bne.w   VBlank_Scenery                            ; $01156
		clr.w   d1                                        ; $0115a
		move.b  (DelayedSfx).w,d1                         ; $0115c
		jsr     (PlaySfx).l                               ; $01160
VBlank_Scenery:
		jsr     (SceneryTick).l                           ; $01166
		jsr     (DrawEntryBorder).l                       ; $0116c
		cmpi.b  #$26,(RoundClock).w                       ; $01172  RoundClock is BCD: the clock shows 26 (5th second of a bout)
		bne.w   VBlank_AfterCopyCheck                     ; $01178
		lea.l   (DiskCheckResult-$7d0).w,a0               ; $0117c  DiskCheckResult in disguise: $FFFFFE4A + $7D0 = $61A
		tst.w   $7d0(a0)                                  ; $01180
		beq.w   VBlank_AfterCopyCheck                     ; $01184
		move.w  #$c8,(CodeMsgTimer).w                     ; $01188
		move.w  #$18,(CodeMsgNumber).w                    ; $0118e
VBlank_AfterCopyCheck:
		nop                                               ; $01194
		move.b  (FrameCounter).w,d1                       ; $01196
		andi.w  #$3,d1                                    ; $0119a
		bne.w   VBlank_Bonus                              ; $0119e
		jsr     (FlashPlayerIcons).l                      ; $011a2
VBlank_Bonus:
		nop                                               ; $011a8
		nop                                               ; $011aa
		jsr     (BallsVBlank).l                           ; $011ac
		jsr     (BombsVBlank).l                           ; $011b2
		move.b  (GameState).w,d0                          ; $011b8
		cmpi.b  #$1,d0                                    ; $011bc
		bne.w   VBlank_Done                               ; $011c0
		move.b  (CurrentMove).w,d0                        ; $011c4
		cmpi.b  #$1c,d0                                   ; $011c8
		beq.w   VBlank_Done                               ; $011cc
		tst.w   (CodeMsgTimer).w                          ; $011d0
		beq.w   VBlank_Clock                              ; $011d4
		subq.w  #$1,(CodeMsgTimer).w                      ; $011d8
VBlank_Clock:
		subq.b  #$1,(ClockFrames).w                       ; $011dc  one second gone?
		bne.w   VBlank_Done                               ; $011e0
		move.b  (RoundClock).w,d0                         ; $011e4
		beq.w   VBlank_Done                               ; $011e8
		move.w  #$1,d3                                    ; $011ec
		sbcd.b  d3,d0                                     ; $011f0  RoundClock - 1 (BCD)
		move.b  d0,(RoundClock).w                         ; $011f2
		move.b  #$32,(ClockFrames).w                      ; $011f6  50 frames to the next second
VBlank_Done:
		nop                                               ; $011fc
VBlank_Exit:
		nop                                               ; $011fe
		movem.l (a7)+,d0-d7/a0-a6                         ; $01200
		move.b  #$0,(InVBlank).w                          ; $01204
		rte                                               ; $0120a

;-----------------------------------------------------------------------------
; VBlankTitle - state 8: colours from Palette (black), then the title
; step for this frame (TitleSequenceTick), which writes PaletteWork.
;-----------------------------------------------------------------------------
; Called from VBlank
VBlankTitle:
		nop                                               ; $0120c
		movem.l (Palette).l,d0-d7                         ; $0120e
		movem.l d0-d7,(CUSTOM+COLOR00).l                  ; $01216
		jsr     (TitleSequenceTick).l                     ; $0121e
		nop                                               ; $01224
		rts                                               ; $01226
