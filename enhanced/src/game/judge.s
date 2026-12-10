; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; The judge, his speech bubble and dust
; $07e32-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; UpdateJudge - the judge and his speech bubble
; RequestedMessage < 0: clear the message. A new message: PlaceJudge
; finds where he can stand, PlaceBubble centres the bubble over him,
; ClearMessage clears the band, DrawBubble draws the bubble
; (BubbleWidth from the message length), ShowMessage writes the text
; and DrawJudge draws him (DrawJudgeDust: the puffs as he appears).
;-----------------------------------------------------------------------------
; Called from BallsFrame, BombsFrame, BombsSetup, CodeMessageFrame, GS3_BoutOver, HofStart (+2 more)
UpdateJudge:
		clr.w   d0                                        ; $07e32
		clr.w   d1                                        ; $07e34
		clr.w   d2                                        ; $07e36
		move.b  (RequestedMessage).w,d0                   ; $07e38
		bpl.w   UpdateJudge_Request                       ; $07e3c
		move.b  (MessageNumber).w,d1                      ; $07e40
		cmp.b   d0,d1                                     ; $07e44
		beq.w   UpdateJudge_Hide                          ; $07e46
		move.b  d0,(MessageNumber).w                      ; $07e4a
UpdateJudge_Clear:
		jsr     (ClearMessage).l                          ; $07e4e
UpdateJudge_Hide:
		clr.b   (BubbleShown).w                           ; $07e54
		jmp     (UpdateJudge_Exit).l                      ; $07e58
UpdateJudge_Request:
		move.b  (RequestedMessage).w,d0                   ; $07e5e
		cmp.b   (MessageNumber).w,d0                      ; $07e62
		beq.w   UpdateJudge_Draw                          ; $07e66
		move.b  d0,(MessageNumber).w                      ; $07e6a
		move.b  (MessageNumber).w,d2                      ; $07e6e
		cmp.b   #$28,d2                                   ; $07e72
		bge.b   UpdateJudge_Clear                         ; $07e76
		lea.l   (BubbleWidths).l,a0                       ; $07e78
		tst.w   (Language).w                              ; $07e7e
		beq.w   UpdateJudge_Width                         ; $07e82
		lea.l   (BubbleWidthsGerman).l,a0                 ; $07e86
UpdateJudge_Width:
		move.b  (a0,d2.w),d0                              ; $07e8c
		addq.b  #$2,d0                                    ; $07e90
		move.b  d0,(BubbleWidth).w                        ; $07e92
		move.b  (BubbleShown).w,d0                        ; $07e96
		beq.w   UpdateJudge_Place                         ; $07e9a
		jsr     (PlaceBubble).l                           ; $07e9e
		jmp     (UpdateJudge_Show).l                      ; $07ea4
UpdateJudge_Place:
		jsr     (PlaceJudge).l                            ; $07eaa
		move.b  #$28,(JudgeDustCount).w                   ; $07eb0
UpdateJudge_Show:
		nop                                               ; $07eb6
		jsr     (ClearMessage).l                          ; $07eb8
		move.b  #$1,(BubbleShown).w                       ; $07ebe
UpdateJudge_Draw:
		move.b  #$4,(TextColour).w                        ; $07ec4
		jsr     (DrawBubble).l                            ; $07eca
		jsr     (ShowMessage).l                           ; $07ed0
		move.b  #$1,(BubbleShown).w                       ; $07ed6
		jsr     (DrawJudge).l                             ; $07edc
UpdateJudge_Exit:
		rts                                               ; $07ee2

;-----------------------------------------------------------------------------
; EraseBubbleTail - erase the speech bubble's tail under the judge
; (both screens).
;-----------------------------------------------------------------------------
; Called from ClearMessage
EraseBubbleTail:
		clr.w   d0                                        ; $07ee4
		clr.w   d1                                        ; $07ee6
		move.b  (JudgeColumn).w,d1                        ; $07ee8
		asl.w   #$2,d1                                    ; $07eec
		addi.w  #$13,d1                                   ; $07eee
		move.w  #$8a,d2                                   ; $07ef2
		move.w  #$7,d6                                    ; $07ef6
		movea.l #SpriteSheetPicture+$6422,a0              ; $07efa
		movea.l (ScreenFront).w,a1                        ; $07f00
		suba.l  a5,a5                                     ; $07f04
		jsr     (EraseSpriteW).l                          ; $07f06
		movea.l (ScreenBack).w,a1                         ; $07f0c
		jsr     (EraseSpriteW).l                          ; $07f10
		rts                                               ; $07f16

;-----------------------------------------------------------------------------
; DrawBubbleTail - draw the bubble's tail under the judge (back
; screen, listed for erasing).
;-----------------------------------------------------------------------------
; Called from DrawBubble
DrawBubbleTail:
		move.w  #$1,d0                                    ; $07f18
		clr.w   d1                                        ; $07f1c
		move.b  (JudgeColumn).w,d1                        ; $07f1e
		asl.w   #$2,d1                                    ; $07f22
		addi.w  #$13,d1                                   ; $07f24
		move.w  #$8a,d2                                   ; $07f28
		move.w  #$7,d6                                    ; $07f2c
		movea.l #SpriteSheetPicture+$6422,a0              ; $07f30
		movea.l (ScreenBack).w,a1                         ; $07f36
		suba.l  a5,a5                                     ; $07f3a
		jsr     (DrawSpriteW).l                           ; $07f3c
		rts                                               ; $07f42

;-----------------------------------------------------------------------------
; PlaceJudge - mark each fighter's extent in JudgeSpaceMap (40
; columns, widths from FrameWidths) and put the judge
; (JudgeColumn) in the widest gap of 6 or more, else the best he can;
; in pause mode he stands at column $22
;-----------------------------------------------------------------------------
; Called from UpdateJudge
PlaceJudge:
		clr.w   d0                                        ; $07f44
		clr.w   d1                                        ; $07f46
		clr.w   d2                                        ; $07f48
		clr.w   d3                                        ; $07f4a
		cmpi.b  #$6,(GameState).w                         ; $07f4c
		bne.w   PlaceJudge_Map                            ; $07f52
		move.b  #$22,(JudgeColumn).w                      ; $07f56
		jmp     (PlaceJudge_Done).l                       ; $07f5c
PlaceJudge_Map:
		move.b  #$27,d2                                   ; $07f62
		clr.w   d0                                        ; $07f66
		lea.l   (JudgeSpaceMap).w,a0                      ; $07f68
PlaceJudge_Loop:
		move.b  d0,(a0,d2.w)                              ; $07f6c
		dbra    d2,PlaceJudge_Loop                        ; $07f70
		clr.w   d2                                        ; $07f74
		move.w  #$5,d2                                    ; $07f76
PlaceJudge_Loop2:
		move.b  d2,d0                                     ; $07f7a
		andi.w  #$3,d0                                    ; $07f7c
		lea.l   (DustTimer).w,a0                          ; $07f80
		move.b  d0,(a0,d2.w)                              ; $07f84
		dbra    d2,PlaceJudge_Loop2                       ; $07f88
		clr.w   d2                                        ; $07f8c
		move.w  #$2,d2                                    ; $07f8e
PlaceJudge_Fighter:
		lea.l   (FighterX).w,a0                           ; $07f92
		move.b  (a0,d2.w),d0                              ; $07f96
		lsr.b   #$2,d0                                    ; $07f9a
		subi.b  #$4,d0                                    ; $07f9c
		bpl.w   PlaceJudge_Left                           ; $07fa0
		clr.w   d0                                        ; $07fa4
PlaceJudge_Left:
		lea.l   (SpanLeft).w,a0                           ; $07fa6
		move.b  d0,(a0,d2.w)                              ; $07faa
		lea.l   (FighterFrame).w,a0                       ; $07fae
		move.b  (a0,d2.w),d1                              ; $07fb2
		lea.l   (FrameWidths).l,a0                        ; $07fb6
		move.b  (a0,d1.w),d0                              ; $07fbc
		lsr.b   #$2,d0                                    ; $07fc0
		addq.b  #$1,d0                                    ; $07fc2
		lea.l   (SpanWidth).w,a0                          ; $07fc4
		move.b  d0,(a0,d2.w)                              ; $07fc8
		lea.l   (FighterFacing).w,a0                      ; $07fcc
		move.b  (a0,d2.w),d0                              ; $07fd0
		beq.w   PlaceJudge_Width                          ; $07fd4
		lea.l   (SpanLeft).w,a0                           ; $07fd8
		move.b  (a0,d2.w),d0                              ; $07fdc
		addi.b  #$a,d0                                    ; $07fe0
		lea.l   (SpanRight).w,a0                          ; $07fe4
		move.b  d0,(a0,d2.w)                              ; $07fe8
		lea.l   (SpanWidth).w,a0                          ; $07fec
		sub.b   (a0,d2.w),d0                              ; $07ff0
		lea.l   (SpanLeft).w,a0                           ; $07ff4
		move.b  d0,(a0,d2.w)                              ; $07ff8
		jmp     (PlaceJudge_NextFighter).l                ; $07ffc
PlaceJudge_Width:
		lea.l   (SpanWidth).w,a0                          ; $08002
		move.b  (a0,d2.w),d0                              ; $08006
		lea.l   (SpanLeft).w,a0                           ; $0800a
		lea.l   (SpanRight).w,a1                          ; $0800e
		add.b   (a0,d2.w),d0                              ; $08012
		move.b  d0,(a1,d2.w)                              ; $08016
PlaceJudge_NextFighter:
		dbra    d2,PlaceJudge_Fighter                     ; $0801a
		clr.w   d2                                        ; $0801e
		move.b  #$a,(SpanWidth+2).w                       ; $08020
		move.b  (SpanRight+2).w,d0                        ; $08026
		cmpi.b  #$1d,d0                                   ; $0802a
		blt.w   PlaceJudge_BlueLeft                       ; $0802e
		move.b  #$27,d0                                   ; $08032
		move.b  d0,(SpanRight+2).w                        ; $08036
PlaceJudge_BlueLeft:
		move.b  (SpanLeft+2).w,d0                         ; $0803a
		cmpi.b  #$9,d0                                    ; $0803e
		bge.w   PlaceJudge_Fill                           ; $08042
		clr.b   (SpanLeft+2).w                            ; $08046
PlaceJudge_Fill:
		move.w  #$0,d2                                    ; $0804a
PlaceJudge_Loop3:
		lea.l   (SpanLeft).w,a0                           ; $0804e
		move.b  (a0,d2.w),d1                              ; $08052
PlaceJudge_Loop4:
		move.b  d2,d0                                     ; $08056
		addq.b  #$1,d0                                    ; $08058
		cmpi.b  #$28,d1                                   ; $0805a
		bge.w   PlaceJudge_FillNext                       ; $0805e
		lea.l   (JudgeSpaceMap).w,a0                      ; $08062
		move.b  d0,(a0,d1.w)                              ; $08066
PlaceJudge_FillNext:
		addq.b  #$1,d1                                    ; $0806a
		move.b  d1,d0                                     ; $0806c
		lea.l   (SpanRight).w,a0                          ; $0806e
		move.b  (a0,d2.w),d3                              ; $08072
		cmp.b   d3,d0                                     ; $08076
		blt.b   PlaceJudge_Loop4                          ; $08078
		addq.b  #$1,d2                                    ; $0807a
		cmpi.b  #$3,d2                                    ; $0807c
		blt.b   PlaceJudge_Loop3                          ; $08080
		clr.w   d2                                        ; $08082
		clr.w   d1                                        ; $08084
		move.b  d1,(GapWidth).w                           ; $08086
		move.b  d1,(GapStart).w                           ; $0808a
PlaceJudge_Gap:
		lea.l   (JudgeSpaceMap).w,a0                      ; $0808e
		move.b  (a0,d1.w),d0                              ; $08092
		beq.w   PlaceJudge_GapGrow                        ; $08096
PlaceJudge_GapEnd:
		move.b  (GapWidth).w,d3                           ; $0809a
		cmp.b   d3,d2                                     ; $0809e
		blt.w   PlaceJudge_GapReset                       ; $080a0
		beq.w   PlaceJudge_GapReset                       ; $080a4
		move.b  d2,(GapWidth).w                           ; $080a8
		move.b  d1,d0                                     ; $080ac
		sub.b   (GapWidth).w,d0                           ; $080ae
		move.b  d0,(GapStart).w                           ; $080b2
PlaceJudge_GapReset:
		clr.w   d2                                        ; $080b6
		jmp     (PlaceJudge_GapNext).l                    ; $080b8
PlaceJudge_GapGrow:
		addq.b  #$1,d2                                    ; $080be
PlaceJudge_GapNext:
		addq.b  #$1,d1                                    ; $080c0
		cmpi.b  #$28,d1                                   ; $080c2
		blt.b   PlaceJudge_Gap                            ; $080c6
		beq.b   PlaceJudge_GapEnd                         ; $080c8
		move.b  (GapWidth).w,d0                           ; $080ca
		cmpi.b  #$6,d0                                    ; $080ce
		bge.w   PlaceJudge_Centre                         ; $080d2
PlaceJudge_Loop5:
		move.b  (GapStart).w,d2                           ; $080d6
		subq.b  #$1,d2                                    ; $080da
		bmi.w   PlaceJudge_FitRight                       ; $080dc
		lea.l   (JudgeSpaceMap).w,a0                      ; $080e0
		move.b  (a0,d2.w),d0                              ; $080e4
		cmpi.b  #$3,d0                                    ; $080e8
		blt.w   PlaceJudge_Fit                            ; $080ec
		addq.b  #$1,(GapStart).w                          ; $080f0
		jmp     (PlaceJudge_Loop5).l                      ; $080f4
PlaceJudge_Fit:
		move.b  (GapWidth).w,d0                           ; $080fa
		add.b   (GapStart).w,d0                           ; $080fe
		move.b  d0,d2                                     ; $08102
		lea.l   (JudgeSpaceMap).w,a0                      ; $08104
		move.b  (a0,d2.w),d0                              ; $08108
		cmpi.b  #$3,d0                                    ; $0810c
		blt.w   PlaceJudge_FitRight                       ; $08110
		subq.b  #$1,(GapStart).w                          ; $08114
PlaceJudge_FitRight:
		move.b  (GapStart).w,d0                           ; $08118
		cmpi.b  #$22,d0                                   ; $0811c
		blt.w   PlaceJudge_NoGap                          ; $08120
		subq.b  #$1,(GapStart).w                          ; $08124
		jmp     (PlaceJudge_Loop5).l                      ; $08128
PlaceJudge_NoGap:
		clr.b   (GapWidth).w                              ; $0812e
PlaceJudge_Centre:
		move.b  (GapWidth).w,d0                           ; $08132
		beq.w   PlaceJudge_Column                         ; $08136
		subq.b  #$6,d0                                    ; $0813a
		lsr.b   #$1,d0                                    ; $0813c
PlaceJudge_Column:
		add.b   (GapStart).w,d0                           ; $0813e
		move.b  d0,(JudgeColumn).w                        ; $08142
PlaceJudge_Done:
		nop                                               ; $08146

;-----------------------------------------------------------------------------
; PlaceBubble - BubbleColumn from JudgeColumn: at the left edge from
; the judge, at the right edge ending at him, otherwise centred.
;-----------------------------------------------------------------------------
; Called from UpdateJudge
PlaceBubble:
		move.b  (JudgeColumn).w,d0                        ; $08148
		cmpi.b  #$a,d0                                    ; $0814c
		bge.w   PlaceBubble_Right                         ; $08150
		move.b  d0,(BubbleColumn).w                       ; $08154
		jmp     (PlaceBubble_Exit).l                      ; $08158
PlaceBubble_Right:
		cmpi.b  #$1b,d0                                   ; $0815e
		blt.w   PlaceBubble_Centre                        ; $08162
		sub.b   (BubbleWidth).w,d0                        ; $08166
		addq.b  #$4,d0                                    ; $0816a
		move.b  d0,(BubbleColumn).w                       ; $0816c
		jmp     (PlaceBubble_Exit).l                      ; $08170
PlaceBubble_Centre:
		move.b  (BubbleWidth).w,d0                        ; $08176
		lsr.b   #$1,d0                                    ; $0817a
		move.b  d0,(ScratchA).w                           ; $0817c
		move.b  (JudgeColumn).w,d0                        ; $08180
		addq.b  #$3,d0                                    ; $08184
		sub.b   (ScratchA).w,d0                           ; $08186
		move.b  d0,(BubbleColumn).w                       ; $0818a
PlaceBubble_Exit:
		rts                                               ; $0818e

;-----------------------------------------------------------------------------
; JudgeTalkFrames - the judge's frames while he talks.
;-----------------------------------------------------------------------------
JudgeTalkFrames:
		dc.b	$46,$47,$48,$47	; $08190

;-----------------------------------------------------------------------------
; DrawJudge - the judge is drawn with the white fighter's routine:
; frame $46 (+JudgeRobe for the checked robe), and for messages with
; speech (MessageTalks) JudgeTalkFrames for the first 10 frames
;-----------------------------------------------------------------------------
; Called from UpdateJudge
DrawJudge:
		move.b  (FighterFrame).w,d0                       ; $08194
		move.b  (FighterFacing).w,d1                      ; $08198
		move.b  (FighterX).w,d2                           ; $0819c
		movem.w d0-d2,-(a7)                               ; $081a0
		move.b  (JudgeRobe).w,d7                          ; $081a4
		move.b  #$46,(FighterFrame).w                     ; $081a8
		add.b   d7,(FighterFrame).w                       ; $081ae
		cmpi.b  #$a,(FramesElapsed).w                     ; $081b2
		bge.w   DrawJudge_Draw                            ; $081b8
		lea.l   (MessageTalks).l,a0                       ; $081bc
		clr.w   d0                                        ; $081c2
		move.b  (MessageNumber).w,d0                      ; $081c4
		tst.b   (a0,d0.w)                                 ; $081c8
		beq.w   DrawJudge_Draw                            ; $081cc
		lea.l   (JudgeTalkFrames).l,a0                    ; $081d0
		move.b  (FrameCount).w,d0                         ; $081d6
		andi.w  #$3,d0                                    ; $081da
		move.b  (a0,d0.w),(FighterFrame).w                ; $081de
		add.b   d7,(FighterFrame).w                       ; $081e4
DrawJudge_Draw:
		clr.b   (FighterFacing).w                         ; $081e8
		move.b  (JudgeColumn).w,d0                        ; $081ec
		asl.b   #$2,d0                                    ; $081f0
		addi.w  #$14,d0                                   ; $081f2
		move.b  d0,(FighterX).w                           ; $081f6
		jsr     (DrawFighterWhite).l                      ; $081fa
		movem.w (a7)+,d0-d2                               ; $08200
		move.b  d2,(FighterX).w                           ; $08204
		move.b  d1,(FighterFacing).w                      ; $08208
		move.b  d0,(FighterFrame).w                       ; $0820c
		jsr     (DrawJudgeDust).l                         ; $08210
		rts                                               ; $08216

;-----------------------------------------------------------------------------
; DustOffsets - positions round the judge's feet for the dust puffs.
;-----------------------------------------------------------------------------
DustOffsets:
		dc.b	$00,$01,$02,$03,$14,$15,$16,$17,$18,$03,$02,$01,$00,$18,$17,$16 ; $08218
		dc.b	$15,$02,$04,$06,$08,$0a,$0c,$0e,$10,$00,$01,$17,$18,$05,$13,$12 ; $08228
		dc.b	$07,$00,$01,$02,$03,$04,$06,$08,$0a,$0c,$0e,$10,$12,$14,$16,$18 ; $08238
		dc.b	$1a,$1c,$1e,$20,$22,$24,$26,$28,$2a,$2c,$2e,$00,$02,$04,$27,$2a ; $08248
		dc.b	$2c,$00                                      ; $08258

;-----------------------------------------------------------------------------
; DrawJudgeDust - 8 little puffs (sprites at SpriteSheetPicture+$6364) round the
; judge's feet at random spots, for JudgeDustCount frames
;-----------------------------------------------------------------------------
; Called from DrawJudge
DrawJudgeDust:
		move.b  #$7,(DustIndex).w                         ; $0825a
		move.w  #$5,d6                                    ; $08260
		movea.l (ScreenBack).w,a1                         ; $08264
		suba.l  a5,a5                                     ; $08268
		lea.l   (DustTimer).w,a2                          ; $0826a
		lea.l   (DustOffsets).l,a3                        ; $0826e
		lea.l   (DustX).w,a4                              ; $08274
		clr.w   d7                                        ; $08278
DrawJudgeDust_Puff:
		move.b  (DustIndex).w,d7                          ; $0827a
		tst.b   (a2,d7.w)                                 ; $0827e
		bne.w   DrawJudgeDust_Count                       ; $08282
		tst.b   (JudgeDustCount).w                        ; $08286
		beq.w   DrawJudgeDust_Next                        ; $0828a
		subq.b  #$1,(JudgeDustCount).w                    ; $0828e
		jsr     (Random).w                                ; $08292
		andi.w  #$1f,d0                                   ; $08296
		move.b  (a3,d0.w),(a4,d7.w)                       ; $0829a
		jsr     (Random).w                                ; $082a0
		andi.w  #$1f,d0                                   ; $082a4
		move.b  $21(a3,d0.w),$8(a4,d7.w)                  ; $082a8
		move.b  #$3,-$8(a4,d7.w)                          ; $082ae
		bra.b   DrawJudgeDust_Draw                        ; $082b4
DrawJudgeDust_Count:
		subq.b  #$1,(a2,d7.w)                             ; $082b6
DrawJudgeDust_Draw:
		clr.l   d0                                        ; $082ba
		clr.w   d1                                        ; $082bc
		clr.w   d2                                        ; $082be
		move.b  (JudgeColumn).w,d1                        ; $082c0
		asl.b   #$2,d1                                    ; $082c4
		addi.b  #$e,d1                                    ; $082c6
		lea.l   (DustX).w,a4                              ; $082ca
		add.b   (a4,d7.w),d1                              ; $082ce
		move.b  $8(a4,d7.w),d2                            ; $082d2
		addi.w  #$8c,d2                                   ; $082d6
		move.b  -$8(a4,d7.w),d0                           ; $082da
		add.b   d0,d0                                     ; $082de
		movea.l #SpriteSheetPicture+$6364,a0              ; $082e0
		adda.l  d0,a0                                     ; $082e6
		move.w  #$1,d0                                    ; $082e8
		jsr     (DrawSpriteW).l                           ; $082ec
DrawJudgeDust_Next:
		subq.b  #$1,(DustIndex).w                         ; $082f2
		bpl.b   DrawJudgeDust_Puff                        ; $082f6
		rts                                               ; $082f8

;-----------------------------------------------------------------------------
; ClearMessage - restore the message band on both screens and erase
; the bubble tail.
;-----------------------------------------------------------------------------
; Called from ResetBout, ShowMessage, UpdateJudge
ClearMessage:
		move.l  (ScreenBack).w,-(a7)                      ; $082fa
		move.l  #$78000,(ScreenBack).w                    ; $082fe
		jsr     (RestoreMessageBandBack).l                ; $08306
		move.l  #$70000,(ScreenBack).w                    ; $0830c
		jsr     (RestoreMessageBandBack).l                ; $08314
		move.l  (a7)+,(ScreenBack).w                      ; $0831a
		jsr     (EraseBubbleTail).w                       ; $0831e
		rts                                               ; $08322
