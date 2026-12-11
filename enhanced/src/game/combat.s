; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Hit detection; fighter control, starting a game, random numbers
; $07666-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; CheckHits - test the six attacker/victim pairs (HitPairs, from
; HitPairVictim last to first). A pair is tested when the attacker's
; frame is one of the 10 AttackFrames (its index -> AttackType), its
; HoldCounter was under 2 at the start of the frame (a held kick only
; scores as it lands) and the victim is not already hit. After a hit,
; HitPairSkip jumps past the attacker's other pair: one hit per
; attacker per frame.
;-----------------------------------------------------------------------------
; Called from GS1_Fight
CheckHits:
		move.w  #$2,d2                                    ; $07666
		lea.l   (HoldCounter).w,a0                        ; $0766a
		lea.l   (HoldAtCheck).w,a1                        ; $0766e
		lea.l   (ScoredHit).w,a2                          ; $07672
CheckHits_Loop:
		move.b  (a0,d2.w),(a1,d2.w)                       ; $07676
		clr.b   (a2,d2.w)                                 ; $0767c
		dbra    d2,CheckHits_Loop                         ; $07680
		clr.w   d2                                        ; $07684
		move.b  #$5,(HitPairIndex).w                      ; $07686
CheckHits_Loop2:
		move.b  (HitPairIndex).w,d2                       ; $0768c
		lea.l   (HitPairs).l,a0                           ; $07690
		clr.w   d1                                        ; $07696
		move.b  (a0,d2.w),d1                              ; $07698
		move.b  #$9,d2                                    ; $0769c
		lea.l   (FighterFrame).w,a0                       ; $076a0
		lea.l   (AttackFrames).w,a1                       ; $076a4
		clr.w   d0                                        ; $076a8
		clr.w   d3                                        ; $076aa
CheckHits_Loop3:
		move.b  (a0,d1.w),d0                              ; $076ac
		move.b  (a1,d2.w),d3                              ; $076b0
		cmp.w   d3,d0                                     ; $076b4
		beq.w   CheckHits_Attack                          ; $076b6
		dbra    d2,CheckHits_Loop3                        ; $076ba
		clr.w   d2                                        ; $076be
CheckHits_NextPair:
		subq.b  #$1,(HitPairIndex).w                      ; $076c0
		bpl.b   CheckHits_Loop2                           ; $076c4
		jmp     (CheckHits_Exit).l                        ; $076c6
CheckHits_Attack:
		move.b  (FirstAttacker).w,d0                      ; $076cc
		bpl.w   CheckHits_Hold                            ; $076d0
		move.b  d1,(FirstAttacker).w                      ; $076d4
CheckHits_Hold:
		lea.l   (HoldAtCheck).w,a0                        ; $076d8
		move.b  (a0,d1.w),d0                              ; $076dc
		cmpi.b  #$2,d0                                    ; $076e0
		bge.b   CheckHits_NextPair                        ; $076e4
		move.b  d1,(ThisFighter).w                        ; $076e6
		move.b  d2,(AttackType).w                         ; $076ea
		move.b  (HitPairIndex).w,d2                       ; $076ee
		lea.l   (HitPairVictim).l,a0                      ; $076f2
		move.b  (a0,d2.w),d1                              ; $076f8
		move.b  d1,(OtherFighter).w                       ; $076fc
		lea.l   (HitTaken).w,a0                           ; $07700
		move.b  (a0,d1.w),d0                              ; $07704
		bne.b   CheckHits_NextPair                        ; $07708
		jsr     (HitCheck).l                              ; $0770a
		clr.w   d0                                        ; $07710
		clr.w   d1                                        ; $07712
		clr.w   d2                                        ; $07714
		move.b  (OtherFighter).w,d1                       ; $07716
		lea.l   (HitTaken).w,a0                           ; $0771a
		move.b  (a0,d1.w),d0                              ; $0771e
		beq.w   CheckHits_Skip                            ; $07722
		move.b  (HitPairIndex).w,d2                       ; $07726
		lea.l   (HitPairSkip).l,a0                        ; $0772a
		move.b  (a0,d2.w),(HitPairIndex).w                ; $07730
CheckHits_Skip:
		jmp     (CheckHits_NextPair).w                    ; $07736
CheckHits_Exit:
		rts                                               ; $0773a

;-----------------------------------------------------------------------------
; WaitFrames - d1 = number of frames to wait (not in state 0).
;-----------------------------------------------------------------------------
; Called from AttractEchoes, EnterName, GS4_HallOfFame, GS5_BonusBalls, GS7_BonusBombs, GS8_Attract
WaitFrames:
		cmpi.b  #$0,(GameState).w                         ; $0773c
		beq.w   WaitFrames_Exit                           ; $07742
		move.b  (FrameCounter).w,d0                       ; $07746
WaitFrames_Loop:
		cmp.b   (FrameCounter).w,d0                       ; $0774a
		beq.b   WaitFrames_Loop                           ; $0774e
		tst.w   d1                                        ; $07750
		beq.w   WaitFrames_Exit                           ; $07752
		subq.w  #$1,d1                                    ; $07756
		bne.b   WaitFrames                                ; $07758
WaitFrames_Exit:
		rts                                               ; $0775a

;-----------------------------------------------------------------------------
; WaitRaster - wait until the beam is between lines d0 and d1.
;-----------------------------------------------------------------------------
; Called from StartDisplay, SwapScreens
WaitRaster:
		move.l  (CUSTOM+VPOSR).l,d3                       ; $0775c
		lsr.l   #$8,d3                                    ; $07762
		andi.w  #$1ff,d3                                  ; $07764
		cmp.w   d0,d3                                     ; $07768
		blt.b   WaitRaster                                ; $0776a
		cmp.w   d1,d3                                     ; $0776c
		bgt.b   WaitRaster                                ; $0776e
		rts                                               ; $07770

;-----------------------------------------------------------------------------
; FighterControlNoInput - FighterControl for the hall of fame demo:
; no input, FighterLoop 3.
;-----------------------------------------------------------------------------
; Called from HofDemo
FighterControlNoInput:
		move.b  #$3,(FighterLoop).w                       ; $07772
		move.w  #$1,d0                                    ; $07778
		bra.b   FighterControl_Next                       ; $0777c

;-----------------------------------------------------------------------------
; FighterControl - per frame: ReadPlayerInput, then for each fighter
; ComputerOpponent and AnimateFighter.
;-----------------------------------------------------------------------------
; Called from GS1_Fight, GS3_BoutOver
FighterControl:
		jsr     (ReadPlayerInput).w                       ; $0777e
		move.b  #$3,(FighterLoop).w                       ; $07782
		clr.w   d0                                        ; $07788
FighterControl_Next:
		move.b  d0,(CurrentFighter).w                     ; $0778a
FighterControl_Loop:
		nop                                               ; $0778e
		jsr     (ComputerOpponent).w                      ; $07790
		jsr     (AnimateFighter).l                        ; $07794
		addq.b  #$1,(CurrentFighter).w                    ; $0779a
		move.b  (CurrentFighter).w,d0                     ; $0779e
		cmp.b   (FighterLoop).w,d0                        ; $077a2
		blt.b   FighterControl_Loop                       ; $077a6
		rts                                               ; $077a8

;-----------------------------------------------------------------------------
; StartGame - silence sound effects, clear the game variables, and
; start the fight (state 1).
;-----------------------------------------------------------------------------
; Called from AttractStartDemo, SoftRestart
StartGame:
		move.b  #$0,(GameState).w                         ; $077aa
		jsr     (SfxReset).w                              ; $077b0
		jsr     (ClearGameVariables).l                    ; $077b4
		move.b  #$1,(GameState).w                         ; $077ba
		jsr     (SwapScreens).w                           ; $077c0
		rts                                               ; $077c4

;-----------------------------------------------------------------------------
; ClearGameVariables - clear $33C bytes of GameVariables; screens,
; collision masks, erase lists back to the start; FightColour1 15; no
; message or bubble; then the bout, panel and belt colours.
;-----------------------------------------------------------------------------
; Called from InitSupervisor, StartGame
ClearGameVariables:
		move.w  #$33b,d0                                  ; $077c6
		lea.l   (GameVariables).w,a0                      ; $077ca
ClearGameVariables_Loop:
		clr.b   (a0,d0.w)                                 ; $077ce
		dbra    d0,ClearGameVariables_Loop                ; $077d2
		clr.w   d0                                        ; $077d6
		move.b  #$4,(ScreenToggle).w                      ; $077d8
		move.l  #$78000,(ScreenBack).w                    ; $077de
		move.l  #$70000,(ScreenFront).w                   ; $077e6
		move.l  #MaskRam,(HitMaskFightersNext).l          ; $077ee
		move.l  #MaskRam+$4000,(HitMaskSpritesNext).l     ; $077f8
		move.l  #MaskRam+$2000,(HitMaskFighters).l        ; $07802
		move.l  #MaskRam+$6000,(HitMaskSprites).l         ; $0780c
		clr.w   (RecordFighterMask).l                     ; $07816
		clr.w   (RecordSpriteMask).l                      ; $0781c
		jsr     (ResetEraseLists).l                       ; $07822
		move.b  #$0,(Unused0903).w                        ; $07828
		move.w  #$f,(FightColour1).w                      ; $0782e
		move.b  #$ff,(RequestedMessage).w                 ; $07834
		clr.b   (BubbleShown).w                           ; $0783a
		jsr     (ResetBout).w                             ; $0783e
		jsr     (DrawSpeedLabel).w                        ; $07842
		jsr     (DrawSpeedName).w                         ; $07846
		jsr     (DrawStatusLine).w                        ; $0784a
		jsr     (SetBeltColours).l                        ; $0784e
		rts                                               ; $07854
RandomSeed1:
		dc.w	$0000                                        ; $07856
RandomSeed2:
		dc.w	$0000                                        ; $07858
RandomSeed3:
		dc.w	$0000                                        ; $0785a

;-----------------------------------------------------------------------------
; Random - d0 = a random byte (0-255).
;-----------------------------------------------------------------------------
; Called from ComputerOpponent, DrawJudgeDust, DropBomb, ExplodeBomb, GS3_BoutOver, GS6_PauseMode (+13 more)
Random:
		jsr     (RandomWord).l                            ; $0785c
		andi.l  #$ff,d0                                   ; $07862
		rts                                               ; $07868

;-----------------------------------------------------------------------------
; RandomWord - 16-bit pseudo-random number from three counters, the
; code bytes of Random itself and FrameCounter; Random keeps the low
; byte (ENHANCED: a xorshift instead of the code bytes; see below)
;-----------------------------------------------------------------------------
; Called from Random, SparkleRandom
RandomWord:
		movem.l d3/a0,-(a7)                               ; $0786a
		addq.w  #$1,(RandomIndex).w                       ; $0786e
		addi.w  #$1b1,(RandomSeed1).w                     ; $07872
		addi.w  #$23b,(RandomSeed2).w                     ; $07878
		addi.w  #$2b3,(RandomSeed3).w                     ; $0787e
	; ENHANCED: the two bytes the original read from memory (the byte at
	; Random+RandomIndex, signed: anywhere from 32 KB below Random to 32 KB
	; above, vectors and variables included; then one at Random+$64+that)
	; come from a 16-bit xorshift instead (x ^= x<<7, x ^= x>>9, x ^= x<<8:
	; all 65,535 non-zero values in turn). The original's numbers changed
	; whenever code or data moved; these don't. The rest is as before.
		move.w  (RandomState).l,d0
		move.w  d0,d3
		lsl.w   #7,d3
		eor.w   d3,d0
		move.w  d0,d3
		lsr.w   #8,d3
		lsr.w   #1,d3
		eor.w   d3,d0
		move.w  d0,d3
		lsl.w   #8,d3
		eor.w   d3,d0
		move.w  d0,(RandomState).l
		move.w  d0,d3
		lsr.w   #8,d3                                     ; the second byte
		andi.l  #$ff,d0                                   ; the first
		add.b   (FrameCounter).w,d0
		eor.b   d3,d0
		sub.b   (RandomIndex).w,d0                        ; $0789c
		mulu.w  (RandomSeed1).w,d0                        ; $078a0
		add.w   (RandomSeed2).w,d0                        ; $078a4
		move.w  (RandomSeed3).w,d3                        ; $078a8
		eor.w   d3,d0                                     ; $078ac
		andi.l  #$ffff,d0                                 ; $078ae
		movem.l (a7)+,d3/a0                               ; $078b4
		rts                                               ; $078b8

; ENHANCED: the xorshift's state (never 0)
RandomState:
		dc.w	$ace1

;-----------------------------------------------------------------------------
; HitPairs / HitPairVictim - attacker and victim of the six pairs.
; RecoverTime[Difficulty] - RecoverTimer start after a knock-down.
;-----------------------------------------------------------------------------
HitPairSkip:
		dc.b	$00,$00,$01,$01,$03,$03	; $078ba
HitPairs:
		dc.b	$00,$00,$01,$01,$02,$02	; $078c0
HitPairVictim:
		dc.b	$02,$01,$02,$00,$01,$00	; $078c6
RecoverTime:
		dc.b	$ff,$c8,$96,$64,$4b,$32	; $078cc

;-----------------------------------------------------------------------------
; HitCheck - does ThisFighter's attack reach OtherFighter (the victim)?
;  - BodyShape[victim frame] = the victim's shape (-1: cannot be hit,
;    e.g. lying down). A few shape/attack pairs are adjusted.
;  - StrikeX = attacker X + AttackReach[type], forward.
;  - For each of 6 target points (BandBits: 2 upper, 2 middle, 2 low)
;    in AttackBands[type]: BodyEdge[shape*6 + point] ($80 = none)
;    gives the victim's edge, BodyX = victim X + edge, forward for the
;    victim. A hit when StrikeX is within AttackWidth[type] of BodyX
;    (the side depends on which way each fighter faces).
; A hit: half point if HalfPointTable[Relation] (not face to face),
; else full. From the full/half tables: ScoreAdd (BCD hundreds),
; PopupValue, DownTimer; RecoverTimer from Difficulty. The victim
; starts HitReaction[type*4 + facings] (bit 7: impact flash), and
; the attacker gets AddScore and AwardPoints.
;-----------------------------------------------------------------------------
; Called from CheckHits
HitCheck:
		clr.w   d0                                        ; $078d2
		clr.w   d1                                        ; $078d4
		clr.w   d2                                        ; $078d6
		move.b  (OtherFighter).w,d1                       ; $078d8
		lea.l   (FighterFrame).w,a0                       ; $078dc
		move.b  (a0,d1.w),d2                              ; $078e0
		lea.l   (BodyShape).w,a0                          ; $078e4
		move.b  (a0,d2.w),d0                              ; $078e8
		bpl.w   HitCheck_Type                             ; $078ec
		jmp     (HitCheck_Exit).l                         ; $078f0
HitCheck_Type:
		cmpi.b  #$17,d0                                   ; $078f6
		bne.w   HitCheck_Shape                            ; $078fa
		move.b  (AttackType).w,d1                         ; $078fe
		cmpi.b  #$2,d1                                    ; $07902
		bne.w   HitCheck_Shape                            ; $07906
		move.w  #$23,d0                                   ; $0790a
HitCheck_Shape:
		move.b  d0,(VictimShape).w                        ; $0790e
		move.b  (ThisFighter).w,d2                        ; $07912
		move.b  (OtherFighter).w,d1                       ; $07916
		jsr     (MeasureRange).w                          ; $0791a
		andi.b  #$3,d0                                    ; $0791e
		move.b  d0,(Facings).w                            ; $07922
		move.b  (VictimShape).w,d0                        ; $07926
		cmpi.b  #$13,d0                                   ; $0792a
		bne.w   HitCheck_Width                            ; $0792e
		move.b  (Relation).w,d0                           ; $07932
		beq.w   HitCheck_NoShape                          ; $07936
		cmpi.b  #$7,d0                                    ; $0793a
		bne.w   HitCheck_Width                            ; $0793e
HitCheck_NoShape:
		clr.b   (VictimShape).w                           ; $07942
HitCheck_Width:
		lea.l   (AttackWidth).w,a0                        ; $07946
		move.b  (AttackType).w,d1                         ; $0794a
		move.b  (a0,d1.w),(StrikeWidth).w                 ; $0794e
		move.b  (AttackType).w,d2                         ; $07954
		move.b  (ThisFighter).w,d1                        ; $07958
		lea.l   (FighterFacing).w,a0                      ; $0795c
		move.b  (a0,d1.w),d0                              ; $07960
		beq.w   HitCheck_ReachRight                       ; $07964
		lea.l   (FighterX).w,a0                           ; $07968
		move.b  (a0,d1.w),d0                              ; $0796c
		addi.b  #$28,d0                                   ; $07970
		lea.l   (AttackReach).w,a0                        ; $07974
		sub.b   (a0,d2.w),d0                              ; $07978
		jmp     (HitCheck_StrikeX).l                      ; $0797c
HitCheck_ReachRight:
		lea.l   (FighterX).w,a0                           ; $07982
		move.b  (a0,d1.w),d0                              ; $07986
		lea.l   (AttackReach).w,a0                        ; $0798a
		add.b   (a0,d2.w),d0                              ; $0798e
HitCheck_StrikeX:
		move.b  d0,(StrikeX).w                            ; $07992
		clr.b   (HitBand).w                               ; $07996
HitCheck_Band:
		move.b  (HitBand).w,d2                            ; $0799a
		lea.l   (BandBits).w,a0                           ; $0799e
		move.b  (a0,d2.w),d0                              ; $079a2
		move.b  (AttackType).w,d1                         ; $079a6
		lea.l   (AttackBands).w,a0                        ; $079aa
		and.b   (a0,d1.w),d0                              ; $079ae
		bne.w   HitCheck_BandOn                           ; $079b2
		jmp     (HitCheck_NextBand).l                     ; $079b6
HitCheck_BandOn:
		move.b  (VictimShape).w,d0                        ; $079bc
		asl.b   #$1,d0                                    ; $079c0
		move.b  d0,(ScratchA).w                           ; $079c2
		asl.b   #$1,d0                                    ; $079c6
		add.b   (ScratchA).w,d0                           ; $079c8
		add.b   (HitBand).w,d0                            ; $079cc
		move.b  d0,(ScratchB).w                           ; $079d0
		move.b  d0,d2                                     ; $079d4
		lea.l   (BodyEdge).w,a0                           ; $079d6
		move.b  (a0,d2.w),d0                              ; $079da
		bpl.w   HitCheck_Edge                             ; $079de
		jmp     (HitCheck_NextBand).l                     ; $079e2
HitCheck_Edge:
		move.b  d0,(ScratchA).w                           ; $079e8
		move.b  (OtherFighter).w,d1                       ; $079ec
		lea.l   (FighterFacing).w,a0                      ; $079f0
		move.b  (a0,d1.w),d0                              ; $079f4
		beq.w   HitCheck_EdgeRight                        ; $079f8
		lea.l   (FighterX).w,a0                           ; $079fc
		move.b  (a0,d1.w),d0                              ; $07a00
		addi.b  #$28,d0                                   ; $07a04
		sub.b   (ScratchA).w,d0                           ; $07a08
		jmp     (HitCheck_BodyX).l                        ; $07a0c
HitCheck_EdgeRight:
		lea.l   (FighterX).w,a0                           ; $07a12
		move.b  (a0,d1.w),d0                              ; $07a16
		add.b   (ScratchA).w,d0                           ; $07a1a
HitCheck_BodyX:
		move.b  d0,(BodyX).w                              ; $07a1e
		move.b  (Facings).w,d1                            ; $07a22
		cmpi.b  #$1,d1                                    ; $07a26
		bne.w   HitCheck_Facing1                          ; $07a2a
		move.b  (StrikeX).w,d0                            ; $07a2e
		sub.b   (BodyX).w,d0                              ; $07a32
		jmp     (HitCheck_Gap).l                          ; $07a36
HitCheck_Facing1:
		move.b  d1,d0                                     ; $07a3c
		bne.w   HitCheck_Facing2                          ; $07a3e
		move.b  (StrikeX).w,d0                            ; $07a42
		sub.b   (BodyX).w,d0                              ; $07a46
		add.b   (StrikeWidth).w,d0                        ; $07a4a
		jmp     (HitCheck_Gap).l                          ; $07a4e
HitCheck_Facing2:
		cmpi.b  #$2,d1                                    ; $07a54
		bne.w   HitCheck_Facing3                          ; $07a58
		move.b  (BodyX).w,d0                              ; $07a5c
		sub.b   (StrikeX).w,d0                            ; $07a60
		jmp     (HitCheck_Gap).l                          ; $07a64
HitCheck_Facing3:
		cmpi.b  #$3,d1                                    ; $07a6a
		bne.w   HitCheck_Miss                             ; $07a6e
		move.b  (BodyX).w,d0                              ; $07a72
		sub.b   (StrikeX).w,d0                            ; $07a76
		add.b   (StrikeWidth).w,d0                        ; $07a7a
HitCheck_Gap:
		move.b  d0,(StrikeGap).w                          ; $07a7e
		bpl.w   HitCheck_InReach                          ; $07a82
HitCheck_Miss:
		jmp     (HitCheck_NextBand).l                     ; $07a86
HitCheck_InReach:
		move.b  (AttackType).w,d2                         ; $07a8c
		andi.w  #$ff,d0                                   ; $07a90
		clr.w   d3                                        ; $07a94
		move.b  (StrikeWidth).w,d3                        ; $07a96
		cmp.w   d3,d0                                     ; $07a9a
		beq.w   HitCheck_Points                           ; $07a9c
		bge.b   HitCheck_Miss                             ; $07aa0
HitCheck_Points:
		move.b  (Relation).w,d1                           ; $07aa2
		lea.l   (HalfPointTable).w,a0                     ; $07aa6
		move.b  (a0,d1.w),d0                              ; $07aaa
		beq.w   HitCheck_Full                             ; $07aae
		move.b  (OtherFighter).w,d1                       ; $07ab2
		lea.l   (ScoreHalf).w,a0                          ; $07ab6
		move.b  (a0,d2.w),(ScoreAdd).w                    ; $07aba
		lea.l   (PopupHalf).w,a0                          ; $07ac0
		lea.l   (PopupValue).w,a1                         ; $07ac4
		move.b  (a0,d2.w),(a1,d1.w)                       ; $07ac8
		lea.l   (DownTimeHalf).w,a0                       ; $07ace
		lea.l   (DownTimer).w,a1                          ; $07ad2
		move.b  (a0,d2.w),d0                              ; $07ad6
		move.b  d0,(a1,d1.w)                              ; $07ada
		subi.b  #$19,d0                                   ; $07ade
		lea.l   (PopupTimer).w,a0                         ; $07ae2
		move.b  d0,(a0,d1.w)                              ; $07ae6
		move.w  #$1,d0                                    ; $07aea  half point
		jmp     (HitCheck_Award).l                        ; $07aee
HitCheck_Full:
		move.b  (OtherFighter).w,d1                       ; $07af4
		lea.l   (ScoreFull).w,a0                          ; $07af8
		move.b  (a0,d2.w),(ScoreAdd).w                    ; $07afc
		lea.l   (PopupFull).w,a0                          ; $07b02
		lea.l   (PopupValue).w,a1                         ; $07b06
		move.b  (a0,d2.w),(a1,d1.w)                       ; $07b0a
		lea.l   (DownTimeFull).w,a0                       ; $07b10
		move.b  (a0,d2.w),d0                              ; $07b14
		lea.l   (DownTimer).w,a0                          ; $07b18
		move.b  d0,(a0,d1.w)                              ; $07b1c
		subi.b  #$19,d0                                   ; $07b20
		lea.l   (PopupTimer).w,a0                         ; $07b24
		move.b  d0,(a0,d1.w)                              ; $07b28
		move.w  #$2,d0                                    ; $07b2c  full point
HitCheck_Award:
		lea.l   (HitTaken).w,a0                           ; $07b30
		move.b  d0,(a0,d1.w)                              ; $07b34
		move.b  d0,(PointsAwarded).w                      ; $07b38
		lea.l   (PopupColour).w,a0                        ; $07b3c
		move.b  (ThisFighter).w,(a0,d1.w)                 ; $07b40
		lea.l   (FighterX).w,a0                           ; $07b46
		move.b  (a0,d1.w),d0                              ; $07b4a
		addi.b  #$c,d0                                    ; $07b4e
		lea.l   (PopupX).w,a0                             ; $07b52
		move.b  d0,(a0,d1.w)                              ; $07b56
		move.b  d1,d0                                     ; $07b5a
		asl.b   #$2,d0                                    ; $07b5c
		addi.b  #$79,d0                                   ; $07b5e
		lea.l   (PopupY).w,a0                             ; $07b62
		move.b  d0,(a0,d1.w)                              ; $07b66
		move.b  (Difficulty).w,d2                         ; $07b6a
		lea.l   (RecoverTime).w,a0                        ; $07b6e
		lea.l   (RecoverTimer).w,a1                       ; $07b72
		move.b  (a0,d2.w),(a1,d1.w)                       ; $07b76
		clr.b   (ScoreLock).w                             ; $07b7c
		move.b  (ThisFighter).w,d2                        ; $07b80
		cmpi.b  #$2,d2                                    ; $07b84
		bge.w   HitCheck_Scorer                           ; $07b88
		move.b  d2,(TopFighter).w                         ; $07b8c
HitCheck_Scorer:
		move.b  d2,(CurrentFighter).w                     ; $07b90
		move.w  #$1,d0                                    ; $07b94
		lea.l   (ScoredHit).w,a0                          ; $07b98
		move.b  d0,(a0,d2.w)                              ; $07b9c
		jsr     (AddScore).l                              ; $07ba0
		jsr     (AwardPoints).l                           ; $07ba6
		clr.w   d0                                        ; $07bac
		clr.w   d1                                        ; $07bae
		clr.w   d2                                        ; $07bb0
		move.b  (AttackType).w,d0                         ; $07bb2
		asl.b   #$2,d0                                    ; $07bb6
		add.b   (Facings).w,d0                            ; $07bb8
		move.w  d0,d1                                     ; $07bbc
		move.b  (OtherFighter).w,d2                       ; $07bbe
		lea.l   (HitReaction).w,a0                        ; $07bc2
		move.b  (a0,d1.w),d0                              ; $07bc6
		andi.w  #$80,d0                                   ; $07bca
		lsr.b   #$7,d0                                    ; $07bce
		lea.l   (ImpactFlash).w,a0                        ; $07bd0
		move.b  d0,(a0,d2.w)                              ; $07bd4
		lea.l   (FighterX).w,a0                           ; $07bd8
		move.b  (a0,d2.w),d0                              ; $07bdc
		lea.l   (FighterFacing).w,a0                      ; $07be0
		addq.w  #$4,d0                                    ; $07be4
		tst.b   (a0,d2.w)                                 ; $07be6
		beq.w   HitCheck_Impact                           ; $07bea
		addi.w  #$12,d0                                   ; $07bee
HitCheck_Impact:
		lea.l   (ImpactX).w,a0                            ; $07bf2
		move.b  d0,(a0,d2.w)                              ; $07bf6
		lea.l   (HitReaction).w,a0                        ; $07bfa
		move.b  (a0,d1.w),d0                              ; $07bfe
		andi.w  #$7f,d0                                   ; $07c02
		lea.l   (RequestedMove).w,a0                      ; $07c06  victim reaction move
		move.b  d0,(a0,d2.w)                              ; $07c0a
		move.b  d2,(CurrentFighter).w                     ; $07c0e
		jsr     (StartMove).l                             ; $07c12
		jmp     (HitCheck_Exit).l                         ; $07c18
HitCheck_NextBand:
		addq.b  #$1,(HitBand).w                           ; $07c1e
		cmpi.b  #$6,(HitBand).w                           ; $07c22
		bge.w   HitCheck_Exit                             ; $07c28
		jmp     (HitCheck_Band).w                         ; $07c2c
HitCheck_Exit:
		rts                                               ; $07c30
