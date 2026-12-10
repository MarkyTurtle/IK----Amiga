; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; States 6 and 3: pause mode, bout over, rounds, placing the fighters
; $05b30-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; PauseStartX - x of the three fighters lined up in pause mode.
;-----------------------------------------------------------------------------
PauseStartX:
		dc.b	$4c,$38,$24	; $05b30

;-----------------------------------------------------------------------------
; PauseRoutine - the 13 moves of the pause-mode kata, in order (PauseStep
; 0-12); the last two bytes are not used.
;-----------------------------------------------------------------------------
PauseRoutine:
		dc.b	$16,$16,$16,$16,$00,$04,$0c,$17,$04,$00,$22,$0a,$16; $05b33
		dc.b	$00,$00                                      ; $05b40  not used

;-----------------------------------------------------------------------------
; GS6_PauseMode - entered from the fight with the space bar
; (CheckPauseKey). Saves each fighter's X and facing (SavedX), lines
; them up at PauseStartX and has them run through the 13-move
; PauseRoutine together (PauseStep each), each drawn twice
; (DrawPauseFighters) so six karateka exercise in two groups. P
; toggles their sound effects (PauseSfx). Space or fire restores
; the saved positions and goes back to the fight (state 1).
;-----------------------------------------------------------------------------
; Called from MainLoop
GS6_PauseMode:
		jsr     (RestoreFightArea).l                      ; $05b42
		clr.w   (PauseSfx).w                              ; $05b48
		clr.w   d0                                        ; $05b4c
		clr.w   d1                                        ; $05b4e
		clr.w   d2                                        ; $05b50
		lea.l   (FighterX).w,a0                           ; $05b52
		lea.l   (FighterFacing).w,a1                      ; $05b56
		lea.l   (SavedX).w,a2                             ; $05b5a
		lea.l   (PauseStartX).w,a3                        ; $05b5e
		lea.l   (FighterFrame).w,a4                       ; $05b62
		lea.l   (RequestedMove).w,a5                      ; $05b66
		move.w  #$2,d2                                    ; $05b6a
GS6_PauseMode_Loop:
		move.b  (a0,d2.w),(a2,d2.w)                       ; $05b6e
		move.b  (a3,d2.w),(a0,d2.w)                       ; $05b74
		move.b  (a1,d2.w),$3(a2,d2.w)                     ; $05b7a
		clr.b   (a4,d2.w)                                 ; $05b80
		move.b  (PauseRoutine).w,(a5,d2.w)                ; $05b84
		clr.w   d0                                        ; $05b8a
		movem.l d2/a0-a5,-(a7)                            ; $05b8c
		jsr     (StartMove).l                             ; $05b90
		movem.l (a7)+,d2/a0-a5                            ; $05b96
		dbra    d2,GS6_PauseMode_Loop                     ; $05b9a
		clr.w   d2                                        ; $05b9e
		clr.b   (PauseStep).w                             ; $05ba0
		clr.b   (PauseStep+1).w                           ; $05ba4
		clr.b   (PauseStep+2).w                           ; $05ba8
		clr.b   (FighterFacing).w                         ; $05bac
		clr.b   (FighterFacing+1).w                       ; $05bb0
		clr.b   (FighterFacing+2).w                       ; $05bb4
		jsr     (Random).l                                ; $05bb8
		andi.w  #$1,d0                                    ; $05bbe
		bne.w   GS6_PauseMode_Loop2                       ; $05bc2
		move.b  #$0,(CurrentFighter).w                    ; $05bc6
		jsr     (AnimateFighter).l                        ; $05bcc
		jsr     (AnimateFighter).l                        ; $05bd2
		move.b  #$1,(CurrentFighter).w                    ; $05bd8
		jsr     (AnimateFighter).l                        ; $05bde
GS6_PauseMode_Loop2:
		move.w  #$2,d2                                    ; $05be4
GS6_PauseMode_Loop3:
		lea.l   (StepFlags).w,a0                          ; $05be8
		move.b  (a0,d2.w),d0                              ; $05bec
		andi.w  #$10,d0                                   ; $05bf0
		beq.w   GS6_PauseMode_Next                        ; $05bf4
		lea.l   (RequestedMove).w,a1                      ; $05bf8
		lea.l   (PauseRoutine).w,a0                       ; $05bfc
		clr.w   d1                                        ; $05c00
		lea.l   (PauseStep).w,a2                          ; $05c02
		move.b  (a2,d2.w),d1                              ; $05c06
		move.b  (a0,d1.w),d0                              ; $05c0a
		move.b  d0,(a1,d2.w)                              ; $05c0e
		move.b  d2,(CurrentFighter).w                     ; $05c12
		movem.l d1-d2/a0-a1,-(a7)                         ; $05c16
		jsr     (StartMove).l                             ; $05c1a
		movem.l (a7)+,d1-d2/a0-a1                         ; $05c20
		lea.l   (RequestedMove).w,a1                      ; $05c24
		clr.b   (a1,d2.w)                                 ; $05c28
		lea.l   (PauseStep).w,a0                          ; $05c2c
		addq.b  #$1,(a0,d2.w)                             ; $05c30
		cmpi.b  #$d,(a0,d2.w)                             ; $05c34
		blt.w   GS6_PauseMode_Next                        ; $05c3a
		clr.b   (a0,d2.w)                                 ; $05c3e
GS6_PauseMode_Next:
		dbra    d2,GS6_PauseMode_Loop3                    ; $05c42
		move.w  #$2,d2                                    ; $05c46
		move.b  d2,(BonusPlayer).w                        ; $05c4a
GS6_PauseMode_Loop4:
		move.b  (BonusPlayer).w,(CurrentFighter).w        ; $05c4e
		jsr     (AnimateFighter).l                        ; $05c54
		subq.b  #$1,(BonusPlayer).w                       ; $05c5a
		bpl.b   GS6_PauseMode_Loop4                       ; $05c5e
		jsr     (DrawPauseFighters).l                     ; $05c60
		jsr     (WaitFrame).l                             ; $05c66
		tst.w   (PauseSfx).w                              ; $05c6c
		beq.w   GS6_PauseMode_CheckKey                    ; $05c70
		jsr     (SfxFromAnimation).w                      ; $05c74
GS6_PauseMode_CheckKey:
		jsr     (CheckPauseKey).l                         ; $05c78
		bne.w   GS6_PauseMode_Loop2                       ; $05c7e
		jsr     (RestoreFightArea).l                      ; $05c82
		lea.l   (RequestedMove).w,a0                      ; $05c88
		lea.l   (SavedX).w,a1                             ; $05c8c
		lea.l   (FighterFacing).w,a2                      ; $05c90
		lea.l   (FighterX).w,a3                           ; $05c94
		move.w  #$2,d2                                    ; $05c98
GS6_PauseMode_Loop5:
		clr.w   d0                                        ; $05c9c
		movem.l d0/d2/a0-a3,-(a7)                         ; $05c9e
		jsr     (StartMove).l                             ; $05ca2
		movem.l (a7)+,d0/d2/a0-a3                         ; $05ca8
		clr.b   (a0,d2.w)                                 ; $05cac
		move.b  (a1,d2.w),(a3,d2.w)                       ; $05cb0
		move.b  $3(a1,d2.w),(a2,d2.w)                     ; $05cb6
		dbra    d2,GS6_PauseMode_Loop5                    ; $05cbc
		clr.w   d2                                        ; $05cc0
		move.b  #$1,(GameState).w                         ; $05cc2
		rts                                               ; $05cc8

;-----------------------------------------------------------------------------
; SortPairA - the pairs compared to sort the three placings (with
; SortPairB): 0-1, 1-2, 0-1.
;-----------------------------------------------------------------------------
SortPairA:
		dc.b	$00,$01,$00	; $05cca
SortPairB:
		dc.b	$01,$02,$01	; $05ccd

;-----------------------------------------------------------------------------
; ResultMessages - what the bout's placings mean, by tie case (rows)
; and by which places are human (HumansByPlace, columns 0-6; with no
; human CpuOnlyMessages is used instead). High nibble: the result
; message; low 3 bits: what follows (0 = no human goes on: hall of
; fame or title; otherwise GS3_SetState).
;-----------------------------------------------------------------------------
ResultMessages:
		dc.b	$a0,$00,$12,$22,$34,$44,$56                  ; $05cd0  clear placings
		dc.b	$b0,$63,$63,$63,$34,$67,$67                  ; $05cd7  2nd and 3rd tied
		dc.b	$b0,$70,$86,$76,$86,$76,$86                  ; $05cde  1st and 2nd tied
		dc.b	$b0,$97,$97,$97,$97,$97,$97                  ; $05ce5  all three tied

;-----------------------------------------------------------------------------
; CpuOnlyMessages - with no human player: a random message from these 32.
;-----------------------------------------------------------------------------
CpuOnlyMessages:
		dc.b	$0a,$0b,$0c,$0d,$0e,$0f,$19,$1a,$1b,$19      ; $05cec
		dc.b	$0b,$0c,$0d,$0e,$0f,$19,$1a,$1b,$0b,$0b      ; $05cf6
		dc.b	$0b,$17,$18,$1c,$1d,$1e,$1f,$0f,$1e,$1f      ; $05d00
		dc.b	$1c,$1d                                      ; $05d0a

;-----------------------------------------------------------------------------
; ResultMessageTime - how long the result message stays up.
;-----------------------------------------------------------------------------
ResultMessageTime:
		dc.b	$c8,$96,$7d,$64,$64,$64	; $05d0c

;-----------------------------------------------------------------------------
; GS3_BoutOver - sort the three fighters into FirstPlace, SecondPlace
; and ThirdPlace (points, then score; pairs from SortPairA/B), work
; out the tie case and HumansByPlace, pick the result message
; (ResultMessages, or CpuOnlyMessages with no human), let the
; fighters finish their moves while it shows (with the copy check's
; second test), then go on to the next bout, a bonus round, the hall
; of fame or the title (state 8).
;-----------------------------------------------------------------------------
; Called from MainLoop
GS3_BoutOver:
		clr.w   d0                                        ; $05d12
		clr.b   (FirstPlace).w                            ; $05d14
		move.b  #$1,(SecondPlace).w                       ; $05d18
		move.b  #$2,(ThirdPlace).w                        ; $05d1e
		move.b  #$2,(ScratchA).w                          ; $05d24
		lea.l   (SortPairA).w,a0                          ; $05d2a
		lea.l   (SortPairB).w,a1                          ; $05d2e
		lea.l   (FirstPlace).w,a2                         ; $05d32
		lea.l   (FighterPoints).w,a3                      ; $05d36
		lea.l   (ScoreHigh).w,a4                          ; $05d3a
		lea.l   (ScoreLow).w,a5                           ; $05d3e
		lea.l   (HumanControlled).w,a6                    ; $05d42
		clr.w   d1                                        ; $05d46
		clr.w   d2                                        ; $05d48
GS3_BoutOver_Loop:
		move.b  (ScratchA).w,d2                           ; $05d4a
		move.b  (a0,d2.w),d1                              ; $05d4e
		move.b  (a1,d2.w),d2                              ; $05d52
		move.b  (a2,d1.w),d1                              ; $05d56
		move.b  (a2,d2.w),d2                              ; $05d5a
		jsr     (ComparePlacing).l                        ; $05d5e
		bcc.w   GS3_NoSwap                                ; $05d64
		clr.w   d2                                        ; $05d68
		clr.w   d1                                        ; $05d6a
		move.b  (ScratchA).w,d2                           ; $05d6c
		move.b  (a0,d2.w),d1                              ; $05d70
		move.b  (a1,d2.w),d2                              ; $05d74
		move.b  (a2,d1.w),d3                              ; $05d78
		move.b  (a2,d2.w),(a2,d1.w)                       ; $05d7c
		move.b  d3,(a2,d2.w)                              ; $05d82
GS3_NoSwap:
		subq.b  #$1,(ScratchA).w                          ; $05d86
		bpl.b   GS3_BoutOver_Loop                         ; $05d8a
		lea.l   (HumanControlled).w,a0                    ; $05d8c
		clr.w   d2                                        ; $05d90
		move.b  (FirstPlace).w,d2                         ; $05d92
		move.b  (a0,d2.w),d0                              ; $05d96
		asl.b   #$1,d0                                    ; $05d9a
		move.b  (SecondPlace).w,d2                        ; $05d9c
		or.b    (a0,d2.w),d0                              ; $05da0
		asl.b   #$1,d0                                    ; $05da4
		move.b  (ThirdPlace).w,d2                         ; $05da6
		or.b    (a0,d2.w),d0                              ; $05daa
		move.b  d0,(HumansByPlace).w                      ; $05dae
		clr.b   (ResultCase).w                            ; $05db2
		move.b  (FirstPlace).w,d1                         ; $05db6
		move.b  (SecondPlace).w,d2                        ; $05dba
		jsr     (ComparePlacing).l                        ; $05dbe
		bne.w   GS3_CaseCompare                           ; $05dc4
		move.b  (ThirdPlace).w,d2                         ; $05dc8
		jsr     (ComparePlacing).l                        ; $05dcc
		bne.w   GS3_CaseTie2                              ; $05dd2
		move.w  #$15,d0                                   ; $05dd6
		jmp     (GS3_SetCase).l                           ; $05dda
GS3_CaseTie2:
		move.w  #$e,d0                                    ; $05de0
		jmp     (GS3_SetCase).l                           ; $05de4
GS3_CaseCompare:
		move.b  (SecondPlace).w,d1                        ; $05dea
		move.b  (ThirdPlace).w,d2                         ; $05dee
		jsr     (ComparePlacing).l                        ; $05df2
		bne.w   GS3_AddHumans                             ; $05df8
		move.w  #$7,d0                                    ; $05dfc
GS3_SetCase:
		move.b  d0,(ResultCase).w                         ; $05e00
GS3_AddHumans:
		move.b  (ResultCase).w,d0                         ; $05e04
		add.b   (HumansByPlace).w,d0                      ; $05e08
		move.b  d0,(ResultCase).w                         ; $05e0c
		clr.w   d1                                        ; $05e10
		move.b  d0,d1                                     ; $05e12
		lea.l   (ResultMessages).w,a0                     ; $05e14
		move.b  (a0,d1.w),d0                              ; $05e18
		lsr.b   #$4,d0                                    ; $05e1c
		move.b  (HumansByPlace).w,d1                      ; $05e1e
		bne.w   GS3_SetMessage                            ; $05e22
		jsr     (Random).l                                ; $05e26
		andi.w  #$1f,d0                                   ; $05e2c
		lea.l   (CpuOnlyMessages).w,a0                    ; $05e30
		move.b  (a0,d0.w),d0                              ; $05e34
GS3_SetMessage:
		move.b  d0,(ResultMessage).w                      ; $05e38
		move.w  #$2,d2                                    ; $05e3c
		lea.l   (MoveHeld).w,a0                           ; $05e40
		lea.l   (RequestedMove).w,a1                      ; $05e44
		lea.l   (DownTimer).w,a2                          ; $05e48
		lea.l   (PopupTimer).w,a3                         ; $05e4c
		lea.l   (RecoverTimer).w,a4                       ; $05e50
		lea.l   (IdleCounter).w,a5                        ; $05e54
GS3_BoutOver_Loop2:
		clr.b   (a0,d2.w)                                 ; $05e58
		clr.b   (a1,d2.w)                                 ; $05e5c
		clr.b   (a5,d2.w)                                 ; $05e60
		tst.b   (a2,d2.w)                                 ; $05e64
		beq.w   GS3_ClearB                                ; $05e68
		andi.b  #$3f,(a2,d2.w)                            ; $05e6c
GS3_ClearB:
		tst.b   (a3,d2.w)                                 ; $05e72
		beq.w   GS3_ClearC                                ; $05e76
		andi.b  #$3f,(a3,d2.w)                            ; $05e7a
GS3_ClearC:
		tst.b   (a4,d2.w)                                 ; $05e80
		beq.w   GS3_NextFighter                           ; $05e84
		move.b  #$78,(a4,d2.w)                            ; $05e88
GS3_NextFighter:
		dbra    d2,GS3_BoutOver_Loop2                     ; $05e8e
		clr.w   d2                                        ; $05e92
		move.b  #$64,(MessageTimer).w                     ; $05e94
		clr.w   (MuteFrameSfx).w                          ; $05e9a
		cmpi.b  #$6,(DelayedSfx).w                        ; $05e9e
		bne.w   GS3_BoutOver_Loop3                        ; $05ea4
		move.w  #$1,(MuteFrameSfx).w                      ; $05ea8
GS3_BoutOver_Loop3:
		jsr     (FighterControl).l                        ; $05eae
		lea.l   (DiskCheckResult+$5c8).w,a0               ; $05eb4  DiskCheckResult in disguise: $BE2 - $5C8 = $61A
		tst.w   -$5c8(a0)                                 ; $05eb8  copy check, second test (see DISASSEMBLY.md): no message,
		beq.w   GS3_CopyOk                                ; $05ebc  the bout-over screen just never returns
		move.l  #PauseSpin,(a7)                           ; $05ec0  copy check failed: this state returns into PauseSpin and hangs
GS3_CopyOk:
		tst.w   (MuteFrameSfx).w                          ; $05ec6
		bne.w   GS3_Frame                                 ; $05eca
		jsr     (SfxFromAnimation).w                      ; $05ece
GS3_Frame:
		jsr     (BoutOverFrame).l                         ; $05ed2
		tst.b   (MessageTimer).w                          ; $05ed8
		bne.b   GS3_BoutOver_Loop3                        ; $05edc
		lea.l   (ResultMessageTime).w,a0                  ; $05ede
		move.b  (Difficulty).w,d2                         ; $05ee2
		move.b  (a0,d2.w),(MessageTimer).w                ; $05ee6
		move.b  (ResultMessage).w,(RequestedMessage).w    ; $05eec
		jsr     (WaitMessage).l                           ; $05ef2
		tst.b   (HumanCount).w                            ; $05ef8
		beq.w   GS3_NextState                             ; $05efc
		clr.w   d0                                        ; $05f00
		move.b  (ResultCase).w,d0                         ; $05f02
		cmpi.b  #$1,d0                                    ; $05f06
		beq.w   GS3_NextState                             ; $05f0a
		cmpi.b  #$6,(ResultMessage).w                     ; $05f0e
		beq.w   GS3_CheckLoss                             ; $05f14
		cmpi.b  #$9,(ResultMessage).w                     ; $05f18
		bne.w   GS3_TimeBonus                             ; $05f1e
GS3_CheckLoss:
		cmpi.b  #$2,(RoundNumber).w                       ; $05f22
		blt.w   GS3_TimeBonus                             ; $05f28
		move.b  (HumanControlled).w,d0                    ; $05f2c
		and.b   (HumanControlled+1).w,d0                  ; $05f30
		eori.b  #$1,d0                                    ; $05f34
		or.b    (LastPlayerMove).w,d0                     ; $05f38
		or.b    (LastPlayerMove+1).w,d0                   ; $05f3c
		beq.w   GS3_GameOver                              ; $05f40
		tst.b   (HumanControlled).w                       ; $05f44
		beq.w   GS3_CheckRed                              ; $05f48
		tst.b   (LastPlayerMove).w                        ; $05f4c
		bne.w   GS3_CheckRed                              ; $05f50
		move.b  (PlayerScores).w,d0                       ; $05f54
		lsl.w   #$8,d0                                    ; $05f58
		move.b  (PlayerScores+1).w,d0                     ; $05f5a
		cmp.w   #$50,d0                                   ; $05f5e
		bge.w   GS3_CheckRed                              ; $05f62
		clr.b   (HumanControlled).w                       ; $05f66
		move.w  #$0,d2                                    ; $05f6a
		jsr     (DrawIconPlain).l                         ; $05f6e
		move.b  #$24,(RequestedMessage).w                 ; $05f74
		move.b  #$c8,(MessageTimer).w                     ; $05f7a
		jsr     (WaitMessage).l                           ; $05f80
		bra.w   GS3_TimeBonus                             ; $05f86
GS3_CheckRed:
		tst.b   (HumanControlled+1).w                     ; $05f8a
		beq.w   GS3_TimeBonus                             ; $05f8e
		tst.b   (LastPlayerMove+1).w                      ; $05f92
		bne.w   GS3_TimeBonus                             ; $05f96
		move.b  (PlayerScores+3).w,d0                     ; $05f9a
		lsl.w   #$8,d0                                    ; $05f9e
		move.b  (PlayerScores+4).w,d0                     ; $05fa0
		cmp.w   #$50,d0                                   ; $05fa4
		bge.w   GS3_TimeBonus                             ; $05fa8
		clr.b   (HumanControlled+1).w                     ; $05fac
		move.w  #$1,d2                                    ; $05fb0
		jsr     (DrawIconPlain).l                         ; $05fb4
		move.b  #$25,(RequestedMessage).w                 ; $05fba
		move.b  #$c8,(MessageTimer).w                     ; $05fc0
		jsr     (WaitMessage).l                           ; $05fc6
		bra.w   GS3_TimeBonus                             ; $05fcc
GS3_GameOver:
		clr.b   (HumanControlled).w                       ; $05fd0
		clr.b   (HumanControlled+1).w                     ; $05fd4
		clr.b   (HumanCount).w                            ; $05fd8
		move.w  #$0,d2                                    ; $05fdc
		jsr     (DrawIconPlain).l                         ; $05fe0
		move.w  #$1,d2                                    ; $05fe6
		jsr     (DrawIconPlain).l                         ; $05fea
		move.b  #$23,(RequestedMessage).w                 ; $05ff0
		move.b  #$c8,(MessageTimer).w                     ; $05ff6
		jsr     (WaitMessage).l                           ; $05ffc
		move.b  #$8,(GameState).w                         ; $06002
		clr.b   (AiInAttract).w                           ; $06008
		jmp     (GS3_Done).l                              ; $0600c
GS3_TimeBonus:
		move.b  (RoundClock).w,d0                         ; $06012
		beq.w   GS3_NextState                             ; $06016
		move.b  d0,(MessageValue).w                       ; $0601a
		jsr     (EraseSprites).l                          ; $0601e
		jsr     (DrawFighters).l                          ; $06024
		move.b  #$10,(RequestedMessage).w                 ; $0602a
		jsr     (UpdateJudge).l                           ; $06030
		jsr     (SlantShadows).l                          ; $06036
		tst.w   (CodeMsgTimer).w                          ; $0603c
		beq.w   GS3_TimeBonusWait                         ; $06040
		jsr     (ShowCodeMessage).w                       ; $06044
GS3_TimeBonusWait:
		jsr     (WaitFrame).l                             ; $06048
		move.b  #$32,(MessageTimer).w                     ; $0604e
		jsr     (WaitMessage).l                           ; $06054
GS3_BoutOver_Loop4:
		move.b  #$1,(ScoreAdd).w                          ; $0605a
		clr.b   (ScoreLock).w                             ; $06060
		move.b  (FirstPlace).w,(CurrentFighter).w         ; $06064
		move.b  (RoundClock).w,d0                         ; $0606a
		beq.w   GS3_NextState                             ; $0606e
		move.b  #$1,d3                                    ; $06072
		sbcd.b  d3,d0                                     ; $06076
		move.b  d0,(RoundClock).w                         ; $06078
		jsr     (AddScore).l                              ; $0607c
		jsr     (DrawClock).l                             ; $06082
		jsr     (SetBeltColours).l                        ; $06088
		clr.b   (MessageTimer).w                          ; $0608e
		jsr     (WaitMessage).l                           ; $06092
		jmp     (GS3_BoutOver_Loop4).w                    ; $06098
GS3_NextState:
		move.b  #$32,(MessageTimer).w                     ; $0609c
		jsr     (WaitMessage).l                           ; $060a2
		clr.w   d2                                        ; $060a8
		clr.w   d1                                        ; $060aa
		move.b  (ResultCase).w,d2                         ; $060ac
		move.b  #$1,d1                                    ; $060b0
		lea.l   (ResultMessages).w,a0                     ; $060b4
		move.b  (a0,d2.w),d0                              ; $060b8
		andi.b  #$7,d0                                    ; $060bc
		bne.w   GS3_SetState                              ; $060c0
		move.b  (HumansByPlace).w,d0                      ; $060c4
		bne.w   GS3_HallOfFame                            ; $060c8
		move.b  #$4,d1                                    ; $060cc
GS3_SetState:
		move.b  d1,(GameState).w                          ; $060d0
		move.b  (ResultCase).w,d2                         ; $060d4
		lea.l   (ResultMessages).w,a0                     ; $060d8
		move.b  (a0,d2.w),d0                              ; $060dc
		andi.w  #$7,d0                                    ; $060e0
		move.b  d0,(ScratchA).w                           ; $060e4
		move.w  #$2,d2                                    ; $060e8
GS3_BoutOver_Loop5:
		clr.w   d1                                        ; $060ec
		lea.l   (FirstPlace).w,a0                         ; $060ee
		lea.l   (HumanControlled).w,a1                    ; $060f2
		move.b  (a0,d2.w),d1                              ; $060f6
		move.b  (a1,d1.w),d0                              ; $060fa
		and.b   (ScratchA).w,d0                           ; $060fe
		move.b  d0,(a1,d1.w)                              ; $06102
		move.b  (ScratchA).w,d3                           ; $06106
		lsr.b   #$1,d3                                    ; $0610a
		move.b  d3,(ScratchA).w                           ; $0610c
		dbra    d2,GS3_BoutOver_Loop5                     ; $06110
		clr.w   d2                                        ; $06114
		clr.b   (HumanControlled+2).w                     ; $06116
		move.b  #$80,(HofPlayer).w                        ; $0611a
		move.b  #$ff,(RequestedMessage).w                 ; $06120
		jsr     (UpdateJudge).l                           ; $06126
		move.w  #$f,(CodeMsgTimer).w                      ; $0612c
		clr.w   (CodeMsgNumber).w                         ; $06132
		move.b  #$14,(MessageTimer).w                     ; $06136
		jsr     (WaitMessage).l                           ; $0613c
		move.b  (GameState).w,d0                          ; $06142
		cmpi.b  #$4,d0                                    ; $06146
		beq.w   GS3_Done                                  ; $0614a
		jsr     (ResetBout).l                             ; $0614e
		jmp     (GS3_Done).l                              ; $06154

;-----------------------------------------------------------------------------
; CheckPauseKey - d0 = 0 (and PauseKeyDelay set) when the space bar
; is pressed, or in pause mode when either fire button is pressed
;-----------------------------------------------------------------------------
; Called from GS1_Fight, GS6_PauseMode
CheckPauseKey:
		tst.b   (PauseKeyDelay).w                         ; $0615a
		bne.w   CheckPauseKey_Exit                        ; $0615e
		cmpi.b  #$39,(LastKey).w                          ; $06162
		beq.w   CheckPauseKey_Debounce                    ; $06168
		cmpi.b  #$6,(GameState).w                         ; $0616c
		bne.w   CheckPauseKey_Pause                       ; $06172
		btst.b  #$4,(Joy1State).w                         ; $06176
		bne.w   CheckPauseKey_Debounce                    ; $0617c
		btst.b  #$4,(Joy0State).w                         ; $06180
		beq.w   CheckPauseKey_Pause                       ; $06186
CheckPauseKey_Debounce:
		clr.b   (LastKey).w                               ; $0618a
		move.b  #$19,(PauseKeyDelay).w                    ; $0618e
		clr.w   d0                                        ; $06194
		bra.b   CheckPauseKey_Exit                        ; $06196
CheckPauseKey_Pause:
		move.w  #$1,d0                                    ; $06198
CheckPauseKey_Exit:
		rts                                               ; $0619c
GS3_HallOfFame:
		move.b  (ThirdPlace).w,(HofPlayer).w              ; $0619e
		move.b  #$4,(GameState).w                         ; $061a4
		move.b  #$11,(RequestedMessage).w                 ; $061aa
		move.b  #$c8,(MessageTimer).w                     ; $061b0
		jsr     (WaitMessage).l                           ; $061b6
		move.w  #$f,(CodeMsgTimer).w                      ; $061bc
		clr.w   (CodeMsgNumber).w                         ; $061c2
		move.b  #$a,(MessageTimer).w                      ; $061c6
		jsr     (WaitMessage).l                           ; $061cc
GS3_Done:
		rts                                               ; $061d2

;-----------------------------------------------------------------------------
; ComparePlacing - compare entries d1 and d2 in the byte tables at
; a3, then a4, then a5; result in the flags.
;-----------------------------------------------------------------------------
; Called from GS3_BoutOver
ComparePlacing:
		clr.w   d3                                        ; $061d4
		clr.w   d4                                        ; $061d6
		move.b  (a3,d1.w),d3                              ; $061d8
		move.b  (a3,d2.w),d4                              ; $061dc
		cmp.w   d4,d3                                     ; $061e0
		bne.w   ComparePlacing_Exit                       ; $061e2
		move.b  (a4,d1.w),d3                              ; $061e6
		move.b  (a4,d2.w),d4                              ; $061ea
		cmp.w   d4,d3                                     ; $061ee
		bne.w   ComparePlacing_Exit                       ; $061f0
		move.b  (a5,d1.w),d3                              ; $061f4
		move.b  (a5,d2.w),d4                              ; $061f8
		cmp.w   d4,d3                                     ; $061fc
ComparePlacing_Exit:
		rts                                               ; $061fe

;-----------------------------------------------------------------------------
; BoutContinues - d0 = 1 while the bout goes on, 0 when the round
; clock has run out or any fighter has 6 points (FighterPoints).
;-----------------------------------------------------------------------------
; Called from GS1_Fight
BoutContinues:
		move.b  (RoundClock).w,d0                         ; $06200
		bne.w   BoutContinues_Points                      ; $06204
		cmpi.b  #$14,(ClockFrames).w                      ; $06208
		blt.w   BoutContinues_Over                        ; $0620e
BoutContinues_Points:
		clr.w   d0                                        ; $06212
		cmpi.b  #$6,(FighterPoints).w                     ; $06214
		bge.w   BoutContinues_Over                        ; $0621a
		cmpi.b  #$6,(FighterPoints+1).w                   ; $0621e
		bge.w   BoutContinues_Over                        ; $06224
		cmpi.b  #$6,(FighterPoints+2).w                   ; $06228
		bge.w   BoutContinues_Over                        ; $0622e
		move.w  #$1,d0                                    ; $06232
		bra.b   BoutContinues_Exit                        ; $06236
BoutContinues_Over:
		clr.w   d0                                        ; $06238
BoutContinues_Exit:
		rts                                               ; $0623a

;-----------------------------------------------------------------------------
; ResetBout - clear every fighter's points and per-bout state
;-----------------------------------------------------------------------------
; Called from ClearGameVariables, GS3_BoutOver, MainLoop
ResetBout:
		nop                                               ; $0623c
		lea.l   (ScoreHigh).w,a0                          ; $0623e
		lea.l   (ScoreLow).w,a1                           ; $06242
		lea.l   (FighterPoints).w,a2                      ; $06246
		lea.l   (LastPlayerMove).w,a3                     ; $0624a
		move.b  #$2,(CurrentFighter).w                    ; $0624e
		move.b  #$2,(BonusPlayer).w                       ; $06254
ResetBout_Loop:
		clr.w   d1                                        ; $0625a
		move.b  (CurrentFighter).w,d1                     ; $0625c
		clr.b   (a0,d1.w)                                 ; $06260
		clr.b   (a1,d1.w)                                 ; $06264
		clr.b   (a2,d1.w)                                 ; $06268
		clr.b   (a3,d1.w)                                 ; $0626c
		clr.b   (PointsAwarded).w                         ; $06270
		clr.b   (ScoreAdd).w                              ; $06274
		clr.b   (ScoreLock).w                             ; $06278
		movem.l a0-a3,-(a7)                               ; $0627c
		jsr     (AwardPoints).l                           ; $06280
		jsr     (AddScore).l                              ; $06286
		movem.l (a7)+,a0-a3                               ; $0628c
		subq.b  #$1,(CurrentFighter).w                    ; $06290
		subq.b  #$1,(BonusPlayer).w                       ; $06294
		bpl.b   ResetBout_Loop                            ; $06298
		clr.b   (HitTaken).w                              ; $0629a
		clr.b   (HitTaken+1).w                            ; $0629e
		clr.b   (HitTaken+2).w                            ; $062a2
		clr.w   d0                                        ; $062a6
		jsr     (ClearMessage).l                          ; $062a8
		clr.w   d2                                        ; $062ae
		tst.b   (HumanControlled).w                       ; $062b0
		bne.w   ResetBout_RedIcon                         ; $062b4
		jsr     (DrawIconPlain).l                         ; $062b8
ResetBout_RedIcon:
		move.b  #$1,d2                                    ; $062be
		tst.b   (HumanControlled+1).w                     ; $062c2
		bne.w   ResetBout_Humans                          ; $062c6
		jsr     (DrawIconPlain).l                         ; $062ca
ResetBout_Humans:
		move.b  (HumanControlled).w,d0                    ; $062d0
		or.b    (HumanControlled+1).w,d0                  ; $062d4
		bne.w   ResetBout_Clock                           ; $062d8
		clr.b   (RoundNumber).w                           ; $062dc
		clr.b   (BoutsToBonus).w                          ; $062e0
		lea.l   (PlayerScores).w,a0                       ; $062e4
		moveq   #8,d2                                     ; $062e8
ResetBout_Loop2:
		clr.b   (a0,d2.w)                                 ; $062ea
		dbra    d2,ResetBout_Loop2                        ; $062ee
		clr.w   d2                                        ; $062f2
		addq.b  #$1,(Difficulty).w                        ; $062f4
		cmpi.b  #$4,(Difficulty).w                        ; $062f8
		blt.w   ResetBout_Clock                           ; $062fe
		move.b  #$2,(Difficulty).w                        ; $06302

;-----------------------------------------------------------------------------
; Round bookkeeping: clock back to 30 (BCD), round number +1 (BCD, to
; 99). Every third round is a bonus round: balls (state 5) or bombs
; (state 7), alternating with BonusToggle.
;-----------------------------------------------------------------------------
ResetBout_Clock:
		nop                                               ; $06308
		move.b  #$19,(ClockFrames).w                      ; $0630a
		move.b  #$30,(RoundClock).w                       ; $06310  clock = 30 seconds (BCD)
		clr.w   d0                                        ; $06316
		move.b  (RoundNumber).w,d0                        ; $06318
		cmpi.w  #$99,d0                                   ; $0631c
		bge.w   ResetBout_Skill                           ; $06320
		move.b  #$1,d3                                    ; $06324
		abcd.b  d3,d0                                     ; $06328  round + 1 (BCD)
		move.b  d0,(RoundNumber).w                        ; $0632a
ResetBout_Skill:
		jsr     (SetRoundSkill).l                         ; $0632e
		addq.b  #$1,(BoutsToBonus).w                      ; $06334  every third round...
		cmpi.b  #$3,(BoutsToBonus).w                      ; $06338
		bne.w   ResetBout_Place                           ; $0633e
		clr.b   (BoutsToBonus).w                          ; $06342
		move.b  #$5,d0                                    ; $06346  ...is a bonus round: balls
		tst.b   (BonusToggle).w                           ; $0634a
		beq.w   ResetBout_SetState                        ; $0634e
		move.b  #$7,d0                                    ; $06352  or bombs
ResetBout_SetState:
		move.b  d0,(GameState).w                          ; $06356
		clr.b   (ScoredHit).w                             ; $0635a
		clr.b   (ScoredHit+1).w                           ; $0635e
		clr.b   (ScoredHit+2).w                           ; $06362
		clr.b   (HitTaken).w                              ; $06366
		clr.b   (HitTaken+1).w                            ; $0636a
		clr.b   (HitTaken+2).w                            ; $0636e
		andi.b  #$1,(BonusToggle).w                       ; $06372
		eori.b  #$1,(BonusToggle).w                       ; $06378  alternate balls / bombs
		addq.b  #$1,(Difficulty).w                        ; $0637e
		cmpi.b  #$6,(Difficulty).w                        ; $06382
		blt.w   ResetBout_Done                            ; $06388
		move.b  #$5,(Difficulty).w                        ; $0638c
		bra.b   ResetBout_Done                            ; $06392
ResetBout_Place:
		jsr     (PlaceFighters).l                         ; $06394
		jsr     (ClearHitMasks).l                         ; $0639a
		clr.b   (LastKey).w                               ; $063a0
		move.b  #$ff,(FirstAttacker).w                    ; $063a4
ResetBout_Done:
		nop                                               ; $063aa
		rts                                               ; $063ac

;-----------------------------------------------------------------------------
; StartX - start x of fighters 0-2 (2-pixel units); PlaceFighters
; adds a random 0-3. StartFacing follows: their facing.
;-----------------------------------------------------------------------------
StartX:
		dc.b	$24,$50,$78                                  ; $063ae

;-----------------------------------------------------------------------------
; StartFacing - facing of fighters 0-2 at the start of a bout.
;-----------------------------------------------------------------------------
StartFacing:
		dc.b	$00,$01,$01                                  ; $063b1  one human or none: facing of fighters 0-2
		dc.b	$00,$00,$01                                  ; $063b4  two humans
		dc.b	$00                                          ; $063b7  (spare)

;-----------------------------------------------------------------------------
; PlaceFighters - start of a bout: count the human players
; (HumanCount, HumanMask), reset each fighter's per-bout state, put
; them at StartX + a random 0-3, facing StartFacing (another set
; with two humans), and start them on a bow (move $1C); clear the
; judge's message
;-----------------------------------------------------------------------------
; Called from ResetBout_Clock
PlaceFighters:
		move.w  #$2,d2                                    ; $063b8
		lea.l   (HumanControlled).w,a0                    ; $063bc
		clr.b   (HumanMask).w                             ; $063c0
		clr.b   (HumanCount).w                            ; $063c4
		clr.b   (TopFighter).w                            ; $063c8
		move.b  #$1e,(PlayerIconFlash).w                  ; $063cc
		move.b  #$1e,(PlayerIconFlash+1).w                ; $063d2
		move.b  (HumanMask).w,d3                          ; $063d8
PlaceFighters_Loop:
		move.b  (a0,d2.w),d0                              ; $063dc
		beq.w   PlaceFighters_Bits                        ; $063e0
		addq.b  #$1,(HumanCount).w                        ; $063e4
PlaceFighters_Bits:
		roxr.w  #$1,d0                                    ; $063e8
		roxl.b  #$1,d3                                    ; $063ea
		dbra    d2,PlaceFighters_Loop                     ; $063ec
		move.b  d3,(HumanMask).w                          ; $063f0
		move.b  #$2,(CurrentFighter).w                    ; $063f4
		lea.l   (FighterFrame+2).w,a0                     ; $063fa  a0 = FighterFrame + fighter (2, 1, 0): the other per-fighter
		lea.l   (StartFacing).w,a1                        ; $063fe  arrays are reached as offsets from it
PlaceFighters_Loop2:
		clr.w   d2                                        ; $06402
		move.b  (CurrentFighter).w,d2                     ; $06404
		clr.b   (a0)                                      ; $06408
		clr.b   CurrentMove-FighterFrame(a0)              ; $0640a
		clr.b   MoveHeld-FighterFrame(a0)                 ; $0640e
		clr.b   HitTaken-FighterFrame(a0)                 ; $06412
		clr.b   PopupTimer-FighterFrame(a0)               ; $06416
		clr.b   DownTimer-FighterFrame(a0)                ; $0641a
		clr.b   PrevStepFlags-FighterFrame(a0)            ; $0641e
		clr.b   StepFlags-FighterFrame(a0)                ; $06422
		clr.b   OnFloor-FighterFrame(a0)                  ; $06426
		clr.b   ImpactFlash-FighterFrame(a0)              ; $0642a
		clr.b   ScoredHit-FighterFrame(a0)                ; $0642e
		move.b  (a1,d2.w),d0                              ; $06432  StartFacing[fighter]
		cmpi.b  #$2,(HumanCount).w                        ; $06436
		blt.w   PlaceFighters_Pick                        ; $0643c
		move.b  $3(a1,d2.w),d0                            ; $06440  StartFacing+3: with two humans
PlaceFighters_Pick:
		move.b  d0,FighterFacing-FighterFrame(a0)         ; $06444
		jsr     (Random).l                                ; $06448
		andi.w  #$3,d0                                    ; $0644e
		add.b   -$3(a1,d2.w),d0                           ; $06452  StartX[fighter] (StartFacing-3) + random 0-3
		move.b  d0,FighterX-FighterFrame(a0)              ; $06456
		move.w  #$1c,d1                                   ; $0645a
		move.b  d1,RequestedMove-FighterFrame(a0)         ; $0645e
		movem.l d0-d2/a0-a2,-(a7)                         ; $06462
		jsr     (NextMove).l                              ; $06466
		movem.l (a7)+,d0-d2/a0-a2                         ; $0646c
		clr.b   RequestedMove-FighterFrame(a0)            ; $06470
		lea.l   -$1(a0),a0                                ; $06474
		subq.b  #$1,(CurrentFighter).w                    ; $06478
		bpl.b   PlaceFighters_Loop2                       ; $0647c
		move.b  #$ff,(RequestedMessage).w                 ; $0647e
		jsr     (UpdateJudge).l                           ; $06484
		rts                                               ; $0648a
