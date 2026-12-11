; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; State 4: hall of fame
; $0a110-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; GS4_HallOfFame - game over for a player (see docs/HALLOFFAME.md)
; GS3_BoutOver ranks the fighters into FirstPlace/SecondPlace/
; ThirdPlace; a human in third place is out and comes here with
; HofPlayer = his fighter ($80 = nobody: just show the table).
; His score (PlayerScores) goes into entry 50 of the table, flagged
; in HofNewFlag. If it beats entry 49, SortHof puts it in place,
; HofNewPos = where it landed, and EnterName takes 3 initials.
; Then the table is shown and the game goes to state 8.
;-----------------------------------------------------------------------------
; Called from MainLoop
GS4_HallOfFame:
		clr.w   d0                                        ; $0a110
		clr.w   d1                                        ; $0a112
		clr.w   d2                                        ; $0a114
		clr.w   d3                                        ; $0a116
		move.b  (HofPlayer).w,d0                          ; $0a118
		bpl.w   GS4_CheckPlayers                          ; $0a11c
GS4_SortAndShow:
		jsr     (SortHof).l                               ; $0a120
		jsr     (HofDemo).l                               ; $0a126
		jmp     (GS4_Done).l                              ; $0a12c
GS4_CheckPlayers:
		move.b  #$1e,(PlayerIconFlash).w                  ; $0a132
		move.b  #$1e,(PlayerIconFlash+1).w                ; $0a138
		clr.w   d2                                        ; $0a13e
		clr.w   d0                                        ; $0a140
		lea.l   (HofNewFlag).w,a0                         ; $0a142
GS4_HallOfFame_Loop:
		move.b  d0,(a0,d2.w)                              ; $0a146
		addq.b  #$1,d2                                    ; $0a14a
		cmpi.b  #$32,d2                                   ; $0a14c
		blt.b   GS4_HallOfFame_Loop                       ; $0a150
		move.b  (ThirdPlace).w,d2                         ; $0a152
		beq.w   GS4_AddPlayer                             ; $0a156
		move.w  #$3,d2                                    ; $0a15a
GS4_AddPlayer:
		move.b  #$1,(HofNewFlag+50).w                     ; $0a15e
		lea.l   (PlayerScores).w,a0                       ; $0a164
		move.b  $1(a0,d2.w),(HofScoreLow+50).w            ; $0a168
		move.b  (a0,d2.w),(HofScoreHigh+50).w             ; $0a16e
		move.b  (a0,d2.w),d0                              ; $0a174
		add.b   $1(a0,d2.w),d0                            ; $0a178
		beq.w   GS4_ClearPlayers                          ; $0a17c
		move.b  #$c,d0                                    ; $0a180
		move.b  d0,(HofInitial1+50).w                     ; $0a184
		move.b  d0,(HofInitial2+50).w                     ; $0a188
		move.b  d0,(HofInitial3+50).w                     ; $0a18c
		move.w  #$31,d1                                   ; $0a190
		move.w  #$32,d2                                   ; $0a194
		jsr     (CompareHof).l                            ; $0a198
		blt.w   GS4_Qualified                             ; $0a19e
GS4_NotQualified:
		move.b  #$13,(RequestedMessage).w                 ; $0a1a2
		move.b  #$c8,(MessageTimer).w                     ; $0a1a8
		jsr     (WaitMessage).w                           ; $0a1ae
GS4_ClearPlayers:
		clr.b   (HumanControlled).w                       ; $0a1b2
		clr.b   (HumanControlled+1).w                     ; $0a1b6
		move.w  #$1,d2                                    ; $0a1ba
		jsr     (DrawIconPlain).w                         ; $0a1be
		clr.w   d2                                        ; $0a1c2
		jsr     (DrawIconPlain).w                         ; $0a1c4
		move.b  #$14,(RequestedMessage).w                 ; $0a1c8
		move.b  #$96,(MessageTimer).w                     ; $0a1ce
		jsr     (WaitMessage).w                           ; $0a1d4
		jmp     (GS4_SortAndShow).l                       ; $0a1d8
GS4_Qualified:
		jsr     (SortHof).l                               ; $0a1de
		clr.w   d2                                        ; $0a1e4
GS4_HallOfFame_Loop2:
		lea.l   (HofNewFlag).w,a0                         ; $0a1e6
		clr.w   d0                                        ; $0a1ea
		move.b  (a0,d2.w),d0                              ; $0a1ec
		bne.w   GS4_FoundEntry                            ; $0a1f0
		addq.b  #$1,d2                                    ; $0a1f4
		cmpi.b  #$32,d2                                   ; $0a1f6
		blt.b   GS4_HallOfFame_Loop2                      ; $0a1fa
		jmp     (GS4_NotQualified).l                      ; $0a1fc
GS4_FoundEntry:
		move.b  d2,(HofNewPos).w                          ; $0a202
		clr.w   d1                                        ; $0a206
		move.b  d2,d0                                     ; $0a208
		cmpi.b  #$6,d0                                    ; $0a20a
		blt.w   GS4_SetRows                               ; $0a20e
		clr.w   d0                                        ; $0a212
		move.b  (HofNewPos).w,d1                          ; $0a214
		cmpi.b  #$2d,d2                                   ; $0a218
		blt.w   GS4_SetRows                               ; $0a21c
		move.b  (HofNewPos).w,d0                          ; $0a220
		subi.b  #$2d,d0                                   ; $0a224
		move.w  #$2d,d1                                   ; $0a228
GS4_SetRows:
		move.b  d0,(HofEntryRow).w                        ; $0a22c
		move.b  d1,(HofTopRow).w                          ; $0a230
		move.b  #$12,(RequestedMessage).w                 ; $0a234
		move.b  #$c8,(MessageTimer).w                     ; $0a23a
		jsr     (WaitMessage).w                           ; $0a240
		clr.w   d1                                        ; $0a244
		move.b  (ThirdPlace).w,d1                         ; $0a246
		lea.l   (FighterFacing).w,a0                      ; $0a24a
		clr.b   (a0,d1.w)                                 ; $0a24e
		lea.l   (FighterX).w,a0                           ; $0a252
		move.b  #$14,(a0,d1.w)                            ; $0a256
		lea.l   (FighterFrame).w,a0                       ; $0a25c
		move.b  #$30,(a0,d1.w)                            ; $0a260
		move.w  #$57,d0                                   ; $0a266
		move.b  (FirstPlace).w,d2                         ; $0a26a
		move.b  d0,(a0,d2.w)                              ; $0a26e
		move.b  (SecondPlace).w,d2                        ; $0a272
		move.b  d0,(a0,d2.w)                              ; $0a276
		move.w  #$1,(BorderOn).w                          ; $0a27a
		clr.w   (BorderShift).w                           ; $0a280
		jsr     (HofStart).l                              ; $0a284
		jsr     (EnterName).l                             ; $0a28a
		jsr     (HofSave).l                               ; ENHANCED: save the table to the disk
		clr.w   d1                                        ; $0a290
		move.b  (ThirdPlace).w,d1                         ; $0a292
		lea.l   (FighterFrame).w,a0                       ; $0a296
		move.b  #$31,(a0,d1.w)                            ; $0a29a
		jsr     (HofShow).l                               ; $0a2a0
		move.w  #$28,d1                                   ; $0a2a6
		jsr     (WaitFrames).w                            ; $0a2aa
		clr.w   d1                                        ; $0a2ae
		move.b  (ThirdPlace).w,d1                         ; $0a2b0
		lea.l   (FighterFrame).w,a0                       ; $0a2b4
		move.b  #$30,(a0,d1.w)                            ; $0a2b8
		jsr     (HofShow).l                               ; $0a2be
		move.w  #$64,d1                                   ; $0a2c4
		jsr     (WaitFrames).w                            ; $0a2c8
		clr.w   d2                                        ; $0a2cc
		move.b  (ThirdPlace).w,d2                         ; $0a2ce
		lea.l   (HumanControlled).w,a0                    ; $0a2d2
		clr.b   (a0,d2.w)                                 ; $0a2d6
		jsr     (DrawIconPlain).w                         ; $0a2da
		clr.w   d0                                        ; $0a2de
		clr.w   d1                                        ; $0a2e0
		clr.w   d2                                        ; $0a2e2
		nop                                               ; $0a2e4
GS4_HallOfFame_Loop3:
		move.b  (SlowTimer).w,d0                          ; $0a2e6
		cmpi.b  #$2,d0                                    ; $0a2ea
		blt.b   GS4_HallOfFame_Loop3                      ; $0a2ee
		clr.b   (AiInAttract).w                           ; $0a2f0
		clr.w   (BorderOn).w                              ; $0a2f4
		jsr     (RestoreFightArea).l                      ; $0a2f8
		jsr     (RestoreMessageBand).l                    ; $0a2fe
GS4_Done:
		move.b  #$8,(GameState).w                         ; $0a304
		clr.w   d0                                        ; $0a30a
		move.b  d0,(HumanControlled).w                    ; $0a30c
		move.b  d0,(HumanControlled+1).w                  ; $0a310
		move.b  d0,(HumanControlled+2).w                  ; $0a314
		move.b  d0,(AiInAttract).w                        ; $0a318
		clr.w   d2                                        ; $0a31c
		jsr     (DrawIconPlain).w                         ; $0a31e
		move.w  #$1,d2                                    ; $0a322
		jsr     (DrawIconPlain).w                         ; $0a326
		rts                                               ; $0a32a

;-----------------------------------------------------------------------------
; HofDemo - the table with a computer fight behind it: the list
; scrolls up from row 49 by itself; then the cursor keys Up and
; Down ($48/$50 in LastKey) scroll it by hand, until SlowTimer
; reaches 5
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame
HofDemo:
		move.w  #$2,d2                                    ; $0a32c
		clr.w   d0                                        ; $0a330
		clr.w   d1                                        ; $0a332
HofDemo_Loop:
		lea.l   (RequestedMove).w,a0                      ; $0a334
		clr.b   (a0,d2.w)                                 ; $0a338
		lea.l   (HitTaken).w,a0                           ; $0a33c
		clr.b   (a0,d2.w)                                 ; $0a340
		lea.l   (OnFloor).w,a0                            ; $0a344
		clr.b   (a0,d2.w)                                 ; $0a348
		jsr     (StartMove).l                             ; $0a34c
		move.b  #$57,d0                                   ; $0a352
		lea.l   (FighterFrame).w,a0                       ; $0a356
		move.b  d0,(a0,d2.w)                              ; $0a35a
		subq.b  #$1,d2                                    ; $0a35e
		bpl.b   HofDemo_Loop                              ; $0a360
		jsr     (Random).w                                ; $0a362
		andi.w  #$1,d0                                    ; $0a366
		move.b  d0,(HofDrawOrder).w                       ; $0a36a
		move.b  #$12,(FighterX).w                         ; $0a36e
		move.b  #$3f,(FighterFrame).w                     ; $0a374
		clr.b   (FighterFacing).w                         ; $0a37a
		move.b  #$a,(FramesElapsed).w                     ; $0a37e
		move.w  #$31,d0                                   ; $0a384
		move.b  d0,(HofTopRow).w                          ; $0a388
		clr.b   (FighterPoints).w                         ; $0a38c
		move.b  #$1,(FighterPoints+1).w                   ; $0a390
		move.b  #$1,(FighterPoints+2).w                   ; $0a396
		move.b  #$6,(AiTargetMode).w                      ; $0a39c
		move.b  #$2,(AiReactSkill).w                      ; $0a3a2
		move.b  #$5,(AiAggression).w                      ; $0a3a8
		jsr     (HofStart).l                              ; $0a3ae
		move.b  #$6,(FramesElapsed).w                     ; $0a3b4
HofDemo_Loop2:
		jsr     (FighterControlNoInput).w                 ; $0a3ba
		jsr     (HofFrame).l                              ; $0a3be
		tst.b   (HofTopRow).w                             ; $0a3c4
		beq.w   HofDemo_Wait                              ; $0a3c8
		cmpi.b  #$48,(LastKey).w                          ; $0a3cc
		beq.w   HofDemo_Wait                              ; $0a3d2
		cmpi.b  #$50,(LastKey).w                          ; $0a3d6
		beq.w   HofDemo_Wait                              ; $0a3dc
		subq.b  #$1,(HofTopRow).w                         ; $0a3e0
		cmpi.b  #$4,(SlowTimer).w                         ; $0a3e4
		blt.b   HofDemo_Loop2                             ; $0a3ea
HofDemo_Done:
		clr.b   (AiInAttract).w                           ; $0a3ec
		jsr     (RestoreFightArea).l                      ; $0a3f0
		jsr     (RestoreMessageBand).l                    ; $0a3f6
		rts                                               ; $0a3fc
HofDemo_Loop3:
		jsr     (FighterControlNoInput).w                 ; $0a3fe
		jsr     (HofFrame).l                              ; $0a402
		cmpi.b  #$48,(LastKey).w                          ; $0a408
		bne.w   HofDemo_KeyDown                           ; $0a40e
		tst.b   (HofTopRow).w                             ; $0a412
		beq.w   HofDemo_Wait                              ; $0a416
		subq.b  #$1,(HofTopRow).w                         ; $0a41a
HofDemo_KeyDown:
		cmpi.b  #$50,(LastKey).w                          ; $0a41e
		bne.w   HofDemo_Wait                              ; $0a424
		cmpi.b  #$31,(HofTopRow).w                        ; $0a428
		bge.w   HofDemo_Wait                              ; $0a42e
		addq.b  #$1,(HofTopRow).w                         ; $0a432
HofDemo_Wait:
		cmpi.b  #$5,(SlowTimer).w                         ; $0a436
		blt.b   HofDemo_Loop3                             ; $0a43c
		bra.b   HofDemo_Done                              ; $0a43e

;-----------------------------------------------------------------------------
; HofStart - no message, restore the fight area, then HofShow.
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame, HofDemo
HofStart:
		move.b  #$ff,(RequestedMessage).w                 ; $0a440
		jsr     (UpdateJudge).w                           ; $0a446
		jsr     (RestoreFightArea).l                      ; $0a44a

;-----------------------------------------------------------------------------
; HofShow - one frame of the hall of fame screen (AI in attract mode).
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame
HofShow:
		move.b  #$1,(AiInAttract).w                       ; $0a450
		clr.b   (SlowTimer).w                             ; $0a456
		andi.b  #$f,(FrameCounter).w                      ; $0a45a
		jsr     (HofFrame).l                              ; $0a460
		rts                                               ; $0a466

;-----------------------------------------------------------------------------
; HofFrame - restore the fight area, draw fighters 1 and 0, and the
; table; fighter 2 before the table or after it (HofDrawOrder).
;-----------------------------------------------------------------------------
; Called from HofDemo, HofShow
HofFrame:
		jsr     (ClearEraseList).l                        ; $0a468
		jsr     (RestoreFightAreaBack).l                  ; $0a46e
		move.b  #$1,(CurrentFighter).w                    ; $0a474
		jsr     (DrawCurrentFighter).l                    ; $0a47a
		move.b  #$0,(CurrentFighter).w                    ; $0a480
		jsr     (DrawCurrentFighter).l                    ; $0a486
		tst.b   (HofDrawOrder).w                          ; $0a48c
		bne.w   HofFrame_Draw                             ; $0a490
		move.b  #$2,(CurrentFighter).w                    ; $0a494
		jsr     (DrawCurrentFighter).l                    ; $0a49a
		jsr     (SlantShadows).l                          ; $0a4a0
		jsr     (DrawHofTable).l                          ; $0a4a6
		jsr     (WaitFrame).w                             ; $0a4ac
		rts                                               ; $0a4b0
HofFrame_Draw:
		jsr     (DrawHofTable).l                          ; $0a4b2
		move.b  #$2,(CurrentFighter).w                    ; $0a4b8
		jsr     (DrawCurrentFighter).l                    ; $0a4be
		jsr     (SlantShadows).l                          ; $0a4c4
		jsr     (WaitFrame).w                             ; $0a4ca
		rts                                               ; $0a4ce

;-----------------------------------------------------------------------------
; DrawEntryBorder - from VBlank while BorderOn: a ring of 8-frame
; animated sprites marching round the name-entry box
;-----------------------------------------------------------------------------
; Called from VBlank
DrawEntryBorder:
		tst.w   (BorderOn).w                              ; $0a4d0
		beq.w   DrawEntryBorder_Exit                      ; $0a4d4
		move.w  #$0,d0                                    ; $0a4d8
		move.w  #$50,d1                                   ; $0a4dc
		add.w   (BorderShift).w,d1                        ; $0a4e0
		move.w  #$78,d2                                   ; $0a4e4
		move.w  #$3,d6                                    ; $0a4e8
		movea.l (ScreenFront).w,a1                        ; $0a4ec
		suba.l  a5,a5                                     ; $0a4f0
		lea.l   (EraseSprite).l,a6                        ; $0a4f2
		clr.w   (BorderOffset).l                          ; $0a4f8
		jsr     (BorderSprites).l                         ; $0a4fe
		addq.w  #$2,(BorderShift).w                       ; $0a504
		andi.w  #$3f,(BorderShift).w                      ; $0a508
		bne.w   DrawEntryBorder_Draw                      ; $0a50e
		subq.w  #$1,(BorderPhase).w                       ; $0a512
DrawEntryBorder_Draw:
		andi.w  #$7,(BorderPhase).w                       ; $0a516
		lea.l   (DrawSprite).l,a6                         ; $0a51c
		clr.w   (BorderOffset).l                          ; $0a522
		jsr     (BorderSprites).l                         ; $0a528
DrawEntryBorder_Exit:
		rts                                               ; $0a52e

;-----------------------------------------------------------------------------
; BorderSprites - the moving border round the name entry: 4 sprites
; along the top, 2 down the right, 4 along the bottom, 2 up the
; left, shifted by BorderShift; a6 = the draw or erase routine.
;-----------------------------------------------------------------------------
; Called from DrawEntryBorder
BorderSprites:
		move.w  #$50,d1                                   ; $0a530
		add.w   (BorderShift).w,d1                        ; $0a534
		move.w  #$78,d2                                   ; $0a538
		move.w  #$3,d3                                    ; $0a53c
BorderSprites_Loop:
		jsr     (BorderSprite).l                          ; $0a540
		addi.w  #$40,d1                                   ; $0a546
		dbra    d3,BorderSprites_Loop                     ; $0a54a
		move.w  #$150,d1                                  ; $0a54e
		move.w  (BorderShift).w,d2                        ; $0a552
		lsr.w   #$1,d2                                    ; $0a556
		addi.w  #$78,d2                                   ; $0a558
		move.w  #$1,d3                                    ; $0a55c
BorderSprites_Loop2:
		jsr     (BorderSprite).l                          ; $0a560
		addi.w  #$20,d2                                   ; $0a566
		dbra    d3,BorderSprites_Loop2                    ; $0a56a
		move.w  #$b8,d2                                   ; $0a56e
		move.w  #$150,d1                                  ; $0a572
		sub.w   (BorderShift).w,d1                        ; $0a576
		move.w  #$3,d3                                    ; $0a57a
BorderSprites_Loop3:
		jsr     (BorderSprite).l                          ; $0a57e
		subi.w  #$40,d1                                   ; $0a584
		dbra    d3,BorderSprites_Loop3                    ; $0a588
		move.w  #$50,d1                                   ; $0a58c
		move.w  #$b8,d2                                   ; $0a590
		move.w  (BorderShift).w,d3                        ; $0a594
		lsr.w   #$1,d3                                    ; $0a598
		sub.w   d3,d2                                     ; $0a59a
		move.w  #$1,d3                                    ; $0a59c
BorderSprites_Loop4:
		jsr     (BorderSprite).l                          ; $0a5a0
		subi.w  #$20,d2                                   ; $0a5a6
		dbra    d3,BorderSprites_Loop4                    ; $0a5aa
		rts                                               ; $0a5ae
BorderOffset:
		dc.w	$0000                                        ; $0a5b0

;-----------------------------------------------------------------------------
; BorderSprite - one border sprite at d1, d2: frame (BorderPhase +
; BorderOffset) & 7, so neighbours differ; calls (a6).
;-----------------------------------------------------------------------------
; Called from BorderSprites
BorderSprite:
		movea.l #SpriteSheetPicture+$6040,a0              ; $0a5b2
		moveq   #0,d4                                     ; $0a5b8
		move.w  (BorderPhase).w,d4                        ; $0a5ba
		add.w   (BorderOffset).l,d4                       ; $0a5be
		andi.w  #$7,d4                                    ; $0a5c4
		add.w   d4,d4                                     ; $0a5c8
		adda.l  d4,a0                                     ; $0a5ca
		jsr     (a6)                                      ; $0a5cc
		addq.w  #$1,(BorderOffset).l                      ; $0a5ce
		rts                                               ; $0a5d4

;-----------------------------------------------------------------------------
; DrawCharBoth - DrawCharAt on both screens.
;-----------------------------------------------------------------------------
; Called from EnterName
DrawCharBoth:
		movem.l d0-d7/a0-a3,-(a7)                         ; $0a5d6
		movea.l #$78000,a0                                ; $0a5da
		movea.l #$70000,a1                                ; $0a5e0
		bra.b   DrawCharAt_Go                             ; $0a5e6

;-----------------------------------------------------------------------------
; DrawCharAt - d0 = font code (ASCII - $30), d2 = column, at
; CharBase on the back screen in CharColour, with a dark outline
; (masked by TextPlaneMask). DrawCharBoth writes both screens.
;-----------------------------------------------------------------------------
; Called from ShowCodeMessage, DrawHofHeader, DrawHofTable, PrintBCD, PrintBeltName
DrawCharAt:
		movem.l d0-d7/a0-a3,-(a7)                         ; $0a5e8
		movea.l (ScreenBack).w,a0                         ; $0a5ec
		movea.l (ScreenBack).w,a1                         ; $0a5f0
DrawCharAt_Go:
		andi.w  #$ff,d2                                   ; $0a5f4
		add.w   (CharBase).w,d2                           ; $0a5f8
		move.w  d2,d1                                     ; $0a5fc
		clr.l   d2                                        ; $0a5fe
		andi.w  #$3ff,d1                                  ; $0a600
		andi.w  #$3f,d0                                   ; $0a604
		move.w  d1,d2                                     ; $0a608
		move.w  d1,d3                                     ; $0a60a
		divu.w  #$28,d2                                   ; $0a60c
		move.l  d2,d4                                     ; $0a610
		swap    d4                                        ; $0a612
		mulu.w  #$500,d2                                  ; $0a614
		andi.w  #$3f,d4                                   ; $0a618
		add.w   d4,d2                                     ; $0a61c
		adda.w  d2,a0                                     ; $0a61e
		adda.w  d2,a1                                     ; $0a620
		adda.w  (TextLineBytes).w,a0                      ; $0a622
		adda.w  (TextLineBytes).w,a1                      ; $0a626
		mulu.w  #$5,d0                                    ; $0a62a
		lea.l   (Font).l,a2                               ; $0a62e
		adda.w  d0,a2                                     ; $0a634
		move.b  (CharColour).w,d4                         ; $0a636
		andi.w  #$f,d4                                    ; $0a63a
		lsl.w   #$3,d4                                    ; $0a63e
		lea.l   (TextColourTable).l,a3                    ; $0a640
		movem.w (a3,d4.w),d4-d7                           ; $0a646
		move.w  #$4,(CharLinesLeft).w                     ; $0a64c
		clr.w   d0                                        ; $0a652
DrawCharAt_Loop:
		move.b  (a2),d0                                   ; $0a654
		move.w  d0,d1                                     ; $0a656
		lsr.w   #$1,d1                                    ; $0a658
		move.w  d1,d3                                     ; $0a65a
		move.w  d0,d1                                     ; $0a65c
		lsl.w   #$1,d1                                    ; $0a65e
		or.w    d1,d3                                     ; $0a660
		or.w    d0,d3                                     ; $0a662
		eor.w   d0,d3                                     ; $0a664
		and.w   (TextPlaneMask).w,d3                      ; $0a666
		move.b  (a2),d0                                   ; $0a66a
		move.b  d0,d1                                     ; $0a66c
		not.w   d1                                        ; $0a66e
		and.b   (a0),d1                                   ; $0a670
		and.w   d4,d0                                     ; $0a672
		or.w    d0,d1                                     ; $0a674
		or.w    d3,d1                                     ; $0a676
		move.b  d1,(a0)                                   ; $0a678
		move.b  d1,(a1)                                   ; $0a67a
		move.b  (a2),d0                                   ; $0a67c
		move.b  d0,d1                                     ; $0a67e
		not.w   d1                                        ; $0a680
		and.b   $28(a0),d1                                ; $0a682
		and.w   d5,d0                                     ; $0a686
		or.w    d0,d1                                     ; $0a688
		or.w    d3,d1                                     ; $0a68a
		move.b  d1,$28(a0)                                ; $0a68c
		move.b  d1,$28(a1)                                ; $0a690
		move.b  (a2),d0                                   ; $0a694
		move.b  d0,d1                                     ; $0a696
		not.w   d1                                        ; $0a698
		and.b   $50(a0),d1                                ; $0a69a
		and.w   d6,d0                                     ; $0a69e
		or.w    d0,d1                                     ; $0a6a0
		or.w    d3,d1                                     ; $0a6a2
		move.b  d1,$50(a0)                                ; $0a6a4
		move.b  d1,$50(a1)                                ; $0a6a8
		move.b  (a2),d0                                   ; $0a6ac
		move.b  d0,d1                                     ; $0a6ae
		not.w   d1                                        ; $0a6b0
		and.b   $78(a0),d1                                ; $0a6b2
		and.w   d7,d0                                     ; $0a6b6
		or.w    d0,d1                                     ; $0a6b8
		or.w    d3,d1                                     ; $0a6ba
		move.b  d1,$78(a0)                                ; $0a6bc
		move.b  d1,$78(a1)                                ; $0a6c0
		lea.l   $1(a2),a2                                 ; $0a6c4
		lea.l   $a0(a0),a0                                ; $0a6c8
		lea.l   $a0(a1),a1                                ; $0a6cc
		subq.w  #$1,(CharLinesLeft).w                     ; $0a6d0
		bpl.w   DrawCharAt_Loop                           ; $0a6d4
		movem.l (a7)+,d0-d7/a0-a3                         ; $0a6d8
		rts                                               ; $0a6dc

;-----------------------------------------------------------------------------
; EntryRowPos - screen offsets of the name-entry rows.
;-----------------------------------------------------------------------------
EntryRowPos:
		dc.w	$02b8,$02e0,$0308,$0330,$0358,$0380          ; $0a6de

;-----------------------------------------------------------------------------
; EnterName - three initials with the player's joystick
; (ReadEntryJoystick): left/right step through EntryChar $10-$2A
; ("@" = space, A-Z; repeat every 5 frames), fire (on release)
; takes the letter. The cursor flashes. Ends after 3 letters or
; when SlowTimer reaches 10 (about 51 s); EntryName goes into
; HofInitial1-3 of entry HofNewPos.
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame
EnterName:
		clr.w   d0                                        ; $0a6ea
		clr.w   d1                                        ; $0a6ec
		clr.w   d2                                        ; $0a6ee
		clr.b   (SlowTimer).w                             ; $0a6f0
		clr.b   (EntryRepeat).w                           ; $0a6f4
		clr.b   (EntryLetter).w                           ; $0a6f8
		move.b  #$c,(EntryName).w                         ; $0a6fc
		move.b  #$c,(EntryName+1).w                       ; $0a702
		move.b  #$c,(EntryName+2).w                       ; $0a708
		jsr     (ReadEntryJoystick).l                     ; $0a70e
		move.b  (EntryFire).w,(EntryFireWas).w            ; $0a714
		move.b  #$11,(EntryChar).w                        ; $0a71a
		move.b  (HofEntryRow).w,d0                        ; $0a720
		asl.w   #$1,d0                                    ; $0a724
		move.w  d0,d2                                     ; $0a726
		lea.l   (EntryRowPos).l,a0                        ; $0a728
		move.w  (a0,d2.w),(CharBase).w                    ; $0a72e
EnterName_Frame:
		move.b  (SlowTimer).w,d0                          ; $0a734
		cmpi.b  #$a,d0                                    ; $0a738
		bge.w   EnterName_Show                            ; $0a73c
		jsr     (ReadEntryJoystick).l                     ; $0a740
		move.b  (EntryFire).w,d0                          ; $0a746
		bne.w   EnterName_Fire                            ; $0a74a
		move.b  (EntryFireWas).w,d0                       ; $0a74e
		bne.w   EnterName_Accept                          ; $0a752
		jmp     (EnterName_Blink).l                       ; $0a756
EnterName_Fire:
		move.b  #$1,(EntryFireWas).w                      ; $0a75c
		move.b  (EntryRepeat).w,d0                        ; $0a762
		cmpi.b  #$5,d0                                    ; $0a766
		blt.w   EnterName_Blink                           ; $0a76a
		clr.b   (EntryRepeat).w                           ; $0a76e
		move.b  (EntryJoy).w,d0                           ; $0a772
		andi.w  #$4,d0                                    ; $0a776
		bne.w   EnterName_Joystick                        ; $0a77a
		move.b  #$f,(CharColour).w                        ; $0a77e
		clr.w   d2                                        ; $0a784
		move.b  (EntryLetter).w,d2                        ; $0a786
		move.b  (EntryChar).w,d0                          ; $0a78a
		jsr     (DrawCharBoth).l                          ; $0a78e
		subq.b  #$1,(EntryChar).w                         ; $0a794
		clr.w   d0                                        ; $0a798
		move.b  (EntryChar).w,d0                          ; $0a79a
		cmpi.w  #$10,d0                                   ; $0a79e
		bge.w   EnterName_SetChar                         ; $0a7a2
		move.w  #$2a,d0                                   ; $0a7a6
		jmp     (EnterName_SetChar).l                     ; $0a7aa
EnterName_Joystick:
		move.b  (EntryJoy).w,d0                           ; $0a7b0
		andi.w  #$8,d0                                    ; $0a7b4
		bne.w   EnterName_Blink                           ; $0a7b8
		move.b  #$f,(CharColour).w                        ; $0a7bc
		clr.w   d2                                        ; $0a7c2
		move.b  (EntryLetter).w,d2                        ; $0a7c4
		move.b  (EntryChar).w,d0                          ; $0a7c8
		jsr     (DrawCharBoth).l                          ; $0a7cc
		addq.b  #$1,(EntryChar).w                         ; $0a7d2
		clr.w   d0                                        ; $0a7d6
		move.b  (EntryChar).w,d0                          ; $0a7d8
		cmpi.w  #$2b,d0                                   ; $0a7dc
		blt.w   EnterName_SetChar                         ; $0a7e0
		move.b  #$10,d0                                   ; $0a7e4
EnterName_SetChar:
		move.b  d0,(EntryChar).w                          ; $0a7e8
EnterName_Blink:
		move.b  #$4,d1                                    ; $0a7ec
		move.b  (FrameCounter).w,d0                       ; $0a7f0
		andi.w  #$1f,d0                                   ; $0a7f4
		cmpi.w  #$18,d0                                   ; $0a7f8
		blt.w   EnterName_Colour                          ; $0a7fc
		move.b  #$8,d1                                    ; $0a800
EnterName_Colour:
		move.b  d1,(CharColour).w                         ; $0a804
		move.b  (EntryChar).w,d0                          ; $0a808
		clr.w   d2                                        ; $0a80c
		move.b  (EntryLetter).w,d2                        ; $0a80e
		jsr     (DrawCharBoth).l                          ; $0a812
		move.w  #$1,d1                                    ; $0a818
		jsr     (WaitFrames).w                            ; $0a81c
		jmp     (EnterName_Frame).l                       ; $0a820
EnterName_Accept:
		move.b  #$4,(CharColour).w                        ; $0a826
		clr.b   (EntryFireWas).w                          ; $0a82c
		move.b  (EntryLetter).w,d2                        ; $0a830
		move.b  (EntryChar).w,d0                          ; $0a834
		jsr     (DrawCharBoth).l                          ; $0a838
		clr.w   d2                                        ; $0a83e
		move.b  (EntryLetter).w,d2                        ; $0a840
		lea.l   (EntryName).w,a0                          ; $0a844
		move.b  (EntryChar).w,(a0,d2.w)                   ; $0a848
		move.b  #$11,(EntryChar).w                        ; $0a84e
		clr.b   (EntryRepeat).w                           ; $0a854
		move.b  (FrameCounter).w,d0                       ; $0a858
		andi.w  #$7,d0                                    ; $0a85c
		move.b  d0,(FrameCounter).w                       ; $0a860
		move.b  (EntryLetter).w,d0                        ; $0a864
		cmpi.b  #$2,d0                                    ; $0a868
		bge.w   EnterName_Show                            ; $0a86c
		addq.b  #$1,(EntryLetter).w                       ; $0a870
		andi.b  #$3,(SlowTimer).w                         ; $0a874
		jmp     (EnterName_Blink).l                       ; $0a87a
EnterName_Show:
		move.b  #$9,(CharColour).w                        ; $0a880
		move.b  (EntryLetter).w,d2                        ; $0a886
		move.b  (EntryChar).w,d0                          ; $0a88a
		jsr     (DrawCharBoth).l                          ; $0a88e
		move.b  (HofNewPos).w,d1                          ; $0a894
		lea.l   (EntryName).w,a0                          ; $0a898
		clr.w   d2                                        ; $0a89c
		lea.l   (HofInitial1).w,a1                        ; $0a89e
		move.b  (a0),(a1,d1.w)                            ; $0a8a2
		lea.l   (HofInitial2).w,a1                        ; $0a8a6
		move.b  $1(a0),(a1,d1.w)                          ; $0a8aa
		lea.l   (HofInitial3).w,a1                        ; $0a8b0
		move.b  $2(a0),(a1,d1.w)                          ; $0a8b4
		rts                                               ; $0a8ba

;-----------------------------------------------------------------------------
; ReadEntryJoystick - HofPlayer's joystick: EntryJoy = directions,
; EntryFire = fire.
;-----------------------------------------------------------------------------
; Called from EnterName
ReadEntryJoystick:
		lea.l   (Joy1State).w,a0                          ; $0a8bc
		clr.w   d2                                        ; $0a8c0
		move.b  (HofPlayer).w,d2                          ; $0a8c2
		move.b  (a0,d2.w),d0                              ; $0a8c6
		move.w  d0,d3                                     ; $0a8ca
		andi.w  #$f,d3                                    ; $0a8cc
		move.b  d3,(EntryJoy).w                           ; $0a8d0
		lsr.w   #$4,d0                                    ; $0a8d4
		andi.w  #$1,d0                                    ; $0a8d6
		eori.w  #$1,d0                                    ; $0a8da
		move.b  d0,(EntryFire).w                          ; $0a8de
		rts                                               ; $0a8e2

;-----------------------------------------------------------------------------
; PrintBeltNameAt - PrintBeltName with registers saved (ShowCodeMessage).
;-----------------------------------------------------------------------------
; Called from ShowCodeMessage
PrintBeltNameAt:
		movem.l d0-d4/a0-a2,-(a7)                         ; $0a8e4
		bra.w   PrintBeltName_Go                          ; $0a8e8

;-----------------------------------------------------------------------------
; PrintBeltName - d7 = score (BCD hundreds): the 8-character belt
; name from BeltNames (German: BeltNamesGerman) by BeltFromScore
;-----------------------------------------------------------------------------
; Called from DrawHofTable
PrintBeltName:
		movem.l d0-d4/a0-a2,-(a7)                         ; $0a8ec
		move.w  #$c,d2                                    ; $0a8f0
		move.w  #$0,(TextLineBytes).w                     ; $0a8f4
PrintBeltName_Go:
		jsr     (BeltFromScore).l                         ; $0a8fa
		mulu.w  #$8,d1                                    ; $0a900
		move.w  #$7,d4                                    ; $0a904
PrintBeltName_Loop:
		lea.l   (BeltNames).l,a0                          ; $0a908
		tst.w   (Language).w                              ; $0a90e
		beq.w   PrintBeltName_Chars                       ; $0a912
		lea.l   (BeltNamesGerman).l,a0                    ; $0a916
PrintBeltName_Chars:
		move.b  (a0,d1.w),d0                              ; $0a91c
		subi.b  #$30,d0                                   ; $0a920
		jsr     (DrawCharAt).l                            ; $0a924
		addq.b  #$1,d1                                    ; $0a92a
		addq.b  #$1,d2                                    ; $0a92c
		dbra    d4,PrintBeltName_Loop                     ; $0a92e
		movem.l (a7)+,d0-d4/a0-a2                         ; $0a932
		rts                                               ; $0a936

;-----------------------------------------------------------------------------
; SetBeltColours - each human fighter's belt colour follows his
; score: BeltColoursP1/P2[BeltFromScore]; red ($C00) for a
; computer fighter, default colours in state 6
;-----------------------------------------------------------------------------
; Called from ClearGameVariables, GS3_BoutOver, SwapScreens
SetBeltColours:
		move.w  #$cc0,(BeltColourBlue).w                  ; $0a938
		cmpi.b  #$6,(GameState).w                         ; $0a93e
		bne.w   SetBeltColours_White                      ; $0a944
		move.w  #$c00,(BeltColourWhite).w                 ; $0a948
		move.w  #$e6e,(BeltColourRed).w                   ; $0a94e
		bra.w   SetBeltColours_Exit                       ; $0a954
SetBeltColours_White:
		tst.b   (HumanControlled).w                       ; $0a958
		bne.w   SetBeltColours_WhiteScore                 ; $0a95c
		move.w  #$c00,(BeltColourWhite).w                 ; $0a960
		bra.w   SetBeltColours_Red                        ; $0a966
SetBeltColours_WhiteScore:
		clr.l   d7                                        ; $0a96a
		move.b  (PlayerScores).w,d7                       ; $0a96c
		lsl.w   #$8,d7                                    ; $0a970
		move.b  (PlayerScores+1).w,d7                     ; $0a972
		jsr     (BeltFromScore).l                         ; $0a976
		lsl.w   #$1,d1                                    ; $0a97c
		lea.l   (BeltColoursP1).l,a0                      ; $0a97e
		move.w  (a0,d1.w),(BeltColourWhite).w             ; $0a984
SetBeltColours_Red:
		tst.b   (HumanControlled+1).w                     ; $0a98a
		bne.w   SetBeltColours_RedScore                   ; $0a98e
		move.w  #$e6e,(BeltColourRed).w                   ; $0a992
		bra.w   SetBeltColours_Exit                       ; $0a998
SetBeltColours_RedScore:
		move.b  (PlayerScores+3).w,d7                     ; $0a99c
		lsl.w   #$8,d7                                    ; $0a9a0
		move.b  (PlayerScores+4).w,d7                     ; $0a9a2
		jsr     (BeltFromScore).l                         ; $0a9a6
		lsl.w   #$1,d1                                    ; $0a9ac
		lea.l   (BeltColoursP2).l,a0                      ; $0a9ae
		move.w  (a0,d1.w),(BeltColourRed).w               ; $0a9b4
SetBeltColours_Exit:
		rts                                               ; $0a9ba

;-----------------------------------------------------------------------------
; BeltFromScore - d7 = score in BCD hundreds; d1 = number of
; BeltThresholds it reaches (0 = WHITE 1 ... 23 = MEGAHERO)
;-----------------------------------------------------------------------------
; Called from PrintBeltName, SetBeltColours
BeltFromScore:
		movem.l d0/a0,-(a7)                               ; $0a9bc
		clr.w   d0                                        ; $0a9c0
		clr.w   d1                                        ; $0a9c2
		lea.l   (BeltThresholds).l,a0                     ; $0a9c4
BeltFromScore_Loop:
		move.w  (a0,d1.w),d0                              ; $0a9ca
		cmp.w   d0,d7                                     ; $0a9ce
		blt.w   BeltFromScore_Found                       ; $0a9d0
		addq.w  #$2,d1                                    ; $0a9d4
		cmpi.w  #$2e,d1                                   ; $0a9d6
		blt.b   BeltFromScore_Loop                        ; $0a9da
BeltFromScore_Found:
		lsr.w   #$1,d1                                    ; $0a9dc
		movem.l (a7)+,d0/a0                               ; $0a9de
		rts                                               ; $0a9e2

;-----------------------------------------------------------------------------
; BeltThresholds - 23 BCD scores in hundreds ($0060 = 6,000 ...
; $1250 = 125,000); BeltNames - 24 names, 8 characters each
;-----------------------------------------------------------------------------
BeltThresholds:
		dc.b	$00,$60,$00,$75,$01,$00,$01,$20,$01,$50,$01,$80,$02,$00,$02,$40	; $0a9e4
		dc.b	$02,$60,$03,$00,$03,$40,$03,$80,$04,$30,$04,$70,$05,$00,$05,$50	; $0a9f4
		dc.b	$06,$00,$06,$75,$07,$50,$08,$50,$09,$25,$10,$00,$12,$50	; $0aa04
BeltNames:
		dc.b	"WHITE<<1WHITE<<2WHITE<<3YELLOW<1"           ; $0aa12
		dc.b	"YELLOW<2YELLOW<3GREEN<<1GREEN<<2"           ; $0aa32
		dc.b	"GREEN<<3PURPLE<1PURPLE<2PURPLE<3"           ; $0aa52
		dc.b	"BROWN<<1BROWN<<2BROWN<<3BLACK<<1"           ; $0aa72
		dc.b	"BLACK<<2BLACK<<3BLACK<<4BLACK<<5"           ; $0aa92
		dc.b	"BLACK<<6BLACK<<7BLACK<<8MEGAHERO"           ; $0aab2
BeltColoursP1:
		dc.b	$0e,$ee,$0e,$ee,$0e,$ee,$0e,$e0,$0e,$e0,$0e,$e0,$06,$e6,$06,$e6	; $0aad2
		dc.b	$06,$e6,$0a,$0a,$0a,$0a,$0a,$0a,$0a,$40,$0a,$40,$0a,$40,$00,$00	; $0aae2
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0aaf2
BeltColoursP2:
		dc.b	$0c,$cc,$0c,$cc,$0c,$cc,$0c,$c0,$0c,$c0,$0c,$c0,$00,$c0,$00,$c0	; $0ab02
		dc.b	$00,$c0,$0e,$0e,$0e,$0e,$0e,$0e,$0e,$86,$0e,$86,$0e,$86,$00,$00	; $0ab12
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0ab22
HofHeader:
		dc.b	"POS@@NAME@@@BELT@@@@@SCORE@@"               ; $0ab32

;-----------------------------------------------------------------------------
; DrawHofHeader - the 27-character table heading in colour 4
; (German if set); "@" is a gap.
;-----------------------------------------------------------------------------
; Called from DrawHofTable
DrawHofHeader:
		clr.w   d2                                        ; $0ab4e
		clr.w   (TextLineBytes).w                         ; $0ab50
		move.w  #$28a,(CharBase).w                        ; $0ab54
		move.b  #$4,(CharColour).w                        ; $0ab5a
DrawHofHeader_Loop:
		lea.l   (HofHeader).l,a0                          ; $0ab60
		tst.w   (Language).w                              ; $0ab66
		beq.w   DrawHofHeader_Char                        ; $0ab6a
		lea.l   (HofHeaderGerman).l,a0                    ; $0ab6e
DrawHofHeader_Char:
		move.b  (a0,d2.w),d0                              ; $0ab74
		cmpi.b  #$40,d0                                   ; $0ab78
		beq.w   DrawHofHeader_Next                        ; $0ab7c
		subi.b  #$30,d0                                   ; $0ab80
		jsr     (DrawCharAt).l                            ; $0ab84
DrawHofHeader_Next:
		addq.b  #$1,d2                                    ; $0ab8a
		cmpi.b  #$1b,d2                                   ; $0ab8c
		blt.b   DrawHofHeader_Loop                        ; $0ab90
		rts                                               ; $0ab92

;-----------------------------------------------------------------------------
; DrawHofTable - header, then 6 rows from HofTopRow: position
; (BCD), initials, belt name, score + "00"
;-----------------------------------------------------------------------------
; Called from HofFrame
DrawHofTable:
		move.w  #$ffff,(TextPlaneMask).w                  ; $0ab94
		clr.w   d0                                        ; $0ab9a
		clr.w   d1                                        ; $0ab9c
		clr.w   d2                                        ; $0ab9e
		clr.w   (TextLineBytes).w                         ; $0aba0
		jsr     (DrawHofHeader).l                         ; $0aba4
		move.b  #$9,(CharColour).w                        ; $0abaa
		move.w  #$2b1,(CharBase).w                        ; $0abb0
		clr.w   d1                                        ; $0abb6
		move.b  d1,(HitBand).w                            ; $0abb8
		move.b  (HofTopRow).w,(HofRowEntry).w             ; $0abbc
		clr.w   d0                                        ; $0abc2
		move.b  (HofTopRow).w,d2                          ; $0abc4
DrawHofTable_Loop:
		beq.w   DrawHofTable_Row                          ; $0abc8
		move.w  #$1,d3                                    ; $0abcc
		abcd.b  d3,d0                                     ; $0abd0
		subq.b  #$1,d2                                    ; $0abd2
		jmp     (DrawHofTable_Loop).l                     ; $0abd4
DrawHofTable_Row:
		move.b  d0,(ScratchC).w                           ; $0abda
DrawHofTable_Loop2:
		move.b  (ScratchC).w,d0                           ; $0abde
		move.w  #$1,d3                                    ; $0abe2
		abcd.b  d3,d0                                     ; $0abe6
		move.w  #$1,d2                                    ; $0abe8
		move.w  #$10,d1                                   ; $0abec
		move.b  d1,(ScratchA).w                           ; $0abf0
		jsr     (PrintBCD).l                              ; $0abf4
		move.w  #$7,d2                                    ; $0abfa
		move.b  (HofRowEntry).w,d1                        ; $0abfe
		lea.l   (HofInitial1).w,a0                        ; $0ac02
		move.b  (a0,d1.w),d0                              ; $0ac06
		jsr     (DrawCharAt).l                            ; $0ac0a
		addq.b  #$1,d2                                    ; $0ac10
		lea.l   (HofInitial2).w,a0                        ; $0ac12
		move.b  (a0,d1.w),d0                              ; $0ac16
		jsr     (DrawCharAt).l                            ; $0ac1a
		addq.b  #$1,d2                                    ; $0ac20
		lea.l   (HofInitial3).w,a0                        ; $0ac22
		move.b  (a0,d1.w),d0                              ; $0ac26
		jsr     (DrawCharAt).l                            ; $0ac2a
		clr.w   d7                                        ; $0ac30
		lea.l   (HofScoreHigh).w,a0                       ; $0ac32
		move.b  (a0,d1.w),d7                              ; $0ac36
		lsl.w   #$8,d7                                    ; $0ac3a
		move.b  $33(a0,d1.w),d7                           ; $0ac3c
		jsr     (PrintBeltName).l                         ; $0ac40
		move.w  #$10,d0                                   ; $0ac46
		move.b  d0,(ScratchA).w                           ; $0ac4a
		move.b  (HofRowEntry).w,d1                        ; $0ac4e
		move.w  #$15,d2                                   ; $0ac52
		lea.l   (HofScoreHigh).w,a0                       ; $0ac56
		move.b  (a0,d1.w),d0                              ; $0ac5a
		jsr     (PrintBCD).l                              ; $0ac5e
		lea.l   (HofScoreLow).w,a0                        ; $0ac64
		move.b  (a0,d1.w),d0                              ; $0ac68
		jsr     (PrintBCD).l                              ; $0ac6c
		clr.w   d0                                        ; $0ac72
		jsr     (PrintBCD).l                              ; $0ac74
		subq.b  #$1,d2                                    ; $0ac7a
		move.w  #$0,d0                                    ; $0ac7c
		jsr     (DrawCharAt).l                            ; $0ac80
		addq.b  #$1,d2                                    ; $0ac86
		addi.w  #$28,(CharBase).w                         ; $0ac88
		addq.b  #$1,(HitBand).w                           ; $0ac8e
		addq.b  #$1,(HofRowEntry).w                       ; $0ac92
		move.b  (ScratchC).w,d0                           ; $0ac96
		move.w  #$1,d3                                    ; $0ac9a
		abcd.b  d3,d0                                     ; $0ac9e
		move.b  d0,(ScratchC).w                           ; $0aca0
		cmpi.b  #$50,d0                                   ; $0aca4
		bge.w   DrawHofTable_Exit                         ; $0aca8
		move.b  (HitBand).w,d1                            ; $0acac
		cmpi.b  #$6,d1                                    ; $0acb0
		blt.w   DrawHofTable_Loop2                        ; $0acb4
DrawHofTable_Exit:
		rts                                               ; $0acb8

;-----------------------------------------------------------------------------
; PrintBCD - two BCD digits at column d2; a leading 0 prints as
; ScratchA (the pad character) until a non-zero digit
;-----------------------------------------------------------------------------
; Called from DrawHofTable
PrintBCD:
		move.b  d0,(ScratchB).w                           ; $0acba
		andi.w  #$f0,d0                                   ; $0acbe
		bne.w   PrintBCD_High                             ; $0acc2
		move.b  (ScratchA).w,d0                           ; $0acc6
		jmp     (PrintBCD_HighDigit).l                    ; $0acca
PrintBCD_High:
		move.b  #$0,(ScratchA).w                          ; $0acd0
		move.b  (ScratchB).w,d0                           ; $0acd6
		andi.w  #$f0,d0                                   ; $0acda
		lsr.b   #$4,d0                                    ; $0acde
PrintBCD_HighDigit:
		jsr     (DrawCharAt).l                            ; $0ace0
		addq.b  #$1,d2                                    ; $0ace6
		move.b  (ScratchB).w,d0                           ; $0ace8
		andi.w  #$f,d0                                    ; $0acec
		bne.w   PrintBCD_Low                              ; $0acf0
		move.b  (ScratchA).w,d0                           ; $0acf4
		jmp     (PrintBCD_LowDigit).l                     ; $0acf8
PrintBCD_Low:
		move.b  #$0,(ScratchA).w                          ; $0acfe
		move.b  (ScratchB).w,d0                           ; $0ad04
		andi.w  #$f,d0                                    ; $0ad08
PrintBCD_LowDigit:
		jsr     (DrawCharAt).l                            ; $0ad0c
		addq.b  #$1,d2                                    ; $0ad12
		rts                                               ; $0ad14

;-----------------------------------------------------------------------------
; SortHof - bubble sort of the 51 entries, highest score first;
; CompareHof compares two entries (high then low byte), SwapHof
; swaps all six arrays (stride $33)
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame
SortHof:
		move.b  #$32,(SortPasses).w                       ; $0ad16
		clr.w   d1                                        ; $0ad1c
		clr.w   d2                                        ; $0ad1e
SortHof_Loop:
		clr.w   d0                                        ; $0ad20
		move.b  d0,(HitBand).w                            ; $0ad22
SortHof_Loop2:
		move.b  (HitBand).w,d1                            ; $0ad26
		move.w  d1,d2                                     ; $0ad2a
		addq.w  #$1,d2                                    ; $0ad2c
		jsr     (CompareHof).l                            ; $0ad2e
		bge.w   SortHof_NoSwap                            ; $0ad34
		jsr     (SwapHof).l                               ; $0ad38
SortHof_NoSwap:
		addq.b  #$1,(HitBand).w                           ; $0ad3e
		move.b  (HitBand).w,d0                            ; $0ad42
		cmp.b   (SortPasses).w,d0                         ; $0ad46
		blt.b   SortHof_Loop2                             ; $0ad4a
		subq.b  #$1,(SortPasses).w                        ; $0ad4c
		bne.b   SortHof_Loop                              ; $0ad50
		rts                                               ; $0ad52

;-----------------------------------------------------------------------------
; CompareHof - compare hall of fame entries d1 and d2 (high byte, then
; low byte of the score); result in the flags.
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame, SortHof
CompareHof:
		lea.l   (HofScoreHigh).w,a0                       ; $0ad54
		clr.w   d0                                        ; $0ad58
		clr.w   d3                                        ; $0ad5a
		move.b  (a0,d1.w),d0                              ; $0ad5c
		move.b  (a0,d2.w),d3                              ; $0ad60
		cmp.w   d3,d0                                     ; $0ad64
		blt.w   CompareHof_Exit                           ; $0ad66
		bne.w   CompareHof_Exit                           ; $0ad6a
		lea.l   (HofScoreLow).w,a0                        ; $0ad6e
		move.b  (a0,d1.w),d0                              ; $0ad72
		move.b  (a0,d2.w),d3                              ; $0ad76
		cmp.w   d3,d0                                     ; $0ad7a
CompareHof_Exit:
		rts                                               ; $0ad7c

;-----------------------------------------------------------------------------
; SwapHof - swap entries d1 and d2 in all six $33-byte tables.
;-----------------------------------------------------------------------------
; Called from SortHof
SwapHof:
		movem.l d0-d3/a0-a3,-(a7)                         ; $0ad7e
		move.b  #$6,(ScratchA).w                          ; $0ad82
SwapHof_Loop:
		lea.l   (HofScoreHigh).w,a0                       ; $0ad88
		move.b  (a0,d1.w),d3                              ; $0ad8c
		move.b  (a0,d2.w),(a0,d1.w)                       ; $0ad90
		move.b  d3,(a0,d2.w)                              ; $0ad96
		addi.w  #$33,d2                                   ; $0ad9a
		addi.w  #$33,d1                                   ; $0ad9e
		subq.b  #$1,(ScratchA).w                          ; $0ada2
		bne.b   SwapHof_Loop                              ; $0ada6
		movem.l (a7)+,d0-d3/a0-a3                         ; $0ada8
		rts                                               ; $0adac
