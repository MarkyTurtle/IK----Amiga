; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; State 7: bonus round - bombs
; $0c5ac-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; GS7_BonusBombs - bonus round: bombs (see docs/BONUS.md)
; Each human player in turn fights normally (ReadPlayerInput,
; AnimateFighter) while bombs drop in (DropBomb). A bomb landed
; lights its fuse; kicked (KickBomb) it flies away for 100.
; Otherwise it explodes into fragments; one hitting the fighter
; knocks him down and ends the turn. 32 bombs survived: bonus
; 5000. Runs at GameSpeed 1 with colour 1 red ($E00).
;-----------------------------------------------------------------------------
; Called from MainLoop
GS7_BonusBombs:
		clr.w   d0                                        ; $0c5ac
		clr.w   d1                                        ; $0c5ae
		clr.w   d2                                        ; $0c5b0
		move.b  (GameSpeed).w,d0                          ; $0c5b2
		move.w  d0,-(a7)                                  ; $0c5b6
		clr.b   (BombsRunning).w                          ; $0c5b8
		clr.b   (BonusObjectsOn).w                        ; $0c5bc
		jsr     (BombsSetup).l                            ; $0c5c0
		jsr     (ClearHitMasks).l                         ; $0c5c6
		move.w  #$e00,(FightColour1).w                    ; $0c5cc
		move.w  #$1,(RecordFighterMask).l                 ; $0c5d2
		move.w  #$1,(RecordSpriteMask).l                  ; $0c5da
		move.b  #$1,(BonusPlayer).w                       ; $0c5e2
		move.b  #$1,(CurrentFighter).w                    ; $0c5e8
		clr.b   (HitTaken).w                              ; $0c5ee
		clr.b   (HitTaken+1).w                            ; $0c5f2
		clr.b   (HitTaken+2).w                            ; $0c5f6
		lea.l   (ObjScreenPtr).w,a0                       ; $0c5fa
		lea.l   (ObjShadowPtr).w,a1                       ; $0c5fe
		move.w  #$9,d7                                    ; $0c602
GS7_BonusBombs_Loop:
		clr.l   (a0)+                                     ; $0c606
		clr.l   (a1)+                                     ; $0c608
		dbra    d7,GS7_BonusBombs_Loop                    ; $0c60a
GS7_NextPlayer:
		clr.w   d2                                        ; $0c60e
		move.b  (BonusPlayer).w,d2                        ; $0c610
		lea.l   (HumanControlled).w,a0                    ; $0c614
		move.b  (a0,d2.w),d0                              ; $0c618
		beq.w   GS7_TurnOver                              ; $0c61c
		move.b  #$0,d0                                    ; $0c620
		jsr     (StartMove).l                             ; $0c624
		lea.l   (PlayerIconFlash).w,a0                    ; $0c62a
		move.b  #$14,(a0,d2.w)                            ; $0c62e
		move.w  #$9,d1                                    ; $0c634
		jsr     (ClearObjects).l                          ; $0c638
		clr.b   (BonusObjectsOn).w                        ; $0c63e
		clr.w   (BombCount).l                             ; $0c642
		move.b  #$1,(GameSpeed).w                         ; $0c648
		clr.w   d1                                        ; $0c64e
		clr.w   d0                                        ; $0c650
		move.b  d0,(BonusLaunched).w                      ; $0c652
		move.b  d0,(BonusAllLaunched).w                   ; $0c656
		move.b  d0,(BonusFallMove).w                      ; $0c65a
		move.b  d0,(BonusPlayerHit).w                     ; $0c65e
		move.b  #$30,(FuseLength).w                       ; $0c662
		move.b  #$18,(BallGravity).w                      ; $0c668
		lea.l   (BombIntervalStart).l,a0                  ; $0c66e
		clr.w   d0                                        ; $0c674
		move.b  (BombsRoundCount).w,d0                    ; $0c676
		move.b  (a0,d0.w),(BombInterval).w                ; $0c67a
		move.b  #$19,(BombTimer).w                        ; $0c680
		move.b  (BonusPlayer).w,d1                        ; $0c686
		move.b  #$20,(RequestedMessage).w                 ; $0c68a
		move.b  #$96,(MessageTimer).w                     ; $0c690
		jsr     (BombsFrame).l                            ; $0c696
		move.b  #$1,(BonusObjectsOn).w                    ; $0c69c
		move.b  #$1,(BombsRunning).w                      ; $0c6a2
		move.b  #$ff,(RequestedMessage).w                 ; $0c6a8
GS7_BonusBombs_Loop2:
		jsr     (BombsFrame).l                            ; $0c6ae
		move.b  (BonusPlayerHit).w,d0                     ; $0c6b4
		bne.w   GS7_StartTurn                             ; $0c6b8
		move.b  (BonusAllLaunched).w,d0                   ; $0c6bc
		beq.b   GS7_BonusBombs_Loop2                      ; $0c6c0
		move.b  (ObjectsInPlay).w,d0                      ; $0c6c2
		bne.b   GS7_BonusBombs_Loop2                      ; $0c6c6
		move.b  d0,(ScoreLock).w                          ; $0c6c8
		move.w  #$50,d0                                   ; $0c6cc
		move.b  d0,(MessageValue).w                       ; $0c6d0
		move.b  d0,(ScoreAdd).w                           ; $0c6d4
		jsr     (AddScore).w                              ; $0c6d8
		move.b  #$64,(MessageTimer).w                     ; $0c6dc
		move.b  #$15,(RequestedMessage).w                 ; $0c6e2
		jsr     (BombsFrame).l                            ; $0c6e8
		move.b  #$ff,(RequestedMessage).w                 ; $0c6ee
		jmp     (GS7_TurnOver).l                          ; $0c6f4
GS7_StartTurn:
		move.b  (BonusPlayer).w,d2                        ; $0c6fa
		lea.l   (OnFloor).w,a0                            ; $0c6fe
		clr.b   (a0,d2.w)                                 ; $0c702
		lea.l   (HitTaken).w,a0                           ; $0c706
		move.b  #$1,(a0,d2.w)                             ; $0c70a
		move.b  (BonusFallMove).w,d0                      ; $0c710
		lea.l   (RequestedMove).w,a0                      ; $0c714
		move.b  d0,(a0,d2.w)                              ; $0c718
		jsr     (StartMove).l                             ; $0c71c
GS7_BonusBombs_Loop3:
		clr.w   d0                                        ; $0c722
		clr.w   d1                                        ; $0c724
		clr.w   d2                                        ; $0c726
		move.b  (BonusPlayer).w,d2                        ; $0c728
		lea.l   (OnFloor).w,a0                            ; $0c72c
		tst.b   (a0,d2.w)                                 ; $0c730
		bne.w   GS7_Landing                               ; $0c734
		jsr     (AnimateFighter).l                        ; $0c738
GS7_Landing:
		jsr     (ThudOnLanding).l                         ; $0c73e
		move.b  #$3,(MessageTimer).w                      ; $0c744
		jsr     (BombsFrame).l                            ; $0c74a
		move.b  (ObjectsInPlay).w,d0                      ; $0c750
		bne.b   GS7_BonusBombs_Loop3                      ; $0c754
		clr.b   (BonusObjectsOn).w                        ; $0c756
		clr.b   (BallsRunning).w                          ; $0c75a
		move.w  #$4b,d1                                   ; $0c75e
		jsr     (WaitFrames).w                            ; $0c762
GS7_TurnOver:
		move.b  (BonusPlayer).w,d1                        ; $0c766
		subq.b  #$1,d1                                    ; $0c76a
		bmi.w   GS7_RoundOver                             ; $0c76c
		move.b  d1,(BonusPlayer).w                        ; $0c770
		move.b  d1,(CurrentFighter).w                     ; $0c774
		jmp     (GS7_NextPlayer).l                        ; $0c778
GS7_RoundOver:
		move.w  #$28,d1                                   ; $0c77e
		jsr     (WaitFrames).w                            ; $0c782
		jsr     (BombsSetup).l                            ; $0c786
		move.w  #$e,(FightColour1).w                      ; $0c78c
		jsr     (RestoreFightArea).l                      ; $0c792
		clr.w   (RecordFighterMask).l                     ; $0c798
		clr.w   (RecordSpriteMask).l                      ; $0c79e
		jsr     (ClearHitMasks).l                         ; $0c7a4
		clr.b   (BombsRunning).w                          ; $0c7aa
		move.w  (a7)+,d0                                  ; $0c7ae
		move.b  d0,(GameSpeed).w                          ; $0c7b0
		move.w  #$1,d1                                    ; $0c7b4
		jsr     (WaitFrames).w                            ; $0c7b8
		move.b  #$1,(GameState).w                         ; $0c7bc
		rts                                               ; $0c7c2

;-----------------------------------------------------------------------------
; BombsSetup - all three fighter slots: frame $57, facing 1,
; x = $78; no message. Two frames drawn, so both screens show it.
;-----------------------------------------------------------------------------
; Called from GS7_BonusBombs
BombsSetup:
		move.w  #$57,d0                                   ; $0c7c4
		move.b  d0,(FighterFrame).w                       ; $0c7c8
		move.b  d0,(FighterFrame+1).w                     ; $0c7cc
		move.b  d0,(FighterFrame+2).w                     ; $0c7d0
		move.b  #$1,(FighterFacing).w                     ; $0c7d4
		move.b  #$1,(FighterFacing+1).w                   ; $0c7da
		move.b  #$1,(FighterFacing+2).w                   ; $0c7e0
		move.b  #$78,(FighterX).w                         ; $0c7e6
		move.b  #$78,(FighterX+1).w                       ; $0c7ec
		move.b  #$78,(FighterX+2).w                       ; $0c7f2
		move.b  #$ff,(RequestedMessage).w                 ; $0c7f8
		move.b  #$0,(MessageTimer).w                      ; $0c7fe
		jsr     (EraseSprites).l                          ; $0c804
		jsr     (UpdateJudge).w                           ; $0c80a
		jsr     (DrawCurrentFighter).l                    ; $0c80e
		jsr     (WaitFrame).w                             ; $0c814
		jsr     (EraseSprites).l                          ; $0c818
		jsr     (UpdateJudge).w                           ; $0c81e
		jsr     (DrawCurrentFighter).l                    ; $0c822
		jsr     (WaitFrame).w                             ; $0c828
		rts                                               ; $0c82c

;-----------------------------------------------------------------------------
; BombsFrame - one frame of the bombs round, repeated while a message
; shows. Once the player is hit, no input and GameSpeed 2. The
; player's IdleCounter is held under 16, so the trousers gag can
; never happen here.
;-----------------------------------------------------------------------------
; Called from GS7_BonusBombs
BombsFrame:
		jsr     (EraseSprites).l                          ; $0c82e
		jsr     (UpdateJudge).w                           ; $0c834
		tst.b   (BonusPlayerHit).w                        ; $0c838
		beq.w   BombsFrame_Input                          ; $0c83c
		move.b  #$2,(GameSpeed).w                         ; $0c840
		bra.b   BombsFrame_Animate                        ; $0c846
BombsFrame_Input:
		jsr     (ReadPlayerInput).w                       ; $0c848
		jsr     (AnimateFighter).l                        ; $0c84c
BombsFrame_Animate:
		jsr     (DrawCurrentFighter).l                    ; $0c852
		lea.l   (IdleCounter).w,a0                        ; $0c858
		clr.w   d0                                        ; $0c85c
		move.b  (BonusPlayer).w,d0                        ; $0c85e
		andi.b  #$f,(a0,d0.w)                             ; $0c862
		jsr     (DrawFootMark).l                          ; $0c868
		jsr     (DrawBlasts).l                            ; $0c86e
		jsr     (SlantShadows).l                          ; $0c874
		jsr     (WaitFrame).w                             ; $0c87a
		jsr     (SfxFromAnimation).w                      ; $0c87e
		tst.b   (MessageTimer).w                          ; $0c882
		bne.b   BombsFrame                                ; $0c886
		rts                                               ; $0c888

;-----------------------------------------------------------------------------
; DrawFootMark - mark at the foot during a low kick or sweep frame
; (frame $15 or $20, first 3 hold frames): what the bombs test
;-----------------------------------------------------------------------------
; Called from BombsFrame
DrawFootMark:
		clr.w   d7                                        ; $0c88a
		clr.w   d3                                        ; $0c88c
		move.b  (BonusPlayer).w,d7                        ; $0c88e
		lea.l   (FighterFrame).w,a0                       ; $0c892
		cmpi.b  #$20,(a0,d7.w)                            ; $0c896
		beq.w   DrawFootMark_Kick                         ; $0c89c
		cmpi.b  #$15,(a0,d7.w)                            ; $0c8a0
		bne.w   DrawFootMark_Exit                         ; $0c8a6
DrawFootMark_Kick:
		move.b  (a0,d7.w),d3                              ; $0c8aa
		lea.l   (HoldCounter).w,a0                        ; $0c8ae
		cmpi.b  #$3,(a0,d7.w)                             ; $0c8b2
		bge.w   DrawFootMark_Exit                         ; $0c8b8
		clr.w   d0                                        ; $0c8bc
		clr.w   d1                                        ; $0c8be
		clr.w   d2                                        ; $0c8c0
		lea.l   (FighterX).w,a0                           ; $0c8c2
		move.b  (a0,d7.w),d1                              ; $0c8c6
		lea.l   (FighterFacing).w,a0                      ; $0c8ca
		lea.l   (FrameWidths).l,a1                        ; $0c8ce
		tst.b   (a0,d7.w)                                 ; $0c8d4
		bne.w   DrawFootMark_Left                         ; $0c8d8
		add.b   (a1,d3.w),d1                              ; $0c8dc
		subq.b  #$4,d1                                    ; $0c8e0
		bra.b   DrawFootMark_Draw                         ; $0c8e2
DrawFootMark_Left:
		addi.b  #$28,d1                                   ; $0c8e4
		sub.b   (a1,d3.w),d1                              ; $0c8e8
		addq.b  #$1,d1                                    ; $0c8ec
DrawFootMark_Draw:
		move.w  #$b8,d2                                   ; $0c8ee
		move.w  #$1,d6                                    ; $0c8f2
		move.w  #$1,d0                                    ; $0c8f6
		movea.l #SpriteSheetPicture+$6360,a0              ; $0c8fa
		movea.l (ScreenBack).w,a1                         ; $0c900
		suba.l  a5,a5                                     ; $0c904
		jsr     (DrawSpriteW).l                           ; $0c906
DrawFootMark_Exit:
		rts                                               ; $0c90c

;-----------------------------------------------------------------------------
; BombStateTable - per object, by BombState: 1 BombLanded,
; 2 BombFuse, 3 BombPause, 4 BombLastFuse, 5 exploded (drawn by
; DrawBlasts), 6 FragmentFly
;-----------------------------------------------------------------------------
BombStateTable:
		dc.l	BombNoState		; $0c90e
		dc.l	BombLanded		; $0c912
		dc.l	BombFuse		; $0c916
		dc.l	BombPause		; $0c91a
		dc.l	BombLastFuse		; $0c91e
		dc.l	BombNoState		; $0c922
		dc.l	FragmentFly		; $0c926
		dc.l	BombNoState		; $0c92a

;-----------------------------------------------------------------------------
; BombNoState - states 0, 5 (blast, drawn by DrawBlasts in the
; foreground) and 7: nothing in the VBlank.
;-----------------------------------------------------------------------------
BombNoState:
		rts                                               ; $0c92e

;-----------------------------------------------------------------------------
; BombsVBlank - run every object's state routine, then DropBomb
;-----------------------------------------------------------------------------
; Called from VBlank
BombsVBlank:
		tst.b   (BombsRunning).w                          ; $0c930
		beq.w   BombsVBlank_Exit                          ; $0c934
		cmpi.b  #$7,(GameState).w                         ; $0c938
		bne.w   BombsVBlank_Exit                          ; $0c93e
		clr.b   (ObjectsInPlay).w                         ; $0c942
		clr.b   (ObjectIndex).w                           ; $0c946
BombsVBlank_Loop:
		lea.l   (ObjFlags).w,a0                           ; $0c94a
		clr.w   d1                                        ; $0c94e
		move.b  (ObjectIndex).w,d1                        ; $0c950
		tst.b   (a0,d1.w)                                 ; $0c954
		beq.w   BombsVBlank_Next                          ; $0c958
		addq.b  #$1,(ObjectsInPlay).w                     ; $0c95c
		move.b  $3c(a0,d1.w),d0                           ; $0c960
		andi.w  #$7,d0                                    ; $0c964
		asl.w   #$2,d0                                    ; $0c968
		lea.l   (BombStateTable).l,a0                     ; $0c96a
		movea.l (a0,d0.w),a0                              ; $0c970
		jsr     (a0)                                      ; $0c974
BombsVBlank_Next:
		addq.b  #$1,(ObjectIndex).w                       ; $0c976
		cmpi.b  #$a,(ObjectIndex).w                       ; $0c97a
		blt.b   BombsVBlank_Loop                          ; $0c980
		tst.b   (BonusPlayerHit).w                        ; $0c982
		bne.w   BombsVBlank_Exit                          ; $0c986
		jsr     (DropBomb).l                              ; $0c98a
BombsVBlank_Exit:
		rts                                               ; $0c990
BombCount:
		dc.w	$0000                                        ; $0c992

;-----------------------------------------------------------------------------
; BombDropX - x of the first nine bombs (then random); 0 ends.
;-----------------------------------------------------------------------------
BombDropX:
		dc.b	$08,$07,$06,$0c,$0d,$0e,$0a,$0a,$0a,$00	; $0c994

;-----------------------------------------------------------------------------
; DropBomb - when BombTimer runs out (reload BombInterval, which
; starts at BombIntervalStart[BombsRoundCount] and falls by 8 a bomb
; to 8), drop a bomb into slot 0 or 1 if it and its fragments are
; free. X from BombDropX for the first six, then random. Its fuse
; delay is FuseLength ($30, -2 a bomb; none after 27 bombs).
; After 32 bombs, BonusAllLaunched.
;-----------------------------------------------------------------------------
; Called from BombsVBlank
DropBomb:
		cmpi.b  #$20,(BonusLaunched).w                    ; $0c99e
		blt.w   DropBomb_Timer                            ; $0c9a4
		move.b  #$1,(BonusAllLaunched).w                  ; $0c9a8
		bra.w   DropBomb_Exit                             ; $0c9ae
DropBomb_Timer:
		tst.b   (BubbleShown).w                           ; $0c9b2
		bne.w   DropBomb_Exit                             ; $0c9b6
		subq.b  #$1,(BombTimer).w                         ; $0c9ba
		bne.w   DropBomb_Exit                             ; $0c9be
		clr.w   d0                                        ; $0c9c2
		move.b  (BombInterval).w,d0                       ; $0c9c4
		cmpi.w  #$10,d0                                   ; $0c9c8
		bgt.w   DropBomb_Reload                           ; $0c9cc
		move.b  #$10,(BombInterval).w                     ; $0c9d0
DropBomb_Reload:
		subq.b  #$8,(BombInterval).w                      ; $0c9d6
		move.b  (BombInterval).w,(BombTimer).w            ; $0c9da
		move.b  (ObjFlags).w,d0                           ; $0c9e0
		or.b    (ObjFlags+2).w,d0                         ; $0c9e4
		or.b    (ObjFlags+3).w,d0                         ; $0c9e8
		or.b    (ObjFlags+4).w,d0                         ; $0c9ec
		or.b    (ObjFlags+5).w,d0                         ; $0c9f0
		bne.w   DropBomb_Slot1                            ; $0c9f4
		move.w  #$0,d1                                    ; $0c9f8
		move.w  #$2,d2                                    ; $0c9fc
		move.w  #$1,d3                                    ; $0ca00
		bra.b   DropBomb_Start                            ; $0ca04
DropBomb_Slot1:
		move.b  (ObjFlags+1).w,d0                         ; $0ca06
		or.b    (ObjFlags+6).w,d0                         ; $0ca0a
		or.b    (ObjFlags+7).w,d0                         ; $0ca0e
		or.b    (ObjFlags+8).w,d0                         ; $0ca12
		or.b    (ObjFlags+9).w,d0                         ; $0ca16
		bne.w   DropBomb_Exit                             ; $0ca1a
		move.w  #$1,d1                                    ; $0ca1e
		move.w  #$6,d2                                    ; $0ca22
		move.w  #$0,d3                                    ; $0ca26
DropBomb_Start:
		addq.b  #$1,(BonusLaunched).w                     ; $0ca2a
		lea.l   (ObjFlags).w,a0                           ; $0ca2e
		move.b  #$1,(a0,d1.w)                             ; $0ca32
		move.b  #$1,$3c(a0,d1.w)                          ; $0ca38
		move.b  #$0,-$a(a0,d1.w)                          ; $0ca3e
		move.b  #$0,-$14(a0,d1.w)                         ; $0ca44
		move.b  #$0,$28(a0,d1.w)                          ; $0ca4a
		move.b  #$0,$a(a0,d1.w)                           ; $0ca50
		move.b  #$0,-$3c(a0,d1.w)                         ; $0ca56
		move.b  #$0,-$32(a0,d1.w)                         ; $0ca5c
		move.b  #$56,$14(a0,d1.w)                         ; $0ca62
		move.b  #$0,$32(a0,d1.w)                          ; $0ca68
		move.b  #$0,$46(a0,d1.w)                          ; $0ca6e
		move.b  (FuseLength).w,$50(a0,d1.w)               ; $0ca74
		move.b  #$0,$5a(a0,d1.w)                          ; $0ca7a
		clr.w   d0                                        ; $0ca80
		clr.w   d4                                        ; $0ca82
		clr.w   d5                                        ; $0ca84
		move.w  (BombCount).l,d0                          ; $0ca86
		addq.w  #$1,(BombCount).l                         ; $0ca8c
		lea.l   (BombDropX).l,a2                          ; $0ca92
		move.b  (a2,d0.w),d4                              ; $0ca98
		cmpi.w  #$6,d0                                    ; $0ca9c
		blt.w   DropBomb_SetX                             ; $0caa0
		jsr     (Random).w                                ; $0caa4
		andi.w  #$f,d0                                    ; $0caa8
		addq.w  #$3,d0                                    ; $0caac
		move.w  d0,d4                                     ; $0caae
DropBomb_SetX:
		lsl.w   #$3,d4                                    ; $0cab0
		addi.w  #$10,d4                                   ; $0cab2
		move.b  d4,-$1e(a0,d1.w)                          ; $0cab6
		clr.b   -$28(a0,d1.w)                             ; $0caba
		move.b  #$56,-$46(a0,d1.w)                        ; $0cabe
		clr.b   -$50(a0,d1.w)                             ; $0cac4
		lea.l   (ObjFlags).w,a0                           ; $0cac8
		clr.b   (a0,d2.w)                                 ; $0cacc
		clr.b   $1(a0,d2.w)                               ; $0cad0
		clr.b   $2(a0,d2.w)                               ; $0cad4
		clr.b   $3(a0,d2.w)                               ; $0cad8
		lea.l   (ObjScreenPtr).w,a1                       ; $0cadc
		move.w  d1,d4                                     ; $0cae0
		move.w  d2,d5                                     ; $0cae2
		asl.w   #$2,d4                                    ; $0cae4
		asl.w   #$2,d5                                    ; $0cae6
		clr.l   (a1,d4.w)                                 ; $0cae8
		clr.l   (a1,d5.w)                                 ; $0caec
		clr.l   $4(a1,d5.w)                               ; $0caf0
		clr.l   $8(a1,d5.w)                               ; $0caf4
		clr.l   $c(a1,d5.w)                               ; $0caf8
		cmpi.b  #$4,(FuseLength).w                        ; $0cafc
		blt.w   DropBomb_FuseFloor                        ; $0cb02
		subq.b  #$2,(FuseLength).w                        ; $0cb06
DropBomb_FuseFloor:
		cmpi.b  #$1b,(BonusLaunched).w                    ; $0cb0a
		blt.w   DropBomb_Done                             ; $0cb10
		clr.b   (FuseLength).w                            ; $0cb14
DropBomb_Done:
		nop                                               ; $0cb18
DropBomb_Exit:
		rts                                               ; $0cb1a

;-----------------------------------------------------------------------------
; BombLanded - state 1: kickable; when FuseDelay runs out, state 2
; with FuseDelay = FuseLength.
;-----------------------------------------------------------------------------
BombLanded:
		jsr     (KickBomb).l                              ; $0cb1c
		clr.w   d1                                        ; $0cb22
		move.b  (ObjectIndex).w,d1                        ; $0cb24
		lea.l   (FuseDelay).w,a0                          ; $0cb28
		subq.b  #$1,(a0,d1.w)                             ; $0cb2c
		bmi.w   BombLanded_Next                           ; $0cb30
		beq.w   BombLanded_Next                           ; $0cb34
		bra.b   BombLanded_Move                           ; $0cb38
BombLanded_Next:
		move.b  #$2,-$14(a0,d1.w)                         ; $0cb3a
		move.b  (FuseLength).w,(a0,d1.w)                  ; $0cb40
BombLanded_Move:
		jsr     (MoveObject).l                            ; $0cb46
		lea.l   (ObjFlags).w,a0                           ; $0cb4c
		tst.b   (a0,d1.w)                                 ; $0cb50
		beq.w   BombLanded_Exit                           ; $0cb54
		jsr     (DrawBomb).l                              ; $0cb58
BombLanded_Exit:
		rts                                               ; $0cb5e

;-----------------------------------------------------------------------------
; FuseSprites - the fuse sprite for each step of a burning fuse.
;-----------------------------------------------------------------------------
FuseSprites:
		dc.l	SpriteSheetPicture+$3994		; $0cb60
		dc.l	SpriteSheetPicture+$3996		; $0cb64
		dc.l	SpriteSheetPicture+$3998		; $0cb68
		dc.l	SpriteSheetPicture+$399a		; $0cb6c
		dc.l	SpriteSheetPicture+$399c		; $0cb70
		dc.l	SpriteSheetPicture+$399e		; $0cb74
		dc.l	SpriteSheetPicture+$39a0		; $0cb78
		dc.l	SpriteSheetPicture+$39a2		; $0cb7c
		dc.l	SpriteSheetPicture+$39a4		; $0cb80
		dc.l	SpriteSheetPicture+$39a6		; $0cb84
		dc.l	SpriteSheetPicture+$41b4		; $0cb88
		dc.l	SpriteSheetPicture+$41b6		; $0cb8c
		dc.l	SpriteSheetPicture+$41b8		; $0cb90
		dc.l	SpriteSheetPicture+$41ba		; $0cb94
		dc.l	SpriteSheetPicture+$41bc		; $0cb98
		dc.l	SpriteSheetPicture+$41be		; $0cb9c
		dc.l	SpriteSheetPicture+$41c0		; $0cba0
		dc.l	SpriteSheetPicture+$41c2		; $0cba4
		dc.l	SpriteSheetPicture+$41c4		; $0cba8
		dc.l	SpriteSheetPicture+$41c6		; $0cbac
		dc.l	SpriteSheetPicture+$49d4		; $0cbb0
		dc.l	SpriteSheetPicture+$49d6		; $0cbb4
		dc.l	SpriteSheetPicture+$49d8		; $0cbb8
		dc.l	SpriteSheetPicture+$49da		; $0cbbc
		dc.l	SpriteSheetPicture+$49dc		; $0cbc0
		dc.l	SpriteSheetPicture+$49de		; $0cbc4
		dc.l	SpriteSheetPicture+$49e0		; $0cbc8
		dc.l	SpriteSheetPicture+$51f4		; $0cbcc
		dc.l	SpriteSheetPicture+$51f6		; $0cbd0
		dc.l	SpriteSheetPicture+$51f8		; $0cbd4
		dc.l	SpriteSheetPicture+$51fa		; $0cbd8
		dc.l	SpriteSheetPicture+$51fc		; $0cbdc
		dc.l	SpriteSheetPicture+$51fe		; $0cbe0
		dc.l	SpriteSheetPicture+$5200		; $0cbe4
		dc.l	SpriteSheetPicture+$5202		; $0cbe8
		dc.l	SpriteSheetPicture+$5204		; $0cbec
		dc.l	SpriteSheetPicture+$5204		; $0cbf0
		dc.l	SpriteSheetPicture+$5204		; $0cbf4
		dc.l	SpriteSheetPicture+$5204		; $0cbf8

;-----------------------------------------------------------------------------
; BombFuse - state 2: the fuse burns, one step every 4 frames. At 26:
; explode, or if FuseDelay is set pause first (state 3).
;-----------------------------------------------------------------------------
BombFuse:
		jsr     (KickBomb).l                              ; $0cbfc
		clr.w   d1                                        ; $0cc02
		move.b  (ObjectIndex).w,d1                        ; $0cc04
		move.b  (FrameCounter).w,d0                       ; $0cc08
		andi.w  #$3,d0                                    ; $0cc0c
		bne.w   BombFuse_Move                             ; $0cc10
		clr.w   d1                                        ; $0cc14
		move.b  (ObjectIndex).w,d1                        ; $0cc16
		lea.l   (FuseBurnt).w,a0                          ; $0cc1a
		addq.b  #$1,(a0,d1.w)                             ; $0cc1e
		cmpi.b  #$1a,(a0,d1.w)                            ; $0cc22
		blt.w   BombFuse_Move                             ; $0cc28
		lea.l   (FuseDelay).w,a0                          ; $0cc2c
		tst.b   (a0,d1.w)                                 ; $0cc30
		beq.w   BombFuse_Pause                            ; $0cc34
		lea.l   (BombState).w,a0                          ; $0cc38
		move.b  #$3,(a0,d1.w)                             ; $0cc3c
		bra.b   BombFuse_Move                             ; $0cc42
BombFuse_Pause:
		jsr     (ExplodeBomb).l                           ; $0cc44
		bra.b   BombFuse_Exit                             ; $0cc4a
BombFuse_Move:
		jsr     (MoveObject).l                            ; $0cc4c
		lea.l   (ObjFlags).w,a0                           ; $0cc52
		tst.b   (a0,d1.w)                                 ; $0cc56
		beq.w   BombFuse_Exit                             ; $0cc5a
		jsr     (DrawBomb).l                              ; $0cc5e
BombFuse_Exit:
		rts                                               ; $0cc64

;-----------------------------------------------------------------------------
; BombPause - state 3: the fuse stops until FuseDelay runs out, then
; state 4.
;-----------------------------------------------------------------------------
BombPause:
		jsr     (KickBomb).l                              ; $0cc66
		clr.w   d1                                        ; $0cc6c
		move.b  (ObjectIndex).w,d1                        ; $0cc6e
		lea.l   (FuseDelay).w,a0                          ; $0cc72
		subq.b  #$1,(a0,d1.w)                             ; $0cc76
		bmi.w   BombPause_Next                            ; $0cc7a
		beq.w   BombPause_Next                            ; $0cc7e
		bra.b   BombPause_Move                            ; $0cc82
BombPause_Next:
		move.b  #$4,-$14(a0,d1.w)                         ; $0cc84
BombPause_Move:
		jsr     (MoveObject).l                            ; $0cc8a
		lea.l   (ObjFlags).w,a0                           ; $0cc90
		tst.b   (a0,d1.w)                                 ; $0cc94
		beq.w   BombPause_Exit                            ; $0cc98
		jsr     (DrawBomb).l                              ; $0cc9c
BombPause_Exit:
		rts                                               ; $0cca2

;-----------------------------------------------------------------------------
; BombLastFuse - state 4: the fuse burns on (every 4 frames) and the
; bomb explodes after step 35.
;-----------------------------------------------------------------------------
BombLastFuse:
		jsr     (KickBomb).l                              ; $0cca4
		move.b  (FrameCounter).w,d0                       ; $0ccaa
		andi.w  #$3,d0                                    ; $0ccae
		bne.w   BombLastFuse_Move                         ; $0ccb2
		lea.l   (FuseBurnt).w,a0                          ; $0ccb6
		clr.w   d1                                        ; $0ccba
		move.b  (ObjectIndex).w,d1                        ; $0ccbc
		addq.b  #$1,(a0,d1.w)                             ; $0ccc0
		cmpi.b  #$23,(a0,d1.w)                            ; $0ccc4
		ble.w   BombLastFuse_Move                         ; $0ccca
		jsr     (ExplodeBomb).l                           ; $0ccce
		bra.w   BombLastFuse_Exit                         ; $0ccd4
BombLastFuse_Move:
		jsr     (MoveObject).l                            ; $0ccd8
		lea.l   (ObjFlags).w,a0                           ; $0ccde
		tst.b   (a0,d1.w)                                 ; $0cce2
		beq.w   BombLastFuse_Exit                         ; $0cce6
		jsr     (DrawBomb).l                              ; $0ccea
BombLastFuse_Exit:
		rts                                               ; $0ccf0

;-----------------------------------------------------------------------------
; BlastFrames - the fighter frames of a blast, $FF ends (DrawBlast).
;-----------------------------------------------------------------------------
BlastFrames:
		dc.b	$49,$4a,$4b,$4c,$4d,$4e,$4f,$50,$51,$ff      ; $0ccf2

;-----------------------------------------------------------------------------
; DrawBlasts - draw the blast of each bomb (0, 1) in state 5.
;-----------------------------------------------------------------------------
; Called from BombsFrame
DrawBlasts:
		tst.b   (ObjFlags).w                              ; $0ccfc
		beq.w   DrawBlasts_Bomb1                          ; $0cd00
		cmpi.b  #$5,(BombState).w                         ; $0cd04
		bne.w   DrawBlasts_Bomb1                          ; $0cd0a
		move.w  #$0,d1                                    ; $0cd0e
		jsr     (DrawBlast).l                             ; $0cd12
DrawBlasts_Bomb1:
		tst.b   (ObjFlags+1).w                            ; $0cd18
		beq.w   DrawBlasts_Exit                           ; $0cd1c
		cmpi.b  #$5,(BombState+1).w                       ; $0cd20
		bne.w   DrawBlasts_Exit                           ; $0cd26
		move.w  #$1,d1                                    ; $0cd2a
		jsr     (DrawBlast).l                             ; $0cd2e
DrawBlasts_Exit:
		rts                                               ; $0cd34

;-----------------------------------------------------------------------------
; DrawBlast - a blast is drawn as a fighter frame: borrow
; fighter slot 2 (frame, x, facing and mask recording saved), put it
; at the bomb's x - 8 (16-$97 only) with the frame BlastFrames
; [BlastFrame], and draw it with DrawFighterBlue. Sound $10 on the
; first frame. A negative frame ends the blast and frees the object.
;-----------------------------------------------------------------------------
; Called from DrawBlasts
DrawBlast:
		move.w  d1,d7                                     ; $0cd36
		move.b  (FighterFrame+2).w,d0                     ; $0cd38
		move.b  (FighterX+2).w,d1                         ; $0cd3c
		move.b  (FighterFacing+2).w,d2                    ; $0cd40
		move.w  (RecordFighterMask).l,d3                  ; $0cd44
		movem.w d0-d3,-(a7)                               ; $0cd4a
		clr.w   (RecordFighterMask).l                     ; $0cd4e
		lea.l   (ObjX).w,a0                               ; $0cd54
		clr.w   d0                                        ; $0cd58
		move.b  (a0,d7.w),d0                              ; $0cd5a
		subq.b  #$8,d0                                    ; $0cd5e
		cmpi.w  #$10,d0                                   ; $0cd60
		blt.w   DrawBlast_End                             ; $0cd64
		cmpi.w  #$98,d0                                   ; $0cd68
		bge.w   DrawBlast_End                             ; $0cd6c
		move.b  d0,(FighterX+2).w                         ; $0cd70
		clr.b   (FighterFacing+2).w                       ; $0cd74
		lea.l   (BlastFrame).w,a0                         ; $0cd78
		move.b  (a0,d7.w),d0                              ; $0cd7c
		bne.w   DrawBlast_Frame                           ; $0cd80
		move.w  #$10,d1                                   ; $0cd84
		jsr     (PlaySfx).w                               ; $0cd88
DrawBlast_Frame:
		addq.b  #$1,(a0,d7.w)                             ; $0cd8c
		andi.w  #$f,d0                                    ; $0cd90
		lea.l   (BlastFrames).l,a1                        ; $0cd94
		move.b  (a1,d0.w),(FighterFrame+2).w              ; $0cd9a
		bpl.w   DrawBlast_Draw                            ; $0cda0
DrawBlast_End:
		lea.l   (BlastFrame).w,a0                         ; $0cda4
		clr.b   (a0,d7.w)                                 ; $0cda8
		lea.l   (ObjFlags).w,a2                           ; $0cdac
		clr.b   (a2,d7.w)                                 ; $0cdb0
		clr.b   $3c(a2,d7.w)                              ; $0cdb4
		bra.w   DrawBlast_Restore                         ; $0cdb8
DrawBlast_Draw:
		jsr     (DrawFighterBlue).l                       ; $0cdbc
DrawBlast_Restore:
		movem.w (a7)+,d0-d3                               ; $0cdc2
		move.w  d3,(RecordFighterMask).l                  ; $0cdc6
		move.b  d2,(FighterFacing+2).w                    ; $0cdcc
		move.b  d1,(FighterX+2).w                         ; $0cdd0
		move.b  d0,(FighterFrame+2).w                     ; $0cdd4
		rts                                               ; $0cdd8

;-----------------------------------------------------------------------------
; FragmentFly - state 6: a bomb fragment. Test it against the player,
; move it, spin it (FragmentSpin) and draw it (DrawFragment).
;-----------------------------------------------------------------------------
FragmentFly:
		jsr     (FragmentHitsPlayer).l                    ; $0cdda
		lea.l   (ObjFlags).w,a0                           ; $0cde0
		clr.w   d1                                        ; $0cde4
		move.b  (ObjectIndex).w,d1                        ; $0cde6
		tst.b   (a0,d1.w)                                 ; $0cdea
		beq.w   FragmentFly_Exit                          ; $0cdee
		jsr     (MoveObject).l                            ; $0cdf2
		lea.l   (ObjFlags).w,a0                           ; $0cdf8
		tst.b   (a0,d1.w)                                 ; $0cdfc
		beq.w   FragmentFly_Exit                          ; $0ce00
		move.w  d1,d0                                     ; $0ce04
		andi.w  #$3,d0                                    ; $0ce06
		asl.w   #$2,d0                                    ; $0ce0a
		move.b  (FrameCounter).w,d2                       ; $0ce0c
		andi.w  #$3,d2                                    ; $0ce10
		add.b   d2,d0                                     ; $0ce14
		lea.l   (FragmentSpin).l,a0                       ; $0ce16
		move.b  (a0,d0.w),d0                              ; $0ce1c
		lea.l   (ObjSpin).w,a0                            ; $0ce20
		add.b   d0,(a0,d1.w)                              ; $0ce24
		andi.b  #$7,(a0,d1.w)                             ; $0ce28
		jsr     (DrawFragment).l                          ; $0ce2e
FragmentFly_Exit:
		rts                                               ; $0ce34

;-----------------------------------------------------------------------------
; FragmentSpin - per fragment: spin direction (+1, -1, 0).
;-----------------------------------------------------------------------------
FragmentSpin:
		dc.b	$00,$01,$00,$01,$00,$ff,$00,$ff,$00,$00,$00,$01,$00,$ff,$00,$00	; $0ce36

;-----------------------------------------------------------------------------
; FragmentHitsPlayer - pixel test of a fragment against the fighter:
; BonusPlayerHit, sound $11, he falls away from it
;-----------------------------------------------------------------------------
; Called from FragmentFly
FragmentHitsPlayer:
		clr.l   d0                                        ; $0ce46
		move.b  (ObjectIndex).w,d0                        ; $0ce48
		move.l  d0,d5                                     ; $0ce4c
		asl.b   #$2,d0                                    ; $0ce4e
		lea.l   (ObjScreenPtr).w,a0                       ; $0ce50
		move.l  (a0,d0.w),d4                              ; $0ce54
		beq.w   FragmentHitsPlayer_Exit                   ; $0ce58
		clr.l   (a0,d0.w)                                 ; $0ce5c
		movea.l d4,a1                                     ; $0ce60
		movea.l #SpriteSheetPicture+$1238,a0              ; $0ce62
		suba.l  a5,a5                                     ; $0ce68
		lea.l   (ObjSpin).w,a4                            ; $0ce6a
		move.b  (a4,d5.w),d7                              ; $0ce6e
		andi.w  #$7,d7                                    ; $0ce72
		add.w   d7,d7                                     ; $0ce76
		lea.l   (FragmentKind).w,a4                       ; $0ce78
		move.b  (a4,d5.w),d0                              ; $0ce7c
		andi.w  #$3,d0                                    ; $0ce80
		mulu.w  #$640,d0                                  ; $0ce84
		add.w   d7,d0                                     ; $0ce88
		adda.l  d0,a0                                     ; $0ce8a
		lea.l   (ObjX).w,a4                               ; $0ce8c
		move.b  (a4,d5.w),d1                              ; $0ce90
		move.b  -$a(a4,d5.w),d4                           ; $0ce94
		roxl.b  #$1,d4                                    ; $0ce98
		roxl.w  #$1,d1                                    ; $0ce9a
		clr.w   d2                                        ; $0ce9c
		move.b  -$28(a4,d5.w),d2                          ; $0ce9e
		addi.w  #$60,d2                                   ; $0cea2
		move.w  #$9,d6                                    ; $0cea6
		jsr     (EraseSpriteHit).l                        ; $0ceaa
		tst.l   d3                                        ; $0ceb0
		beq.w   FragmentHitsPlayer_Exit                   ; $0ceb2
		tst.b   (BonusPlayerHit).w                        ; $0ceb6
		bne.w   FragmentHitsPlayer_Exit                   ; $0ceba
		move.w  #$11,d1                                   ; $0cebe
		move.b  d1,(DelayedSfx).w                         ; $0cec2
		move.b  #$3,(DelayedSfxTimer).w                   ; $0cec6
		jsr     (PlaySfx).w                               ; $0cecc
		move.b  #$32,(BounceSfxHold).w                    ; $0ced0
		clr.w   d1                                        ; $0ced6
		move.b  (ObjectIndex).w,d1                        ; $0ced8
		lea.l   (ObjFlags).w,a0                           ; $0cedc
		clr.w   d2                                        ; $0cee0
		move.b  (BonusPlayer).w,d2                        ; $0cee2
		move.b  #$1,(BonusPlayerHit).w                    ; $0cee6
		move.b  -$14(a0,d1.w),d0                          ; $0ceec
		asl.b   #$1,d0                                    ; $0cef0
		roxl.b  #$1,d0                                    ; $0cef2
		lea.l   (FighterFacing).w,a1                      ; $0cef4
		move.b  (a1,d2.w),d3                              ; $0cef8
		eor.b   d3,d0                                     ; $0cefc
		andi.w  #$1,d0                                    ; $0cefe
		lea.l   (BonusFallMoves).l,a1                     ; $0cf02
		move.b  (a1,d0.w),(BonusFallMove).w               ; $0cf08
		jsr     (NegateVY).l                              ; $0cf0e
		jsr     (NegateVX).l                              ; $0cf14
FragmentHitsPlayer_Exit:
		rts                                               ; $0cf1a

;-----------------------------------------------------------------------------
; DrawFragment - a fragment is a black hole the shape of its picture:
; EraseSpriteB clears its outline to colour 0 on VBlankScreen (10
; lines; picture by FragmentKind x $640 + spin).
;-----------------------------------------------------------------------------
; Called from FragmentFly
DrawFragment:
		movea.l (VBlankScreen).w,a1                       ; $0cf1c
		suba.l  a5,a5                                     ; $0cf20
		movea.l #SpriteSheetPicture+$1238,a0              ; $0cf22
		clr.l   d0                                        ; $0cf28
		move.b  (ObjectIndex).w,d0                        ; $0cf2a
		lea.l   (ObjScreenPtr).w,a4                       ; $0cf2e
		move.w  d0,d5                                     ; $0cf32
		asl.w   #$2,d5                                    ; $0cf34
		move.l  a1,(a4,d5.w)                              ; $0cf36
		move.l  d0,d5                                     ; $0cf3a
		lea.l   (ObjSpin).w,a4                            ; $0cf3c
		move.b  (a4,d5.w),d7                              ; $0cf40
		andi.w  #$7,d7                                    ; $0cf44
		add.w   d7,d7                                     ; $0cf48
		lea.l   (FragmentKind).w,a4                       ; $0cf4a
		move.b  (a4,d5.w),d0                              ; $0cf4e
		andi.w  #$3,d0                                    ; $0cf52
		mulu.w  #$640,d0                                  ; $0cf56
		add.w   d7,d0                                     ; $0cf5a
		adda.l  d0,a0                                     ; $0cf5c
		lea.l   (ObjX).w,a4                               ; $0cf5e
		move.b  (a4,d5.w),d1                              ; $0cf62
		move.b  -$a(a4,d5.w),d4                           ; $0cf66
		roxl.b  #$1,d4                                    ; $0cf6a
		roxl.w  #$1,d1                                    ; $0cf6c
		clr.w   d2                                        ; $0cf6e
		move.b  -$28(a4,d5.w),d2                          ; $0cf70
		addi.w  #$60,d2                                   ; $0cf74
		move.w  #$9,d6                                    ; $0cf78
		jsr     (EraseSpriteB).l                          ; $0cf7c
		rts                                               ; $0cf82

;-----------------------------------------------------------------------------
; FragmentDX - fragment start offsets from the bomb (x, then y in
; FragmentDY).
;-----------------------------------------------------------------------------
FragmentDX:
		dc.b	$00,$00,$04,$04	; $0cf84
FragmentDY:
		dc.b	$fe,$02,$fe,$02	; $0cf88

;-----------------------------------------------------------------------------
; FragmentSpeeds - random fragment speeds (signed 8.8): x then y.
;-----------------------------------------------------------------------------
FragmentSpeeds:
		dc.w	-191,-176,-160,-128,-96,-64,-32,-16          ; $0cf8c
		dc.w	0,16,32,48,80,128,160,191                    ; $0cf9c
		dc.w	-768,-768,-736,-704,-704,-672,-640,-640      ; $0cfac
		dc.w	-640,-608,-576,-544,-512,-480,-448,-384      ; $0cfbc

;-----------------------------------------------------------------------------
; ExplodeBomb - bomb 0 throws fragments into slots 2-5, bomb 1 into
; 6-9 (3 when the other bomb is still in play), with random
; speeds from FragmentSpeeds; the bomb goes to state 5
;-----------------------------------------------------------------------------
; Called from BombFuse, BombLastFuse
ExplodeBomb:
		clr.w   d1                                        ; $0cfcc
		move.b  (ObjectIndex).w,d1                        ; $0cfce
		move.w  #$2,d2                                    ; $0cfd2
		move.w  #$1,d4                                    ; $0cfd6
		cmpi.b  #$0,d1                                    ; $0cfda
		beq.w   ExplodeBomb_Count                         ; $0cfde
		move.w  #$6,d2                                    ; $0cfe2
		move.w  #$0,d4                                    ; $0cfe6
		cmpi.b  #$1,d1                                    ; $0cfea
		bne.w   ExplodeBomb_Exit                          ; $0cfee
ExplodeBomb_Count:
		move.w  #$4,d3                                    ; $0cff2
		lea.l   (ObjFlags).w,a0                           ; $0cff6
		tst.b   (a0,d4.w)                                 ; $0cffa
		beq.w   ExplodeBomb_Throw                         ; $0cffe
		move.w  #$3,d3                                    ; $0d002
ExplodeBomb_Throw:
		clr.w   d0                                        ; $0d006
		move.w  #$0,d6                                    ; $0d008
ExplodeBomb_Loop:
		lea.l   (ObjFlags).w,a0                           ; $0d00c
		lea.l   (FragmentDX).l,a1                         ; $0d010
		lea.l   (FragmentDY).l,a2                         ; $0d016
		lea.l   (FragmentKind).w,a3                       ; $0d01c
		move.b  -$1e(a0,d1.w),d0                          ; $0d020
		andi.b  #$f8,-$1e(a0,d1.w)                        ; $0d024
		add.b   (a1,d6.w),d0                              ; $0d02a
		move.b  d0,-$1e(a0,d2.w)                          ; $0d02e
		move.b  -$46(a0,d1.w),d0                          ; $0d032
		add.b   (a2,d6.w),d0                              ; $0d036
		move.b  d0,-$46(a0,d2.w)                          ; $0d03a
		move.b  #$1,(a0,d2.w)                             ; $0d03e
		move.b  #$6,$3c(a0,d2.w)                          ; $0d044
		move.b  d6,(a3,d2.w)                              ; $0d04a
		move.b  #$18,$a(a0,d2.w)                          ; $0d04e
		move.b  #$7,$28(a0,d2.w)                          ; $0d054
		move.b  #$74,$14(a0,d2.w)                         ; $0d05a
		lea.l   (ObjVX).w,a0                              ; $0d060
		move.b  (a0,d1.w),(a0,d2.w)                       ; $0d064
		move.b  $a(a0,d1.w),$a(a0,d2.w)                   ; $0d06a
		lea.l   (FragmentSpeeds).l,a1                     ; $0d070
		jsr     (Random).w                                ; $0d076
		andi.w  #$1e,d0                                   ; $0d07a
		move.w  (a1,d0.w),d4                              ; $0d07e
		add.b   d4,$a(a0,d2.w)                            ; $0d082
		lsr.w   #$8,d4                                    ; $0d086
		add.b   d4,(a0,d2.w)                              ; $0d088
		jsr     (Random).w                                ; $0d08c
		andi.w  #$1e,d0                                   ; $0d090
		move.w  $20(a1,d0.w),d4                           ; $0d094
		move.b  d4,-$28(a0,d2.w)                          ; $0d098
		lsr.w   #$8,d4                                    ; $0d09c
		move.b  d4,-$1e(a0,d2.w)                          ; $0d09e
		addq.w  #$1,d2                                    ; $0d0a2
		addq.w  #$1,d6                                    ; $0d0a4
		cmp.w   d3,d6                                     ; $0d0a6
		blt.w   ExplodeBomb_Loop                          ; $0d0a8
		lea.l   (ObjFlags).w,a0                           ; $0d0ac
		move.b  #$5,$3c(a0,d1.w)                          ; $0d0b0
ExplodeBomb_Exit:
		rts                                               ; $0d0b6

;-----------------------------------------------------------------------------
; DrawBomb - the bomb body is its outline cleared to colour 0
; (EraseSpriteB, 11 lines); the fuse sprite (FuseSprites, by fuse
; time, last one from 35) is drawn 8 lines above. Then the shadow.
;-----------------------------------------------------------------------------
; Called from BombFuse, BombLanded, BombLastFuse, BombPause
DrawBomb:
		clr.w   d7                                        ; $0d0b8
		move.b  (ObjectIndex).w,d7                        ; $0d0ba
		suba.l  a1,a1                                     ; $0d0be
		lea.l   (ObjFlags).w,a4                           ; $0d0c0
		tst.b   (a4,d7.w)                                 ; $0d0c4
		beq.w   DrawBomb_Save                             ; $0d0c8
		movea.l (VBlankScreen).w,a1                       ; $0d0cc
		clr.w   d0                                        ; $0d0d0
		clr.w   d1                                        ; $0d0d2
		clr.w   d2                                        ; $0d0d4
		move.b  -$1e(a4,d7.w),d1                          ; $0d0d6
		move.b  -$28(a4,d7.w),d2                          ; $0d0da
		roxl.b  #$1,d2                                    ; $0d0de
		roxl.w  #$1,d1                                    ; $0d0e0
		move.b  -$46(a4,d7.w),d2                          ; $0d0e2
		addi.w  #$60,d2                                   ; $0d0e6
		move.w  #$a,d6                                    ; $0d0ea
		movea.l #SpriteSheetPicture+$6420,a0              ; $0d0ee
		movem.l d1-d2/d6-d7/a1,-(a7)                      ; $0d0f4
		jsr     (EraseSpriteB).l                          ; $0d0f8
		movem.l (a7)+,d1-d2/d6-d7/a1                      ; $0d0fe
		lea.l   (ObjFlags).w,a4                           ; $0d102
		subi.w  #$8,d2                                    ; $0d106
		move.w  #$d,d6                                    ; $0d10a
		lea.l   (FuseSprites).l,a6                        ; $0d10e
		move.b  $46(a4,d7.w),d3                           ; $0d114
		andi.w  #$3f,d3                                   ; $0d118
		cmpi.w  #$23,d3                                   ; $0d11c
		blt.w   DrawBomb_Sprite                           ; $0d120
		move.w  #$23,d3                                   ; $0d124
DrawBomb_Sprite:
		asl.w   #$2,d3                                    ; $0d128
		movea.l (a6,d3.w),a0                              ; $0d12a
		suba.l  a5,a5                                     ; $0d12e
		clr.w   d0                                        ; $0d130
		jsr     (DrawSprite).l                            ; $0d132
DrawBomb_Save:
		lea.l   (ObjScreenPtr).w,a4                       ; $0d138
		move.w  d7,d6                                     ; $0d13c
		asl.w   #$2,d7                                    ; $0d13e
		move.l  a1,(a4,d7.w)                              ; $0d140
		move.l  (VBlankScreen).w,d0                       ; $0d144
		addi.l  #$7800,d0                                 ; $0d148
		subq.l  #$4,d0                                    ; $0d14e
		movea.l d0,a6                                     ; $0d150
		jsr     (DrawBombShadow).l                        ; $0d152
		rts                                               ; $0d158

;-----------------------------------------------------------------------------
; KickBomb - pixel test of the bomb against the foot mark; a hit
; sends it off the way the fighter faces (VX 4, VY -3), +100
;-----------------------------------------------------------------------------
; Called from BombFuse, BombLanded, BombLastFuse, BombPause
KickBomb:
		clr.w   d7                                        ; $0d15a
		move.b  (ObjectIndex).w,d7                        ; $0d15c
		lea.l   (ObjFlags).w,a4                           ; $0d160
		tst.b   (a4,d7.w)                                 ; $0d164
		beq.w   KickBomb_Clear                            ; $0d168
		lea.l   (ObjScreenPtr).w,a6                       ; $0d16c
		move.w  d7,d5                                     ; $0d170
		asl.w   #$2,d5                                    ; $0d172
		move.l  (a6,d5.w),d5                              ; $0d174
		beq.w   KickBomb_Exit                             ; $0d178
		movea.l d5,a1                                     ; $0d17c
		clr.w   d0                                        ; $0d17e
		clr.w   d1                                        ; $0d180
		clr.w   d2                                        ; $0d182
		move.b  -$1e(a4,d7.w),d1                          ; $0d184
		move.b  -$28(a4,d7.w),d2                          ; $0d188
		roxl.b  #$1,d2                                    ; $0d18c
		roxl.w  #$1,d1                                    ; $0d18e
		move.b  -$46(a4,d7.w),d2                          ; $0d190
		addi.w  #$60,d2                                   ; $0d194
		move.w  #$a,d6                                    ; $0d198
		movea.l #SpriteSheetPicture+$6420,a0              ; $0d19c
		movem.l d1-d2/d6-d7/a1,-(a7)                      ; $0d1a2
		jsr     (EraseSpriteHit).l                        ; $0d1a6
		movem.l (a7)+,d1-d2/d6-d7/a1                      ; $0d1ac
		tst.l   d4                                        ; $0d1b0
		beq.w   KickBomb_Erase                            ; $0d1b2
		lea.l   (ObjFlags).w,a4                           ; $0d1b6
		move.b  (a4,d7.w),d0                              ; $0d1ba
		andi.w  #$2,d0                                    ; $0d1be
		bne.w   KickBomb_Erase                            ; $0d1c2
		movem.l d0-d7/a0-a6,-(a7)                         ; $0d1c6
		lea.l   (ObjVX).w,a0                              ; $0d1ca
		move.b  #$4,(a0,d7.w)                             ; $0d1ce
		clr.w   d1                                        ; $0d1d4
		move.b  (ObjectIndex).w,d1                        ; $0d1d6
		clr.w   d2                                        ; $0d1da
		move.b  (BonusPlayer).w,d2                        ; $0d1dc
		lea.l   (ObjFlags).w,a0                           ; $0d1e0
		move.b  #$13,(a0,d1.w)                            ; $0d1e4
		move.b  #$30,$a(a0,d1.w)                          ; $0d1ea
		move.b  #$fd,-$32(a0,d1.w)                        ; $0d1f0
		move.b  #$0,-$3c(a0,d1.w)                         ; $0d1f6
		move.b  #$1,-$14(a0,d1.w)                         ; $0d1fc
		move.b  #$0,-$a(a0,d1.w)                          ; $0d202
		lea.l   (FighterFacing).w,a1                      ; $0d208
		tst.b   (a1,d2.w)                                 ; $0d20c
		beq.w   KickBomb_Score                            ; $0d210
		jsr     (NegateVX).l                              ; $0d214
KickBomb_Score:
		move.b  #$1,(ScoreAdd).w                          ; $0d21a
		move.b  (CurrentFighter).w,-(a7)                  ; $0d220
		move.b  (BonusPlayer).w,(CurrentFighter).w        ; $0d224
		jsr     (AddScoreKeep).w                          ; $0d22a
		move.b  (CurrentFighter).w,(BonusPlayer).w        ; $0d22e
		move.b  (a7)+,(CurrentFighter).w                  ; $0d234
		movem.l (a7)+,d0-d7/a0-a6                         ; $0d238
KickBomb_Erase:
		clr.w   d7                                        ; $0d23c
		move.b  (ObjectIndex).w,d7                        ; $0d23e
		lea.l   (ObjFlags).w,a4                           ; $0d242
		subi.w  #$8,d2                                    ; $0d246
		move.w  #$d,d6                                    ; $0d24a
		lea.l   (FuseSprites).l,a6                        ; $0d24e
		move.b  $46(a4,d7.w),d3                           ; $0d254
		andi.w  #$3f,d3                                   ; $0d258
		cmpi.w  #$23,d3                                   ; $0d25c
		blt.w   KickBomb_Sprite                           ; $0d260
		move.w  #$23,d3                                   ; $0d264
KickBomb_Sprite:
		asl.w   #$2,d3                                    ; $0d268
		movea.l (a6,d3.w),a0                              ; $0d26a
		suba.l  a5,a5                                     ; $0d26e
		clr.w   d0                                        ; $0d270
		jsr     (EraseSprite).l                           ; $0d272
KickBomb_Clear:
		lea.l   (ObjScreenPtr).w,a4                       ; $0d278
		asl.w   #$2,d7                                    ; $0d27c
		clr.l   (a4,d7.w)                                 ; $0d27e
KickBomb_Exit:
		rts                                               ; $0d282
