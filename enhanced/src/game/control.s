; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Player input and computer opponents
; $06d24-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; ReadPlayerInput - turn each human fighter's joystick into a move
; JoyValue = Joy1State (fighter 0) / Joy0State (fighter 1): bits 0-3
; up/down/left/right (0 = pressed), bit 4 fire (1 = pressed); idle = 15.
; The value indexes a 32-byte move table:
;   JoyMovesRight / JoyMovesLeft - normal (mirrored by facing)
;   JoyBlockRight / JoyBlockLeft - an opponent facing us is attacking
;     within range 8: back and up-back become move 20 (Block).
; The move goes to RequestedMove (and LastPlayerMove). See docs/FIGHT.md.
;-----------------------------------------------------------------------------
; Called from BombsFrame, FighterControl
ReadPlayerInput:
		clr.w   d0                                        ; $06d24
		clr.w   d1                                        ; $06d26
		clr.w   d2                                        ; $06d28
		clr.w   d7                                        ; $06d2a
		lea.l   (HumanControlled).w,a0                    ; $06d2c
		move.b  (a0,d2.w),d0                              ; $06d30
		beq.w   ReadPlayerInput_Next                      ; $06d34
ReadPlayerInput_Human:
		move.b  (GameState).w,d0                          ; $06d38
		cmpi.w  #$3,d0                                    ; $06d3c
		bne.w   ReadPlayerInput_Joystick                  ; $06d40
		move.w  d7,d2                                     ; $06d44
		clr.w   d0                                        ; $06d46
		jmp     (ReadPlayerInput_Request).l               ; $06d48
ReadPlayerInput_Joystick:
		lea.l   (Joy1State).w,a0                          ; $06d4e
		move.b  (a0,d2.w),(JoyValue).w                    ; $06d52
		lea.l   (HoldCounter).w,a0                        ; $06d58
		move.b  (a0,d2.w),d0                              ; $06d5c
		bne.w   ReadPlayerInput_Moves                     ; $06d60
		eori.w  #$1,d2                                    ; $06d64
		lea.l   (Attacking).w,a0                          ; $06d68
		move.b  (a0,d2.w),d0                              ; $06d6c
		beq.w   ReadPlayerInput_Moves                     ; $06d70
		lea.l   (FirstOpponent).l,a0                      ; $06d74
		move.b  (a0,d2.w),d1                              ; $06d7a
		jsr     (MeasureRange).l                          ; $06d7e
		move.b  d0,d1                                     ; $06d84
		lea.l   (FaceToFace).l,a0                         ; $06d86
		move.b  (a0,d1.w),d0                              ; $06d8c
		bne.w   ReadPlayerInput_Block                     ; $06d90
		move.w  d7,d2                                     ; $06d94
		lea.l   (SecondOpponent).l,a0                     ; $06d96
		move.b  (a0,d2.w),d1                              ; $06d9c
		jsr     (MeasureRange).l                          ; $06da0
		move.w  d0,d2                                     ; $06da6
		lea.l   (FaceToFace).l,a0                         ; $06da8
		move.b  (a0,d2.w),d0                              ; $06dae
		beq.w   ReadPlayerInput_Moves                     ; $06db2
ReadPlayerInput_Block:
		move.b  (RangeCoarse).w,d0                        ; $06db6
		andi.w  #$ff,d0                                   ; $06dba
		cmpi.w  #$8,d0                                    ; $06dbe
		bge.w   ReadPlayerInput_Moves                     ; $06dc2
		move.b  (JoyValue).w,d1                           ; $06dc6
		move.w  d7,d2                                     ; $06dca
		lea.l   (FighterFacing).w,a0                      ; $06dcc
		move.b  (a0,d2.w),d0                              ; $06dd0
		beq.w   ReadPlayerInput_BlockRight                ; $06dd4
		lea.l   (JoyBlockLeft).l,a0                       ; $06dd8
		move.b  (a0,d1.w),d0                              ; $06dde
		jmp     (ReadPlayerInput_Request).l               ; $06de2
ReadPlayerInput_BlockRight:
		lea.l   (JoyBlockRight).l,a0                      ; $06de8
		move.b  (a0,d1.w),d0                              ; $06dee
		jmp     (ReadPlayerInput_Request).l               ; $06df2
ReadPlayerInput_Moves:
		move.b  (JoyValue).w,d1                           ; $06df8
		move.w  d7,d2                                     ; $06dfc
		lea.l   (FighterFacing).w,a0                      ; $06dfe
		move.b  (a0,d2.w),d0                              ; $06e02
		lea.l   (TurnedRound).w,a0                        ; $06e06
		move.b  (a0,d2.w),d3                              ; $06e0a
		eor.b   d3,d0                                     ; $06e0e
		bne.w   ReadPlayerInput_Left                      ; $06e10
		lea.l   (JoyMovesRight).l,a0                      ; $06e14
		move.b  (a0,d1.w),d0                              ; $06e1a
		jmp     (ReadPlayerInput_Request).l               ; $06e1e
ReadPlayerInput_Left:
		lea.l   (JoyMovesLeft).l,a0                       ; $06e24
		move.b  (a0,d1.w),d0                              ; $06e2a
ReadPlayerInput_Request:
		lea.l   (RequestedMove).w,a0                      ; $06e2e
		move.b  d0,(a0,d2.w)                              ; $06e32
		beq.w   ReadPlayerInput_Next                      ; $06e36
		lea.l   (LastPlayerMove).w,a0                     ; $06e3a
		move.b  d0,(a0,d2.w)                              ; $06e3e
ReadPlayerInput_Next:
		move.w  d7,d2                                     ; $06e42
		bne.w   ReadPlayerInput_Exit                      ; $06e44
		addq.b  #$1,d2                                    ; $06e48
		move.w  d2,d7                                     ; $06e4a
		lea.l   (HumanControlled).w,a0                    ; $06e4c
		move.b  (a0,d2.w),d0                              ; $06e50
		beq.w   ReadPlayerInput_Exit                      ; $06e54
		jmp     (ReadPlayerInput_Human).w                 ; $06e58
ReadPlayerInput_Exit:
		rts                                               ; $06e5c

;-----------------------------------------------------------------------------
; Fighter relationship and joystick tables
; FirstOpponent/SecondOpponent: the other two fighters of each fighter.
; FaceToFace[Relation]: 1 when the two fighters face each other.
;-----------------------------------------------------------------------------
FirstOpponent:
		dc.b	$01,$00,$00	; $06e5e
SecondOpponent:
		dc.b	$02,$02,$01	; $06e61
FaceToFace:
		dc.b	$00,$01,$00,$00,$00,$00,$01,$00	; $06e64
JoyMovesRight:
		dc.b	$00,$00,$00,$00,$00,$04,$02,$03,$00,$06,$08,$07,$00,$05,$01,$00	; $06e6c
		dc.b	$00,$00,$00,$00,$00,$0c,$0a,$0b,$00,$0e,$10,$0f,$00,$0d,$09,$00	; $06e7c
JoyMovesLeft:
		dc.b	$00,$00,$00,$00,$00,$06,$08,$07,$00,$04,$02,$03,$00,$05,$01,$00	; $06e8c
		dc.b	$00,$00,$00,$00,$00,$0e,$10,$0f,$00,$0c,$0a,$0b,$00,$0d,$09,$00	; $06e9c
JoyBlockRight:
		dc.b	$00,$00,$00,$00,$00,$04,$02,$03,$00,$06,$14,$14,$00,$05,$01,$00	; $06eac
		dc.b	$00,$00,$00,$00,$00,$0c,$0a,$0b,$00,$06,$14,$14,$00,$0d,$09,$00	; $06ebc
JoyBlockLeft:
		dc.b	$00,$00,$00,$00,$00,$06,$14,$14,$00,$04,$02,$03,$00,$05,$01,$00	; $06ecc
		dc.b	$00,$00,$00,$00,$00,$06,$14,$14,$00,$0c,$0a,$0b,$00,$0d,$09,$00	; $06edc
RoundSkillTable:
		dc.b	$80,$00,$00,$02,$80,$01,$80,$00,$80,$00,$00,$05,$00,$05,$05,$05	; $06eec
		dc.b	$00,$00,$00,$00,$00,$06,$00,$06	; $06efc

;-----------------------------------------------------------------------------
; SetRoundSkill - called each round. AiReactSkill and AiAggression
; start at Difficulty (0-5); RoundSkillTable[RoundNumber & 7] can
; override them (+0 react, +8 aggression; $80 = always react / never
; start an attack) and sets AiTargetMode (+16).
;-----------------------------------------------------------------------------
; Called from ResetBout_Clock
SetRoundSkill:
		clr.w   d0                                        ; $06f04
		clr.w   d1                                        ; $06f06
		clr.w   d2                                        ; $06f08
		move.b  (Difficulty).w,d0                         ; $06f0a
		move.b  d0,(AiReactSkill).w                       ; $06f0e
		move.b  d0,(AiAggression).w                       ; $06f12
		move.b  (RoundNumber).w,d2                        ; $06f16
		andi.w  #$7,d2                                    ; $06f1a
		lea.l   (RoundSkillTable).w,a0                    ; $06f1e
		move.b  $10(a0,d2.w),(AiTargetMode).w             ; $06f22
		move.b  (a0,d2.w),d0                              ; $06f28
		beq.w   SetRoundSkill_Aggression                  ; $06f2c
		move.b  d0,(AiReactSkill).w                       ; $06f30
SetRoundSkill_Aggression:
		move.b  $8(a0,d2.w),d0                            ; $06f34
		beq.w   SetRoundSkill_Exit                        ; $06f38
		move.b  d0,(AiAggression).w                       ; $06f3c
SetRoundSkill_Exit:
		rts                                               ; $06f40

;-----------------------------------------------------------------------------
; ChooseTarget - pick OtherFighter for the computer fighter ThisFighter
; With 0 or 2 humans: attack whichever opponent has more points, but
; not one that is down (HitTaken). With one human: TargetTable (by
; fighter, which player is human and AiTargetMode) - normally the human;
; in some rounds the two computer fighters go for each other.
;-----------------------------------------------------------------------------
; Called from ComputerOpponent
ChooseTarget:
		clr.w   d0                                        ; $06f42
		clr.w   d1                                        ; $06f44
		clr.w   d2                                        ; $06f46
		tst.b   (HumanCount).w                            ; $06f48
		bne.w   ChooseTarget_Humans                       ; $06f4c
ChooseTarget_Cpu:
		clr.w   d1                                        ; $06f50
		clr.w   d2                                        ; $06f52
		move.b  (ThisFighter).w,d2                        ; $06f54
		lea.l   (FirstOpponent).w,a0                      ; $06f58
		move.b  (a0,d2.w),d1                              ; $06f5c
		lea.l   (FighterPoints).w,a1                      ; $06f60
		move.b  (a1,d1.w),d0                              ; $06f64
		lea.l   (SecondOpponent).w,a2                     ; $06f68
		move.b  (a2,d2.w),d1                              ; $06f6c
		cmp.b   (a1,d1.w),d0                              ; $06f70
		blt.w   ChooseTarget_Check                        ; $06f74
		move.b  (a0,d2.w),d1                              ; $06f78
ChooseTarget_Check:
		lea.l   (HitTaken).w,a3                           ; $06f7c
		move.b  (a3,d1.w),d0                              ; $06f80
		beq.w   ChooseTarget_Set                          ; $06f84
		lea.l   (FirstOpponent).w,a0                      ; $06f88
		move.b  (a0,d1.w),d1                              ; $06f8c
		jmp     (ChooseTarget_Set).l                      ; $06f90
ChooseTarget_Humans:
		move.b  (HumanCount).w,d0                         ; $06f96
		cmpi.b  #$2,d0                                    ; $06f9a
		beq.b   ChooseTarget_Cpu                          ; $06f9e
		move.b  (ThisFighter).w,d0                        ; $06fa0
		add.b   (HumanControlled+1).w,d0                  ; $06fa4
		add.b   (HumanControlled+1).w,d0                  ; $06fa8
		add.b   (HumanControlled+1).w,d0                  ; $06fac
		add.b   (AiTargetMode).w,d0                       ; $06fb0
		clr.w   d2                                        ; $06fb4
		move.b  d0,d2                                     ; $06fb6
		lea.l   (TargetTable).l,a4                        ; $06fb8
		move.b  (a4,d2.w),d1                              ; $06fbe
		lea.l   (HitTaken).w,a3                           ; $06fc2
		move.b  (a3,d1.w),d0                              ; $06fc6
		beq.w   ChooseTarget_Set                          ; $06fca
		lea.l   (TargetFallback).l,a5                     ; $06fce
		move.b  (a5,d2.w),d1                              ; $06fd4
ChooseTarget_Set:
		move.b  d1,(OtherFighter).w                       ; $06fd8
		rts                                               ; $06fdc

;-----------------------------------------------------------------------------
; TargetTable - ChooseTarget's choices with one human player, by
; fighter and AiTargetMode; TargetFallback when that one is down.
;-----------------------------------------------------------------------------
TargetTable:
		dc.b	$00,$00,$00,$01,$01,$01	; $06fde
TargetFallback:
		dc.b	$02,$02,$01,$02,$02,$00,$00,$00,$00,$01,$01,$01	; $06fe4

;-----------------------------------------------------------------------------
; ComputerOpponent - choose a move for a computer-controlled fighter
; Skipped for human fighters and while a move runs (unless its step has
; flag $10, interruptible). MeasureRange gives Range/Relation. Then:
;  1. Defend: OtherFighter is attacking (hold < 4) and RangeCoarse < 9.
;     AttackHeight[its move] = 0 high / 1 low / -1 ignore. Punch, sweep
;     and low punch get a counter with chance AiCounterChance[skill]
;     (first 4 of 8 choices), any attack with AiReactChance (all 8):
;     AiCounterMoves[(Relation*2 + height)*8 + pick], with Relation
;     folded to 0-3 (4-7 become 3-0).
;  2. Attack: when idle for $30 frames, or with chance
;     AiAttackChance[AiAggression] each frame:
;     - other is down          -> AiMovesOtherDown
;     - our back to the other  -> AiMovesBackFar / roundhouse / BackNear
;     - range 10 and over      -> AiMovesFar (walk in, flying kick)
;     - closer: AiMovesByRange row for the range, choosing from the
;       first AiChoiceWidth[Difficulty] of 12 (fewer, better moves at
;       higher levels).
; The move is started straight away with NextMove.
;-----------------------------------------------------------------------------
; Called from AttractFrame, FighterControl
ComputerOpponent:
		clr.w   d0                                        ; $06ff0
		clr.w   d1                                        ; $06ff2
		clr.w   d2                                        ; $06ff4
		move.b  (GameState).w,d0                          ; $06ff6
		cmpi.b  #$1,d0                                    ; $06ffa
		beq.w   ComputerOpponent_Fighter                  ; $06ffe
		tst.b   (AiInAttract).w                           ; $07002
		beq.w   ComputerOpponent_Human                    ; $07006
ComputerOpponent_Fighter:
		move.b  (CurrentFighter).w,d2                     ; $0700a
		move.b  d2,(ThisFighter).w                        ; $0700e
		lea.l   (HumanControlled).w,a0                    ; $07012
		move.b  (a0,d2.w),d0                              ; $07016
		beq.w   ComputerOpponent_Think                    ; $0701a
ComputerOpponent_Human:
		jmp     (ComputerOpponent_Exit).l                 ; $0701e
ComputerOpponent_Think:
		jsr     (ChooseTarget).w                          ; $07024
		move.b  (ThisFighter).w,d2                        ; $07028
		move.b  (OtherFighter).w,d1                       ; $0702c
		jsr     (MeasureRange).l                          ; $07030
		move.b  (ThisFighter).w,d2                        ; $07036
		lea.l   (CurrentMove).w,a0                        ; $0703a
		move.b  (a0,d2.w),d0                              ; $0703e
		beq.w   ComputerOpponent_TargetAttacks            ; $07042
		lea.l   (StepFlags).w,a0                          ; $07046
		move.b  (a0,d2.w),d0                              ; $0704a
		andi.w  #$10,d0                                   ; $0704e
		bne.w   ComputerOpponent_TargetAttacks            ; $07052
		jmp     (ComputerOpponent_Exit).l                 ; $07056
ComputerOpponent_TargetAttacks:
		move.b  (OtherFighter).w,d1                       ; $0705c
		lea.l   (Attacking).w,a0                          ; $07060
		move.b  (a0,d1.w),d0                              ; $07064
		bne.w   ComputerOpponent_TargetHolds              ; $07068
		jmp     (ComputerOpponent_Idle).l                 ; $0706c
ComputerOpponent_TargetHolds:
		move.b  (OtherFighter).w,d1                       ; $07072
		lea.l   (HoldCounter).w,a0                        ; $07076
		clr.w   d0                                        ; $0707a
		move.b  (a0,d1.w),d0                              ; $0707c
		cmpi.w  #$4,d0                                    ; $07080
		blt.w   ComputerOpponent_Range                    ; $07084
		jmp     (ComputerOpponent_Idle).l                 ; $07088
ComputerOpponent_Range:
		move.b  (RangeCoarse).w,d1                        ; $0708e
		cmpi.b  #$9,d1                                    ; $07092
		blt.w   ComputerOpponent_Counter                  ; $07096
ComputerOpponent_Far:
		jmp     (ComputerOpponent_Aggression).l           ; $0709a
ComputerOpponent_Counter:
		move.b  (OtherFighter).w,d1                       ; $070a0
		lea.l   (CurrentMove).w,a0                        ; $070a4
		lea.l   (AttackHeight).l,a1                       ; $070a8
		move.b  (a0,d1.w),d2                              ; $070ae
		move.b  (a1,d2.w),d0                              ; $070b2
		bmi.b   ComputerOpponent_Far                      ; $070b6
		move.b  d0,(ScratchA).w                           ; $070b8
		cmpi.b  #$5,d2                                    ; $070bc
		beq.w   ComputerOpponent_CounterChance            ; $070c0
		cmpi.b  #$6,d2                                    ; $070c4
		beq.w   ComputerOpponent_CounterChance            ; $070c8
		cmpi.b  #$2,d2                                    ; $070cc
		bne.w   ComputerOpponent_Block                    ; $070d0
ComputerOpponent_CounterChance:
		jsr     (Random).l                                ; $070d4
		clr.w   d3                                        ; $070da
		move.b  (AiReactSkill).w,d1                       ; $070dc
		bmi.w   ComputerOpponent_CounterPick              ; $070e0
		lea.l   (AiCounterChance).l,a0                    ; $070e4
		move.b  (a0,d1.w),d3                              ; $070ea
		cmp.w   d3,d0                                     ; $070ee
		blt.w   ComputerOpponent_Block                    ; $070f0
ComputerOpponent_CounterPick:
		andi.w  #$3,d0                                    ; $070f4
		move.b  d0,(ScratchB).w                           ; $070f8
ComputerOpponent_CounterRow:
		move.b  (Relation).w,d0                           ; $070fc
		cmpi.b  #$4,d0                                    ; $07100
		blt.w   ComputerOpponent_CounterMove              ; $07104
		andi.w  #$3,d0                                    ; $07108
		eori.w  #$3,d0                                    ; $0710c
ComputerOpponent_CounterMove:
		asl.b   #$1,d0                                    ; $07110
		add.b   (ScratchA).w,d0                           ; $07112
		asl.b   #$3,d0                                    ; $07116
		add.b   (ScratchB).w,d0                           ; $07118
		andi.w  #$ff,d0                                   ; $0711c
		move.w  d0,d1                                     ; $07120
		lea.l   (AiCounterMoves).l,a0                     ; $07122
		move.b  (a0,d1.w),d0                              ; $07128
		jmp     (ComputerOpponent_Request).l              ; $0712c
ComputerOpponent_Block:
		jsr     (Random).l                                ; $07132
		clr.w   d1                                        ; $07138
		move.b  (AiReactSkill).w,d1                       ; $0713a
		bmi.w   ComputerOpponent_BlockPick                ; $0713e
		lea.l   (AiReactChance).l,a0                      ; $07142
		clr.w   d3                                        ; $07148
		move.b  (a0,d1.w),d3                              ; $0714a
		cmp.w   d3,d0                                     ; $0714e
		blt.w   ComputerOpponent_Aggression               ; $07150
ComputerOpponent_BlockPick:
		andi.w  #$7,d0                                    ; $07154
		move.b  d0,(ScratchB).w                           ; $07158
		jmp     (ComputerOpponent_CounterRow).w           ; $0715c
ComputerOpponent_Idle:
		move.b  (ThisFighter).w,d2                        ; $07160
		lea.l   (IdleCounter).w,a0                        ; $07164
		clr.w   d0                                        ; $07168
		move.b  (a0,d2.w),d0                              ; $0716a
		cmpi.w  #$30,d0                                   ; $0716e
		bge.w   ComputerOpponent_Attack                   ; $07172
ComputerOpponent_Aggression:
		clr.w   d1                                        ; $07176
		move.b  (AiAggression).w,d1                       ; $07178
		bmi.w   ComputerOpponent_Wait                     ; $0717c
		jsr     (Random).l                                ; $07180
		lea.l   (AiAttackChance).l,a0                     ; $07186
		clr.w   d3                                        ; $0718c
		move.b  (a0,d1.w),d3                              ; $0718e
		cmp.w   d3,d0                                     ; $07192
		bge.w   ComputerOpponent_Attack                   ; $07194
ComputerOpponent_Wait:
		jmp     (ComputerOpponent_Exit).l                 ; $07198
ComputerOpponent_Attack:
		move.b  (OtherFighter).w,d1                       ; $0719e
		lea.l   (HitTaken).w,a0                           ; $071a2
		move.b  (a0,d1.w),d0                              ; $071a6
		beq.w   ComputerOpponent_Position                 ; $071aa
		move.w  #$c,d1                                    ; $071ae
		jsr     (RandomBelow).l                           ; $071b2
		lea.l   (AiMovesOtherDown).l,a0                   ; $071b8
		move.b  (a0,d1.w),d0                              ; $071be
		jmp     (ComputerOpponent_Request).l              ; $071c2
ComputerOpponent_Position:
		move.b  (Relation).w,d1                           ; $071c8
		lea.l   (BackTurned).l,a0                         ; $071cc
		move.b  (a0,d1.w),d0                              ; $071d2
		beq.w   ComputerOpponent_Facing                   ; $071d6
		move.w  #$c,d1                                    ; $071da
		jsr     (RandomBelow).l                           ; $071de
		move.b  (RangeCoarse).w,d0                        ; $071e4
		cmpi.b  #$c,d0                                    ; $071e8
		bge.w   ComputerOpponent_BackFar                  ; $071ec
		cmpi.b  #$8,d0                                    ; $071f0
		blt.w   ComputerOpponent_BackNear                 ; $071f4
		move.b  #$e,d0                                    ; $071f8
		jmp     (ComputerOpponent_Request).l              ; $071fc
ComputerOpponent_BackNear:
		lea.l   (AiMovesBackNear).l,a0                    ; $07202
		move.b  (a0,d1.w),d0                              ; $07208
		jmp     (ComputerOpponent_Request).l              ; $0720c
ComputerOpponent_BackFar:
		lea.l   (AiMovesBackFar).l,a0                     ; $07212
		move.b  (a0,d1.w),d0                              ; $07218
		jmp     (ComputerOpponent_Request).l              ; $0721c
ComputerOpponent_Facing:
		move.b  (RangeCoarse).w,d0                        ; $07222
		cmpi.b  #$a,d0                                    ; $07226
		blt.w   ComputerOpponent_ByRange                  ; $0722a
		move.w  #$c,d1                                    ; $0722e
		jsr     (RandomBelow).l                           ; $07232
		lea.l   (AiMovesFar).l,a0                         ; $07238
		move.b  (a0,d1.w),d0                              ; $0723e
		jmp     (ComputerOpponent_Request).l              ; $07242
ComputerOpponent_ByRange:
		move.b  (RangeCoarse).w,d1                        ; $07248
		lea.l   (AiRangeRow).l,a0                         ; $0724c
		move.b  (a0,d1.w),(ScratchA).w                    ; $07252
		move.b  (Difficulty).w,d2                         ; $07258
		lea.l   (AiChoiceWidth).l,a0                      ; $0725c
		move.b  (a0,d2.w),d1                              ; $07262
		jsr     (RandomBelow).l                           ; $07266
		move.b  d1,d0                                     ; $0726c
		add.b   (ScratchA).w,d0                           ; $0726e
		move.b  d0,d2                                     ; $07272
		lea.l   (AiMovesByRange).l,a0                     ; $07274
		move.b  (a0,d2.w),d0                              ; $0727a
ComputerOpponent_Request:
		move.b  (ThisFighter).w,d2                        ; $0727e
		lea.l   (RequestedMove).w,a0                      ; $07282
		move.b  d0,(a0,d2.w)                              ; $07286
		jsr     (NextMove).l                              ; $0728a
		move.b  (ThisFighter).w,d2                        ; $07290
		andi.w  #$ff,d2                                   ; $07294
		lea.l   (RequestedMove).w,a0                      ; $07298
		clr.b   (a0,d2.w)                                 ; $0729c
ComputerOpponent_Exit:
		rts                                               ; $072a0

;-----------------------------------------------------------------------------
; Computer opponent tables (see ComputerOpponent and docs/FIGHT.md)
; Chances are thresholds for Random (0-255): act if Random >= value.
;-----------------------------------------------------------------------------
AiCounterChance:
		dc.b	$f0,$a0,$60,$20,$08,$00	; $072a2
AiReactChance:
		dc.b	$e0,$c0,$80,$40,$10,$10	; $072a8
AiAttackChance:
		dc.b	$e8,$d0,$60,$30,$10,$00	; $072ae
AiChoiceWidth:
		dc.b	$0c,$0a,$08,$08,$06,$06	; $072b4
BackTurned:
		dc.b	$00,$00,$01,$01,$01,$01,$00,$00	; $072ba
HalfPointTable:
		dc.b	$01,$00,$01,$01,$01,$01,$00,$01,$00,$01,$00,$01,$01,$00,$01,$00	; $072c2
AttackHeight:
		dc.b	$ff,$ff,$00,$ff,$01,$01,$00,$ff,$00,$00,$00,$00,$00,$01,$00,$ff	; $072d2
		dc.b	$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $072e2
		dc.b	$ff,$ff,$ff,$ff	; $072f2
AiMovesOtherDown:
		dc.b	$00,$00,$19,$1b,$1a,$00,$00,$00,$0f,$00,$00,$00,$00	; $072f6
AiMovesBackFar:
		dc.b	$19,$1b,$0f,$0e,$0f,$0f,$0f,$0e,$1b,$1b,$19,$1b	; $07303
AiMovesBackNear:
		dc.b	$19,$19,$08,$08,$0d,$1b,$0f,$19,$08,$0d,$0d,$1a	; $0730f
AiMovesFar:
		dc.b	$1a,$1a,$1d,$19,$09,$19,$09,$09,$08,$0d,$1a,$1a	; $0731b
AiCounterMoves:
		dc.b	$0f,$05,$1e,$0e,$06,$09,$0a,$0b,$21,$28,$0f,$0c,$21,$06,$09,$0f	; $07327
		dc.b	$0f,$28,$14,$05,$04,$0a,$02,$28,$21,$28,$0f,$06,$21,$0c,$06,$02	; $07337
		dc.b	$1a,$28,$0d,$0e,$1d,$06,$08,$0d,$21,$28,$0e,$0d,$21,$09,$0f,$08	; $07347
		dc.b	$0d,$08,$1a,$28,$0f,$0e,$1d,$0d,$21,$28,$08,$21,$1d,$0d,$0f,$09	; $07357
AiMovesByRange:
		dc.b	$1b,$0f,$08,$05,$06,$04,$1b,$0f,$0e,$0b,$1b,$1e,$02,$04,$0c,$0b	; $07367
		dc.b	$0a,$1e,$1e,$0f,$1e,$02,$04,$0a,$05,$06,$04,$0c,$0b,$0a,$10,$1e	; $07377
		dc.b	$1b,$1a,$0a,$02,$06,$02,$0b,$1b,$04,$0a,$10,$1d,$1d,$1b,$0b,$02	; $07387
		dc.b	$09,$04,$10,$09,$06,$1d,$06,$1d,$1b,$04,$09,$06,$09,$04,$09,$04	; $07397
		dc.b	$06,$05,$1a,$1d,$0a,$02,$0c,$0b,$09,$09,$1a,$06,$05,$1e,$09,$06	; $073a7
		dc.b	$05,$10,$1a,$05,$05,$09,$05,$09,$1a,$06,$1a,$1a,$1d,$05,$0a,$02	; $073b7
		dc.b	$1a,$1a,$09,$09,$08,$1d,$05,$09,$1a,$06,$09,$1d	; $073c7
AiRangeRow:
		dc.b	$00,$00,$0c,$18,$24,$30,$3c,$48,$54,$60,$60	; $073d3

;-----------------------------------------------------------------------------
; RandomBelow - d1 = random number 0..d1-1 (d1 up to 32)
;-----------------------------------------------------------------------------
; Called from ComputerOpponent
RandomBelow:
		move.l  d0,-(a7)                                  ; $073de
RandomBelow_Loop:
		jsr     (Random).l                                ; $073e0
		andi.w  #$1f,d0                                   ; $073e6
		andi.w  #$ff,d1                                   ; $073ea
		cmp.w   d1,d0                                     ; $073ee
		blt.w   RandomBelow_Done                          ; $073f0
		andi.w  #$f,d0                                    ; $073f4
		cmp.w   d1,d0                                     ; $073f8
		bge.b   RandomBelow_Loop                          ; $073fa
RandomBelow_Done:
		move.w  d0,d1                                     ; $073fc
		move.l  (a7)+,d0                                  ; $073fe
		rts                                               ; $07400

;-----------------------------------------------------------------------------
; MeasureRange - d2 = this fighter, d1 = other fighter
; Reference X = FighterX + 12 (facing right) or + 28 (facing left).
; Range = |difference| (2-pixel units), RangeCoarse = Range / 4.
; Relation (returned in d0) = bit 2: this fighter is to the right,
; bit 1: this fighter faces left, bit 0: the other faces left.
; So 1 and 6 = face to face, 2-5 = this fighter has its back turned.
;-----------------------------------------------------------------------------
; Called from ComputerOpponent, HitCheck, ReadPlayerInput
MeasureRange:
		move.b  d2,(RangeFighter).w                       ; $07402
		move.b  d1,(RangeTarget).w                        ; $07406
		lea.l   (FighterX).w,a0                           ; $0740a
		lea.l   (FighterFacing).w,a1                      ; $0740e
		move.b  (a0,d2.w),d0                              ; $07412
		move.b  (a1,d2.w),d1                              ; $07416
		beq.w   MeasureRange_ThisRight                    ; $0741a
		addi.b  #$28,d0                                   ; $0741e
		subi.b  #$c,d0                                    ; $07422
		jmp     (MeasureRange_ThisRef).l                  ; $07426
MeasureRange_ThisRight:
		addi.b  #$c,d0                                    ; $0742c
MeasureRange_ThisRef:
		move.b  d0,(ThisRefX).w                           ; $07430
		move.b  (RangeTarget).w,d2                        ; $07434
		move.b  (a0,d2.w),d0                              ; $07438
		move.b  (a1,d2.w),d1                              ; $0743c
		beq.w   MeasureRange_OtherRight                   ; $07440
		addi.b  #$28,d0                                   ; $07444
		subi.b  #$c,d0                                    ; $07448
		jmp     (MeasureRange_OtherRef).l                 ; $0744c
MeasureRange_OtherRight:
		addi.b  #$c,d0                                    ; $07452
MeasureRange_OtherRef:
		move.b  d0,(OtherRefX).w                          ; $07456
		move.w  #$1,d1                                    ; $0745a
		move.b  (ThisRefX).w,d0                           ; $0745e
		sub.b   (OtherRefX).w,d0                          ; $07462
		move.b  d0,(Range).w                              ; $07466
		bpl.w   MeasureRange_Side                         ; $0746a
		clr.w   d1                                        ; $0746e
MeasureRange_Side:
		move.b  d1,d0                                     ; $07470
		asl.b   #$1,d0                                    ; $07472
		move.b  (RangeFighter).w,d2                       ; $07474
		or.b    (a1,d2.w),d0                              ; $07478
		asl.b   #$1,d0                                    ; $0747c
		move.b  (RangeTarget).w,d2                        ; $0747e
		or.b    (a1,d2.w),d0                              ; $07482
		move.b  d0,(Relation).w                           ; $07486
		move.b  (Range).w,d0                              ; $0748a
		bpl.w   MeasureRange_Store                        ; $0748e
		eori.b  #$ff,d0                                   ; $07492
		addq.b  #$1,d0                                    ; $07496
MeasureRange_Store:
		move.b  d0,(Range).w                              ; $07498
		lsr.b   #$2,d0                                    ; $0749c
		move.b  d0,(RangeCoarse).w                        ; $0749e
		move.b  (RangeTarget).w,d1                        ; $074a2
		move.b  (RangeFighter).w,d2                       ; $074a6
		move.b  (Relation).w,d0                           ; $074aa
		rts                                               ; $074ae

;-----------------------------------------------------------------------------
; Hit tables, by AttackType 0-9 (see docs/FIGHT.md for the values)
; AttackFrames: the frame that strikes. AttackReach: strike point from
; the fighter's X. AttackBands: target points it can hit (BandBits).
; AttackWidth: tolerance. Score*: BCD hundreds. Popup*: 0-5 = 100,
; 200, 400, 500, 800, 1000. DownTime*: frames on the floor.
;-----------------------------------------------------------------------------
AttackFrames:
		dc.b	$0e,$10,$12,$14,$15,$1b,$20,$43,$45,$44,$ff	; $074b0
AttackReach:
		dc.b	$22,$20,$1e,$17,$1a,$15,$22,$21,$1c,$00	; $074bb
AttackBands:
		dc.b	$30,$20,$30,$10,$0c,$20,$03,$20,$20,$20	; $074c5
AttackWidth:
		dc.b	$07,$06,$06,$05,$05,$06,$04,$06,$06,$06	; $074cf
ScoreFull:
		dc.b	$02,$08,$04,$08,$04,$10,$04,$10,$08,$10	; $074d9
ScoreHalf:
		dc.b	$01,$04,$02,$04,$02,$05,$02,$10,$04,$10	; $074e3
PopupFull:
		dc.b	$01,$04,$02,$02,$02,$05,$01,$05,$04,$05	; $074ed
PopupHalf:
		dc.b	$00,$02,$01,$01,$01,$03,$00,$05,$02,$05	; $074f7
DownTimeFull:
		dc.b	$64,$96,$64,$64,$64,$c8,$4b,$fa,$96,$fa	; $07501
DownTimeHalf:
		dc.b	$4b,$4b,$4b,$4b,$4b,$c8,$4b,$c8,$4b,$c8	; $0750b
BandBits:
		dc.b	$20,$10,$08,$04,$02,$01,$00	; $07515
HitReaction:
		dc.b	$11,$12,$12,$11,$11,$92,$12,$11,$11,$13,$13,$11,$11,$92,$92,$11	; $0751c
		dc.b	$11,$1f,$1f,$11,$26,$a7,$27,$26,$11,$1f,$1f,$11,$26,$27,$27,$26	; $0752c
		dc.b	$11,$92,$92,$11,$27,$26,$26,$27	; $0753c

;-----------------------------------------------------------------------------
; BodyShape[frame] - shape number for each fighter frame (-1 = none)
; BodyEdge[shape*6 + point] - 6 target points from X ($80 = none):
; upper, upper, body back, body front, back foot, front foot.
; tools/extract_hits.py draws them (data/assets/gfx/hits_*.png).
;-----------------------------------------------------------------------------
BodyShape:
		dc.b	$00,$01,$02,$03,$ff,$04,$05,$06,$ff,$ff,$ff,$ff,$07,$08,$09,$0a	; $07544
		dc.b	$0b,$0c,$0d,$0e,$0f,$10,$11,$11,$ff,$12,$13,$14,$15,$16,$ff,$ff	; $07554
		dc.b	$17,$18,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $07564
		dc.b	$ff,$ff,$19,$19,$ff,$ff,$ff,$ff,$ff,$ff,$1a,$1b,$1c,$1d,$1e,$ff	; $07574
		dc.b	$19,$1f,$20,$21,$22,$ff,$ff,$ff,$ff	; $07584
BodyEdge:
		dc.b	$0d,$0d,$07,$12,$03,$16,$0c,$0c,$08,$0f,$03,$11,$0a,$0a,$06,$0c ; $0758d
		dc.b	$05,$0b,$0a,$0a,$07,$0b,$07,$0c,$0c,$0a,$0a,$0f,$06,$0e,$80,$0c ; $0759d
		dc.b	$11,$11,$11,$11,$08,$0c,$0f,$0f,$10,$10,$0a,$0a,$06,$0c,$04,$0c ; $075ad
		dc.b	$08,$09,$08,$0f,$09,$80,$08,$0d,$11,$11,$12,$80,$0a,$0a,$06,$10 ; $075bd
		dc.b	$03,$10,$06,$10,$12,$12,$12,$80,$80,$07,$08,$0a,$03,$0e,$80,$11 ; $075cd
		dc.b	$0d,$14,$04,$14,$0d,$0d,$07,$12,$03,$17,$0d,$0b,$09,$11,$04,$11 ; $075dd
		dc.b	$07,$09,$09,$80,$09,$80,$0a,$08,$80,$80,$80,$80,$09,$0c,$07,$08 ; $075ed
		dc.b	$03,$16,$06,$0f,$07,$11,$80,$13,$16,$10,$07,$0f,$80,$10,$0f,$07 ; $075fd
		dc.b	$07,$07,$06,$06,$05,$06,$0b,$0b,$09,$09,$80,$80,$0a,$0d,$0c,$11 ; $0760d
		dc.b	$80,$0a,$08,$0a,$06,$10,$0e,$0d,$07,$08,$03,$20,$0d,$0d,$07,$12 ; $0761d
		dc.b	$03,$16,$0a,$0a,$07,$0b,$09,$09,$0b,$0d,$08,$12,$06,$16,$0f,$0f ; $0762d
		dc.b	$0d,$0d,$09,$11,$13,$0f,$80,$0c,$80,$09,$0c,$0c,$03,$10,$03,$12 ; $0763d
		dc.b	$12,$12,$80,$80,$80,$80,$80,$12,$80,$80,$80,$80,$80,$12,$80,$80 ; $0764d
		dc.b	$80,$80,$80,$0f,$0a,$0f,$0c,$12,$00          ; $0765d
