; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Title steps 3-31: fades, credits, the tile puzzle, the split, the help page
; $04e20-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; Step 3 - sparkles only, for 5 frames.
;-----------------------------------------------------------------------------
TStep03_Sparkles:
		jsr     (MoveSparkles).w                          ; $04e20
		cmpi.w  #$5,(TitleStepFrames).w                   ; $04e24
		blt.w   TStep03_Sparkles_Exit                     ; $04e2a
		move.w  #$1,(TitleStepDone).w                     ; $04e2e
TStep03_Sparkles_Exit:
		rts                                               ; $04e34

;-----------------------------------------------------------------------------
; FadeTo04 - fade targets of the title steps: FadeTo04/05 to black
; (colour 13 kept), FadeTo10-16 bring the credits and logo colours in
; and out, Palette17 the credits-alone palette, PaletteTitle the
; panel. Each is 16 colours; FadePalette moves a step towards it.
;-----------------------------------------------------------------------------
FadeTo04:
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $04e36
		dc.w	$0000,$0000,$0000,$0000,$0000,$0e0e,$0000,$0000 ; $04e46

;-----------------------------------------------------------------------------
; Step 4 - fade everything but colour 13 to black (FadeTo04, a step
; every 4 frames) while the sparkles move: the logo dissolves.
;-----------------------------------------------------------------------------
TStep04_FadeToSparkles:
		lea.l   (FadeTo04).w,a1                           ; $04e56
		move.w  #$4,d0                                    ; $04e5a
		jsr     (FadePalette).l                           ; $04e5e
		jsr     (MoveSparkles).w                          ; $04e64
		rts                                               ; $04e68
FadeTo05:
		dcb.b	32,0			; $04e6a-$04e89

;-----------------------------------------------------------------------------
; Step 5 - fade the rest to black (FadeTo05), sparkles still moving.
;-----------------------------------------------------------------------------
TStep05_FadeOut:
		lea.l   (FadeTo05).w,a1                           ; $04e8a
		move.w  #$5,d0                                    ; $04e8e
		jsr     (FadePalette).l                           ; $04e92
		jsr     (MoveSparkles).w                          ; $04e98
		rts                                               ; $04e9c

;-----------------------------------------------------------------------------
; Step 6 - clear the whole front screen ($70000, 32000 bytes) with
; movem.l, 40 bytes a store, from the end backwards.
;-----------------------------------------------------------------------------
TStep06_ClearScreen:
		lea.l   $77d00.l,a4                               ; $04e9e
		move.w  #$c7,d7                                   ; $04ea4
		clr.l   d0                                        ; $04ea8
		clr.l   d1                                        ; $04eaa
		clr.l   d2                                        ; $04eac
		clr.l   d3                                        ; $04eae
		clr.l   d4                                        ; $04eb0
		clr.l   d5                                        ; $04eb2
		clr.l   d6                                        ; $04eb4
		suba.l  a0,a0                                     ; $04eb6
		suba.l  a1,a1                                     ; $04eb8
		suba.l  a2,a2                                     ; $04eba
TStep06_ClearScreen_Loop:
		movem.l d0-d6/a0-a2,-(a4)                         ; $04ebc
		movem.l d0-d6/a0-a2,-(a4)                         ; $04ec0
		movem.l d0-d6/a0-a2,-(a4)                         ; $04ec4
		movem.l d0-d6/a0-a2,-(a4)                         ; $04ec8
		dbra    d7,TStep06_ClearScreen_Loop               ; $04ecc
		move.w  #$1,(TitleStepDone).w                     ; $04ed0
		rts                                               ; $04ed6

;-----------------------------------------------------------------------------
; Step 7 - redraw the logo, plane 3 kept (DrawTitleLogo).
;-----------------------------------------------------------------------------
TStep07_DrawLogo:
		jsr     (DrawTitleLogo).l                         ; $04ed8
		move.w  #$1,(TitleStepDone).w                     ; $04ede
		rts                                               ; $04ee4

;-----------------------------------------------------------------------------
; Step 8 - merge the credits over the logo (OverlayCredits).
;-----------------------------------------------------------------------------
TStep08_DrawCredits:
		jsr     (OverlayCredits).l                        ; $04ee6
		move.w  #$1,(TitleStepDone).w                     ; $04eec
		rts                                               ; $04ef2

;-----------------------------------------------------------------------------
; Step 9 - merge the music credit over the logo (OverlayMusicCredit).
;-----------------------------------------------------------------------------
TStep09_DrawMusicCredit:
		jsr     (OverlayMusicCredit).l                    ; $04ef4
		move.w  #$1,(TitleStepDone).w                     ; $04efa
		rts                                               ; $04f00

;-----------------------------------------------------------------------------
; FadeTo10 - fade target of step 10 (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
FadeTo10:
		dc.w	$0000,$0000,$0000,$0ee0,$0000,$0000,$0000,$0eee ; $04f02
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $04f12

;-----------------------------------------------------------------------------
; Step 10 - fade to FadeTo10, a step a frame.
;-----------------------------------------------------------------------------
TStep10_Fade:
		lea.l   (FadeTo10).w,a1                           ; $04f22
		move.w  #$1,d0                                    ; $04f26
		jsr     (FadePalette).l                           ; $04f2a
		rts                                               ; $04f30

;-----------------------------------------------------------------------------
; FadeTo11 - fade target of step 11 (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
FadeTo11:
		dc.w	$0000,$00e0,$0000,$0ee0,$0000,$00ee,$0000,$0eee ; $04f32
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $04f42

;-----------------------------------------------------------------------------
; Step 11 - fade to FadeTo11, a step a frame.
;-----------------------------------------------------------------------------
TStep11_Fade:
		lea.l   (FadeTo11).w,a1                           ; $04f52
		move.w  #$1,d0                                    ; $04f56
		jsr     (FadePalette).l                           ; $04f5a
		rts                                               ; $04f60

;-----------------------------------------------------------------------------
; FadeTo12 - fade target of step 12 (and 19) (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
FadeTo12:
		dc.w	$0000,$00e0,$0e00,$0ee0,$000e,$00ee,$0e0e,$0eee ; $04f62
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $04f72

;-----------------------------------------------------------------------------
; Step 12 - fade to FadeTo12, a step a frame.
;-----------------------------------------------------------------------------
TStep12_Fade:
		lea.l   (FadeTo12).w,a1                           ; $04f82
		move.w  #$1,d0                                    ; $04f86
		jsr     (FadePalette).l                           ; $04f8a
		rts                                               ; $04f90

;-----------------------------------------------------------------------------
; FadeTo13 - fade target of step 13 (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
FadeTo13:
		dc.w	$0000,$00e0,$0e00,$0ee0,$000e,$00ee,$0e0e,$0eee ; $04f92
		dc.w	$0222,$0200,$0200,$0400,$0600,$0800,$0000,$0aaa ; $04fa2

;-----------------------------------------------------------------------------
; Step 13 - fade in colours 8-15 too (FadeTo13, every 2 frames); when
; done EchoesOn is set and the foreground starts the echoes.
;-----------------------------------------------------------------------------
TStep13_FadeIn:
		lea.l   (FadeTo13).w,a1                           ; $04fb2
		move.w  #$2,d0                                    ; $04fb6
		jsr     (FadePalette).l                           ; $04fba
		tst.w   (TitleStepDone).w                         ; $04fc0
		beq.w   TStep13_FadeIn_Exit                       ; $04fc4
		move.w  #$1,(EchoesOn).w                          ; $04fc8
TStep13_FadeIn_Exit:
		rts                                               ; $04fce

;-----------------------------------------------------------------------------
; Step 14 - hold for 300 frames (6 seconds).
;-----------------------------------------------------------------------------
TStep14_Hold:
		cmpi.w  #$12c,(TitleStepFrames).w                 ; $04fd0
		blt.w   TStep14_Hold_Exit                         ; $04fd6
		move.w  #$1,(TitleStepDone).w                     ; $04fda
TStep14_Hold_Exit:
		rts                                               ; $04fe0

;-----------------------------------------------------------------------------
; FadeTo15 - fade target of step 15 (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
FadeTo15:
		dc.w	$0000,$00e0,$0e00,$0ee0,$000e,$00ee,$0e0e,$0eee ; $04fe2
		dc.w	$0222,$0e00,$0e00,$0e00,$0e00,$0000,$0e00,$0000 ; $04ff2

;-----------------------------------------------------------------------------
; Step 15 - fade to FadeTo15 (every 3 frames).
;-----------------------------------------------------------------------------
TStep15_Fade:
		lea.l   (FadeTo15).w,a1                           ; $05002
		move.w  #$3,d0                                    ; $05006
		jsr     (FadePalette).l                           ; $0500a
		rts                                               ; $05010

;-----------------------------------------------------------------------------
; FadeTo16 - fade target of step 16 (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
FadeTo16:
		dc.w	$0000,$00e0,$0e00,$0ee0,$000e,$00ee,$0e0e,$0eee ; $05012
		dc.w	$0222,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $05022

;-----------------------------------------------------------------------------
; Step 16 - fade the logo (colours 9-15) to black (FadeTo16).
;-----------------------------------------------------------------------------
TStep16_FadeLogo:
		lea.l   (FadeTo16).w,a1                           ; $05032
		move.w  #$3,d0                                    ; $05036
		jsr     (FadePalette).l                           ; $0503a
		rts                                               ; $05040

;-----------------------------------------------------------------------------
; Palette17 - fade target of step 17: the credits alone (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
Palette17:
		dc.w	$0000,$00e0,$0e00,$0ee0,$000e,$00ee,$0e0e,$0eee ; $05042
		dc.w	$0222,$00e0,$0e00,$0ee0,$000e,$00ee,$0e0e,$0eee ; $05052

;-----------------------------------------------------------------------------
; Step 17 - credits alone in the box (CreditsOnly), Palette17, and
; SolidifyText puts the text in plane 3 (colours 9-15).
;-----------------------------------------------------------------------------
TStep17_CreditsOnly:
		jsr     (CreditsOnly).l                           ; $05062
		movem.l (Palette17).w,d0-d7                       ; $05068
		movem.l d0-d7,(PaletteWork).w                     ; $0506e
		jsr     (SolidifyText).l                          ; $05074
		move.w  #$1,(TitleStepDone).w                     ; $0507a
		rts                                               ; $05080

;-----------------------------------------------------------------------------
; Step 18 - hold for 50 frames.
;-----------------------------------------------------------------------------
TStep18_Hold:
		cmpi.w  #$32,(TitleStepFrames).w                  ; $05082
		blt.w   TStep18_Hold_Exit                         ; $05088
		move.w  #$1,(TitleStepDone).w                     ; $0508c
TStep18_Hold_Exit:
		rts                                               ; $05092

;-----------------------------------------------------------------------------
; Step 19 - fade back to FadeTo12 (every 3 frames): the text in
; colours 9-15 goes black, the echoes keep 1-7.
;-----------------------------------------------------------------------------
TStep19_Fade:
		lea.l   (FadeTo12).w,a1                           ; $05094
		move.w  #$3,d0                                    ; $05098
		jsr     (FadePalette).l                           ; $0509c
		rts                                               ; $050a2

;-----------------------------------------------------------------------------
; Step 29 - wait 50 frames, then reset the help page colour cycle.
;-----------------------------------------------------------------------------
TStep29_Wait:
		cmpi.w  #$32,(TitleStepFrames).w                  ; $050a4
		blt.w   TStep29_Wait_Exit                         ; $050aa
		move.w  #$1,(TitleStepDone).w                     ; $050ae
		clr.w   (HelpCycleIndex).w                        ; $050b4
		clr.w   (HelpCycleHold).w                         ; $050b8
		clr.w   (HelpCycleRepeat).w                       ; $050bc
TStep29_Wait_Exit:
		rts                                               ; $050c0

;-----------------------------------------------------------------------------
; Steps 20 and 28 - clear the box (120 lines, 160 pixels from $7190A)
; with zeros taken from Palette (black), and colours 8-15 to
; black.
;-----------------------------------------------------------------------------
TStep_ClearBox:
		lea.l   $7190a.l,a4                               ; $050c2
		move.w  #$77,d7                                   ; $050c8
		movem.l (Palette).w,d0-d4                         ; $050cc
TStep_ClearBox_Loop:
		movem.l d0-d4,(a4)                                ; $050d2
		movem.l d0-d4,$28(a4)                             ; $050d6
		movem.l d0-d4,$50(a4)                             ; $050dc
		movem.l d0-d4,$78(a4)                             ; $050e2
		lea.l   $a0(a4),a4                                ; $050e8
		dbra    d7,TStep_ClearBox_Loop                    ; $050ec
		movem.l (Palette).w,d0-d3                         ; $050f0
		movem.l d0-d3,(PaletteWorkHi).w                   ; $050f6
		move.w  #$1,(TitleStepDone).w                     ; $050fc
		rts                                               ; $05102

;-----------------------------------------------------------------------------
; Step 21 - wait 20 frames.
;-----------------------------------------------------------------------------
TStep21_Wait:
		cmpi.w  #$14,(TitleStepFrames).w                  ; $05104
		blt.w   TStep21_Wait_Exit                         ; $0510a
		move.w  #$1,(TitleStepDone).w                     ; $0510e
TStep21_Wait_Exit:
		rts                                               ; $05114

;-----------------------------------------------------------------------------
; PaletteTitle - fade target of the studio panel (step 22) (FadeTo04 explains the set).
;-----------------------------------------------------------------------------
PaletteTitle:
		dc.w	$0000,$00e0,$0e00,$0ee0,$000e,$00ee,$0e0e,$0eee ; $05116
		dc.w	$0666,$0000,$0400,$0800,$0e00,$0a00,$0600,$0400 ; $05126

;-----------------------------------------------------------------------------
; Steps 22-23 - the "Software Studios" panel arrives as a sliding-tile
; puzzle. Step 23 places its 60 tiles (10 x 6, 16x13 pixels) one a
; frame, scrambled: position TileNext gets source tile
; TileOrder[TileNext], and TileNext steps by a random stride from
; TileStrides (7, 37, 13, 17: each visits all 60). Step 24 then
; solves it. TileOrderGerman is the German panel's puzzle, never
; used (TitleGerman is never set).
;-----------------------------------------------------------------------------
TStep22_SetupTiles:
		clr.w   (EffectIndex).l                           ; $05136
		clr.w   (EffectFrame).l                           ; $0513c
		clr.w   (EffectDone).l                            ; $05142
		clr.w   (TilesDone).l                             ; $05148
		clr.w   (TileNext).l                              ; $0514e
		jsr     (Random).l                                ; $05154
		andi.w  #$6,d0                                    ; $0515a
		lea.l   (TileStrides).l,a0                        ; $0515e
		move.w  (a0,d0.w),(TileStride).l                  ; $05164
		movem.l (PaletteTitle).w,d0-d7                    ; $0516c
		movem.l d0-d7,(PaletteWork).w                     ; $05172
		move.w  #$1,(TitleStepDone).w                     ; $05178
		rts                                               ; $0517e
TilesDone:
		dc.w	$0000                                        ; $05180
TileNext:
		dc.w	$0000                                        ; $05182
TileStride:
		dc.w	$0000                                        ; $05184

;-----------------------------------------------------------------------------
; TileStrides - step sizes for placing the 60 puzzle tiles (each one
; visits every tile).
;-----------------------------------------------------------------------------
TileStrides:
		dc.w	$0007,$0025,$000d,$0011                      ; $05186

;-----------------------------------------------------------------------------
; TileOrder - the scrambled puzzle: position n gets source tile
; TileOrder[n] (10 tiles a row, 6 rows). docs/TITLE_GFX.md.
;-----------------------------------------------------------------------------
TileOrder:
		dc.b	$00,$01,$0c,$02,$03,$04,$05,$06,$07,$08      ; $0518e
		dc.b	$14,$0a,$16,$17,$0d,$0e,$0f,$10,$12,$09      ; $05198
		dc.b	$1e,$1f,$15,$20,$21,$18,$19,$11,$1c,$13      ; $051a2
		dc.b	$28,$29,$2a,$22,$23,$24,$1a,$1b,$26,$1d      ; $051ac
		dc.b	$32,$34,$2b,$2c,$2d,$2e,$2f,$25,$30,$27      ; $051b6
		dc.b	$33,$0b,$35,$36,$37,$38,$39,$3a,$3b,$31      ; $051c0

;-----------------------------------------------------------------------------
; TileOrderGerman - the German panel's puzzle (never used).
;-----------------------------------------------------------------------------
TileOrderGerman:
		dc.b	$0b,$01,$03,$04,$05,$06,$07,$10,$08,$09      ; $051ca
		dc.b	$00,$15,$02,$0d,$18,$0e,$0f,$1b,$11,$12      ; $051d4
		dc.b	$1e,$1f,$0c,$16,$17,$22,$19,$25,$1c,$13      ; $051de
		dc.b	$14,$1e,$29,$20,$21,$2c,$23,$1a,$2f,$1d      ; $051e8
		dc.b	$28,$33,$2a,$2b,$2d,$2e,$24,$30,$26,$27      ; $051f2
		dc.b	$32,$34,$35,$36,$37,$38,$39,$3a,$3b,$31      ; $051fc

;-----------------------------------------------------------------------------
; Step 23 - place one tile of the panel puzzle a frame (see step 22),
; coin colours cycling. Done after 60 tiles.
;-----------------------------------------------------------------------------
TStep23_TileReveal:
		jsr     (CycleCoinColours).l                      ; $05206
		move.w  (TilesDone).w,d7                          ; $0520c
		move.w  (TileNext).w,d6                           ; $05210
		move.b  (FrameCounter).w,d0                       ; $05214
		andi.w  #$0,d0                                    ; $05218
		bne.w   TileReveal_Save                           ; $0521c
		lea.l   (TileOrder).w,a6                          ; $05220
		tst.w   (TitleGerman).w                           ; $05224
		beq.w   TileReveal_Copy                           ; $05228
		lea.l   (TileOrderGerman).w,a6                    ; $0522c
TileReveal_Copy:
		clr.w   d0                                        ; $05230
		move.b  (a6,d6.w),d0                              ; $05232
		lea.l   (TitleStudioPanel).l,a0                   ; $05236
		jsr     (TileAddress).l                           ; $0523c
		movea.l a0,a1                                     ; $05242
		move.w  d6,d0                                     ; $05244
		lea.l   $7262a.l,a0                               ; $05246
		jsr     (TileAddress).l                           ; $0524c
		move.w  #$c,d2                                    ; $05252
TStep23_TileReveal_Loop:
		move.w  (a1),(a0)                                 ; $05256
		move.w  $28(a1),$28(a0)                           ; $05258
		move.w  $50(a1),$50(a0)                           ; $0525e
		move.w  $78(a1),$78(a0)                           ; $05264
		lea.l   $a0(a0),a0                                ; $0526a
		lea.l   $a0(a1),a1                                ; $0526e
		dbra    d2,TStep23_TileReveal_Loop                ; $05272
		add.w   (TileStride).w,d6                         ; $05276
		cmpi.w  #$3c,d6                                   ; $0527a
		blt.w   TileReveal_Count                          ; $0527e
		subi.w  #$3c,d6                                   ; $05282
TileReveal_Count:
		addq.w  #$1,d7                                    ; $05286
		cmpi.w  #$3c,d7                                   ; $05288
		blt.w   TileReveal_Save                           ; $0528c
		move.w  #$1,(TitleStepDone).w                     ; $05290
TileReveal_Save:
		move.w  d7,(TilesDone).w                          ; $05296
		move.w  d6,(TileNext).w                           ; $0529a
		rts                                               ; $0529e

;-----------------------------------------------------------------------------
; TileAddress - a0 += the address of tile d0 of the 10x6 panel grid:
; column (d0 mod 10) x 2 bytes + row (d0 / 10) x 13 lines.
;-----------------------------------------------------------------------------
; Called from TStep23_TileReveal
TileAddress:
		clr.l   d1                                        ; $052a0
		clr.l   d2                                        ; $052a2
		move.w  d0,d2                                     ; $052a4
		move.w  d0,d1                                     ; $052a6
		divu.w  #$a,d1                                    ; $052a8
		move.w  d1,d0                                     ; $052ac
		mulu.w  #$a,d0                                    ; $052ae
		sub.w   d0,d2                                     ; $052b2
		move.w  d2,d0                                     ; $052b4
		mulu.w  #$2,d0                                    ; $052b6
		mulu.w  #$a0,d1                                   ; $052ba
		mulu.w  #$d,d1                                    ; $052be
		lea.l   (a0,d0.w),a0                              ; $052c2
		lea.l   (a0,d1.w),a0                              ; $052c6
		rts                                               ; $052ca
EffectFrame:
		dc.w	$0000                                        ; $052cc
EffectIndex:
		dc.w	$0000                                        ; $052ce
EffectDone:
		dc.w	$0000                                        ; $052d0

;-----------------------------------------------------------------------------
; EffectColumn - the 14 moves that solve the puzzle: one column each
; in EffectColumn, EffectRow, EffectWidth (tiles) and EffectKind (0 =
; shift right, 1 = slide down, 2 = shift left, 3 = slide up).
;-----------------------------------------------------------------------------
EffectColumn:
		dc.w	$0001,$0002,$0006,$0003,$0003,$0004,$0007,$0002,$0002,$0003,$0009,$0000,$0000,$0001 ; $052d2
EffectRow:
		dc.w	$0002,$0002,$0003,$0003,$0001,$0001,$0002,$0004,$0000,$0000,$0001,$0005,$0001,$0001 ; $052ee
EffectWidth:
		dc.w	$0003,$0005,$0001,$0003,$0002,$0004,$0003,$0005,$0004,$0007,$0005,$0009,$0004,$0001 ; $0530a
EffectKind:
		dc.w	$0001,$0002,$0003,$0000,$0001,$0002,$0003,$0000,$0001,$0002,$0003,$0000,$0001,$0002 ; $05326

;-----------------------------------------------------------------------------
; EffectColumnGerman - the German puzzle's 15 moves (never used).
;-----------------------------------------------------------------------------
EffectColumnGerman:
		dc.w	$0000,$0001,$0008,$0007,$0007,$0002,$0002,$0003,$0006,$0004,$0004,$0005,$0009,$0001,$0001 ; $05342
EffectRowGerman:
		dc.w	$0001,$0003,$0004,$0004,$0000,$0000,$0001,$0002,$0003,$0004,$0001,$0001,$0002,$0005,$0001 ; $05360
EffectWidthGerman:
		dc.w	$0003,$0008,$0001,$0001,$0004,$0005,$0002,$0004,$0002,$0002,$0003,$0005,$0004,$0008,$0004 ; $0537e
EffectKindGerman:
		dc.w	$0003,$0002,$0003,$0000,$0001,$0000,$0003,$0002,$0003,$0000,$0001,$0002,$0003,$0000,$0001 ; $0539c

;-----------------------------------------------------------------------------
; EffectRoutines - the four tile moves, by EffectKind.
;-----------------------------------------------------------------------------
EffectRoutines:
		dc.l	EffectShiftRight		; $053ba
		dc.l	EffectSlideDown		; $053be
		dc.l	EffectShiftLeft		; $053c2
		dc.l	EffectSlideUp		; $053c6

;-----------------------------------------------------------------------------
; Step 24 - the puzzle solves itself: 14 moves (EffectColumn/Row/
; Width, EffectKind), each pushing tiles one tile into a gap (the
; panel has two blank tiles, 43 and 47) with EffectShiftRight/Left
; (16 frames) or EffectSlideDown/Up (13 frames). Afterwards every
; tile matches the real panel (checked in the emulator). The
; FrameCounter & 0 test never skips a frame.
;-----------------------------------------------------------------------------
TStep24_PanelEffects:
		jsr     (CycleCoinColours).l                      ; $053ca
		move.b  (FrameCounter).w,d0                       ; $053d0
		andi.w  #$0,d0                                    ; $053d4
		bne.w   TStep24_PanelEffects_Exit                 ; $053d8
		move.w  #$e,d7                                    ; $053dc
		lea.l   (EffectColumn).w,a3                       ; $053e0
		lea.l   (EffectRow).w,a4                          ; $053e4
		lea.l   (EffectWidth).w,a5                        ; $053e8
		lea.l   (EffectKind).w,a6                         ; $053ec
		tst.w   (TitleGerman).w                           ; $053f0
		beq.w   PanelEffects_Next                         ; $053f4
		move.w  #$f,d7                                    ; $053f8
		lea.l   (EffectColumnGerman).w,a3                 ; $053fc
		lea.l   (EffectRowGerman).w,a4                    ; $05400
		lea.l   (EffectWidthGerman).w,a5                  ; $05404
		lea.l   (EffectKindGerman).w,a6                   ; $05408
PanelEffects_Next:
		move.w  (EffectIndex).w,d0                        ; $0540c
		cmp.w   d7,d0                                     ; $05410
		blt.w   PanelEffects_Run                          ; $05412
		move.w  #$1,(TitleStepDone).w                     ; $05416
		bra.w   TStep24_PanelEffects_Exit                 ; $0541c
PanelEffects_Run:
		add.w   d0,d0                                     ; $05420
		move.w  (a5,d0.w),d7                              ; $05422
		lea.l   $7262a.l,a2                               ; $05426
		move.w  (a3,d0.w),d1                              ; $0542c
		mulu.w  #$2,d1                                    ; $05430
		lea.l   (a2,d1.w),a2                              ; $05434
		move.w  (a4,d0.w),d1                              ; $05438
		mulu.w  #$d,d1                                    ; $0543c
		mulu.w  #$a0,d1                                   ; $05440
		lea.l   (a2,d1.w),a2                              ; $05444
		move.w  (a6,d0.w),d1                              ; $05448
		mulu.w  #$4,d1                                    ; $0544c
		lea.l   (EffectRoutines).w,a0                     ; $05450
		movea.l (a0,d1.w),a0                              ; $05454
		jsr     (a0)                                      ; $05458
		tst.w   (EffectDone).w                            ; $0545a
		beq.w   TStep24_PanelEffects_Exit                 ; $0545e
		clr.w   (EffectDone).w                            ; $05462
		addq.w  #$1,(EffectIndex).w                       ; $05466
		clr.w   (EffectFrame).w                           ; $0546a
TStep24_PanelEffects_Exit:
		rts                                               ; $0546e

;-----------------------------------------------------------------------------
; EffectShiftRight - a row of tiles (13 lines, 4 planes) moves one
; pixel right per frame for 16 frames: one tile. The tile at the
; right end drops off and the left one becomes blank.
;-----------------------------------------------------------------------------
EffectShiftRight:
		move.w  #$c,d6                                    ; $05470
EffectShiftRight_Loop:
		movea.l a2,a1                                     ; $05474
		move.w  #$3,d5                                    ; $05476
EffectShiftRight_Loop2:
		movea.l a1,a0                                     ; $0547a
		move.w  d7,d4                                     ; $0547c
		subq.w  #$1,d4                                    ; $0547e
		lsr.w   (a0)                                      ; $05480
EffectShiftRight_Loop3:
		roxr.w  $2(a0)                                    ; $05482
		lea.l   $2(a0),a0                                 ; $05486
		dbra    d4,EffectShiftRight_Loop3                 ; $0548a
		lea.l   $28(a1),a1                                ; $0548e
		dbra    d5,EffectShiftRight_Loop2                 ; $05492
		lea.l   $a0(a2),a2                                ; $05496
		dbra    d6,EffectShiftRight_Loop                  ; $0549a
		addq.w  #$1,(EffectFrame).w                       ; $0549e
		cmpi.w  #$10,(EffectFrame).w                      ; $054a2
		blt.w   EffectShiftRight_Exit                     ; $054a8
		move.w  #$1,(EffectDone).w                        ; $054ac
EffectShiftRight_Exit:
		rts                                               ; $054b2

;-----------------------------------------------------------------------------
; EffectShiftLeft - as EffectShiftRight, leftwards, starting one tile
; left of EffectColumn.
;-----------------------------------------------------------------------------
EffectShiftLeft:
		move.w  #$c,d6                                    ; $054b4
EffectShiftLeft_Loop:
		movea.l a2,a1                                     ; $054b8
		move.w  #$3,d5                                    ; $054ba
EffectShiftLeft_Loop2:
		movea.l a1,a0                                     ; $054be
		move.w  d7,d4                                     ; $054c0
		subq.w  #$1,d4                                    ; $054c2
		mulu.w  #$2,d4                                    ; $054c4
		lea.l   (a0,d4.w),a0                              ; $054c8
		move.w  d7,d4                                     ; $054cc
		subq.w  #$1,d4                                    ; $054ce
		lsl.w   (a0)                                      ; $054d0
EffectShiftLeft_Loop3:
		roxl.w  -$2(a0)                                   ; $054d2
		lea.l   -$2(a0),a0                                ; $054d6
		dbra    d4,EffectShiftLeft_Loop3                  ; $054da
		lea.l   $28(a1),a1                                ; $054de
		dbra    d5,EffectShiftLeft_Loop2                  ; $054e2
		lea.l   $a0(a2),a2                                ; $054e6
		dbra    d6,EffectShiftLeft_Loop                   ; $054ea
		addq.w  #$1,(EffectFrame).w                       ; $054ee
		cmpi.w  #$10,(EffectFrame).w                      ; $054f2
		blt.w   EffectShiftLeft_Exit                      ; $054f8
		move.w  #$1,(EffectDone).w                        ; $054fc
EffectShiftLeft_Exit:
		rts                                               ; $05502

;-----------------------------------------------------------------------------
; EffectSlideUp - a column of tiles (one word wide) moves up one line
; per frame for 13 frames: one tile. It starts one tile above
; EffectRow; EffectWidth is its height in tiles.
;-----------------------------------------------------------------------------
EffectSlideUp:
		lea.l   -$820(a2),a2                              ; $05504
		addq.w  #$1,d7                                    ; $05508
		mulu.w  #$d,d7                                    ; $0550a
		subq.w  #$2,d7                                    ; $0550e
EffectSlideUp_Loop:
		move.w  $a0(a2),(a2)                              ; $05510
		move.w  $c8(a2),$28(a2)                           ; $05514
		move.w  $f0(a2),$50(a2)                           ; $0551a
		move.w  $118(a2),$78(a2)                          ; $05520
		lea.l   $a0(a2),a2                                ; $05526
		dbra    d7,EffectSlideUp_Loop                     ; $0552a
		clr.w   (a2)                                      ; $0552e
		clr.w   $28(a2)                                   ; $05530
		clr.w   $50(a2)                                   ; $05534
		clr.w   $78(a2)                                   ; $05538
		addq.w  #$1,(EffectFrame).w                       ; $0553c
		cmpi.w  #$d,(EffectFrame).w                       ; $05540
		blt.w   EffectSlideUp_Exit                        ; $05546
		move.w  #$1,(EffectDone).w                        ; $0554a
EffectSlideUp_Exit:
		rts                                               ; $05550

;-----------------------------------------------------------------------------
; EffectSlideDown - as EffectSlideUp, downwards.
;-----------------------------------------------------------------------------
EffectSlideDown:
		addq.w  #$1,d7                                    ; $05552
		mulu.w  #$d,d7                                    ; $05554
		subq.w  #$1,d7                                    ; $05558
		clr.w   d0                                        ; $0555a
		clr.w   d1                                        ; $0555c
		clr.w   d2                                        ; $0555e
		clr.w   d3                                        ; $05560
EffectSlideDown_Loop:
		move.w  (a2),d4                                   ; $05562
		move.w  d0,(a2)                                   ; $05564
		move.w  d4,d0                                     ; $05566
		move.w  $28(a2),d4                                ; $05568
		move.w  d1,$28(a2)                                ; $0556c
		move.w  d4,d1                                     ; $05570
		move.w  $50(a2),d4                                ; $05572
		move.w  d2,$50(a2)                                ; $05576
		move.w  d4,d2                                     ; $0557a
		move.w  $78(a2),d4                                ; $0557c
		move.w  d3,$78(a2)                                ; $05580
		move.w  d4,d3                                     ; $05584
		lea.l   $a0(a2),a2                                ; $05586
		dbra    d7,EffectSlideDown_Loop                   ; $0558a
		addq.w  #$1,(EffectFrame).w                       ; $0558e
		cmpi.w  #$d,(EffectFrame).w                       ; $05592
		blt.w   EffectSlideDown_Exit                      ; $05598
		move.w  #$1,(EffectDone).w                        ; $0559c
EffectSlideDown_Exit:
		rts                                               ; $055a2

;-----------------------------------------------------------------------------
; Step 25 - hold the finished panel 200 frames, coins cycling.
;-----------------------------------------------------------------------------
TStep25_Hold:
		jsr     (CycleCoinColours).l                      ; $055a4
		cmpi.w  #$c8,(TitleStepFrames).w                  ; $055aa
		blt.w   TStep25_Hold_Exit                         ; $055b0
		move.w  #$1,(TitleStepDone).w                     ; $055b4
TStep25_Hold_Exit:
		rts                                               ; $055ba

;-----------------------------------------------------------------------------
; CycleCoinColours - every 4 frames rotate 7 colours (the IK+
; coins in the panel)
;-----------------------------------------------------------------------------
; Called from TStep23_TileReveal, TStep24_PanelEffects, TStep25_Hold, TStep26_SetupSplit, TStep27_SplitPanel
CycleCoinColours:
		move.b  (FrameCounter).w,d0                       ; $055bc
		andi.w  #$3,d0                                    ; $055c0
		bne.w   CycleCoinColours_Exit                     ; $055c4
		movem.w (PaletteWorkHi+2).w,d0-d6                 ; $055c8
		movem.w d0-d5,(PaletteWorkHi+4).w                 ; $055ce
		move.w  d6,(PaletteWorkHi+2).w                    ; $055d4
CycleCoinColours_Exit:
		rts                                               ; $055d8
SplitTimer:
		dc.w	$0000                                        ; $055da
SplitPhase:
		dc.w	$0000                                        ; $055dc

;-----------------------------------------------------------------------------
; Step 26 - start the split: 80 frames of phase 2.
;-----------------------------------------------------------------------------
TStep26_SetupSplit:
		jsr     (CycleCoinColours).w                      ; $055de
		move.w  #$50,(SplitTimer).w                       ; $055e2
		move.w  #$2,(SplitPhase).w                        ; $055e8
		move.w  #$1,(TitleStepDone).w                     ; $055ee
		rts                                               ; $055f4

;-----------------------------------------------------------------------------
; Step 27 - the panel splits apart: SplitRows rolls the two halves
; of each row outwards, SplitColumns every other frame
;-----------------------------------------------------------------------------
TStep27_SplitPanel:
		jsr     (CycleCoinColours).w                      ; $055f6
		jsr     (SplitRows).l                             ; $055fa
		btst.b  #$0,(FrameCounter).w                      ; $05600
		beq.w   SplitPanel_Count                          ; $05606
		jsr     (SplitColumns).l                          ; $0560a
SplitPanel_Count:
		subq.w  #$1,(SplitTimer).w                        ; $05610
		bne.w   TStep27_SplitPanel_Exit                   ; $05614
		move.w  #$50,(SplitTimer).w                       ; $05618
		subq.w  #$1,(SplitPhase).w                        ; $0561e
		bne.w   TStep27_SplitPanel_Exit                   ; $05622
		move.w  #$1,(TitleStepDone).w                     ; $05626
TStep27_SplitPanel_Exit:
		rts                                               ; $0562c

;-----------------------------------------------------------------------------
; SplitRows - 79 lines of one plane of the panel: the left half shifts
; one pixel left and the right half one pixel right (phase 2, plane 1),
; or both inwards (phase 1, plane 3).
;-----------------------------------------------------------------------------
; Called from TStep27_SplitPanel
SplitRows:
		move.w  #$4e,d7                                   ; $0562e
		lea.l   $72652.l,a0                               ; $05632
		cmpi.w  #$1,(SplitPhase).w                        ; $05638
		bne.w   SplitRows_Loop2                           ; $0563e
		lea.l   $726a2.l,a0                               ; $05642
SplitRows_Loop:
		lsl.w   $12(a0)                                   ; $05648
		roxl.w  $10(a0)                                   ; $0564c
		roxl.w  $e(a0)                                    ; $05650
		roxl.w  $c(a0)                                    ; $05654
		roxl.w  $a(a0)                                    ; $05658
		lsr.w   (a0)                                      ; $0565c
		roxr.w  $2(a0)                                    ; $0565e
		roxr.w  $4(a0)                                    ; $05662
		roxr.w  $6(a0)                                    ; $05666
		roxr.w  $8(a0)                                    ; $0566a
		lea.l   $a0(a0),a0                                ; $0566e
		dbra    d7,SplitRows_Loop                         ; $05672
		bra.w   SplitRows_Exit                            ; $05676
SplitRows_Loop2:
		lsl.w   $8(a0)                                    ; $0567a
		roxl.w  $6(a0)                                    ; $0567e
		roxl.w  $4(a0)                                    ; $05682
		roxl.w  $2(a0)                                    ; $05686
		roxl.w  (a0)                                      ; $0568a
		lsr.w   $a(a0)                                    ; $0568c
		roxr.w  $c(a0)                                    ; $05690
		roxr.w  $e(a0)                                    ; $05694
		roxr.w  $10(a0)                                   ; $05698
		roxr.w  $12(a0)                                   ; $0569c
		lea.l   $a0(a0),a0                                ; $056a0
		dbra    d7,SplitRows_Loop2                        ; $056a4
SplitRows_Exit:
		rts                                               ; $056a8

;-----------------------------------------------------------------------------
; SplitColumns - one plane of the panel: the top half moves up a line and
; the bottom half down (phase 2, plane 0), or both towards the middle
; (phase 1, plane 2); the lines left behind are cleared.
;-----------------------------------------------------------------------------
; Called from TStep27_SplitPanel
SplitColumns:
		lea.l   $7262a.l,a0                               ; $056aa
		lea.l   $7564a.l,a1                               ; $056b0
		lea.l   $73e8a.l,a2                               ; $056b6
		lea.l   $73e8a.l,a3                               ; $056bc
		cmpi.w  #$1,(SplitPhase).w                        ; $056c2
		bne.w   SplitColumns_Go                           ; $056c8
		lea.l   $73eda.l,a0                               ; $056cc
		lea.l   $73e3a.l,a1                               ; $056d2
		lea.l   $7267a.l,a2                               ; $056d8
		lea.l   (a0),a3                                   ; $056de
SplitColumns_Go:
		move.w  #$26,d7                                   ; $056e0
SplitColumns_Loop:
		movem.l $a0(a0),d0-d4                             ; $056e4
		movem.l d0-d4,(a0)                                ; $056ea
		movem.l (a1),d0-d4                                ; $056ee
		movem.l d0-d4,$a0(a1)                             ; $056f2
		lea.l   $a0(a0),a0                                ; $056f8
		lea.l   -$a0(a1),a1                               ; $056fc
		dbra    d7,SplitColumns_Loop                      ; $05700
		move.w  #$4,d7                                    ; $05704
SplitColumns_Loop2:
		clr.l   (a2)+                                     ; $05708
		clr.l   (a3)+                                     ; $0570a
		dbra    d7,SplitColumns_Loop2                     ; $0570c
		rts                                               ; $05710

;-----------------------------------------------------------------------------
; Step 30 - draw the help page (DrawHelpPage).
;-----------------------------------------------------------------------------
TStep30_DrawHelpPage:
		jsr     (DrawHelpPage).l                          ; $05712
		move.w  #$1,(TitleStepDone).w                     ; $05718
		rts                                               ; $0571e

;-----------------------------------------------------------------------------
; FadePalette - a1 = target palette, d0 = frames per step: move
; every colour of PaletteWork one step towards the target; sets
; TitleStepDone when they all match
;-----------------------------------------------------------------------------
; Called from TStep04_FadeToSparkles, TStep05_FadeOut, TStep10_Fade, TStep11_Fade, TStep12_Fade, TStep13_FadeIn (+3 more)
FadePalette:
		clr.w   d5                                        ; $05720
		addq.w  #$1,(FadeDelay).w                         ; $05722
		andi.w  #$f,(FadeDelay).w                         ; $05726
		move.w  (FadeDelay).w,d1                          ; $0572c
		cmp.w   d0,d1                                     ; $05730
		blt.w   FadePalette_Exit                          ; $05732
		clr.w   (FadeDelay).w                             ; $05736
		lea.l   (PaletteWork).w,a0                        ; $0573a
		move.w  #$f,d7                                    ; $0573e
FadePalette_Colour:
		move.w  #$f,d2                                    ; $05742
		move.w  #$1,d3                                    ; $05746
		move.w  #$2,d6                                    ; $0574a
FadePalette_Component:
		move.w  (a0),d0                                   ; $0574e
		move.w  (a1),d1                                   ; $05750
		and.w   d2,d0                                     ; $05752
		and.w   d2,d1                                     ; $05754
		cmp.w   d0,d1                                     ; $05756
		beq.w   FadePalette_NextComponent                 ; $05758
		bgt.w   FadePalette_Up                            ; $0575c
		sub.w   d3,(a0)                                   ; $05760
		bra.w   FadePalette_Changed                       ; $05762
FadePalette_Up:
		add.w   d3,(a0)                                   ; $05766
FadePalette_Changed:
		st.b    d5                                        ; $05768
FadePalette_NextComponent:
		asl.w   #$4,d2                                    ; $0576a
		asl.w   #$4,d3                                    ; $0576c
		dbra    d6,FadePalette_Component                  ; $0576e
		lea.l   $2(a0),a0                                 ; $05772
		lea.l   $2(a1),a1                                 ; $05776
		dbra    d7,FadePalette_Colour                     ; $0577a
		tst.w   d5                                        ; $0577e
		bne.w   FadePalette_Exit                          ; $05780
		move.w  #$1,(TitleStepDone).w                     ; $05784
FadePalette_Exit:
		rts                                               ; $0578a
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0578c  read too: TStep31 takes 8 colours from 14 bytes back

;-----------------------------------------------------------------------------
; HelpColourTable - the help page colour cycle: groups of 8 colours for
; colours 8-15; a top nibble in the last colour of a group holds it
; for that many extra steps.
;-----------------------------------------------------------------------------
HelpColourTable:
		dc.w	$0200,$0400,$0600,$0800,$0a00,$0a00,$0e00,$0e22 ; $0579c
		dc.w	$0e00,$0c00,$0a00,$0800,$0600,$0400,$0200,$0000 ; $057ac
		dc.w	$0200,$0400,$0600,$0800,$0a00,$0c00,$0e00,$0e22 ; $057bc
		dc.w	$0e00,$0c00,$0a00,$0800,$0600,$0400,$0200,$0000 ; $057cc
		dc.w	$0020,$0040,$0060,$0080,$00a0,$00c0,$00e0,$02e2 ; $057dc
		dc.w	$00e0,$00c0,$00a0,$0080,$0060,$0040,$0020,$0000 ; $057ec
		dc.w	$0002,$0004,$0006,$0008,$000a,$000c,$000e,$022e ; $057fc
		dc.w	$000e,$000c,$000a,$0008,$0006,$0004,$0002,$0000 ; $0580c
		dc.w	$0222,$0444,$0666,$0888,$0aaa,$0ccc,$0eee,$0ccc ; $0581c
		dc.w	$0aac,$0ccc,$0eec,$0eea,$0ecc,$0eae,$0cce,$0cee ; $0582c
		dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$eeee ; $0583c
		dc.w	$4eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee ; $0584c
		dc.w	$0eee,$0ece,$0cae,$0a8e,$086e,$066e,$064e,$042e ; $0585c
		dc.w	$020e,$000e,$060c,$060a,$080a,$0a08,$0c08,$0e06 ; $0586c
		dc.w	$0e04,$0e02,$0e00,$0e40,$0e60,$0e80,$0ea0,$0ec0 ; $0587c
		dc.w	$0ee0,$0ce0,$0ae0,$08e0,$06e0,$04e0,$02e0,$00e0 ; $0588c
		dc.w	$02e2,$04c4,$06a6,$0888,$0a6a,$0c4c,$0c4a,$0c88 ; $0589c
		dc.w	$0c26,$0c04,$0c02,$0c00,$0a00,$0800,$0600,$0400 ; $058ac
		dc.w	$0200,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $058bc
		dc.w	$0000,$3000,$0000,$0000,$0000,$0000,$0000,$0000 ; $058cc
		dc.w	$0000,$0000                                  ; $058dc

;-----------------------------------------------------------------------------
; Step 31 - the help page: colours run through HelpColourTable
; (154 entries, 3 frames each; some held and rotated) for about
; 18 seconds, then the sequence ends
;-----------------------------------------------------------------------------
TStep31_HelpColours:
		andi.w  #$f,(HelpCycleTimer).w                    ; $058e0
		subq.w  #$1,(HelpCycleTimer).w                    ; $058e6
		bne.w   TStep31_HelpColours_Exit                  ; $058ea
		move.w  #$3,(HelpCycleTimer).w                    ; $058ee
		move.w  (HelpCycleIndex).w,d0                     ; $058f4
		cmpi.w  #$134,d0                                  ; $058f8
		blt.w   HelpColours_Hold                          ; $058fc
		move.w  #$1,(TitleStepDone).w                     ; $05900
		bra.w   TStep31_HelpColours_Exit                  ; $05906
HelpColours_Hold:
		tst.w   (HelpCycleHold).w                         ; $0590a
		beq.w   HelpColours_Next                          ; $0590e
		move.w  (PaletteWorkHi).w,d0                      ; $05912
		movem.w (PaletteWorkHi+2).w,d1-d7                 ; $05916
		movem.w d1-d7,(PaletteWorkHi).w                   ; $0591c
		move.w  d0,(PaletteWorkHi+14).w                   ; $05922
		subq.w  #$1,(HelpCycleRepeat).w                   ; $05926
		bne.w   TStep31_HelpColours_Exit                  ; $0592a
		subq.w  #$1,(HelpCycleHold).w                     ; $0592e
		beq.w   TStep31_HelpColours_Exit                  ; $05932
		move.w  #$8,(HelpCycleRepeat).w                   ; $05936
		bra.w   TStep31_HelpColours_Exit                  ; $0593c
HelpColours_Next:
		move.w  (HelpCycleIndex).w,d0                     ; $05940
		addq.w  #$2,(HelpCycleIndex).w                    ; $05944
		lea.l   (HelpColourTable).w,a0                    ; $05948
		movem.l -$e(a0,d0.w),d4-d7                        ; $0594c
		movem.l d4-d7,(PaletteWorkHi).w                   ; $05952
		move.w  (a0,d0.w),d0                              ; $05958
		andi.w  #$f000,d0                                 ; $0595c
		beq.w   TStep31_HelpColours_Exit                  ; $05960
		lsr.w   #$8,d0                                    ; $05964
		lsr.w   #$4,d0                                    ; $05966
		move.w  d0,(HelpCycleHold).w                      ; $05968
		move.w  #$8,(HelpCycleRepeat).w                   ; $0596c
TStep31_HelpColours_Exit:
		rts                                               ; $05972

;-----------------------------------------------------------------------------
; DrawTitleLogo - the IK+ logo (top-left of TitlePicture) into the
; 160x121 box at $7190A. OverlayCredits / OverlayMusicCredit merge
; the credit texts over it; DrawHelpPage copies the help page.
;-----------------------------------------------------------------------------
; Called from GS8_Attract, TStep07_DrawLogo
DrawTitleLogo:
		lea.l   (TitlePicture).l,a0                       ; $05974
		lea.l   $7190a.l,a1                               ; $0597a
		move.w  #$78,d7                                   ; $05980
DrawTitleLogo_Loop:
		movem.l (a0),d0-d4                                ; $05984
		movem.l d0-d4,(a1)                                ; $05988
		movem.l $28(a0),d0-d4                             ; $0598c
		movem.l d0-d4,$28(a1)                             ; $05992
		movem.l $50(a0),d0-d4                             ; $05998
		movem.l d0-d4,$50(a1)                             ; $0599e
		movem.l $78(a0),d0-d4                             ; $059a4
		movem.l d0-d4,$78(a1)                             ; $059aa
		lea.l   $a0(a0),a0                                ; $059b0
		lea.l   $a0(a1),a1                                ; $059b4
		dbra    d7,DrawTitleLogo_Loop                     ; $059b8
		rts                                               ; $059bc

;-----------------------------------------------------------------------------
; OverlayCredits - merge TitleCredits (41 lines) over the logo with
; OverlayPicture.
;-----------------------------------------------------------------------------
; Called from TStep08_DrawCredits
OverlayCredits:
		lea.l   (TitleCredits).l,a0                       ; $059be
		lea.l   $726ca.l,a1                               ; $059c4
		move.w  #$28,d7                                   ; $059ca
		bra.w   OverlayPicture                            ; $059ce

;-----------------------------------------------------------------------------
; OverlayMusicCredit - merge "Music by Dave Lowe" (41 lines) over the logo.
;-----------------------------------------------------------------------------
; Called from TStep09_DrawMusicCredit
OverlayMusicCredit:
		lea.l   (TitleMusicCredit).l,a0                   ; $059d2
		lea.l   $73fca.l,a1                               ; $059d8
		move.w  #$28,d7                                   ; $059de

;-----------------------------------------------------------------------------
; OverlayPicture - a0 picture, a1 screen, d7+1 lines of 160 pixels:
; where the picture has any plane set it replaces the screen pixel
; (mask = NOT (p0|p1|p2|p3)), elsewhere the screen shows through.
;-----------------------------------------------------------------------------
OverlayPicture:
		move.w  #$4,d6                                    ; $059e2
OverlayPicture_Loop:
		move.l  (a0),d0                                   ; $059e6
		or.l    $28(a0),d0                                ; $059e8
		or.l    $50(a0),d0                                ; $059ec
		or.l    $78(a0),d0                                ; $059f0
		not.l   d0                                        ; $059f4
		move.l  d0,d1                                     ; $059f6
		and.l   (a1),d1                                   ; $059f8
		or.l    (a0),d1                                   ; $059fa
		move.l  d1,(a1)                                   ; $059fc
		move.l  d0,d1                                     ; $059fe
		and.l   $28(a1),d1                                ; $05a00
		or.l    $28(a0),d1                                ; $05a04
		move.l  d1,$28(a1)                                ; $05a08
		move.l  d0,d1                                     ; $05a0c
		and.l   $50(a1),d1                                ; $05a0e
		or.l    $50(a0),d1                                ; $05a12
		move.l  d1,$50(a1)                                ; $05a16
		move.l  d0,d1                                     ; $05a1a
		and.l   $78(a1),d1                                ; $05a1c
		or.l    $78(a0),d1                                ; $05a20
		move.l  d1,$78(a1)                                ; $05a24
		addq.l  #$4,a0                                    ; $05a28
		addq.l  #$4,a1                                    ; $05a2a
		dbra    d6,OverlayPicture_Loop                    ; $05a2c
		lea.l   $8c(a0),a0                                ; $05a30
		lea.l   $8c(a1),a1                                ; $05a34
		dbra    d7,OverlayPicture                         ; $05a38
		rts                                               ; $05a3c

;-----------------------------------------------------------------------------
; CreditsOnly - copy the credits (81 lines) into the box without the logo,
; and clear 22 lines above and below them.
;-----------------------------------------------------------------------------
; Called from TStep17_CreditsOnly
CreditsOnly:
		lea.l   (TitleCredits).l,a0                       ; $05a3e
		lea.l   $726ca.l,a1                               ; $05a44
		move.w  #$50,d7                                   ; $05a4a
CreditsOnly_Loop:
		move.w  #$4,d6                                    ; $05a4e
CreditsOnly_Loop2:
		move.l  (a0),(a1)                                 ; $05a52
		move.l  $28(a0),$28(a1)                           ; $05a54
		move.l  $50(a0),$50(a1)                           ; $05a5a
		move.l  $78(a0),$78(a1)                           ; $05a60
		addq.l  #$4,a0                                    ; $05a66
		addq.l  #$4,a1                                    ; $05a68
		dbra    d6,CreditsOnly_Loop2                      ; $05a6a
		lea.l   $8c(a0),a0                                ; $05a6e
		lea.l   $8c(a1),a1                                ; $05a72
		dbra    d7,CreditsOnly_Loop                       ; $05a76
		lea.l   $7190a.l,a0                               ; $05a7a
		lea.l   $7582a.l,a1                               ; $05a80
		move.l  #$0,d0                                    ; $05a86
		move.w  #$15,d7                                   ; $05a8c
CreditsOnly_Loop3:
		move.w  #$4,d6                                    ; $05a90
CreditsOnly_Loop4:
		move.l  d0,(a0)                                   ; $05a94
		move.l  d0,$28(a0)                                ; $05a96
		move.l  d0,$50(a0)                                ; $05a9a
		move.l  d0,$78(a0)                                ; $05a9e
		move.l  d0,(a1)                                   ; $05aa2
		move.l  d0,$28(a1)                                ; $05aa4
		move.l  d0,$50(a1)                                ; $05aa8
		move.l  d0,$78(a1)                                ; $05aac
		addq.l  #$4,a0                                    ; $05ab0
		addq.l  #$4,a1                                    ; $05ab2
		dbra    d6,CreditsOnly_Loop4                      ; $05ab4
		lea.l   $8c(a0),a0                                ; $05ab8
		lea.l   $8c(a1),a1                                ; $05abc
		dbra    d7,CreditsOnly_Loop3                      ; $05ac0
		rts                                               ; $05ac4

;-----------------------------------------------------------------------------
; SolidifyText - OR planes 0-2 of the credits into plane 3: the text moves
; to colours 9-15 (Palette17 makes them the same colours), so it can be
; faded on its own while the echoes keep colours 1-7.
;-----------------------------------------------------------------------------
; Called from TStep17_CreditsOnly
SolidifyText:
		lea.l   $726ca.l,a0                               ; $05ac6
		move.w  #$50,d7                                   ; $05acc
SolidifyText_Loop:
		move.w  #$4,d6                                    ; $05ad0
SolidifyText_Loop2:
		move.l  (a0),d0                                   ; $05ad4
		or.l    $28(a0),d0                                ; $05ad6
		or.l    $50(a0),d0                                ; $05ada
		or.l    d0,$78(a0)                                ; $05ade
		addq.l  #$4,a0                                    ; $05ae2
		dbra    d6,SolidifyText_Loop2                     ; $05ae4
		lea.l   $8c(a0),a0                                ; $05ae8
		dbra    d7,SolidifyText_Loop                      ; $05aec
		rts                                               ; $05af0

;-----------------------------------------------------------------------------
; DrawHelpPage - copy the help page (120 lines, colours 8-15) into the box.
;-----------------------------------------------------------------------------
; Called from TStep30_DrawHelpPage
DrawHelpPage:
		lea.l   $7190a.l,a0                               ; $05af2
		lea.l   (TitleHelpPage).l,a1                      ; $05af8
		move.w  #$77,d7                                   ; $05afe
DrawHelpPage_Loop:
		move.w  #$4,d6                                    ; $05b02
DrawHelpPage_Loop2:
		move.l  (a1),(a0)                                 ; $05b06
		move.l  $28(a1),$28(a0)                           ; $05b08
		move.l  $50(a1),$50(a0)                           ; $05b0e
		move.l  $78(a1),$78(a0)                           ; $05b14
		addq.l  #$4,a0                                    ; $05b1a
		addq.l  #$4,a1                                    ; $05b1c
		dbra    d6,DrawHelpPage_Loop2                     ; $05b1e
		lea.l   $8c(a0),a0                                ; $05b22
		lea.l   $8c(a1),a1                                ; $05b26
		dbra    d7,DrawHelpPage_Loop                      ; $05b2a
		rts                                               ; $05b2e
