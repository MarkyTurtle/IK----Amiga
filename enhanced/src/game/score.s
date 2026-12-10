; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Status-line text, points and score
; $07c32-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; DrawPanelChar - d0 = font code, d1 = position (40 per row of 8
; lines), drawn on both screens in PanelColour (TextColourTable)
;-----------------------------------------------------------------------------
; Called from AddScore, AwardPoints, DrawClock, DrawLevel, DrawTimeLabel, PrintHexByte
DrawPanelChar:
		movem.l d0-d7/a0-a3,-(a7)                         ; $07c32
		clr.l   d2                                        ; $07c36
		andi.w  #$3ff,d1                                  ; $07c38
		andi.w  #$3f,d0                                   ; $07c3c
		move.w  d1,d2                                     ; $07c40
		divu.w  #$28,d2                                   ; $07c42
		move.l  d2,d4                                     ; $07c46
		swap    d4                                        ; $07c48
		mulu.w  #$500,d2                                  ; $07c4a
		andi.w  #$3f,d4                                   ; $07c4e
		add.w   d4,d2                                     ; $07c52
		lea.l   $78000.l,a0                               ; $07c54
		lea.l   $70000.l,a1                               ; $07c5a
		adda.w  d2,a0                                     ; $07c60
		adda.w  d2,a1                                     ; $07c62
		lsl.w   #$3,d0                                    ; $07c64
		lea.l   (PanelFont).l,a2                          ; $07c66
		adda.w  d0,a2                                     ; $07c6c
		move.b  (PanelColour).w,d4                        ; $07c6e
		andi.w  #$f,d4                                    ; $07c72
		lsl.w   #$3,d4                                    ; $07c76
		lea.l   (TextColourTable).l,a3                    ; $07c78
		movem.w (a3,d4.w),d4-d7                           ; $07c7e
		moveq   #7,d3                                     ; $07c84
DrawPanelChar_Loop:
		move.b  (a2)+,d0                                  ; $07c86
		move.b  d0,d1                                     ; $07c88
		and.b   d4,d1                                     ; $07c8a
		move.b  d1,(a0)                                   ; $07c8c
		move.b  d1,(a1)                                   ; $07c8e
		move.b  d0,d1                                     ; $07c90
		and.b   d5,d1                                     ; $07c92
		move.b  d1,$28(a0)                                ; $07c94
		move.b  d1,$28(a1)                                ; $07c98
		move.b  d0,d1                                     ; $07c9c
		and.b   d6,d1                                     ; $07c9e
		move.b  d1,$50(a0)                                ; $07ca0
		move.b  d1,$50(a1)                                ; $07ca4
		move.b  d0,d1                                     ; $07ca8
		and.b   d7,d1                                     ; $07caa
		move.b  d1,$78(a0)                                ; $07cac
		move.b  d1,$78(a1)                                ; $07cb0
		lea.l   $a0(a0),a0                                ; $07cb4
		lea.l   $a0(a1),a1                                ; $07cb8
		dbra    d3,DrawPanelChar_Loop                     ; $07cbc
		movem.l (a7)+,d0-d7/a0-a3                         ; $07cc0
		rts                                               ; $07cc4

;-----------------------------------------------------------------------------
; PointsIconPos - where AwardPoints draws the point markers.
;-----------------------------------------------------------------------------
PointsIconPos:
		dc.b	$01,$04,$05,$03,$03,$03	; $07cc6

;-----------------------------------------------------------------------------
; AwardPoints - FighterPoints[CurrentFighter] += points (max 7, six
; markers = a win), then redraw the point markers.
;-----------------------------------------------------------------------------
; Called from HitCheck, ResetBout
AwardPoints:
		nop                                               ; $07ccc
		movem.l d0-d5/a0-a1,-(a7)                         ; $07cce
		clr.w   d0                                        ; $07cd2
		clr.w   d1                                        ; $07cd4
		clr.w   d2                                        ; $07cd6
		move.b  (CurrentFighter).w,d2                     ; $07cd8
		lea.l   (PointsIconPos).w,a0                      ; $07cdc
		move.b  (a0,d2.w),d4                              ; $07ce0
		move.b  $3(a0,d2.w),d5                            ; $07ce4
		lea.l   (FighterPoints).w,a0                      ; $07ce8
		move.b  (PointsAwarded).w,d0                      ; $07cec
		add.b   d0,(a0,d2.w)                              ; $07cf0
		cmpi.b  #$7,(a0,d2.w)                             ; $07cf4
		blt.b   AwardPoints_Icon                          ; $07cfa
		move.b  #$7,(a0,d2.w)                             ; $07cfc
AwardPoints_Icon:
		move.b  (a0,d2.w),d3                              ; $07d02
		lea.l   (PointsIconCols).l,a0                     ; $07d06
		move.b  (a0,d2.w),d1                              ; $07d0c
		clr.w   d2                                        ; $07d10
AwardPoints_Loop:
		move.b  #$c,d0                                    ; $07d12
		move.b  d4,(PanelColour).w                        ; $07d16
		cmp.b   d3,d2                                     ; $07d1a
		blt.w   AwardPoints_Draw                          ; $07d1c
		move.b  d5,(PanelColour).w                        ; $07d20
AwardPoints_Draw:
		jsr     (DrawPanelChar).w                         ; $07d24
		addq.b  #$1,d1                                    ; $07d28
		addq.b  #$1,d2                                    ; $07d2a
		cmp.b   #$6,d2                                    ; $07d2c
		blt.b   AwardPoints_Loop                          ; $07d30
		movem.l (a7)+,d0-d5/a0-a1                         ; $07d32
		rts                                               ; $07d36
PointsIconCols:
		dc.b	$00,$0a,$14,$28,$32,$3c	; $07d38

;-----------------------------------------------------------------------------
; ScoreSlot - where AddScore puts each fighter's score.
;-----------------------------------------------------------------------------
ScoreSlot:
		dc.b	$00,$03,$06,$01,$04,$05	; $07d3e

;-----------------------------------------------------------------------------
; AddScore - add ScoreAdd (BCD hundreds) to CurrentFighter's score
; (ScoreLow, carry into ScoreHigh) and to PlayerScores, then
; redraw the score.
;-----------------------------------------------------------------------------
; Called from AddScoreKeep, GS3_BoutOver, GS5_BonusBalls, GS7_BonusBombs, HitCheck, ResetBout
AddScore:
		nop                                               ; $07d44
		tst.b   (ScoreLock).w                             ; $07d46
		bne.w   AddScore_Exit                             ; $07d4a
		movem.l d0-d4/a0-a2,-(a7)                         ; $07d4e
		move.b  (ScoreAdd).w,(ScoreLock).w                ; $07d52
		clr.w   d0                                        ; $07d58
		clr.w   d1                                        ; $07d5a
		clr.w   d2                                        ; $07d5c
		clr.w   d4                                        ; $07d5e
		move.w  #$0,ccr                                   ; $07d60
		lea.l   (ScoreLow).w,a0                           ; $07d64
		move.b  (CurrentFighter).w,d2                     ; $07d68
		move.b  (a0,d2.w),d3                              ; $07d6c
		move.b  (ScoreAdd).w,d4                           ; $07d70
		abcd.b  d4,d3                                     ; $07d74
		move.b  d3,(a0,d2.w)                              ; $07d76
		clr.w   d4                                        ; $07d7a
		move.b  -$3(a0,d2.w),d3                           ; $07d7c
		abcd.b  d4,d3                                     ; $07d80
		move.b  d3,-$3(a0,d2.w)                           ; $07d82
		lea.l   (ScoreSlot).w,a0                          ; $07d86
		move.b  (a0,d2.w),d1                              ; $07d8a
		lea.l   (PlayerScores).w,a1                       ; $07d8e
		move.w  #$0,ccr                                   ; $07d92
		move.b  $1(a1,d1.w),d3                            ; $07d96
		move.b  (ScoreAdd).w,d4                           ; $07d9a
		abcd.b  d4,d3                                     ; $07d9e
		move.b  d3,$1(a1,d1.w)                            ; $07da0
		clr.w   d4                                        ; $07da4
		move.b  (a1,d1.w),d3                              ; $07da6
		abcd.b  d4,d3                                     ; $07daa
		move.b  d3,(a1,d1.w)                              ; $07dac
		move.b  -$3(a0,d2.w),d1                           ; $07db0
		move.b  $3(a0,d2.w),(PanelColour).w               ; $07db4
		move.b  (a0,d2.w),d2                              ; $07dba
		clr.w   d4                                        ; $07dbe
		moveq   #2,d3                                     ; $07dc0
		move.w  #$6,d5                                    ; $07dc2
AddScore_Loop:
		move.b  (a1,d2.w),d0                              ; $07dc6
		lsr.w   #$4,d0                                    ; $07dca
		beq.w   AddScore_Digit                            ; $07dcc
		bset.l  #$1,d4                                    ; $07dd0
AddScore_Digit:
		subq.w  #$1,d5                                    ; $07dd4
		tst.w   d4                                        ; $07dd6
		bne.w   AddScore_Draw                             ; $07dd8
		move.w  #$a,d0                                    ; $07ddc
AddScore_Draw:
		jsr     (DrawPanelChar).w                         ; $07de0
		addq.b  #$1,d1                                    ; $07de4
		move.b  (a1,d2.w),d0                              ; $07de6
		andi.w  #$f,d0                                    ; $07dea
		beq.w   AddScore_Digit2                           ; $07dee
		bset.l  #$1,d4                                    ; $07df2
AddScore_Digit2:
		subq.w  #$1,d5                                    ; $07df6
		beq.w   AddScore_Draw2                            ; $07df8
		tst.w   d4                                        ; $07dfc
		bne.w   AddScore_Draw2                            ; $07dfe
		move.w  #$a,d0                                    ; $07e02
AddScore_Draw2:
		jsr     (DrawPanelChar).w                         ; $07e06
		addq.w  #$1,d1                                    ; $07e0a
		addq.w  #$1,d2                                    ; $07e0c
		dbra    d3,AddScore_Loop                          ; $07e0e
		movem.l (a7)+,d0-d4/a0-a2                         ; $07e12
AddScore_Exit:
		rts                                               ; $07e16

;-----------------------------------------------------------------------------
; AddScoreKeep - AddScore even if ScoreLock is set; ScoreAdd and
; ScoreLock are kept.
;-----------------------------------------------------------------------------
; Called from BallsVBlank, KickBomb
AddScoreKeep:
		move.b  (ScoreAdd).w,-(a7)                        ; $07e18
		move.b  (ScoreLock).w,-(a7)                       ; $07e1c
		clr.b   (ScoreLock).w                             ; $07e20
		jsr     (AddScore).w                              ; $07e24
		move.b  (a7)+,(ScoreLock).w                       ; $07e28
		move.b  (a7)+,(ScoreAdd).w                        ; $07e2c
		rts                                               ; $07e30
