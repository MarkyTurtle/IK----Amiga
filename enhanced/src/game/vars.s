; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Entry jump and game variables
; $00600-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; Entry - the loader jumps here ($600)
;-----------------------------------------------------------------------------
GameEntry:
		nop                                               ; $00600
		jmp     (Start).l                                 ; $00602

;-----------------------------------------------------------------------------
; Game variables ($608-$abf)
; Named where understood; the rest are D_xxxxx labels.
;-----------------------------------------------------------------------------
FrameCounter:
		dc.b	$00	; $00608
HumanControlled:
		dc.b	$00,$00,$00	; $00609
HumanCount:
		dc.b	$00	; $0060c
HumanMask:
		dc.b	$00	; $0060d
KeyDelay:
		dc.b	$00	; $0060e
GameSpeed:
		dc.b	$00	; $0060f
MusicEnabled:
		dc.b	$00	; $00610
SfxEnabled:
		dc.b	$00	; $00611
MusicSlowFlag:
		dc.b	$00	; $00612
RippleColour:
		dc.b	$00,$00	; $00613
ScreenToggle:
		dc.b	$00	; $00615
InVBlank:
		dc.b	$00	; $00616
JudgeRobe:
		dc.b	$00	; $00617
TitleDisplay:
		dc.w	$0000                                        ; $00618
DiskCheckResult:
		dc.b	$00,$00	; $0061a
ShadowColour:
		dc.w	$0000                                        ; $0061c
BeltColourWhite:
		dc.w	$0000                                        ; $0061e
BeltColourRed:
		dc.w	$0000                                        ; $00620
BeltColourBlue:
		dc.w	$0000                                        ; $00622
FightColour1:
		dc.w	$0000                                        ; $00624
MusicVolume:
		dc.w	$0000                                        ; $00626
RudeCount:
		dc.w	$0000                                        ; $00628
TitleGerman:
		dc.w	$0000                                        ; $0062a
Unused062C:
		dc.w	$0000                                        ; $0062c
TextPlaneMask:
		dc.w	$0000                                        ; $0062e
FilterOff:
		dc.w	$0000                                        ; $00630
Language:
		dc.w	$0000                                        ; $00632
ScreenFront:
		dc.l	$00000000                                    ; $00634
ScreenBack:
		dc.l	$00000000                                    ; $00638
EraseList:
		dc.l	$00000000                                    ; $0063c
EraseListWrite:
		dc.l	$00000000                                    ; $00640
VBlankScreen:
		dc.l	$00000000                                    ; $00644
PausedPC:
		dc.l	$00000000                                    ; $00648
WarmStartMagic:
		dc.l	$00000000                                    ; $0064c
GameVariables:
		dc.b	$00,$00	; $00650
ScratchA:
		dc.b	$00	; $00652
ScratchB:
		dc.b	$00	; $00653
ScratchC:
		dc.b	$00	; $00654
HofRowEntry:
		dc.b	$00	; $00655
SortPasses:
		dc.b	$00,$00	; $00656
CharBase:
		dcb.b	32,0			; $00658-$00677
GameState:
		dc.b	$00	; $00678
BonusPlayer:
		dc.b	$00	; $00679
CurrentFighter:
		dc.b	$00	; $0067a
ThisFighter:
		dc.b	$00	; $0067b
HitBand:
		dc.b	$00	; $0067c
FighterFrame:
		dc.b	$00,$00,$00	; $0067d
FighterX:
		dc.b	$00,$00,$00	; $00680
FighterFacing:
		dc.b	$00,$00,$00	; $00683
OtherFighter:
		dc.b	$00,$00,$00,$00	; $00686
RangeCoarse:
		dc.b	$00	; $0068a
Range:
		dc.b	$00	; $0068b
Relation:
		dc.b	$00	; $0068c
ThisRefX:
		dc.b	$00	; $0068d
OtherRefX:
		dc.b	$00	; $0068e
RangeFighter:
		dc.b	$00	; $0068f
RangeTarget:
		dc.b	$00	; $00690
RequestedMessage:
		dc.b	$00	; $00691
MessageNumber:
		dc.b	$00	; $00692
HumansByPlace:
		dc.b	$00	; $00693
ResultMessage:
		dc.b	$00	; $00694
FirstPlace:
		dc.b	$00	; $00695
SecondPlace:
		dc.b	$00	; $00696
ThirdPlace:
		dc.b	$00	; $00697
RecoverTimer:
		dc.b	$00,$00,$00,$00	; $00698
BonusLaunched:
		dc.b	$00	; $0069c
BonusAllLaunched:
		dc.b	$00	; $0069d
ObjectsInPlay:
		dc.b	$00	; $0069e
BallsRunning:
		dc.b	$00	; $0069f
BombsRunning:
		dc.b	$00	; $006a0
ObjectIndex:
		dc.b	$00	; $006a1
BallHitSfxHold:
		dc.b	$00	; $006a2
BounceSfxHold:
		dc.b	$00	; $006a3
BonusToggle:
		dc.b	$00	; $006a4
BonusPlayerHit:
		dc.b	$00	; $006a5
ShieldShown:
		dc.b	$00	; $006a6
ObjHitBody:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006a7
ObjHitShield:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006b1
ObjYFrac:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006bb
ObjY:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006c5
ObjVYFrac:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006cf
ObjVY:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006d9
ObjXFrac:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006e3
ObjX:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006ed
ObjVX:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $006f7
ObjVXFrac:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00701
ObjFlags:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0070b
ObjGravity:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00715
ObjFloor:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0071f
ObjType:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00729
ObjSpin:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00733
ObjBounces:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0073d
BombState:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00747
FuseBurnt:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00751
FuseDelay:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0075b
BlastFrame:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00765
FragmentKind:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0076f
ObjScreenPtr:
		dcb.b	40,0			; $0077a-$007a1
ObjShadowPtr:
		dcb.b	40,0			; $007a2-$007c9
BombInterval:
		dc.b	$00	; $007ca
BombTimer:
		dc.b	$00	; $007cb
PauseStep:
		dc.b	$00,$00,$00	; $007cc
RoundNumber:
		dc.b	$00	; $007cf
AttackType:
		dc.b	$00	; $007d0
MessageTimer:
		dc.b	$00	; $007d1
FighterPoints:
		dc.b	$00,$00,$00	; $007d2
ScoreLock:
		dc.b	$00	; $007d5
PlayerScores:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00	; $007d6
RoundClock:
		dc.b	$00	; $007df
VBlankCount:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $007e0
TurnedRound:
		dc.b	$00,$00,$00,$00,$00,$00	; $007ed
RequestedMove:
		dc.b	$00,$00,$00	; $007f3
CurrentStep:
		dc.b	$00,$00,$00	; $007f6
MoveFirstStep:
		dc.b	$00,$00,$00	; $007f9
CurrentMove:
		dc.b	$00,$00,$00	; $007fc
MoveHeld:
		dc.b	$00,$00,$00	; $007ff
HoldCounter:
		dc.b	$00,$00,$00	; $00802
MoveHalted:
		dc.b	$00,$00,$00	; $00805
StopPoint:
		dc.b	$00,$00,$00	; $00808
HitTaken:
		dc.b	$00,$00,$00	; $0080b
ScoredHit:
		dc.b	$00,$00,$00	; $0080e
IdleCounter:
		dc.b	$00,$00,$00	; $00811
OnFloor:
		dc.b	$00,$00,$00	; $00814
Attacking:
		dc.b	$00,$00,$00	; $00817
StepFlags:
		dc.b	$00,$00,$00	; $0081a
PrevStepFlags:
		dc.b	$00,$00,$00	; $0081d
LastPlayerMove:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00820
TopFighter:
		dc.b	$00	; $00829
HofDrawOrder:
		dc.b	$00,$00,$00,$00	; $0082a
FramesElapsed:
		dc.b	$00,$00,$00,$00,$00,$00,$00	; $0082e
VictimShape:
		dc.b	$00	; $00835
StrikeGap:
		dc.b	$00	; $00836
Facings:
		dc.b	$00	; $00837
StrikeWidth:
		dc.b	$00,$00	; $00838
StrikeX:
		dc.b	$00	; $0083a
BodyX:
		dc.b	$00	; $0083b
ScoreAdd:
		dc.b	$00	; $0083c
Difficulty:
		dc.b	$00,$00	; $0083d
ClockFrames:
		dc.b	$00,$00,$00	; $0083f
PointsAwarded:
		dc.b	$00	; $00842
ScoreHigh:
		dc.b	$00,$00,$00	; $00843
ScoreLow:
		dc.b	$00,$00,$00,$00	; $00846
JoyValue:
		dc.b	$00,$00	; $0084a
MessageValue:
		dc.b	$00	; $0084c
BoutsToBonus:
		dc.b	$00	; $0084d
FirstAttacker:
		dc.b	$00,$00	; $0084e
Joy1State:
		dc.b	$00	; $00850
Joy0State:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00851
HofPlayer:
		dc.b	$00	; $0085a
HofNewPos:
		dc.b	$00	; $0085b
EntryRepeat:
		dc.b	$00	; $0085c
EntryChar:
		dc.b	$00	; $0085d
EntryFire:
		dc.b	$00	; $0085e
EntryFireWas:
		dc.b	$00	; $0085f
EntryJoy:
		dc.b	$00	; $00860
EntryLetter:
		dc.b	$00	; $00861
SlowTimer:
		dc.b	$00,$00	; $00862
SfxLastFrame:
		dc.b	$00,$00,$00	; $00864
SfxPick:
		dc.b	$00	; $00867
SfxFrame:
		dc.b	$00,$00	; $00868
SfxStepFlags:
		dc.b	$00	; $0086a
SfxFighterLoop:
		dc.b	$00,$00,$00	; $0086b
DelayedSfxTimer:
		dc.b	$00	; $0086e
DelayedSfx:
		dc.b	$00,$00,$00	; $0086f
BubbleWidth:
		dc.b	$00	; $00872
BubbleShown:
		dc.b	$00	; $00873
JudgeColumn:
		dc.b	$00	; $00874
BubbleColumn:
		dc.b	$00	; $00875
SpanLeft:
		dc.b	$00,$00,$00	; $00876
SpanRight:
		dc.b	$00,$00,$00	; $00879
SpanWidth:
		dc.b	$00,$00,$00	; $0087c
GapStart:
		dc.b	$00	; $0087f
GapWidth:
		dc.b	$00	; $00880
MsgCharCount:
		dc.b	$00	; $00881
NameCharIndex:
		dc.b	$00,$00	; $00882
TextDoubleHeight:
		dc.b	$00	; $00884
TextRow:
		dc.b	$00	; $00885
TextColumn:
		dc.b	$00	; $00886
LastChar:
		dc.b	$00	; $00887
SavedTextRow:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00888
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00	; $00898
DustTimer:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00	; $008a1
DustX:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $008a9
DustIndex:
		dc.b	$00	; $008b9
HitPairIndex:
		dc.b	$00	; $008ba
PopupTimer:
		dc.b	$00,$00,$00	; $008bb
DownTimer:
		dc.b	$00,$00,$00	; $008be
StarPhase:
		dc.b	$00,$00,$00	; $008c1
PopupValue:
		dc.b	$00,$00,$00	; $008c4
PopupColour:
		dc.b	$00,$00,$00	; $008c7
PopupX:
		dc.b	$00,$00,$00	; $008ca
PopupY:
		dc.b	$00,$00,$00,$00,$00,$00	; $008cd
BallSpeedFrac:
		dc.b	$00	; $008d3
BallSpeed:
		dc.b	$00	; $008d4
LaunchTimerFrac:
		dc.b	$00	; $008d5
LaunchTimer:
		dc.b	$00	; $008d6
FuseLength:
		dc.b	$00	; $008d7
BonusFallMove:
		dc.b	$00,$00	; $008d8
BonusStartMove:
		dc.b	$00,$00,$00	; $008da
ShieldSprite:
		dc.b	$00	; $008dd
BonusObjectsOn:
		dc.b	$00	; $008de
BallGravity:
		dc.b	$00	; $008df
ImpactFlash:
		dc.b	$00,$00,$00,$00,$00	; $008e0
ImpactX:
		dc.b	$00,$00,$00	; $008e5
BallsRoundCount:
		dc.b	$00	; $008e8
BombsRoundCount:
		dc.b	$00	; $008e9
JudgeDustCount:
		dc.b	$00	; $008ea
ResultCase:
		dc.b	$00	; $008eb
SavedX:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00	; $008ec
PauseKeyDelay:
		dc.b	$00	; $008f5
PlayerIconFlash:
		dc.b	$00,$00	; $008f6
AiInAttract:
		dc.b	$00	; $008f8
HofEntryRow:
		dc.b	$00	; $008f9
HofTopRow:
		dc.b	$00	; $008fa
FighterLoop:
		dc.b	$00	; $008fb
HoldAtCheck:
		dc.b	$00,$00,$00	; $008fc
AiReactSkill:
		dc.b	$00	; $008ff
AiAggression:
		dc.b	$00	; $00900
AiTargetMode:
		dc.b	$00	; $00901
MusicSlowCount:
		dc.b	$00	; $00902
Unused0903:
		dc.b	$00	; $00903
JudgeSpaceMap:
		dcb.b	40,0			; $00904-$0092b
TextColour:
		dc.b	$00	; $0092c
PanelColour:
		dc.b	$00	; $0092d
RandomIndex:
		dc.b	$00,$00	; $0092e
FrameCount:
		dc.b	$00,$00,$00,$00,$00	; $00930
CharColour:
		dc.b	$00	; $00935
EntryName:
		dc.b	$00,$00,$00	; $00936
StartFromKeys:
		dc.b	$00,$00,$00	; $00939
CharLinesLeft:
		dc.w	$0000                                        ; $0093c
DrawingFighter:
		dc.w	$0000                                        ; $0093e
DrawingFrame:
		dc.w	$0000                                        ; $00940
BorderPhase:
		dc.w	$0000                                        ; $00942
BorderShift:
		dc.w	$0000                                        ; $00944
BorderOn:
		dc.w	$0000                                        ; $00946
AltShield:
		dc.w	$0000                                        ; $00948
PauseSfx:
		dc.w	$0000                                        ; $0094a
PauseFlag:
		dc.w	$0000                                        ; $0094c
SfxBusy:
		dc.w	$0000                                        ; $0094e
TextLineBytes:
		dc.w	$0000                                        ; $00950
CodeMsgTimer:
		dc.w	$0000                                        ; $00952
CodeMsgNumber:
		dc.w	$0000                                        ; $00954
CodeMsgLine:
		dc.w	$0000                                        ; $00956
MuteFrameSfx:
		dc.b	$00,$00,$00,$00,$00,$00	; $00958
FadeDelay:
		dc.w	$0000                                        ; $0095e
TitleStep:
		dc.w	$0000                                        ; $00960
TitleStepDone:
		dc.w	$0000                                        ; $00962
TitleFinished:
		dc.w	$0000                                        ; $00964
TitleStepFrames:
		dc.w	$0000                                        ; $00966
DemoCountdown:
		dc.w	$0000                                        ; $00968
EchoesOn:
		dc.w	$0000                                        ; $0096a
EchoFrame:
		dc.w	$0000                                        ; $0096c
HelpCycleIndex:
		dc.w	$0000                                        ; $0096e
HelpCycleHold:
		dc.w	$0000                                        ; $00970
HelpCycleRepeat:
		dc.w	$0000                                        ; $00972
HelpCycleTimer:
		dc.w	$0000                                        ; $00974
LastKeys4:
		dc.l	$00000000                                    ; $00976
LastRawKey:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0097a
LastKey:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00	; $00986
HofScoreHigh:
		dcb.b	51,0			; $0098e-$009c0
HofScoreLow:
		dcb.b	51,0			; $009c1-$009f3
HofNewFlag:
		dcb.b	51,0			; $009f4-$00a26
HofInitial1:
		dcb.b	51,0			; $00a27-$00a59
HofInitial2:
		dcb.b	51,0			; $00a5a-$00a8c
HofInitial3:
		dcb.b	51,0			; $00a8d-$00abf
