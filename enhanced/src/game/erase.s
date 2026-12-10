; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Erasing, shadows and their slant
; $0adae-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; ResetEraseLists - restore the fight area on both screens and empty both
; erase lists.
;-----------------------------------------------------------------------------
; Called from ClearGameVariables
ResetEraseLists:
		jsr     (RestoreFightArea).l                      ; $0adae
		clr.l   (EraseListA).l                            ; $0adb4
		clr.w   (EraseListA+4).l                          ; $0adba
		clr.l   (EraseListB).l                            ; $0adc0
		clr.w   (EraseListB+4).l                          ; $0adc6
		rts                                               ; $0adcc

;-----------------------------------------------------------------------------
; RestoreFightArea - copy the arena picture back over the bottom 83
; lines (from line 117: fighters, message band, shadows) on both
; screens
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame, GS5_BonusBalls, GS6_PauseMode, GS7_BonusBombs, HofDemo, HofStart (+1 more)
RestoreFightArea:
		move.l  (ScreenBack).w,-(a7)                      ; $0adce
		move.l  #$78000,(ScreenBack).w                    ; $0add2
		jsr     (RestoreFightAreaBack).l                  ; $0adda
		move.l  #$70000,(ScreenBack).w                    ; $0ade0
		jsr     (RestoreFightAreaBack).l                  ; $0ade8
		move.l  (a7)+,(ScreenBack).w                      ; $0adee
		rts                                               ; $0adf2

;-----------------------------------------------------------------------------
; RestoreFightAreaBack - copy lines 117-199 of the arena picture to the
; back screen (movem.l, 40 bytes a plane a line).
;-----------------------------------------------------------------------------
; Called from CodeMessageFrame, HofFrame, RestoreFightArea
RestoreFightAreaBack:
		movea.l (ScreenBack).w,a0                         ; $0adf4
		movea.l #ArenaPicture,a1                          ; $0adf8
		adda.l  #$4920,a0                                 ; $0adfe
		adda.l  #$4920,a1                                 ; $0ae04
		move.w  #$52,d7                                   ; $0ae0a
RestoreFightAreaBack_Loop:
		movem.l (a1),d0-d6/a2-a4                          ; $0ae0e
		movem.l d0-d6/a2-a4,(a0)                          ; $0ae12
		movem.l $28(a1),d0-d6/a2-a4                       ; $0ae16
		movem.l d0-d6/a2-a4,$28(a0)                       ; $0ae1c
		movem.l $50(a1),d0-d6/a2-a4                       ; $0ae22
		movem.l d0-d6/a2-a4,$50(a0)                       ; $0ae28
		movem.l $78(a1),d0-d6/a2-a4                       ; $0ae2e
		movem.l d0-d6/a2-a4,$78(a0)                       ; $0ae34
		lea.l   $a0(a0),a0                                ; $0ae3a
		lea.l   $a0(a1),a1                                ; $0ae3e
		dbra    d7,RestoreFightAreaBack_Loop              ; $0ae42
		rts                                               ; $0ae46
		dc.b	$4e,$75	; $0ae48  an rts that is never reached

;-----------------------------------------------------------------------------
; EraseSprites - erase everything drawn last frame on this screen:
; each entry of EraseList (address, lines; up to 59) is copied back
; from the arena picture (and cleared in the collision masks being
; recorded, if recording); then the shadow strip is cleared
;-----------------------------------------------------------------------------
; Called from BallsFrame, BombsFrame, BombsSetup, BoutOverFrame, DrawPauseFighters, EraseAndDrawFighters (+2 more)
EraseSprites:
		jsr     (EraseListed).l                           ; $0ae4a
		jsr     (ClearShadowStrip).l                      ; $0ae50
		rts                                               ; $0ae56

;-----------------------------------------------------------------------------
; EraseListed - for each entry of EraseList (screen address, lines; up to
; 59): copy those lines, 32 pixels wide and in all four planes, back from
; ArenaPicture + (address & $7FFE), and clear them in the masks being
; recorded (if recording). Then empty the list. docs/DRAWING.md.
;-----------------------------------------------------------------------------
; Called from EraseSprites
EraseListed:
		movea.l (EraseList).w,a3                          ; $0ae58
		clr.w   d3                                        ; $0ae5c
		move.w  (RecordFighterMask).l,d4                  ; $0ae5e
		move.w  (RecordSpriteMask).l,d5                   ; $0ae64
		clr.l   d6                                        ; $0ae6a
EraseListed_Loop:
		addq.w  #$1,d3                                    ; $0ae6c
		cmpi.w  #$3c,d3                                   ; $0ae6e
		bge.w   EraseListed_Done                          ; $0ae72
		move.l  (a3)+,d0                                  ; $0ae76
		beq.w   EraseListed_Done                          ; $0ae78
		move.w  (a3)+,d1                                  ; $0ae7c
		beq.w   EraseListed_Done                          ; $0ae7e
		andi.w  #$7f,d1                                   ; $0ae82
		movea.l d0,a0                                     ; $0ae86
		move.l  d0,d2                                     ; $0ae88
		andi.l  #$7ffe,d2                                 ; $0ae8a
		divu.w  #$a0,d2                                   ; $0ae90
		move.l  d2,d7                                     ; $0ae94
		mulu.w  #$28,d2                                   ; $0ae96
		swap    d7                                        ; $0ae9a
		add.w   d7,d2                                     ; $0ae9c
		movea.l d2,a4                                     ; $0ae9e
		movea.l d2,a5                                     ; $0aea0
		adda.l  (HitMaskFightersNext).l,a4                ; $0aea2
		adda.l  (HitMaskSpritesNext).l,a5                 ; $0aea8
		andi.l  #$7ffe,d0                                 ; $0aeae
		addi.l  #ArenaPicture,d0                          ; $0aeb4
		movea.l d0,a1                                     ; $0aeba
EraseListed_Loop2:
		move.l  (a1),(a0)                                 ; $0aebc
		move.l  $28(a1),$28(a0)                           ; $0aebe
		move.l  $50(a1),$50(a0)                           ; $0aec4
		move.l  $78(a1),$78(a0)                           ; $0aeca
		tst.w   d4                                        ; $0aed0
		beq.w   EraseListed_SpriteMask                    ; $0aed2
		move.l  d6,(a4)                                   ; $0aed6
		lea.l   $28(a4),a4                                ; $0aed8
EraseListed_SpriteMask:
		tst.w   d5                                        ; $0aedc
		beq.w   EraseListed_NextLine                      ; $0aede
		move.l  d6,(a5)                                   ; $0aee2
		lea.l   $28(a5),a5                                ; $0aee4
EraseListed_NextLine:
		lea.l   $a0(a0),a0                                ; $0aee8
		lea.l   $a0(a1),a1                                ; $0aeec
		dbra    d1,EraseListed_Loop2                      ; $0aef0
		bra.w   EraseListed_Loop                          ; $0aef4
EraseListed_Done:
		jsr     (ClearEraseList).l                        ; $0aef8
		rts                                               ; $0aefe

;-----------------------------------------------------------------------------
; ClearEraseList - zero the 60 entries ($168 bytes) of EraseList. It
; does not touch the screen.
;-----------------------------------------------------------------------------
; Called from AttractFrame, CodeMessageFrame, EraseListed, HofFrame
ClearEraseList:
		movea.l (EraseList).w,a3                          ; $0af00
		lea.l   $168(a3),a3                               ; $0af04
		clr.l   d0                                        ; $0af08
		move.l  d0,d1                                     ; $0af0a
		move.l  d0,d2                                     ; $0af0c
		move.l  d0,d3                                     ; $0af0e
		move.l  d0,d4                                     ; $0af10
		move.l  d0,d5                                     ; $0af12
		move.l  d0,d6                                     ; $0af14
		move.l  d0,d7                                     ; $0af16
		movea.l d0,a0                                     ; $0af18
		movem.l d0-d7/a0,-(a3)                            ; $0af1a
		movem.l d0-d7/a0,-(a3)                            ; $0af1e
		movem.l d0-d7/a0,-(a3)                            ; $0af22
		movem.l d0-d7/a0,-(a3)                            ; $0af26
		movem.l d0-d7/a0,-(a3)                            ; $0af2a
		movem.l d0-d7/a0,-(a3)                            ; $0af2e
		movem.l d0-d7/a0,-(a3)                            ; $0af32
		movem.l d0-d7/a0,-(a3)                            ; $0af36
		movem.l d0-d7/a0,-(a3)                            ; $0af3a
		movem.l d0-d7/a0,-(a3)                            ; $0af3e
		rts                                               ; $0af42

;-----------------------------------------------------------------------------
; ClearShadowStripPicture - clear the shadow strip in the arena picture
; itself (start-up), so erasing the strip leaves bare floor.
;-----------------------------------------------------------------------------
; Called from InitSupervisor
ClearShadowStripPicture:
		movea.l #ArenaPicture,a0                          ; $0af44
		jsr     (ClearShadowStripAt).l                    ; $0af4a
		rts                                               ; $0af50

;-----------------------------------------------------------------------------
; ClearShadowStrip - clear plane 0 of lines 192-199, where the
; shadows are drawn (Init clears it in the arena picture as well)
;-----------------------------------------------------------------------------
; Called from EraseSprites
ClearShadowStrip:
		movea.l (ScreenBack).w,a0                         ; $0af52

;-----------------------------------------------------------------------------
; ClearShadowStripAt - clear plane 0 of lines 192-199 of the screen at a0.
;-----------------------------------------------------------------------------
; Called from ClearShadowStripPicture
ClearShadowStripAt:
		lea.l   $7800(a0),a0                              ; $0af56
		move.w  #$7,d1                                    ; $0af5a
		moveq   #0,d0                                     ; $0af5e
ClearShadowStripAt_Loop:
		move.l  d0,(a0)+                                  ; $0af60
		move.l  d0,(a0)+                                  ; $0af62
		move.l  d0,(a0)+                                  ; $0af64
		move.l  d0,(a0)+                                  ; $0af66
		move.l  d0,(a0)+                                  ; $0af68
		move.l  d0,(a0)+                                  ; $0af6a
		move.l  d0,(a0)+                                  ; $0af6c
		move.l  d0,(a0)+                                  ; $0af6e
		move.l  d0,(a0)+                                  ; $0af70
		move.l  d0,(a0)+                                  ; $0af72
		lea.l   $78(a0),a0                                ; $0af74
		dbra    d1,ClearShadowStripAt_Loop                ; $0af78
		rts                                               ; $0af7c

;-----------------------------------------------------------------------------
; DrawShadow - 8-line, 80-pixel shadow for the current frame
; (ShadowFrames: 96 x 8 x 10 bytes), OR-ed into plane 0 of lines
; 192-199 under the fighter. Not in the erase list: EraseSprites
; clears the whole strip, and SlantShadows splays it afterwards.
;-----------------------------------------------------------------------------
; Called from DrawFighterBlue, DrawFighterRed, DrawFighterWhite
DrawShadow:
		cmpi.b  #$8,(GameState).w                         ; $0af7e
		beq.w   DrawShadow_Exit                           ; $0af84
		andi.w  #$ff,d0                                   ; $0af88
		andi.w  #$ff,d1                                   ; $0af8c
		mulu.w  #$50,d0                                   ; $0af90
		lea.l   (ShadowFrames).l,a0                       ; $0af94
		tst.w   d1                                        ; $0af9a
		beq.w   DrawShadow_Frame                          ; $0af9c
		lea.l   (FighterFrameTableMirrored+$180).l,a0     ; $0afa0  ENHANCED: was LeftoverMemory+$190
DrawShadow_Frame:
		lea.l   (a0,d0.w),a0                              ; $0afa6
		lea.l   $3c00(a5),a1                              ; $0afaa
		move.w  #$7,d6                                    ; $0afae
DrawShadow_Loop:
		moveq   #0,d0                                     ; $0afb2
		moveq   #0,d1                                     ; $0afb4
		moveq   #0,d2                                     ; $0afb6
		moveq   #0,d3                                     ; $0afb8
		moveq   #0,d4                                     ; $0afba
		move.w  (a0)+,d0                                  ; $0afbc
		move.w  (a0)+,d1                                  ; $0afbe
		move.w  (a0)+,d2                                  ; $0afc0
		move.w  (a0)+,d3                                  ; $0afc2
		move.w  (a0)+,d4                                  ; $0afc4
		ror.l   d7,d0                                     ; $0afc6
		ror.l   d7,d1                                     ; $0afc8
		ror.l   d7,d2                                     ; $0afca
		ror.l   d7,d3                                     ; $0afcc
		ror.l   d7,d4                                     ; $0afce
		or.w    d0,(a1)                                   ; $0afd0
		or.w    d1,$2(a1)                                 ; $0afd2
		or.w    d2,$4(a1)                                 ; $0afd6
		or.w    d3,$6(a1)                                 ; $0afda
		or.w    d4,$8(a1)                                 ; $0afde
		swap    d0                                        ; $0afe2
		swap    d1                                        ; $0afe4
		swap    d2                                        ; $0afe6
		swap    d3                                        ; $0afe8
		swap    d4                                        ; $0afea
		or.w    d0,$2(a1)                                 ; $0afec
		or.w    d1,$4(a1)                                 ; $0aff0
		or.w    d2,$6(a1)                                 ; $0aff4
		or.w    d3,$8(a1)                                 ; $0aff8
		or.w    d4,$a(a1)                                 ; $0affc
		lea.l   $a0(a1),a1                                ; $0b000
		dbra    d6,DrawShadow_Loop                        ; $0b004
DrawShadow_Exit:
		rts                                               ; $0b008

;-----------------------------------------------------------------------------
; SlantShadows - after the shadows are drawn, splay them outwards
; from the middle of the screen: the left half of each line (words
; 0-8) is shifted left and the right half right, a pixel a pass.
; Lines from 193 down get more passes, each over a shorter stretch
; nearer the edge, so a pixel moves further the lower and further
; out it is (193: left 112 pixels by 1; 199: leftmost word by 9).
; A light above the middle of the arena. SLAN code: docs/KEYS.md.
;-----------------------------------------------------------------------------
; Called from BallsFrame, BombsFrame, BoutOverFrame, CodeMessageFrame, DrawPauseFighters, GS1_Fight (+3 more)
SlantShadows:
		movea.l (ScreenBack).w,a0                         ; $0b00a
		lea.l   $78b2(a0),a0                              ; $0b00e
		move.w  -$6(a0),d0                                ; $0b012
		lsr.w   #$1,d0                                    ; $0b016
		roxl.w  -$6(a0)                                   ; $0b018
		roxl.w  -$8(a0)                                   ; $0b01c
		roxl.w  -$a(a0)                                   ; $0b020
		roxl.w  -$c(a0)                                   ; $0b024
		roxl.w  -$e(a0)                                   ; $0b028
		roxl.w  -$10(a0)                                  ; $0b02c
		roxl.w  -$12(a0)                                  ; $0b030
		lea.l   $a0(a0),a0                                ; $0b034
		move.w  -$4(a0),d0                                ; $0b038
		lsr.w   #$1,d0                                    ; $0b03c
		roxl.w  -$4(a0)                                   ; $0b03e
		roxl.w  -$6(a0)                                   ; $0b042
		roxl.w  -$8(a0)                                   ; $0b046
		roxl.w  -$a(a0)                                   ; $0b04a
		roxl.w  -$c(a0)                                   ; $0b04e
		roxl.w  -$e(a0)                                   ; $0b052
		roxl.w  -$10(a0)                                  ; $0b056
		roxl.w  -$12(a0)                                  ; $0b05a
		move.w  -$c(a0),d0                                ; $0b05e
		lsr.w   #$1,d0                                    ; $0b062
		roxl.w  -$c(a0)                                   ; $0b064
		roxl.w  -$e(a0)                                   ; $0b068
		roxl.w  -$10(a0)                                  ; $0b06c
		roxl.w  -$12(a0)                                  ; $0b070
		move.w  -$12(a0),d0                               ; $0b074
		lsr.w   #$1,d0                                    ; $0b078
		roxl.w  -$12(a0)                                  ; $0b07a
		lea.l   $a0(a0),a0                                ; $0b07e
		move.w  -$4(a0),d0                                ; $0b082
		lsr.w   #$1,d0                                    ; $0b086
		roxl.w  -$4(a0)                                   ; $0b088
		roxl.w  -$6(a0)                                   ; $0b08c
		roxl.w  -$8(a0)                                   ; $0b090
		roxl.w  -$a(a0)                                   ; $0b094
		roxl.w  -$c(a0)                                   ; $0b098
		roxl.w  -$e(a0)                                   ; $0b09c
		roxl.w  -$10(a0)                                  ; $0b0a0
		roxl.w  -$12(a0)                                  ; $0b0a4
		move.w  -$8(a0),d0                                ; $0b0a8
		lsr.w   #$1,d0                                    ; $0b0ac
		roxl.w  -$8(a0)                                   ; $0b0ae
		roxl.w  -$a(a0)                                   ; $0b0b2
		roxl.w  -$c(a0)                                   ; $0b0b6
		roxl.w  -$e(a0)                                   ; $0b0ba
		roxl.w  -$10(a0)                                  ; $0b0be
		roxl.w  -$12(a0)                                  ; $0b0c2
		move.w  -$c(a0),d0                                ; $0b0c6
		lsr.w   #$1,d0                                    ; $0b0ca
		roxl.w  -$c(a0)                                   ; $0b0cc
		roxl.w  -$e(a0)                                   ; $0b0d0
		roxl.w  -$10(a0)                                  ; $0b0d4
		roxl.w  -$12(a0)                                  ; $0b0d8
		move.w  -$10(a0),d0                               ; $0b0dc
		lsr.w   #$1,d0                                    ; $0b0e0
		roxl.w  -$10(a0)                                  ; $0b0e2
		roxl.w  -$12(a0)                                  ; $0b0e6
		move.w  -$12(a0),d0                               ; $0b0ea
		lsr.w   #$1,d0                                    ; $0b0ee
		roxl.w  -$12(a0)                                  ; $0b0f0
		lea.l   $a0(a0),a0                                ; $0b0f4
		move.w  -$2(a0),d0                                ; $0b0f8
		lsr.w   #$1,d0                                    ; $0b0fc
		roxl.w  -$2(a0)                                   ; $0b0fe
		roxl.w  -$4(a0)                                   ; $0b102
		roxl.w  -$6(a0)                                   ; $0b106
		roxl.w  -$8(a0)                                   ; $0b10a
		roxl.w  -$a(a0)                                   ; $0b10e
		roxl.w  -$c(a0)                                   ; $0b112
		roxl.w  -$e(a0)                                   ; $0b116
		roxl.w  -$10(a0)                                  ; $0b11a
		roxl.w  -$12(a0)                                  ; $0b11e
		move.w  -$6(a0),d0                                ; $0b122
		lsr.w   #$1,d0                                    ; $0b126
		roxl.w  -$6(a0)                                   ; $0b128
		roxl.w  -$8(a0)                                   ; $0b12c
		roxl.w  -$a(a0)                                   ; $0b130
		roxl.w  -$c(a0)                                   ; $0b134
		roxl.w  -$e(a0)                                   ; $0b138
		roxl.w  -$10(a0)                                  ; $0b13c
		roxl.w  -$12(a0)                                  ; $0b140
		move.w  -$a(a0),d0                                ; $0b144
		lsr.w   #$1,d0                                    ; $0b148
		roxl.w  -$a(a0)                                   ; $0b14a
		roxl.w  -$c(a0)                                   ; $0b14e
		roxl.w  -$e(a0)                                   ; $0b152
		roxl.w  -$10(a0)                                  ; $0b156
		roxl.w  -$12(a0)                                  ; $0b15a
		move.w  -$e(a0),d0                                ; $0b15e
		lsr.w   #$1,d0                                    ; $0b162
		roxl.w  -$e(a0)                                   ; $0b164
		roxl.w  -$10(a0)                                  ; $0b168
		roxl.w  -$12(a0)                                  ; $0b16c
		move.w  -$10(a0),d0                               ; $0b170
		lsr.w   #$1,d0                                    ; $0b174
		roxl.w  -$10(a0)                                  ; $0b176
		roxl.w  -$12(a0)                                  ; $0b17a
		move.w  -$12(a0),d0                               ; $0b17e
		lsr.w   #$1,d0                                    ; $0b182
		roxl.w  -$12(a0)                                  ; $0b184
		lea.l   $a0(a0),a0                                ; $0b188
		move.w  -$2(a0),d0                                ; $0b18c
		lsr.w   #$1,d0                                    ; $0b190
		roxl.w  -$2(a0)                                   ; $0b192
		roxl.w  -$4(a0)                                   ; $0b196
		roxl.w  -$6(a0)                                   ; $0b19a
		roxl.w  -$8(a0)                                   ; $0b19e
		roxl.w  -$a(a0)                                   ; $0b1a2
		roxl.w  -$c(a0)                                   ; $0b1a6
		roxl.w  -$e(a0)                                   ; $0b1aa
		roxl.w  -$10(a0)                                  ; $0b1ae
		roxl.w  -$12(a0)                                  ; $0b1b2
		move.w  -$4(a0),d0                                ; $0b1b6
		lsr.w   #$1,d0                                    ; $0b1ba
		roxl.w  -$4(a0)                                   ; $0b1bc
		roxl.w  -$6(a0)                                   ; $0b1c0
		roxl.w  -$8(a0)                                   ; $0b1c4
		roxl.w  -$a(a0)                                   ; $0b1c8
		roxl.w  -$c(a0)                                   ; $0b1cc
		roxl.w  -$e(a0)                                   ; $0b1d0
		roxl.w  -$10(a0)                                  ; $0b1d4
		roxl.w  -$12(a0)                                  ; $0b1d8
		move.w  -$8(a0),d0                                ; $0b1dc
		lsr.w   #$1,d0                                    ; $0b1e0
		roxl.w  -$8(a0)                                   ; $0b1e2
		roxl.w  -$a(a0)                                   ; $0b1e6
		roxl.w  -$c(a0)                                   ; $0b1ea
		roxl.w  -$e(a0)                                   ; $0b1ee
		roxl.w  -$10(a0)                                  ; $0b1f2
		roxl.w  -$12(a0)                                  ; $0b1f6
		move.w  -$a(a0),d0                                ; $0b1fa
		lsr.w   #$1,d0                                    ; $0b1fe
		roxl.w  -$a(a0)                                   ; $0b200
		roxl.w  -$c(a0)                                   ; $0b204
		roxl.w  -$e(a0)                                   ; $0b208
		roxl.w  -$10(a0)                                  ; $0b20c
		roxl.w  -$12(a0)                                  ; $0b210
		move.w  -$e(a0),d0                                ; $0b214
		lsr.w   #$1,d0                                    ; $0b218
		roxl.w  -$e(a0)                                   ; $0b21a
		roxl.w  -$10(a0)                                  ; $0b21e
		roxl.w  -$12(a0)                                  ; $0b222
		move.w  -$10(a0),d0                               ; $0b226
		lsr.w   #$1,d0                                    ; $0b22a
		roxl.w  -$10(a0)                                  ; $0b22c
		roxl.w  -$12(a0)                                  ; $0b230
		move.w  -$12(a0),d0                               ; $0b234
		lsr.w   #$1,d0                                    ; $0b238
		roxl.w  -$12(a0)                                  ; $0b23a
		lea.l   $a0(a0),a0                                ; $0b23e
		move.w  -$2(a0),d0                                ; $0b242
		lsr.w   #$1,d0                                    ; $0b246
		roxl.w  -$2(a0)                                   ; $0b248
		roxl.w  -$4(a0)                                   ; $0b24c
		roxl.w  -$6(a0)                                   ; $0b250
		roxl.w  -$8(a0)                                   ; $0b254
		roxl.w  -$a(a0)                                   ; $0b258
		roxl.w  -$c(a0)                                   ; $0b25c
		roxl.w  -$e(a0)                                   ; $0b260
		roxl.w  -$10(a0)                                  ; $0b264
		roxl.w  -$12(a0)                                  ; $0b268
		move.w  -$4(a0),d0                                ; $0b26c
		lsr.w   #$1,d0                                    ; $0b270
		roxl.w  -$4(a0)                                   ; $0b272
		roxl.w  -$6(a0)                                   ; $0b276
		roxl.w  -$8(a0)                                   ; $0b27a
		roxl.w  -$a(a0)                                   ; $0b27e
		roxl.w  -$c(a0)                                   ; $0b282
		roxl.w  -$e(a0)                                   ; $0b286
		roxl.w  -$10(a0)                                  ; $0b28a
		roxl.w  -$12(a0)                                  ; $0b28e
		move.w  -$6(a0),d0                                ; $0b292
		lsr.w   #$1,d0                                    ; $0b296
		roxl.w  -$6(a0)                                   ; $0b298
		roxl.w  -$8(a0)                                   ; $0b29c
		roxl.w  -$a(a0)                                   ; $0b2a0
		roxl.w  -$c(a0)                                   ; $0b2a4
		roxl.w  -$e(a0)                                   ; $0b2a8
		roxl.w  -$10(a0)                                  ; $0b2ac
		roxl.w  -$12(a0)                                  ; $0b2b0
		move.w  -$a(a0),d0                                ; $0b2b4
		lsr.w   #$1,d0                                    ; $0b2b8
		roxl.w  -$a(a0)                                   ; $0b2ba
		roxl.w  -$c(a0)                                   ; $0b2be
		roxl.w  -$e(a0)                                   ; $0b2c2
		roxl.w  -$10(a0)                                  ; $0b2c6
		roxl.w  -$12(a0)                                  ; $0b2ca
		move.w  -$c(a0),d0                                ; $0b2ce
		lsr.w   #$1,d0                                    ; $0b2d2
		roxl.w  -$c(a0)                                   ; $0b2d4
		roxl.w  -$e(a0)                                   ; $0b2d8
		roxl.w  -$10(a0)                                  ; $0b2dc
		roxl.w  -$12(a0)                                  ; $0b2e0
		move.w  -$e(a0),d0                                ; $0b2e4
		lsr.w   #$1,d0                                    ; $0b2e8
		roxl.w  -$e(a0)                                   ; $0b2ea
		roxl.w  -$10(a0)                                  ; $0b2ee
		roxl.w  -$12(a0)                                  ; $0b2f2
		move.w  -$10(a0),d0                               ; $0b2f6
		lsr.w   #$1,d0                                    ; $0b2fa
		roxl.w  -$10(a0)                                  ; $0b2fc
		roxl.w  -$12(a0)                                  ; $0b300
		move.w  -$12(a0),d0                               ; $0b304
		lsr.w   #$1,d0                                    ; $0b308
		roxl.w  -$12(a0)                                  ; $0b30a
		lea.l   $a0(a0),a0                                ; $0b30e
		move.w  -$2(a0),d0                                ; $0b312
		lsr.w   #$1,d0                                    ; $0b316
		roxl.w  -$2(a0)                                   ; $0b318
		roxl.w  -$4(a0)                                   ; $0b31c
		roxl.w  -$6(a0)                                   ; $0b320
		roxl.w  -$8(a0)                                   ; $0b324
		roxl.w  -$a(a0)                                   ; $0b328
		roxl.w  -$c(a0)                                   ; $0b32c
		roxl.w  -$e(a0)                                   ; $0b330
		roxl.w  -$10(a0)                                  ; $0b334
		roxl.w  -$12(a0)                                  ; $0b338
		move.w  -$4(a0),d0                                ; $0b33c
		lsr.w   #$1,d0                                    ; $0b340
		roxl.w  -$4(a0)                                   ; $0b342
		roxl.w  -$6(a0)                                   ; $0b346
		roxl.w  -$8(a0)                                   ; $0b34a
		roxl.w  -$a(a0)                                   ; $0b34e
		roxl.w  -$c(a0)                                   ; $0b352
		roxl.w  -$e(a0)                                   ; $0b356
		roxl.w  -$10(a0)                                  ; $0b35a
		roxl.w  -$12(a0)                                  ; $0b35e
		move.w  -$6(a0),d0                                ; $0b362
		lsr.w   #$1,d0                                    ; $0b366
		roxl.w  -$6(a0)                                   ; $0b368
		roxl.w  -$8(a0)                                   ; $0b36c
		roxl.w  -$a(a0)                                   ; $0b370
		roxl.w  -$c(a0)                                   ; $0b374
		roxl.w  -$e(a0)                                   ; $0b378
		roxl.w  -$10(a0)                                  ; $0b37c
		roxl.w  -$12(a0)                                  ; $0b380
		move.w  -$8(a0),d0                                ; $0b384
		lsr.w   #$1,d0                                    ; $0b388
		roxl.w  -$8(a0)                                   ; $0b38a
		roxl.w  -$a(a0)                                   ; $0b38e
		roxl.w  -$c(a0)                                   ; $0b392
		roxl.w  -$e(a0)                                   ; $0b396
		roxl.w  -$10(a0)                                  ; $0b39a
		roxl.w  -$12(a0)                                  ; $0b39e
		move.w  -$a(a0),d0                                ; $0b3a2
		lsr.w   #$1,d0                                    ; $0b3a6
		roxl.w  -$a(a0)                                   ; $0b3a8
		roxl.w  -$c(a0)                                   ; $0b3ac
		roxl.w  -$e(a0)                                   ; $0b3b0
		roxl.w  -$10(a0)                                  ; $0b3b4
		roxl.w  -$12(a0)                                  ; $0b3b8
		move.w  -$c(a0),d0                                ; $0b3bc
		lsr.w   #$1,d0                                    ; $0b3c0
		roxl.w  -$c(a0)                                   ; $0b3c2
		roxl.w  -$e(a0)                                   ; $0b3c6
		roxl.w  -$10(a0)                                  ; $0b3ca
		roxl.w  -$12(a0)                                  ; $0b3ce
		move.w  -$e(a0),d0                                ; $0b3d2
		lsr.w   #$1,d0                                    ; $0b3d6
		roxl.w  -$e(a0)                                   ; $0b3d8
		roxl.w  -$10(a0)                                  ; $0b3dc
		roxl.w  -$12(a0)                                  ; $0b3e0
		move.w  -$10(a0),d0                               ; $0b3e4
		lsr.w   #$1,d0                                    ; $0b3e8
		roxl.w  -$10(a0)                                  ; $0b3ea
		roxl.w  -$12(a0)                                  ; $0b3ee
		move.w  -$12(a0),d0                               ; $0b3f2
		lsr.w   #$1,d0                                    ; $0b3f6
		roxl.w  -$12(a0)                                  ; $0b3f8
		movea.l (ScreenBack).w,a0                         ; $0b3fc
		lea.l   $78b4(a0),a0                              ; $0b400
		asr.w   $6(a0)                                    ; $0b404
		roxr.w  $8(a0)                                    ; $0b408
		roxr.w  $a(a0)                                    ; $0b40c
		roxr.w  $c(a0)                                    ; $0b410
		roxr.w  $e(a0)                                    ; $0b414
		roxr.w  $10(a0)                                   ; $0b418
		roxr.w  $12(a0)                                   ; $0b41c
		lea.l   $a0(a0),a0                                ; $0b420
		asr.w   $4(a0)                                    ; $0b424
		roxr.w  $6(a0)                                    ; $0b428
		roxr.w  $8(a0)                                    ; $0b42c
		roxr.w  $a(a0)                                    ; $0b430
		roxr.w  $c(a0)                                    ; $0b434
		roxr.w  $e(a0)                                    ; $0b438
		roxr.w  $10(a0)                                   ; $0b43c
		roxr.w  $12(a0)                                   ; $0b440
		asr.w   $c(a0)                                    ; $0b444
		roxr.w  $e(a0)                                    ; $0b448
		roxr.w  $10(a0)                                   ; $0b44c
		roxr.w  $12(a0)                                   ; $0b450
		asr.w   $12(a0)                                   ; $0b454
		lea.l   $a0(a0),a0                                ; $0b458
		asr.w   $4(a0)                                    ; $0b45c
		roxr.w  $6(a0)                                    ; $0b460
		roxr.w  $8(a0)                                    ; $0b464
		roxr.w  $a(a0)                                    ; $0b468
		roxr.w  $c(a0)                                    ; $0b46c
		roxr.w  $e(a0)                                    ; $0b470
		roxr.w  $10(a0)                                   ; $0b474
		roxr.w  $12(a0)                                   ; $0b478
		asr.w   $8(a0)                                    ; $0b47c
		roxr.w  $a(a0)                                    ; $0b480
		roxr.w  $c(a0)                                    ; $0b484
		roxr.w  $e(a0)                                    ; $0b488
		roxr.w  $10(a0)                                   ; $0b48c
		roxr.w  $12(a0)                                   ; $0b490
		asr.w   $c(a0)                                    ; $0b494
		roxr.w  $e(a0)                                    ; $0b498
		roxr.w  $10(a0)                                   ; $0b49c
		roxr.w  $12(a0)                                   ; $0b4a0
		asr.w   $10(a0)                                   ; $0b4a4
		roxr.w  $12(a0)                                   ; $0b4a8
		asr.w   $12(a0)                                   ; $0b4ac
		lea.l   $a0(a0),a0                                ; $0b4b0
		asr.w   $2(a0)                                    ; $0b4b4
		roxr.w  $4(a0)                                    ; $0b4b8
		roxr.w  $6(a0)                                    ; $0b4bc
		roxr.w  $8(a0)                                    ; $0b4c0
		roxr.w  $a(a0)                                    ; $0b4c4
		roxr.w  $c(a0)                                    ; $0b4c8
		roxr.w  $e(a0)                                    ; $0b4cc
		roxr.w  $10(a0)                                   ; $0b4d0
		roxr.w  $12(a0)                                   ; $0b4d4
		asr.w   $6(a0)                                    ; $0b4d8
		roxr.w  $8(a0)                                    ; $0b4dc
		roxr.w  $a(a0)                                    ; $0b4e0
		roxr.w  $c(a0)                                    ; $0b4e4
		roxr.w  $e(a0)                                    ; $0b4e8
		roxr.w  $10(a0)                                   ; $0b4ec
		roxr.w  $12(a0)                                   ; $0b4f0
		asr.w   $a(a0)                                    ; $0b4f4
		roxr.w  $c(a0)                                    ; $0b4f8
		roxr.w  $e(a0)                                    ; $0b4fc
		roxr.w  $10(a0)                                   ; $0b500
		roxr.w  $12(a0)                                   ; $0b504
		asr.w   $e(a0)                                    ; $0b508
		roxr.w  $10(a0)                                   ; $0b50c
		roxr.w  $12(a0)                                   ; $0b510
		asr.w   $10(a0)                                   ; $0b514
		roxr.w  $12(a0)                                   ; $0b518
		asr.w   $12(a0)                                   ; $0b51c
		lea.l   $a0(a0),a0                                ; $0b520
		asr.w   $2(a0)                                    ; $0b524
		roxr.w  $4(a0)                                    ; $0b528
		roxr.w  $6(a0)                                    ; $0b52c
		roxr.w  $8(a0)                                    ; $0b530
		roxr.w  $a(a0)                                    ; $0b534
		roxr.w  $c(a0)                                    ; $0b538
		roxr.w  $e(a0)                                    ; $0b53c
		roxr.w  $10(a0)                                   ; $0b540
		roxr.w  $12(a0)                                   ; $0b544
		asr.w   $4(a0)                                    ; $0b548
		roxr.w  $6(a0)                                    ; $0b54c
		roxr.w  $8(a0)                                    ; $0b550
		roxr.w  $a(a0)                                    ; $0b554
		roxr.w  $c(a0)                                    ; $0b558
		roxr.w  $e(a0)                                    ; $0b55c
		roxr.w  $10(a0)                                   ; $0b560
		roxr.w  $12(a0)                                   ; $0b564
		asr.w   $8(a0)                                    ; $0b568
		roxr.w  $a(a0)                                    ; $0b56c
		roxr.w  $c(a0)                                    ; $0b570
		roxr.w  $e(a0)                                    ; $0b574
		roxr.w  $10(a0)                                   ; $0b578
		roxr.w  $12(a0)                                   ; $0b57c
		asr.w   $a(a0)                                    ; $0b580
		roxr.w  $c(a0)                                    ; $0b584
		roxr.w  $e(a0)                                    ; $0b588
		roxr.w  $10(a0)                                   ; $0b58c
		roxr.w  $12(a0)                                   ; $0b590
		asr.w   $e(a0)                                    ; $0b594
		roxr.w  $10(a0)                                   ; $0b598
		roxr.w  $12(a0)                                   ; $0b59c
		asr.w   $10(a0)                                   ; $0b5a0
		roxr.w  $12(a0)                                   ; $0b5a4
		asr.w   $12(a0)                                   ; $0b5a8
		lea.l   $a0(a0),a0                                ; $0b5ac
		asr.w   $2(a0)                                    ; $0b5b0
		roxr.w  $4(a0)                                    ; $0b5b4
		roxr.w  $6(a0)                                    ; $0b5b8
		roxr.w  $8(a0)                                    ; $0b5bc
		roxr.w  $a(a0)                                    ; $0b5c0
		roxr.w  $c(a0)                                    ; $0b5c4
		roxr.w  $e(a0)                                    ; $0b5c8
		roxr.w  $10(a0)                                   ; $0b5cc
		roxr.w  $12(a0)                                   ; $0b5d0
		asr.w   $4(a0)                                    ; $0b5d4
		roxr.w  $6(a0)                                    ; $0b5d8
		roxr.w  $8(a0)                                    ; $0b5dc
		roxr.w  $a(a0)                                    ; $0b5e0
		roxr.w  $c(a0)                                    ; $0b5e4
		roxr.w  $e(a0)                                    ; $0b5e8
		roxr.w  $10(a0)                                   ; $0b5ec
		roxr.w  $12(a0)                                   ; $0b5f0
		asr.w   $6(a0)                                    ; $0b5f4
		roxr.w  $8(a0)                                    ; $0b5f8
		roxr.w  $a(a0)                                    ; $0b5fc
		roxr.w  $c(a0)                                    ; $0b600
		roxr.w  $e(a0)                                    ; $0b604
		roxr.w  $10(a0)                                   ; $0b608
		roxr.w  $12(a0)                                   ; $0b60c
		asr.w   $a(a0)                                    ; $0b610
		roxr.w  $c(a0)                                    ; $0b614
		roxr.w  $e(a0)                                    ; $0b618
		roxr.w  $10(a0)                                   ; $0b61c
		roxr.w  $12(a0)                                   ; $0b620
		asr.w   $c(a0)                                    ; $0b624
		roxr.w  $e(a0)                                    ; $0b628
		roxr.w  $10(a0)                                   ; $0b62c
		roxr.w  $12(a0)                                   ; $0b630
		asr.w   $e(a0)                                    ; $0b634
		roxr.w  $10(a0)                                   ; $0b638
		roxr.w  $12(a0)                                   ; $0b63c
		asr.w   $10(a0)                                   ; $0b640
		roxr.w  $12(a0)                                   ; $0b644
		asr.w   $12(a0)                                   ; $0b648
		lea.l   $a0(a0),a0                                ; $0b64c
		asr.w   $2(a0)                                    ; $0b650
		roxr.w  $4(a0)                                    ; $0b654
		roxr.w  $6(a0)                                    ; $0b658
		roxr.w  $8(a0)                                    ; $0b65c
		roxr.w  $a(a0)                                    ; $0b660
		roxr.w  $c(a0)                                    ; $0b664
		roxr.w  $e(a0)                                    ; $0b668
		roxr.w  $10(a0)                                   ; $0b66c
		roxr.w  $12(a0)                                   ; $0b670
		asr.w   $4(a0)                                    ; $0b674
		roxr.w  $6(a0)                                    ; $0b678
		roxr.w  $8(a0)                                    ; $0b67c
		roxr.w  $a(a0)                                    ; $0b680
		roxr.w  $c(a0)                                    ; $0b684
		roxr.w  $e(a0)                                    ; $0b688
		roxr.w  $10(a0)                                   ; $0b68c
		roxr.w  $12(a0)                                   ; $0b690
		asr.w   $6(a0)                                    ; $0b694
		roxr.w  $8(a0)                                    ; $0b698
		roxr.w  $a(a0)                                    ; $0b69c
		roxr.w  $c(a0)                                    ; $0b6a0
		roxr.w  $e(a0)                                    ; $0b6a4
		roxr.w  $10(a0)                                   ; $0b6a8
		roxr.w  $12(a0)                                   ; $0b6ac
		asr.w   $8(a0)                                    ; $0b6b0
		roxr.w  $a(a0)                                    ; $0b6b4
		roxr.w  $c(a0)                                    ; $0b6b8
		roxr.w  $e(a0)                                    ; $0b6bc
		roxr.w  $10(a0)                                   ; $0b6c0
		roxr.w  $12(a0)                                   ; $0b6c4
		asr.w   $a(a0)                                    ; $0b6c8
		roxr.w  $c(a0)                                    ; $0b6cc
		roxr.w  $e(a0)                                    ; $0b6d0
		roxr.w  $10(a0)                                   ; $0b6d4
		roxr.w  $12(a0)                                   ; $0b6d8
		asr.w   $c(a0)                                    ; $0b6dc
		roxr.w  $e(a0)                                    ; $0b6e0
		roxr.w  $10(a0)                                   ; $0b6e4
		roxr.w  $12(a0)                                   ; $0b6e8
		asr.w   $e(a0)                                    ; $0b6ec
		roxr.w  $10(a0)                                   ; $0b6f0
		roxr.w  $12(a0)                                   ; $0b6f4
		asr.w   $10(a0)                                   ; $0b6f8
		roxr.w  $12(a0)                                   ; $0b6fc
		asr.w   $12(a0)                                   ; $0b700
		rts                                               ; $0b704
