; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; State 5: bonus round - balls
; $0b706-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; GS5_BonusBalls - bonus round: balls (see docs/BONUS.md)
; Each human player in turn (BonusPlayer 1, then 0) stands in the
; middle with a shield and turns it high/middle/low, left or right
; (ShieldControl). Balls come from both sides (LaunchBall, in
; BallsVBlank). Each one deflected scores 100. Hit by a ball, the
; fighter falls and his turn ends. After 64 balls with no hit:
; bonus 5000 (ScoreAdd $50 = BCD hundreds) and message $15.
;-----------------------------------------------------------------------------
; Called from MainLoop
GS5_BonusBalls:
		clr.w   d0                                        ; $0b706
		clr.w   d1                                        ; $0b708
		clr.w   d2                                        ; $0b70a
		clr.b   (BallsRunning).w                          ; $0b70c
		clr.b   (BonusObjectsOn).w                        ; $0b710
		jsr     (HideFighters).l                          ; $0b714
		jsr     (ClearHitMasks).l                         ; $0b71a
		move.w  #$1,(RecordFighterMask).l                 ; $0b720
		move.w  #$1,(RecordSpriteMask).l                  ; $0b728
		move.b  #$1,(BonusPlayer).w                       ; $0b730
		move.b  #$1,(CurrentFighter).w                    ; $0b736
		lea.l   (ObjScreenPtr).w,a0                       ; $0b73c
		move.w  #$4,d7                                    ; $0b740
GS5_BonusBalls_Loop:
		clr.l   (a0)+                                     ; $0b744
		dbra    d7,GS5_BonusBalls_Loop                    ; $0b746
GS5_NextPlayer:
		move.b  (BonusPlayer).w,d2                        ; $0b74a
		lea.l   (HumanControlled).w,a0                    ; $0b74e
		move.b  (a0,d2.w),d0                              ; $0b752
		beq.w   GS5_TurnOver                              ; $0b756
		move.b  #$14,d0                                   ; $0b75a
		lea.l   (PlayerIconFlash).w,a0                    ; $0b75e
		move.b  d0,(a0,d2.w)                              ; $0b762
		move.w  #$4,d1                                    ; $0b766
		jsr     (ClearObjects).l                          ; $0b76a
		clr.b   (BonusObjectsOn).w                        ; $0b770
		move.b  #$1,(ShieldSprite).w                      ; $0b774
		clr.w   d1                                        ; $0b77a
		clr.w   d0                                        ; $0b77c
		move.b  d0,(BallSpeed).w                          ; $0b77e
		move.b  d0,(BonusLaunched).w                      ; $0b782
		move.b  d0,(BonusAllLaunched).w                   ; $0b786
		move.b  d0,(BonusFallMove).w                      ; $0b78a
		move.b  d0,(BonusPlayerHit).w                     ; $0b78e
		move.b  #$80,(BallSpeedFrac).w                    ; $0b792
		move.b  #$c,(BallGravity).w                       ; $0b798
		move.b  (BonusPlayer).w,d1                        ; $0b79e
		move.b  #$3,d0                                    ; $0b7a2
		move.b  d0,(BonusStartMove).w                     ; $0b7a6
		lea.l   (RequestedMove).w,a0                      ; $0b7aa
		move.b  d0,(a0,d1.w)                              ; $0b7ae
		jsr     (ShieldControl).l                         ; $0b7b2
		move.b  #$1,(ObjFlags+4).w                        ; $0b7b8
		move.b  #$73,(ObjFloor+4).w                       ; $0b7be
		move.b  #$1,(ShieldShown).w                       ; $0b7c4
		move.b  #$16,(RequestedMessage).w                 ; $0b7ca
		move.b  #$64,(MessageTimer).w                     ; $0b7d0
		jsr     (BallsFrame).l                            ; $0b7d6
		jsr     (ClearHitMasks).l                         ; $0b7dc
		move.b  #$1,(BonusObjectsOn).w                    ; $0b7e2
		move.b  #$1,(BallsRunning).w                      ; $0b7e8
		move.b  #$ff,(RequestedMessage).w                 ; $0b7ee
GS5_BonusBalls_Loop2:
		jsr     (BallsFrame).l                            ; $0b7f4
		move.b  (BonusPlayerHit).w,d0                     ; $0b7fa
		bne.w   GS5_StartTurn                             ; $0b7fe
		move.b  (BonusAllLaunched).w,d0                   ; $0b802
		beq.b   GS5_BonusBalls_Loop2                      ; $0b806
		move.b  (ObjectsInPlay).w,d0                      ; $0b808
		bne.b   GS5_BonusBalls_Loop2                      ; $0b80c
		move.b  d0,(ScoreLock).w                          ; $0b80e
		move.w  #$50,d0                                   ; $0b812
		move.b  d0,(MessageValue).w                       ; $0b816
		move.b  d0,(ScoreAdd).w                           ; $0b81a
		jsr     (AddScore).w                              ; $0b81e
		move.b  #$64,(MessageTimer).w                     ; $0b822
		move.b  #$15,(RequestedMessage).w                 ; $0b828
		jsr     (BallsFrame).l                            ; $0b82e
		move.b  #$ff,(RequestedMessage).w                 ; $0b834
		move.b  #$32,(MessageTimer).w                     ; $0b83a
		jsr     (BallsFrame).l                            ; $0b840
		jmp     (GS5_TurnOver).l                          ; $0b846
GS5_StartTurn:
		move.b  (BonusPlayer).w,d2                        ; $0b84c
		lea.l   (OnFloor).w,a0                            ; $0b850
		clr.b   (a0,d2.w)                                 ; $0b854
		lea.l   (HitTaken).w,a0                           ; $0b858
		move.b  #$1,(a0,d2.w)                             ; $0b85c
		move.b  (BonusFallMove).w,d0                      ; $0b862
		lea.l   (RequestedMove).w,a0                      ; $0b866
		move.b  d0,(a0,d2.w)                              ; $0b86a
		jsr     (StartMove).l                             ; $0b86e
GS5_BonusBalls_Loop3:
		clr.w   d0                                        ; $0b874
		clr.w   d1                                        ; $0b876
		clr.w   d2                                        ; $0b878
		move.b  (BonusPlayer).w,d2                        ; $0b87a
		lea.l   (OnFloor).w,a0                            ; $0b87e
		tst.b   (a0,d2.w)                                 ; $0b882
		bne.w   GS5_Landing                               ; $0b886
		jsr     (AnimateFighter).l                        ; $0b88a
GS5_Landing:
		jsr     (ThudOnLanding).l                         ; $0b890
		clr.b   (MessageTimer).w                          ; $0b896
		move.b  #$14,(FramesElapsed).w                    ; $0b89a
		jsr     (BallsFrame).l                            ; $0b8a0
		move.b  (ObjectsInPlay).w,d0                      ; $0b8a6
		bne.b   GS5_BonusBalls_Loop3                      ; $0b8aa
GS5_TurnOver:
		move.b  (BonusPlayer).w,d1                        ; $0b8ac
		subq.b  #$1,d1                                    ; $0b8b0
		bmi.w   GS5_RoundOver                             ; $0b8b2
		move.b  d1,(BonusPlayer).w                        ; $0b8b6
		move.b  d1,(CurrentFighter).w                     ; $0b8ba
		jmp     (GS5_NextPlayer).l                        ; $0b8be
GS5_RoundOver:
		move.w  #$28,d1                                   ; $0b8c4
		jsr     (WaitFrames).w                            ; $0b8c8
		jsr     (HideFighters).l                          ; $0b8cc
		jsr     (RestoreFightArea).l                      ; $0b8d2
		clr.w   (RecordFighterMask).l                     ; $0b8d8
		clr.w   (RecordSpriteMask).l                      ; $0b8de
		jsr     (ClearHitMasks).l                         ; $0b8e4
		clr.b   (BallsRunning).w                          ; $0b8ea
		move.w  #$1,d1                                    ; $0b8ee
		jsr     (WaitFrames).w                            ; $0b8f2
		move.b  #$1,(GameState).w                         ; $0b8f6
		rts                                               ; $0b8fc

;-----------------------------------------------------------------------------
; HideFighters - all three fighters on the blank frame $57, X = $88
;-----------------------------------------------------------------------------
; Called from GS5_BonusBalls
HideFighters:
		move.w  #$57,d0                                   ; $0b8fe
		move.b  d0,(FighterFrame).w                       ; $0b902
		move.b  d0,(FighterFrame+1).w                     ; $0b906
		move.b  d0,(FighterFrame+2).w                     ; $0b90a
		move.b  #$88,(FighterX).w                         ; $0b90e
		move.b  #$88,(FighterX+1).w                       ; $0b914
		move.b  #$88,(FighterX+2).w                       ; $0b91a
		clr.b   (ShieldShown).w                           ; $0b920
		move.b  #$ff,(RequestedMessage).w                 ; $0b924
		move.b  #$0,(MessageTimer).w                      ; $0b92a
		jsr     (BallsFrame).l                            ; $0b930
		jsr     (BallsFrame).l                            ; $0b936
		rts                                               ; $0b93c

;-----------------------------------------------------------------------------
; BallsFrame - one frame of the balls round: redraw the background,
; score, shield, fighter; then WaitFrame. Repeats while MessageTimer
; is non-zero.
;-----------------------------------------------------------------------------
; Called from GS5_BonusBalls, HideFighters
BallsFrame:
		jsr     (EraseSprites).l                          ; $0b93e
		jsr     (UpdateJudge).w                           ; $0b944
		jsr     (ShieldControl).l                         ; $0b948
		jsr     (DrawCurrentFighter).l                    ; $0b94e
		jsr     (DrawShield).l                            ; $0b954
		tst.b   (BubbleShown).w                           ; $0b95a
		beq.w   BallsFrame_Wait                           ; $0b95e
		jsr     (SlantShadows).l                          ; $0b962
BallsFrame_Wait:
		move.b  #$14,(FramesElapsed).w                    ; $0b968
		jsr     (WaitFrame).w                             ; $0b96e
		tst.b   (MessageTimer).w                          ; $0b972
		bne.b   BallsFrame                                ; $0b976
		rts                                               ; $0b978

;-----------------------------------------------------------------------------
; DrawShield - if the shield is up (ShieldShown, object 4 live): draw
; it at object 4's position, 24 lines, picked by ShieldSprite
; (0, 1, 2; AltShield gives the other picture, key B). Shape 1 is
; 32 pixels wide, drawn as two 16-pixel halves.
;-----------------------------------------------------------------------------
; Called from BallsFrame
DrawShield:
		tst.b   (ShieldShown).w                           ; $0b97a
		beq.w   DrawShield_Exit                           ; $0b97e
		tst.b   (ObjFlags+4).w                            ; $0b982
		beq.w   DrawShield_Exit                           ; $0b986
		move.w  #$1,d0                                    ; $0b98a
		movea.l (ScreenBack).w,a1                         ; $0b98e
		clr.w   d1                                        ; $0b992
		clr.w   d2                                        ; $0b994
		move.b  (ObjX+4).w,d1                             ; $0b996
		move.b  (ObjXFrac+4).w,d4                         ; $0b99a
		roxl.b  #$1,d4                                    ; $0b99e
		roxl.w  #$1,d1                                    ; $0b9a0
		move.b  (ObjY+4).w,d2                             ; $0b9a2
		addi.w  #$60,d2                                   ; $0b9a6
		move.w  #$17,d6                                   ; $0b9aa
		movea.l #SpriteSheetPicture+$5b58,a0              ; $0b9ae
		tst.b   (ShieldSprite).w                          ; $0b9b4
		beq.w   DrawShield_Draw                           ; $0b9b8
		movea.l #SpriteSheetPicture+$5b5a,a0              ; $0b9bc
		cmpi.b  #$2,(ShieldSprite).w                      ; $0b9c2
		beq.w   DrawShield_Draw                           ; $0b9c8
		movea.l #SpriteSheetPicture+$5b5c,a0              ; $0b9cc
		tst.w   (AltShield).w                             ; $0b9d2
		beq.w   DrawShield_Draw                           ; $0b9d6
		movea.l #SpriteSheetPicture+$6f40,a0              ; $0b9da
DrawShield_Draw:
		suba.l  a5,a5                                     ; $0b9e0
		jsr     (DrawSprite).l                            ; $0b9e2
		cmpi.b  #$1,(ShieldSprite).w                      ; $0b9e8
		bne.w   DrawShield_Exit                           ; $0b9ee
		addi.w  #$10,d1                                   ; $0b9f2
		lea.l   $2(a0),a0                                 ; $0b9f6
		jsr     (DrawSprite).l                            ; $0b9fa
DrawShield_Exit:
		rts                                               ; $0ba00

;-----------------------------------------------------------------------------
; ClearObjects - d1 = last object: clear flags, speed, position
; and type of objects 0..d1
;-----------------------------------------------------------------------------
; Called from GS5_BonusBalls, GS7_BonusBombs
ClearObjects:
		clr.l   d0                                        ; $0ba02
ClearObjects_Loop:
		lea.l   (ObjFlags).w,a0                           ; $0ba04
		move.b  d0,(a0,d1.w)                              ; $0ba08
		lea.l   (ObjVX).w,a0                              ; $0ba0c
		move.b  d0,(a0,d1.w)                              ; $0ba10
		lea.l   (ObjVXFrac).w,a0                          ; $0ba14
		move.b  d0,(a0,d1.w)                              ; $0ba18
		lea.l   (ObjVY).w,a0                              ; $0ba1c
		move.b  d0,(a0,d1.w)                              ; $0ba20
		lea.l   (ObjVYFrac).w,a0                          ; $0ba24
		move.b  d0,(a0,d1.w)                              ; $0ba28
		lea.l   (ObjType).w,a0                            ; $0ba2c
		move.b  d0,(a0,d1.w)                              ; $0ba30
		lea.l   (ObjGravity).w,a0                         ; $0ba34
		move.b  d0,(a0,d1.w)                              ; $0ba38
		lea.l   (ObjX).w,a0                               ; $0ba3c
		move.b  d0,(a0,d1.w)                              ; $0ba40
		lea.l   (ObjY).w,a0                               ; $0ba44
		move.b  d0,(a0,d1.w)                              ; $0ba48
		lea.l   (ObjXFrac).w,a0                           ; $0ba4c
		move.b  d0,(a0,d1.w)                              ; $0ba50
		dbra    d1,ClearObjects_Loop                      ; $0ba54
		rts                                               ; $0ba58

;-----------------------------------------------------------------------------
; ThudOnLanding - when the fallen fighter reaches frame $2E or $2A,
; play sound $0D/$0E three frames later (DelayedSfx)
;-----------------------------------------------------------------------------
; Called from GS5_BonusBalls, GS7_BonusBombs
ThudOnLanding:
		clr.w   d1                                        ; $0ba5a
		clr.w   d2                                        ; $0ba5c
		move.b  (BonusPlayer).w,d2                        ; $0ba5e
		lea.l   (FighterFrame).w,a0                       ; $0ba62
		move.w  #$d,d1                                    ; $0ba66
		cmpi.b  #$2e,(a0,d2.w)                            ; $0ba6a
		beq.w   ThudOnLanding_Play                        ; $0ba70
		move.w  #$e,d1                                    ; $0ba74
		cmpi.b  #$2a,(a0,d2.w)                            ; $0ba78
		bne.w   ThudOnLanding_Exit                        ; $0ba7e
ThudOnLanding_Play:
		move.b  d1,(DelayedSfx).w                         ; $0ba82
		move.b  #$3,(DelayedSfxTimer).w                   ; $0ba86
ThudOnLanding_Exit:
		rts                                               ; $0ba8c

;-----------------------------------------------------------------------------
; BallsVBlank - the ball physics, run from the VBlank interrupt
; For balls 3..0: shield hit -> sound, reverse, +100; body hit ->
; BonusPlayerHit, the shield flies off, the fighter falls the way
; the ball was going (BonusFallMoves). Then MoveObject and SpinBall,
; and finally shadows, balls and LaunchBall.
;-----------------------------------------------------------------------------
; Called from VBlank
BallsVBlank:
		cmpi.b  #$5,(GameState).w                         ; $0ba8e
		bne.w   BallsVBlank_Exit                          ; $0ba94
		clr.w   d0                                        ; $0ba98
		clr.w   d1                                        ; $0ba9a
		clr.w   d2                                        ; $0ba9c
		move.b  (BallsRunning).w,d0                       ; $0ba9e
		bne.w   BallsVBlank_Go                            ; $0baa2
		jmp     (BallsVBlank_Exit).l                      ; $0baa6
BallsVBlank_Go:
		jsr     (BallCollisions).l                        ; $0baac
		clr.b   (ObjectsInPlay).w                         ; $0bab2
		move.b  #$4,(ObjectIndex).w                       ; $0bab6
BallsVBlank_Object:
		clr.w   d1                                        ; $0babc
		move.b  (ObjectIndex).w,d1                        ; $0babe
		lea.l   (ObjFlags).w,a0                           ; $0bac2
		move.b  (a0,d1.w),d0                              ; $0bac6
		beq.w   BallsVBlank_Next                          ; $0baca
		cmpi.b  #$4,d1                                    ; $0bace
		bge.w   BallsVBlank_Move                          ; $0bad2
		addq.b  #$1,(ObjectsInPlay).w                     ; $0bad6
		lea.l   (ObjFlags).w,a0                           ; $0bada
		move.b  (a0,d1.w),d0                              ; $0bade
		andi.b  #$2,d0                                    ; $0bae2
		bne.w   BallsVBlank_Deflected                     ; $0bae6
		lea.l   (ObjHitShield).w,a0                       ; $0baea
		tst.b   (a0,d1.w)                                 ; $0baee
		beq.w   BallsVBlank_Body                          ; $0baf2
		move.w  d1,d2                                     ; $0baf6
		move.w  d1,-(a7)                                  ; $0baf8
		move.w  #$f,d1                                    ; $0bafa
		lea.l   (ObjType).w,a1                            ; $0bafe
		cmpi.b  #$7,(a1,d2.w)                             ; $0bb02
		bne.w   BallsVBlank_Deflect                       ; $0bb08
		move.w  #$b,d1                                    ; $0bb0c
BallsVBlank_Deflect:
		jsr     (PlaySfx).w                               ; $0bb10
		move.b  #$1e,(BallHitSfxHold).w                   ; $0bb14
		move.w  (a7)+,d1                                  ; $0bb1a
		move.w  #$13,d0                                   ; $0bb1c
		lea.l   (ObjFlags).w,a0                           ; $0bb20
		move.b  d0,(a0,d1.w)                              ; $0bb24
		jsr     (NegateVX).l                              ; $0bb28
		move.b  #$1,(ScoreAdd).w                          ; $0bb2e
		move.b  (CurrentFighter).w,d0                     ; $0bb34
		move.w  d0,-(a7)                                  ; $0bb38
		move.b  (BonusPlayer).w,(CurrentFighter).w        ; $0bb3a
		jsr     (AddScoreKeep).w                          ; $0bb40
		move.w  (a7)+,d0                                  ; $0bb44
		move.b  d0,(CurrentFighter).w                     ; $0bb46
BallsVBlank_Deflected:
		jmp     (BallsVBlank_Move).l                      ; $0bb4a
BallsVBlank_Body:
		lea.l   (ObjHitBody).w,a0                         ; $0bb50
		tst.b   (a0,d1.w)                                 ; $0bb54
		beq.w   BallsVBlank_Move                          ; $0bb58
		tst.b   (BonusPlayerHit).w                        ; $0bb5c
		beq.w   BallsVBlank_HitPlayer                     ; $0bb60
		lea.l   (ObjFlags).w,a0                           ; $0bb64
		move.b  (a0,d1.w),d0                              ; $0bb68
		ori.b   #$10,d0                                   ; $0bb6c
		move.b  d0,(a0,d1.w)                              ; $0bb70
		jsr     (NegateVY).l                              ; $0bb74
		move.w  d1,-(a7)                                  ; $0bb7a
		move.w  #$3,d1                                    ; $0bb7c
		jsr     (PlaySfx).w                               ; $0bb80
		move.w  (a7)+,d1                                  ; $0bb84
		jmp     (BallsVBlank_Bounce).l                    ; $0bb86
BallsVBlank_HitPlayer:
		move.b  #$1,(BonusPlayerHit).w                    ; $0bb8c
		move.b  #$24,(ObjGravity+4).w                     ; $0bb92
		move.b  #$7f,(ObjFloor+4).w                       ; $0bb98
		move.w  d1,-(a7)                                  ; $0bb9e
		move.w  #$11,d1                                   ; $0bba0
		jsr     (PlaySfx).w                               ; $0bba4
		move.b  #$32,(BallHitSfxHold).w                   ; $0bba8
		move.b  #$32,(BounceSfxHold).w                    ; $0bbae
		move.w  (a7)+,d1                                  ; $0bbb4
		clr.w   d2                                        ; $0bbb6
		move.b  (BonusPlayer).w,d2                        ; $0bbb8
		lea.l   (FighterFacing).w,a0                      ; $0bbbc
		move.b  (a0,d2.w),d2                              ; $0bbc0
		lea.l   (ShieldFlyVX).l,a0                        ; $0bbc4
		move.b  (a0,d2.w),(ObjVX+4).w                     ; $0bbca
		lea.l   (ShieldFlyVXFrac).l,a0                    ; $0bbd0
		move.b  (a0,d2.w),(ObjVXFrac+4).w                 ; $0bbd6
		move.b  #$ff,(ObjVY+4).w                          ; $0bbdc
		move.b  #$c0,(ObjVYFrac+4).w                      ; $0bbe2
		lea.l   (ObjVY).w,a0                              ; $0bbe8
		clr.b   (a0,d1.w)                                 ; $0bbec
		lea.l   (ObjVYFrac).w,a0                          ; $0bbf0
		clr.b   (a0,d1.w)                                 ; $0bbf4
		lea.l   (ObjVX).w,a0                              ; $0bbf8
		move.b  (a0,d1.w),d0                              ; $0bbfc
		asl.b   #$1,d0                                    ; $0bc00
		roxl.b  #$1,d0                                    ; $0bc02
		lea.l   (FighterFacing).w,a0                      ; $0bc04
		move.b  (BonusPlayer).w,d2                        ; $0bc08
		move.b  (a0,d2.w),d3                              ; $0bc0c
		eor.b   d3,d0                                     ; $0bc10
		andi.b  #$1,d0                                    ; $0bc12
		move.b  d0,d2                                     ; $0bc16
		lea.l   (BonusFallMoves).l,a0                     ; $0bc18
		move.b  (a0,d2.w),(BonusFallMove).w               ; $0bc1e
BallsVBlank_Bounce:
		lea.l   (ObjFlags).w,a0                           ; $0bc24
		move.b  #$13,(a0,d1.w)                            ; $0bc28
BallsVBlank_Move:
		jsr     (MoveObject).l                            ; $0bc2e
		jsr     (SpinBall).l                              ; $0bc34
BallsVBlank_Next:
		subq.b  #$1,(ObjectIndex).w                       ; $0bc3a
		bpl.w   BallsVBlank_Object                        ; $0bc3e
		move.b  (BonusObjectsOn).w,d0                     ; $0bc42
		beq.w   BallsVBlank_Exit                          ; $0bc46
		jsr     (DrawBalls).l                             ; $0bc4a
		jsr     (DrawBallShadows).l                       ; $0bc50
		jsr     (LaunchBall).l                            ; $0bc56
BallsVBlank_Exit:
		rts                                               ; $0bc5c

;-----------------------------------------------------------------------------
; BonusFallMoves - the moves for falling over when hit in a bonus round.
;-----------------------------------------------------------------------------
BonusFallMoves:
		dc.b	$11,$12	; $0bc5e

;-----------------------------------------------------------------------------
; ShieldFlyVX - x speed (whole, fraction in ShieldFlyVXFrac) of the
; shield when it is knocked away, by facing.
;-----------------------------------------------------------------------------
ShieldFlyVX:
		dc.b	$00,$ff	; $0bc60
ShieldFlyVXFrac:
		dc.b	$40,$c0	; $0bc62

;-----------------------------------------------------------------------------
; SpinBall - step the ball's spin frame (0-8) forwards or backwards
; with the sign of its x speed. With flag $20 set its type flips
; between 0 and 1 every 8 frames (BallTypeCycle): a flashing ball.
;-----------------------------------------------------------------------------
; Called from BallsVBlank
SpinBall:
		clr.w   d1                                        ; $0bc64
		clr.w   d0                                        ; $0bc66
		move.b  (ObjectIndex).w,d1                        ; $0bc68
		lea.l   (ObjVX).w,a0                              ; $0bc6c
		tst.b   (a0,d1.w)                                 ; $0bc70
		bpl.w   SpinBall_Step                             ; $0bc74
		lea.l   (ObjSpin).w,a0                            ; $0bc78
		subq.b  #$1,(a0,d1.w)                             ; $0bc7c
		bpl.w   SpinBall_Flags                            ; $0bc80
		move.b  #$8,(a0,d1.w)                             ; $0bc84
		bra.b   SpinBall_Flags                            ; $0bc8a
SpinBall_Step:
		lea.l   (ObjSpin).w,a0                            ; $0bc8c
		addq.b  #$1,(a0,d1.w)                             ; $0bc90
		cmpi.b  #$9,(a0,d1.w)                             ; $0bc94
		blt.w   SpinBall_Flags                            ; $0bc9a
		clr.b   (a0,d1.w)                                 ; $0bc9e
SpinBall_Flags:
		lea.l   (ObjFlags).w,a0                           ; $0bca2
		move.b  (a0,d1.w),d0                              ; $0bca6
		andi.w  #$20,d0                                   ; $0bcaa
		beq.w   SpinBall_Exit                             ; $0bcae
		lea.l   (ObjType).w,a0                            ; $0bcb2
		move.b  (FrameCounter).w,d0                       ; $0bcb6
		andi.w  #$7,d0                                    ; $0bcba
		bne.w   SpinBall_Exit                             ; $0bcbe
		move.b  (a0,d1.w),d0                              ; $0bcc2
		lea.l   (BallTypeCycle).l,a4                      ; $0bcc6
		move.b  (a4,d0.w),(a0,d1.w)                       ; $0bccc
SpinBall_Exit:
		rts                                               ; $0bcd2

;-----------------------------------------------------------------------------
; BallTypeCycle - next type for a flashing ball (0 and 1 swap).
;-----------------------------------------------------------------------------
BallTypeCycle:
		dc.b	$01,$00,$02,$03,$04,$05,$06,$07	; $0bcd4

;-----------------------------------------------------------------------------
; MoveObject - 8.8 fixed-point motion for object ObjectIndex
; VY += ObjGravity; Y += VY. At ObjFloor it bounces (Y mirrored,
; NegateVY, ObjBounces + 1, a bounce sound). ObjFlags: $08 halve VY
; on each bounce; $20 alternate double/halve VY ($10 = halve next);
; $04 halve VX. X += VX; gone when X leaves 3..$B6 (2-pixel units)
; or drops below the floor past Y $68.
;-----------------------------------------------------------------------------
; Called from BallsVBlank, BombFuse, BombLanded, BombLastFuse, BombPause, FragmentFly
MoveObject:
		clr.w   d0                                        ; $0bcdc
		clr.w   d1                                        ; $0bcde
		clr.w   d2                                        ; $0bce0
		clr.w   d3                                        ; $0bce2
		move.b  (ObjectIndex).w,d1                        ; $0bce4
		lea.l   (ObjVYFrac).w,a0                          ; $0bce8
		move.b  (a0,d1.w),d0                              ; $0bcec
		lea.l   (ObjGravity).w,a1                         ; $0bcf0
		add.b   (a1,d1.w),d0                              ; $0bcf4
		move.b  d0,(a0,d1.w)                              ; $0bcf8
		lea.l   (ObjVY).w,a2                              ; $0bcfc
		move.b  (a2,d1.w),d0                              ; $0bd00
		clr.w   d3                                        ; $0bd04
		addx.b  d3,d0                                     ; $0bd06
		move.b  d0,(a2,d1.w)                              ; $0bd08
		move.b  (a0,d1.w),d0                              ; $0bd0c
		lea.l   (ObjYFrac).w,a3                           ; $0bd10
		add.b   (a3,d1.w),d0                              ; $0bd14
		move.b  d0,(a3,d1.w)                              ; $0bd18
		move.b  (a2,d1.w),d0                              ; $0bd1c
		lea.l   (ObjY).w,a4                               ; $0bd20
		move.b  (a4,d1.w),d3                              ; $0bd24
		addx.b  d3,d0                                     ; $0bd28
		move.b  d0,(a4,d1.w)                              ; $0bd2a
		lea.l   (ObjFloor).w,a0                           ; $0bd2e
		clr.w   d3                                        ; $0bd32
		move.b  (a0,d1.w),d3                              ; $0bd34
		cmp.w   d3,d0                                     ; $0bd38
		blt.w   MoveObject_CheckY                         ; $0bd3a
		lea.l   (ObjFloor).w,a0                           ; $0bd3e
		move.b  (a0,d1.w),d0                              ; $0bd42
		asl.b   #$1,d0                                    ; $0bd46
		lea.l   (ObjY).w,a0                               ; $0bd48
		sub.b   (a0,d1.w),d0                              ; $0bd4c
		move.b  d0,(a0,d1.w)                              ; $0bd50
		jsr     (NegateVY).l                              ; $0bd54
		lea.l   (ObjVY).w,a0                              ; $0bd5a
		move.b  (a0,d1.w),d0                              ; $0bd5e
		or.b    -$a(a0,d1.w),d0                           ; $0bd62
		beq.w   MoveObject_Bounced                        ; $0bd66
		lea.l   (ObjBounces).w,a0                         ; $0bd6a
		addq.b  #$1,(a0,d1.w)                             ; $0bd6e
		tst.b   (BallHitSfxHold).w                        ; $0bd72
		bne.w   MoveObject_Bounced                        ; $0bd76
		tst.b   (BounceSfxHold).w                         ; $0bd7a
		bne.w   MoveObject_Bounced                        ; $0bd7e
		move.b  #$a,(BounceSfxHold).w                     ; $0bd82
		move.w  #$3,d1                                    ; $0bd88
		jsr     (PlaySfx).w                               ; $0bd8c
MoveObject_Bounced:
		clr.w   d1                                        ; $0bd90
		move.b  (ObjectIndex).w,d1                        ; $0bd92
		lea.l   (ObjFlags).w,a0                           ; $0bd96
		move.b  (a0,d1.w),d0                              ; $0bd9a
		andi.w  #$8,d0                                    ; $0bd9e
		beq.w   MoveObject_Skip                           ; $0bda2
		jsr     (HalveVY).l                               ; $0bda6
MoveObject_Skip:
		nop                                               ; $0bdac
		lea.l   (ObjFlags).w,a0                           ; $0bdae
		move.b  (a0,d1.w),d0                              ; $0bdb2
		andi.w  #$20,d0                                   ; $0bdb6
		beq.w   MoveObject_HalveNext                      ; $0bdba
		move.b  (a0,d1.w),d0                              ; $0bdbe
		andi.w  #$10,d0                                   ; $0bdc2
		beq.w   MoveObject_Halve                          ; $0bdc6
		jsr     (HalveVY).l                               ; $0bdca
		lea.l   (ObjFlags).w,a0                           ; $0bdd0
		move.b  (a0,d1.w),d0                              ; $0bdd4
		andi.b  #$ef,d0                                   ; $0bdd8
		move.b  d0,(a0,d1.w)                              ; $0bddc
		jmp     (MoveObject_HalveX).l                     ; $0bde0
MoveObject_Halve:
		lea.l   (ObjVYFrac).w,a0                          ; $0bde6
		move.b  (a0,d1.w),d0                              ; $0bdea
		add.b   (a0,d1.w),d0                              ; $0bdee
		move.b  d0,(a0,d1.w)                              ; $0bdf2
		lea.l   (ObjVY).w,a0                              ; $0bdf6
		move.b  (a0,d1.w),d0                              ; $0bdfa
		addx.b  d0,d0                                     ; $0bdfe
		move.b  d0,(a0,d1.w)                              ; $0be00
		lea.l   (ObjFlags).w,a0                           ; $0be04
		move.b  (a0,d1.w),d0                              ; $0be08
		ori.b   #$30,d0                                   ; $0be0c
		move.b  d0,(a0,d1.w)                              ; $0be10
		jmp     (MoveObject_HalveX).l                     ; $0be14
MoveObject_HalveNext:
		lea.l   (ObjFlags).w,a0                           ; $0be1a
		move.b  (a0,d1.w),d0                              ; $0be1e
		andi.w  #$10,d0                                   ; $0be22
		beq.w   MoveObject_HalveX                         ; $0be26
		jsr     (HalveVY).l                               ; $0be2a
		lea.l   (ObjFlags).w,a0                           ; $0be30
		move.b  (a0,d1.w),d0                              ; $0be34
		andi.b  #$ef,d0                                   ; $0be38
		move.b  d0,(a0,d1.w)                              ; $0be3c
MoveObject_HalveX:
		lea.l   (ObjFlags).w,a0                           ; $0be40
		move.b  (a0,d1.w),d0                              ; $0be44
		andi.w  #$4,d0                                    ; $0be48
		beq.w   MoveObject_MoveX                          ; $0be4c
		jsr     (HalveVX).l                               ; $0be50
		jmp     (MoveObject_MoveX).l                      ; $0be56
MoveObject_CheckY:
		lea.l   (ObjY).w,a0                               ; $0be5c
		clr.w   d0                                        ; $0be60
		move.b  (a0,d1.w),d0                              ; $0be62
		cmpi.w  #$68,d0                                   ; $0be66
		blt.w   MoveObject_MoveX                          ; $0be6a
MoveObject_Remove:
		lea.l   (ObjFlags).w,a0                           ; $0be6e
		clr.b   (a0,d1.w)                                 ; $0be72
		clr.b   -$1e(a0,d1.w)                             ; $0be76
		clr.b   $3c(a0,d1.w)                              ; $0be7a
		jmp     (MoveObject_Exit).l                       ; $0be7e
MoveObject_MoveX:
		lea.l   (ObjXFrac).w,a0                           ; $0be84
		move.b  (a0,d1.w),d0                              ; $0be88
		add.b   $1e(a0,d1.w),d0                           ; $0be8c
		move.b  d0,(a0,d1.w)                              ; $0be90
		clr.w   d0                                        ; $0be94
		move.b  $a(a0,d1.w),d0                            ; $0be96
		move.b  $14(a0,d1.w),d3                           ; $0be9a
		addx.b  d3,d0                                     ; $0be9e
		move.b  d0,$a(a0,d1.w)                            ; $0bea0
		cmpi.w  #$b7,d0                                   ; $0bea4
		bge.b   MoveObject_Remove                         ; $0bea8
		cmpi.w  #$3,d0                                    ; $0beaa
		blt.b   MoveObject_Remove                         ; $0beae
MoveObject_Exit:
		rts                                               ; $0beb0

;-----------------------------------------------------------------------------
; NegateVY - negate object d1's y speed (whole byte and fraction):
; a bounce.
;-----------------------------------------------------------------------------
; Called from BallsVBlank, FragmentHitsPlayer, MoveObject
NegateVY:
		lea.l   (ObjVYFrac).w,a0                          ; $0beb2
		move.b  (a0,d1.w),d0                              ; $0beb6
		eori.b  #$ff,d0                                   ; $0beba
		addq.b  #$1,d0                                    ; $0bebe
		move.b  d0,(a0,d1.w)                              ; $0bec0
		lea.l   (ObjVY).w,a0                              ; $0bec4
		move.b  (a0,d1.w),d0                              ; $0bec8
		eori.b  #$ff,d0                                   ; $0becc
		clr.w   d3                                        ; $0bed0
		addx.b  d3,d0                                     ; $0bed2
		move.b  d0,(a0,d1.w)                              ; $0bed4
		rts                                               ; $0bed8

;-----------------------------------------------------------------------------
; NegateVX - negate object d1's x speed (whole byte and fraction).
;-----------------------------------------------------------------------------
; Called from BallsVBlank, FragmentHitsPlayer, KickBomb, LaunchBall
NegateVX:
		lea.l   (ObjVXFrac).w,a0                          ; $0beda
		move.b  (a0,d1.w),d0                              ; $0bede
		eori.b  #$ff,d0                                   ; $0bee2
		addq.b  #$1,d0                                    ; $0bee6
		move.b  d0,(a0,d1.w)                              ; $0bee8
		lea.l   (ObjVX).w,a0                              ; $0beec
		move.b  (a0,d1.w),d0                              ; $0bef0
		eori.b  #$ff,d0                                   ; $0bef4
		clr.w   d3                                        ; $0bef8
		addx.b  d3,d0                                     ; $0befa
		move.b  d0,(a0,d1.w)                              ; $0befc
		rts                                               ; $0bf00

;-----------------------------------------------------------------------------
; HalveVY - halve object d1's y speed (signed, with its fraction).
;-----------------------------------------------------------------------------
; Called from MoveObject
HalveVY:
		lea.l   (ObjVY).w,a0                              ; $0bf02
		move.b  (a0,d1.w),d0                              ; $0bf06
		asr.b   #$1,d0                                    ; $0bf0a
		move.b  d0,(a0,d1.w)                              ; $0bf0c
		lea.l   (ObjVYFrac).w,a0                          ; $0bf10
		move.b  (a0,d1.w),d0                              ; $0bf14
		roxr.b  #$1,d0                                    ; $0bf18
		move.b  d0,(a0,d1.w)                              ; $0bf1a
		rts                                               ; $0bf1e

;-----------------------------------------------------------------------------
; HalveVX - halve object d1's x speed (signed, with its fraction).
;-----------------------------------------------------------------------------
; Called from MoveObject
HalveVX:
		lea.l   (ObjVX).w,a0                              ; $0bf20
		move.b  (a0,d1.w),d0                              ; $0bf24
		asr.b   #$1,d0                                    ; $0bf28
		move.b  d0,(a0,d1.w)                              ; $0bf2a
		lea.l   (ObjVXFrac).w,a0                          ; $0bf2e
		move.b  (a0,d1.w),d0                              ; $0bf32
		roxr.b  #$1,d0                                    ; $0bf36
		move.b  d0,(a0,d1.w)                              ; $0bf38
		rts                                               ; $0bf3c

;-----------------------------------------------------------------------------
; LaunchBall - LaunchTimer += BallSpeed each frame; at $2C, put a
; ball in the first free slot 0-3 (BonusLaunched + 1; 64 = all
; launched). Start: Y = BallStartY[random], X = left or right edge
; (random), VX = BallSpeed (towards the middle), gravity =
; BallGravity (+1 per ball, to $38). BallSpeed rises by 8/256 a ball
; up to BallSpeedCap[BallsRoundCount]. Slots from
; BallPlainSlots[BallsRoundCount] up get the flashing, skipping ball
; (flags $31, type 1); others a random type 0-7.
;-----------------------------------------------------------------------------
; Called from BallsVBlank
LaunchBall:
		clr.w   d0                                        ; $0bf3e
		clr.w   d1                                        ; $0bf40
		clr.w   d2                                        ; $0bf42
		move.b  (BonusPlayerHit).w,d0                     ; $0bf44
		bne.w   LaunchBall_Exit                           ; $0bf48
		move.b  (LaunchTimer).w,d0                        ; $0bf4c
		cmpi.w  #$2c,d0                                   ; $0bf50
		bge.w   LaunchBall_FindSlot                       ; $0bf54
		move.b  (LaunchTimerFrac).w,d0                    ; $0bf58
		add.b   (BallSpeedFrac).w,d0                      ; $0bf5c
		move.b  d0,(LaunchTimerFrac).w                    ; $0bf60
		move.b  (LaunchTimer).w,d0                        ; $0bf64
		move.b  (BallSpeed).w,d3                          ; $0bf68
		addx.b  d3,d0                                     ; $0bf6c
		move.b  d0,(LaunchTimer).w                        ; $0bf6e
		jmp     (LaunchBall_Exit).l                       ; $0bf72
LaunchBall_FindSlot:
		move.w  #$3,d1                                    ; $0bf78
LaunchBall_Loop:
		lea.l   (ObjFlags).w,a0                           ; $0bf7c
		move.b  (a0,d1.w),d0                              ; $0bf80
		beq.w   LaunchBall_Slot                           ; $0bf84
		subq.b  #$1,d1                                    ; $0bf88
		bpl.b   LaunchBall_Loop                           ; $0bf8a
		jmp     (LaunchBall_Exit).l                       ; $0bf8c
LaunchBall_Slot:
		move.b  d1,(ObjectIndex).w                        ; $0bf92
		move.b  (BonusLaunched).w,d0                      ; $0bf96
		cmpi.b  #$40,d0                                   ; $0bf9a
		blt.w   LaunchBall_Count                          ; $0bf9e
		move.b  #$1,(BonusAllLaunched).w                  ; $0bfa2
		jmp     (LaunchBall_Exit).l                       ; $0bfa8
LaunchBall_Count:
		addq.b  #$1,(BonusLaunched).w                     ; $0bfae
		clr.w   d1                                        ; $0bfb2
		move.b  (ObjectIndex).w,d1                        ; $0bfb4
		move.b  (BallGravity).w,d0                        ; $0bfb8
		lea.l   (ObjGravity).w,a0                         ; $0bfbc
		move.b  d0,(a0,d1.w)                              ; $0bfc0
		move.w  #$55,d0                                   ; $0bfc4
		lea.l   (ObjFloor).w,a0                           ; $0bfc8
		move.b  d0,(a0,d1.w)                              ; $0bfcc
		move.b  (FrameCounter).w,d0                       ; $0bfd0
		ror.b   #$4,d0                                    ; $0bfd4
		move.b  (WavePhase).l,d3                          ; $0bfd6
		eor.b   d3,d0                                     ; $0bfdc
		add.b   (WavePhase+3).l,d0                        ; $0bfde
		move.b  d0,d4                                     ; $0bfe4
		andi.w  #$7,d0                                    ; $0bfe6
		move.w  d0,d2                                     ; $0bfea
		lea.l   (BallStartY).l,a0                         ; $0bfec
		lea.l   (ObjY).w,a1                               ; $0bff2
		move.b  (a0,d2.w),(a1,d1.w)                       ; $0bff6
		lea.l   (ObjYFrac).w,a0                           ; $0bffc
		clr.b   (a0,d1.w)                                 ; $0c000
		lea.l   (ObjVYFrac).w,a0                          ; $0c004
		clr.b   (a0,d1.w)                                 ; $0c008
		lea.l   (ObjVY).w,a0                              ; $0c00c
		clr.b   (a0,d1.w)                                 ; $0c010
		lea.l   (ObjFlags).w,a0                           ; $0c014
		move.b  #$1,(a0,d1.w)                             ; $0c018
		lea.l   (ObjVXFrac).w,a0                          ; $0c01e
		move.b  (BallSpeedFrac).w,(a0,d1.w)               ; $0c022
		lea.l   (ObjVX).w,a0                              ; $0c028
		move.b  (BallSpeed).w,(a0,d1.w)                   ; $0c02c
		move.b  d4,d0                                     ; $0c032
		bpl.w   LaunchBall_Left                           ; $0c034
		lea.l   (ObjX).w,a0                               ; $0c038
		move.b  #$b6,(a0,d1.w)                            ; $0c03c
		jsr     (NegateVX).l                              ; $0c042
		jmp     (LaunchBall_Speed).l                      ; $0c048
LaunchBall_Left:
		lea.l   (ObjX).w,a0                               ; $0c04e
		move.b  #$4,(a0,d1.w)                             ; $0c052
LaunchBall_Speed:
		clr.b   (LaunchTimerFrac).w                       ; $0c058
		clr.b   (LaunchTimer).w                           ; $0c05c
		move.b  (BallsRoundCount).w,d0                    ; $0c060
		andi.w  #$7,d0                                    ; $0c064
		move.w  d0,d2                                     ; $0c068
		move.b  (BallSpeed).w,d0                          ; $0c06a
		cmpi.b  #$1,d0                                    ; $0c06e
		blt.w   LaunchBall_Faster                         ; $0c072
		move.b  (BallSpeedFrac).w,d0                      ; $0c076
		lea.l   (BallSpeedCap).l,a0                       ; $0c07a
		clr.w   d3                                        ; $0c080
		move.b  (a0,d2.w),d3                              ; $0c082
		cmp.w   d3,d0                                     ; $0c086
		bge.w   LaunchBall_Gravity                        ; $0c088
LaunchBall_Faster:
		move.b  (BallSpeedFrac).w,d0                      ; $0c08c
		addq.b  #$8,d0                                    ; $0c090
		move.b  d0,(BallSpeedFrac).w                      ; $0c092
		clr.w   d3                                        ; $0c096
		move.b  (BallSpeed).w,d0                          ; $0c098
		addx.b  d3,d0                                     ; $0c09c
		move.b  d0,(BallSpeed).w                          ; $0c09e
LaunchBall_Gravity:
		move.b  (BallGravity).w,d0                        ; $0c0a2
		cmpi.b  #$38,d0                                   ; $0c0a6
		bge.w   LaunchBall_Kind                           ; $0c0aa
		addq.b  #$1,(BallGravity).w                       ; $0c0ae
LaunchBall_Kind:
		clr.w   d1                                        ; $0c0b2
		move.b  (ObjectIndex).w,d1                        ; $0c0b4
		jsr     (Random).w                                ; $0c0b8
		andi.w  #$7,d0                                    ; $0c0bc
		lea.l   (ObjSpin).w,a0                            ; $0c0c0
		move.b  d0,(a0,d1.w)                              ; $0c0c4
		lea.l   (ObjType).w,a0                            ; $0c0c8
		move.b  d0,(a0,d1.w)                              ; $0c0cc
		move.w  d1,d0                                     ; $0c0d0
		clr.w   d3                                        ; $0c0d2
		lea.l   (BallPlainSlots).l,a0                     ; $0c0d4
		move.b  (a0,d2.w),d3                              ; $0c0da
		cmp.w   d3,d0                                     ; $0c0de
		blt.w   LaunchBall_Exit                           ; $0c0e0
		lea.l   (ObjFlags).w,a0                           ; $0c0e4
		move.b  #$31,(a0,d1.w)                            ; $0c0e8
		move.b  (FrameCounter).w,d0                       ; $0c0ee
		add.b   (WavePhase+6).l,d0                        ; $0c0f2
		andi.w  #$1,d0                                    ; $0c0f8
		move.w  d0,d2                                     ; $0c0fc
		lea.l   (ObjType).w,a0                            ; $0c0fe
		move.b  #$1,(a0,d1.w)                             ; $0c102
		lea.l   (ObjSpin).w,a0                            ; $0c108
		move.b  #$0,(a0,d1.w)                             ; $0c10c
		lea.l   (BallStartY).l,a0                         ; $0c112
		lea.l   (ObjY).w,a1                               ; $0c118
		move.b  (a0,d2.w),(a1,d1.w)                       ; $0c11c
LaunchBall_Exit:
		rts                                               ; $0c122

;-----------------------------------------------------------------------------
; BallStartY - start heights of a new ball, picked at random.
;-----------------------------------------------------------------------------
BallStartY:
		dc.b	$20,$30,$40,$20,$30,$40,$20,$20	; $0c124

;-----------------------------------------------------------------------------
; BallPlainSlots - per balls round: slots from this one up get the
; flashing, skipping ball.
;-----------------------------------------------------------------------------
BallPlainSlots:
		dc.b	$04,$03,$03,$04,$02,$01,$00,$01	; $0c12c

;-----------------------------------------------------------------------------
; BallSpeedCap - per balls round: top speed of new balls.
;-----------------------------------------------------------------------------
BallSpeedCap:
		dc.b	$40,$60,$80,$a0,$c0,$e0,$e0,$00              ; $0c134
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00              ; $0c13c
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00              ; $0c144

;-----------------------------------------------------------------------------
; ShadowShape - the bonus-round shadow: 16 pixels wide, read from the
; bottom up so a higher object gets a smaller shadow.
;-----------------------------------------------------------------------------
ShadowShape:
		dc.w	%0000111111000000                            ; $0c14c
		dc.w	%0011111111110000                            ; $0c14e
		dc.w	%0111111111111000                            ; $0c150
		dc.w	%1111111111111100                            ; $0c152
		dc.w	%1111111111111100                            ; $0c154
		dc.w	%1111111111111100                            ; $0c156
		dc.w	%1111111111111100                            ; $0c158
		dc.w	%0111111111111000                            ; $0c15a
		dc.w	%0011111111110000                            ; $0c15c
		dc.w	%0000111111000000                            ; $0c15e
		dc.w	%0000000000000000                            ; $0c160
		dc.w	%0000000000000000                            ; $0c162

;-----------------------------------------------------------------------------
; DrawBallShadows - a shadow under each ball, smaller the higher it is
;-----------------------------------------------------------------------------
; Called from BallsVBlank
DrawBallShadows:
		clr.w   d0                                        ; $0c164
		move.b  #$3,(ObjectIndex).w                       ; $0c166
		move.l  (VBlankScreen).w,d7                       ; $0c16c
		addi.l  #$7800,d7                                 ; $0c170
		subq.l  #$4,d7                                    ; $0c176
		movea.l d7,a6                                     ; $0c178
DrawBallShadows_Loop:
		jsr     (DrawObjShadow).l                         ; $0c17a
		subq.b  #$1,(ObjectIndex).w                       ; $0c180
		bpl.b   DrawBallShadows_Loop                      ; $0c184
		rts                                               ; $0c186

;-----------------------------------------------------------------------------
; DrawBombShadow - first put back plane 0 of the 8 lines under last
; frame's shadow (ObjShadowPtr) from the arena picture, then draw
; the shadow (DrawObjShadow with the ground one line lower).
;-----------------------------------------------------------------------------
; Called from DrawBomb
DrawBombShadow:
		clr.w   d7                                        ; $0c188
		move.b  (ObjectIndex).w,d7                        ; $0c18a
		move.w  d7,d5                                     ; $0c18e
		asl.w   #$2,d5                                    ; $0c190
		lea.l   (ObjShadowPtr).w,a3                       ; $0c192
		move.l  (a3,d5.w),d5                              ; $0c196
		beq.w   DrawBombShadow_Go                         ; $0c19a
		movea.l d5,a3                                     ; $0c19e
		andi.l  #$7ffe,d5                                 ; $0c1a0
		addi.l  #$2c5ca,d5                                ; $0c1a6
		movea.l d5,a4                                     ; $0c1ac
		move.l  (a4),(a3)                                 ; $0c1ae
		move.l  $a0(a4),$a0(a3)                           ; $0c1b0
		move.l  $140(a4),$140(a3)                         ; $0c1b6
		move.l  $1e0(a4),$1e0(a3)                         ; $0c1bc
		move.l  $280(a4),$280(a3)                         ; $0c1c2
		move.l  $320(a4),$320(a3)                         ; $0c1c8
		move.l  $3c0(a4),$3c0(a3)                         ; $0c1ce
		move.l  $460(a4),$460(a3)                         ; $0c1d4
DrawBombShadow_Go:
		lea.l   (ObjY).w,a3                               ; $0c1da
		move.w  #$b6,d0                                   ; $0c1de
		bra.b   DrawObjShadow_Size                        ; $0c1e2

;-----------------------------------------------------------------------------
; DrawObjShadow - the shadow of object ObjectIndex in plane 0 of the
; screen at a6: 8 lines of ShadowShape, smaller the higher the object
; (none from 8 lines up), clipped at the screen edges. In the bombs
; round a moving object remembers where it went (ObjShadowPtr).
;-----------------------------------------------------------------------------
; Called from DrawBallShadows
DrawObjShadow:
		clr.w   d7                                        ; $0c1e4
		move.b  (ObjectIndex).w,d7                        ; $0c1e6
		lea.l   (ObjY).w,a3                               ; $0c1ea
		move.w  #$b5,d0                                   ; $0c1ee
DrawObjShadow_Size:
		sub.b   (a3,d7.w),d0                              ; $0c1f2
		subi.b  #$60,d0                                   ; $0c1f6
		move.w  d7,d5                                     ; $0c1fa
		asl.w   #$2,d5                                    ; $0c1fc
		lea.l   (ObjShadowPtr).w,a3                       ; $0c1fe
		clr.l   (a3,d5.w)                                 ; $0c202
		cmpi.w  #$8,d0                                    ; $0c206
		bge.w   DrawObjShadow_Exit                        ; $0c20a
		add.w   d0,d0                                     ; $0c20e
		lea.l   (ShadowShape).l,a0                        ; $0c210
		suba.w  d0,a0                                     ; $0c216
		lea.l   (ObjX).w,a3                               ; $0c218
		clr.w   d1                                        ; $0c21c
		move.b  (a3,d7.w),d1                              ; $0c21e
		lea.l   (EdgeMaskMid).l,a4                        ; $0c222
		cmpi.w  #$10,d1                                   ; $0c228
		bge.w   DrawObjShadow_Right                       ; $0c22c
		lea.l   (EdgeMaskLeft).l,a4                       ; $0c230
		cmpi.w  #$8,d1                                    ; $0c236
		blt.w   DrawObjShadow_Exit                        ; $0c23a
		bra.b   DrawObjShadow_Draw                        ; $0c23e
DrawObjShadow_Right:
		cmpi.w  #$a8,d1                                   ; $0c240
		blt.w   DrawObjShadow_Draw                        ; $0c244
		lea.l   (EdgeMaskRight).l,a4                      ; $0c248
		cmpi.w  #$b0,d1                                   ; $0c24e
		bge.w   DrawObjShadow_Exit                        ; $0c252
DrawObjShadow_Draw:
		move.b  d1,d7                                     ; $0c256
		andi.w  #$7,d7                                    ; $0c258
		add.w   d7,d7                                     ; $0c25c
		andi.w  #$f8,d1                                   ; $0c25e
		lsr.w   #$2,d1                                    ; $0c262
		movea.l a6,a1                                     ; $0c264
		adda.w  d1,a1                                     ; $0c266
		move.w  #$7,d6                                    ; $0c268
		cmpi.b  #$7,(GameState).w                         ; $0c26c
		bne.w   DrawObjShadow_Loop                        ; $0c272
		move.b  (ObjectIndex).w,d1                        ; $0c276
		lea.l   (ObjVX).w,a5                              ; $0c27a
		move.b  (a5,d1.w),d0                              ; $0c27e
		or.b    $a(a5,d1.w),d0                            ; $0c282
		beq.w   DrawObjShadow_Loop                        ; $0c286
		asl.w   #$2,d1                                    ; $0c28a
		lea.l   (ObjShadowPtr).w,a5                       ; $0c28c
		move.l  a1,(a5,d1.w)                              ; $0c290
DrawObjShadow_Loop:
		moveq   #0,d0                                     ; $0c294
		move.w  (a0)+,d0                                  ; $0c296
		move.l  (a4),d4                                   ; $0c298
		swap    d4                                        ; $0c29a
		ror.l   d7,d0                                     ; $0c29c
		and.l   d4,d0                                     ; $0c29e
		move.l  d0,d4                                     ; $0c2a0
		not.l   d4                                        ; $0c2a2
		move.w  d4,d5                                     ; $0c2a4
		and.w   (a1),d5                                   ; $0c2a6
		or.w    d0,d5                                     ; $0c2a8
		move.w  d5,(a1)                                   ; $0c2aa
		swap    d0                                        ; $0c2ac
		swap    d4                                        ; $0c2ae
		move.w  d4,d5                                     ; $0c2b0
		and.w   $2(a1),d5                                 ; $0c2b2
		or.w    d0,d5                                     ; $0c2b6
		move.w  d5,$2(a1)                                 ; $0c2b8
		lea.l   $a0(a1),a1                                ; $0c2bc
		dbra    d6,DrawObjShadow_Loop                     ; $0c2c0
DrawObjShadow_Exit:
		rts                                               ; $0c2c4

;-----------------------------------------------------------------------------
; DrawBalls - from the VBlank: draw the four balls on VBlankScreen
; (12 lines, picture by type x $6E0 + spin frame), and keep each one's
; screen address in ObjScreenPtr.
;-----------------------------------------------------------------------------
; Called from BallsVBlank
DrawBalls:
		clr.w   d1                                        ; $0c2c6
		clr.w   d2                                        ; $0c2c8
		movea.l (VBlankScreen).w,a1                       ; $0c2ca
		move.w  #$0,d0                                    ; $0c2ce
		move.w  #$b,d6                                    ; $0c2d2
		suba.l  a5,a5                                     ; $0c2d6
		lea.l   (ObjX).w,a2                               ; $0c2d8
		lea.l   (ObjY).w,a3                               ; $0c2dc
		lea.l   (ObjScreenPtr).w,a6                       ; $0c2e0
		move.w  #$3,d3                                    ; $0c2e4
DrawBalls_Loop:
		movea.l #SpriteSheetPicture+$1860,a0              ; $0c2e8
		move.b  (a2,d3.w),d1                              ; $0c2ee
		move.b  -$a(a2,d3.w),d4                           ; $0c2f2
		roxl.b  #$1,d4                                    ; $0c2f6
		roxl.w  #$1,d1                                    ; $0c2f8
		move.b  (a3,d3.w),d2                              ; $0c2fa
		addi.w  #$60,d2                                   ; $0c2fe
		clr.l   d4                                        ; $0c302
		move.b  $3c(a2,d3.w),d4                           ; $0c304
		mulu.w  #$6e0,d4                                  ; $0c308
		adda.l  d4,a0                                     ; $0c30c
		clr.l   d4                                        ; $0c30e
		move.b  $46(a2,d3.w),d4                           ; $0c310
		add.w   d4,d4                                     ; $0c314
		adda.l  d4,a0                                     ; $0c316
		jsr     (DrawSprite).l                            ; $0c318
		move.w  d3,d4                                     ; $0c31e
		asl.w   #$2,d4                                    ; $0c320
		move.l  a1,(a6,d4.w)                              ; $0c322
		dbra    d3,DrawBalls_Loop                         ; $0c326
		rts                                               ; $0c32a

;-----------------------------------------------------------------------------
; BallCollisions - pixel test of each ball against the fighter
; (ObjHitBody) and the shield (ObjHitShield), only near the middle
; of the screen unless the fighter is already hit
;-----------------------------------------------------------------------------
; Called from BallsVBlank
BallCollisions:
		lea.l   (ObjHitBody).w,a0                         ; $0c32c
		lea.l   (ObjHitShield).w,a1                       ; $0c330
		clr.w   d0                                        ; $0c334
		move.b  #$3,d0                                    ; $0c336
BallCollisions_Loop:
		clr.b   (a0,d0.w)                                 ; $0c33a
		clr.b   (a1,d0.w)                                 ; $0c33e
		dbra    d0,BallCollisions_Loop                    ; $0c342
		clr.w   d1                                        ; $0c346
		clr.w   d2                                        ; $0c348
		move.w  #$b,d6                                    ; $0c34a
		suba.l  a5,a5                                     ; $0c34e
		lea.l   (ObjX).w,a2                               ; $0c350
		lea.l   (ObjY).w,a3                               ; $0c354
		lea.l   (ObjScreenPtr).w,a4                       ; $0c358
		move.w  #$3,d3                                    ; $0c35c
BallCollisions_Loop2:
		move.w  d3,d4                                     ; $0c360
		asl.w   #$2,d4                                    ; $0c362
		move.l  (a4,d4.w),d4                              ; $0c364
		beq.w   BallCollisions_Next                       ; $0c368
		movea.l d4,a1                                     ; $0c36c
		clr.l   d1                                        ; $0c36e
		move.b  (a2,d3.w),d1                              ; $0c370
		move.b  -$a(a2,d3.w),d4                           ; $0c374
		roxl.b  #$1,d4                                    ; $0c378
		roxl.w  #$1,d1                                    ; $0c37a
		move.b  (a3,d3.w),d2                              ; $0c37c
		addi.w  #$60,d2                                   ; $0c380
		movea.l #SpriteSheetPicture+$1860,a0              ; $0c384
		clr.l   d4                                        ; $0c38a
		move.b  $3c(a2,d3.w),d4                           ; $0c38c
		mulu.w  #$6e0,d4                                  ; $0c390
		adda.l  d4,a0                                     ; $0c394
		clr.l   d4                                        ; $0c396
		move.b  $46(a2,d3.w),d4                           ; $0c398
		add.w   d4,d4                                     ; $0c39c
		adda.l  d4,a0                                     ; $0c39e
		clr.l   d0                                        ; $0c3a0
		jsr     (EraseSprite).l                           ; $0c3a2
		tst.b   (BonusPlayerHit).w                        ; $0c3a8
		bne.w   BallCollisions_Test                       ; $0c3ac
		cmpi.w  #$77,d1                                   ; $0c3b0
		blt.w   BallCollisions_Next                       ; $0c3b4
		cmpi.w  #$10e,d1                                  ; $0c3b8
		bge.w   BallCollisions_Next                       ; $0c3bc
BallCollisions_Test:
		jsr     (DrawSpriteHit).l                         ; $0c3c0
		tst.l   d0                                        ; $0c3c6
		beq.w   BallCollisions_Shield                     ; $0c3c8
		lea.l   (ObjHitBody).w,a1                         ; $0c3cc
		move.b  #$1,(a1,d3.w)                             ; $0c3d0
BallCollisions_Shield:
		tst.l   d1                                        ; $0c3d6
		beq.w   BallCollisions_Next                       ; $0c3d8
		lea.l   (ObjHitShield).w,a1                       ; $0c3dc
		move.b  #$1,(a1,d3.w)                             ; $0c3e0
BallCollisions_Next:
		dbra    d3,BallCollisions_Loop2                   ; $0c3e6
		rts                                               ; $0c3ea

;-----------------------------------------------------------------------------
; ShieldControl - the joystick (ShieldJoyDir: 8 directions -> 1-8)
; moves through ShieldStates[state*9 + dir]: 7 positions, 0-3
; facing one way, 4-6 the other ($80+n = turn round). Each position
; sets shield X/Y and sprite, facing, fighter frame and X.
;-----------------------------------------------------------------------------
; Called from BallsFrame, GS5_BonusBalls
ShieldControl:
		clr.w   d0                                        ; $0c3ec
		clr.w   d1                                        ; $0c3ee
		clr.w   d2                                        ; $0c3f0
		tst.b   (BonusPlayerHit).w                        ; $0c3f2
		bne.w   ShieldControl_Exit                        ; $0c3f6
		move.b  (BonusPlayer).w,d2                        ; $0c3fa
		lea.l   (Joy1State).w,a0                          ; $0c3fe
		move.b  (a0,d2.w),d0                              ; $0c402
		andi.w  #$f,d0                                    ; $0c406
		move.b  d0,d1                                     ; $0c40a
		lea.l   (ShieldJoyDir).l,a0                       ; $0c40c
		move.b  (a0,d1.w),(JoyValue).w                    ; $0c412
		lea.l   (RequestedMove).w,a0                      ; $0c418
		move.b  (a0,d2.w),d0                              ; $0c41c
		mulu.w  #$9,d0                                    ; $0c420
		add.b   (JoyValue).w,d0                           ; $0c424
		move.b  d0,d1                                     ; $0c428
		lea.l   (ShieldStates).l,a0                       ; $0c42a
		move.b  (a0,d1.w),d0                              ; $0c430
		bpl.w   ShieldControl_Set                         ; $0c434
		andi.w  #$3,d0                                    ; $0c438
		move.b  d0,(JoyValue).w                           ; $0c43c
		lea.l   (FighterFacing).w,a0                      ; $0c440
		move.b  (a0,d2.w),d0                              ; $0c444
		eori.b  #$1,d0                                    ; $0c448
		asl.b   #$2,d0                                    ; $0c44c
		add.b   (JoyValue).w,d0                           ; $0c44e
ShieldControl_Set:
		lea.l   (RequestedMove).w,a0                      ; $0c452
		move.b  d0,(a0,d2.w)                              ; $0c456
		move.b  d0,d1                                     ; $0c45a
		lea.l   (ShieldXTable).l,a0                       ; $0c45c
		move.b  (a0,d1.w),(ObjX+4).w                      ; $0c462
		andi.b  #$f8,(ObjX+4).w                           ; $0c468
		lea.l   (ShieldYTable).l,a0                       ; $0c46e
		move.b  (a0,d1.w),(ObjY+4).w                      ; $0c474
		lea.l   (ShieldSpriteTable).l,a0                  ; $0c47a
		move.b  (a0,d1.w),(ShieldSprite).w                ; $0c480
		lea.l   (ShieldFacing).l,a0                       ; $0c486
		lea.l   (FighterFacing).w,a1                      ; $0c48c
		move.b  (a0,d1.w),(a1,d2.w)                       ; $0c490
		lea.l   (ShieldFrame).l,a0                        ; $0c496
		lea.l   (FighterFrame).w,a1                       ; $0c49c
		move.b  (a0,d1.w),(a1,d2.w)                       ; $0c4a0
		lea.l   (ShieldFighterX).l,a0                     ; $0c4a6
		lea.l   (FighterX).w,a1                           ; $0c4ac
		move.b  (a0,d1.w),(a1,d2.w)                       ; $0c4b0
		andi.b  #$f8,(a1,d2.w)                            ; $0c4b6
ShieldControl_Exit:
		rts                                               ; $0c4bc

;-----------------------------------------------------------------------------
; ShieldJoyDir - joystick bits (up, down, left, right) -> direction
; 1-8, 0 = none.
;-----------------------------------------------------------------------------
ShieldJoyDir:
		dc.b	$00,$00,$00,$00,$00,$06,$04,$05,$00,$02,$00,$01,$00,$08,$07,$03 ; $0c4be

;-----------------------------------------------------------------------------
; ShieldStates - 7 shield positions x 9 directions: the next position
; ($80+n: turn round to position n).
;-----------------------------------------------------------------------------
ShieldStates:
		dc.b	$00,$01,$01,$00,$04,$03,$03,$00,$01          ; $0c4ce
		dc.b	$00,$01,$02,$01,$03,$03,$03,$00,$02          ; $0c4d7
		dc.b	$01,$01,$02,$02,$03,$03,$06,$01,$02          ; $0c4e0
		dc.b	$00,$01,$02,$03,$04,$05,$06,$80,$82          ; $0c4e9
		dc.b	$00,$03,$03,$04,$04,$05,$05,$04,$05          ; $0c4f2
		dc.b	$03,$03,$03,$05,$04,$05,$06,$04,$06          ; $0c4fb
		dc.b	$03,$03,$02,$06,$05,$05,$06,$05,$06          ; $0c504

;-----------------------------------------------------------------------------
; ShieldSpriteTable - per shield position: shield picture, x, fighter x, y,
; facing and fighter frame (this and the next five tables).
;-----------------------------------------------------------------------------
ShieldSpriteTable:
		dc.b	$00,$00,$00,$01,$02,$02,$02	; $0c50d
ShieldXTable:
		dc.b	$58,$58,$58,$58,$68,$68,$68	; $0c514
ShieldFighterX:
		dc.b	$48,$48,$48,$48,$58,$58,$58	; $0c51b
ShieldYTable:
		dc.b	$20,$35,$4a,$35,$20,$35,$4a	; $0c522
ShieldFacing:
		dc.b	$01,$01,$01,$01,$00,$00,$00	; $0c529
ShieldFrame:
		dc.b	$18,$23,$22,$3a,$18,$23,$22,$00	; $0c530

;-----------------------------------------------------------------------------
; PrintHexLong / Word / Byte - unused debug routines: print d0 as
; hex digits with DrawPanelChar
;-----------------------------------------------------------------------------
PrintHexLong:
		movem.l d0/d2,-(a7)                               ; $0c538
		swap    d0                                        ; $0c53c
		jsr     (PrintHexWord).l                          ; $0c53e
		swap    d0                                        ; $0c544
		jsr     (PrintHexWord).l                          ; $0c546
		movem.l (a7)+,d0/d2                               ; $0c54c
		rts                                               ; $0c550

;-----------------------------------------------------------------------------
; PrintHexWord - debug: print d0.w as 4 hex digits on the panel at
; column d1 (no callers left; see PrintHexLong).
;-----------------------------------------------------------------------------
; Called from PrintHexLong
PrintHexWord:
		movem.l d0/d2,-(a7)                               ; $0c552
		ror.w   #$8,d0                                    ; $0c556
		jsr     (PrintHexByte).l                          ; $0c558
		ror.w   #$8,d0                                    ; $0c55e
		jsr     (PrintHexByte).l                          ; $0c560
		movem.l (a7)+,d0/d2                               ; $0c566
		rts                                               ; $0c56a

;-----------------------------------------------------------------------------
; PrintHexByte - debug: print d0.b as 2 hex digits on the panel.
;-----------------------------------------------------------------------------
; Called from PrintHexWord
PrintHexByte:
		movem.l d0/d2,-(a7)                               ; $0c56c
		move.w  d0,d2                                     ; $0c570
		lsr.w   #$4,d0                                    ; $0c572
		andi.w  #$f,d0                                    ; $0c574
		cmpi.w  #$a,d0                                    ; $0c578
		blt.w   PrintHexByte_Low                          ; $0c57c
		addq.w  #$7,d0                                    ; $0c580
PrintHexByte_Low:
		jsr     (DrawPanelChar).w                         ; $0c582
		addq.w  #$1,d1                                    ; $0c586
		move.w  d2,d0                                     ; $0c588
		andi.w  #$f,d0                                    ; $0c58a
		cmpi.w  #$a,d0                                    ; $0c58e
		blt.w   PrintHexByte_Done                         ; $0c592
		addq.w  #$7,d0                                    ; $0c596
PrintHexByte_Done:
		jsr     (DrawPanelChar).w                         ; $0c598
		addq.w  #$1,d1                                    ; $0c59c
		movem.l (a7)+,d0/d2                               ; $0c59e
		rts                                               ; $0c5a2

;-----------------------------------------------------------------------------
; BombIntervalStart - per bombs round: frames between bombs at the start.
;-----------------------------------------------------------------------------
BombIntervalStart:
		dc.b	$96,$78,$5a,$32,$32,$32,$32,$19	; $0c5a4
