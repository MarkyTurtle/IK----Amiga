; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; State 8: attract mode - the hidden fight and its echoes
; $024ac-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; GS8_Attract - title sequence and attract mode (docs/ATTRACT.md)
; Clears the screens, draws the IK+ logo (DrawTitleLogo) and starts
; the title steps, which run from VBlank (TitleSequenceTick). From
; step 13 (EchoesOn) the foreground runs a computer fight between
; the three fighters each frame. Their outlines are recorded into
; the collision-mask buffer, shrunk into a 16-frame history
; (MakeBigEcho/MakeSmallEcho) and drawn as 22 "echoes" round the
; screen, each with its own delay, size and mirroring (DrawEchoes).
; In the first 64 frames the fighters join one at a time. 18 frames
; after the last step (TitleFinished) it starts the demo game.
;-----------------------------------------------------------------------------
; Called from MainLoop, StartAttract
GS8_Attract:
		jsr     (ResetTitle).l                            ; $024ac
		clr.w   (DemoCountdown).w                         ; $024b2
		clr.b   (GagState).l                              ; $024b6
		clr.w   (EchoFrame).w                             ; $024bc
		move.w  #$2,d1                                    ; $024c0
		jsr     (WaitFrames).l                            ; $024c4
		move.l  #$70000,(ScreenFront).w                   ; $024ca
		move.l  #$78000,(ScreenBack).w                    ; $024d2
		move.l  #EraseListA,(EraseList).w                 ; $024da
		move.l  #EraseListA,(EraseListWrite).w            ; $024e2
		move.l  #MaskRam,(HitMaskFighters).l              ; $024ea
		move.l  #MaskRam+$4000,(HitMaskSprites).l         ; $024f4
		move.l  #MaskRam,(HitMaskFightersNext).l          ; $024fe
		move.l  #MaskRam+$4000,(HitMaskSpritesNext).l     ; $02508
		clr.b   (HumanControlled).w                       ; $02512
		clr.b   (HumanControlled+1).w                     ; $02516
		clr.b   (HumanControlled+2).w                     ; $0251a
		clr.b   (FighterPoints).w                         ; $0251e
		clr.b   (FighterPoints+1).w                       ; $02522
		clr.b   (FighterPoints+2).w                       ; $02526
		move.w  #$0,(RecordFighterMask).l                 ; $0252a
		move.w  #$0,(RecordSpriteMask).l                  ; $02532
		move.b  #$1,(AiInAttract).w                       ; $0253a
		lea.l   $78000.l,a0                               ; $02540
		lea.l   $70000.l,a1                               ; $02546
		clr.l   d0                                        ; $0254c
		move.w  #$f9f,d7                                  ; $0254e
GS8_Attract_Loop:
		move.l  d0,(a0)+                                  ; $02552
		move.l  d0,(a0)+                                  ; $02554
		move.l  d0,(a1)+                                  ; $02556
		move.l  d0,(a1)+                                  ; $02558
		dbra    d7,GS8_Attract_Loop                       ; $0255a
		lea.l   (MaskRam+$2000).l,a0                      ; $0255e
		clr.l   d0                                        ; $02564
		move.w  #$fa0,d7                                  ; $02566
GS8_Attract_Loop2:
		move.l  d0,(a0)+                                  ; $0256a
		dbra    d7,GS8_Attract_Loop2                      ; $0256c
		jsr     (InitSparkles).l                          ; $02570
		movem.l (Palette).l,d0-d7                         ; $02576
		movem.l d0-d7,(PaletteWork).l                     ; $0257e
		jsr     (DrawTitleLogo).l                         ; $02586
		lea.l   $7190a.l,a0                               ; $0258c
		move.w  #$77,d7                                   ; $02592
GS8_Attract_Loop3:
		move.w  #$9,d6                                    ; $02596
GS8_Attract_Loop4:
		clr.w   $78(a0)                                   ; $0259a
		lea.l   $2(a0),a0                                 ; $0259e
		dbra    d6,GS8_Attract_Loop4                      ; $025a2
		lea.l   $8c(a0),a0                                ; $025a6
		dbra    d7,GS8_Attract_Loop3                      ; $025aa
		move.w  #$1,(TitleStepDone).w                     ; $025ae
GS8_Attract_Loop5:
		tst.w   (EchoesOn).w                              ; $025b4
		beq.b   GS8_Attract_Loop5                         ; $025b8
		move.w  #$2,d2                                    ; $025ba
		clr.w   d0                                        ; $025be
		clr.w   d1                                        ; $025c0
GS8_Attract_Loop6:
		lea.l   (RequestedMove).w,a0                      ; $025c2
		clr.b   (a0,d2.w)                                 ; $025c6
		lea.l   (HitTaken).w,a0                           ; $025ca
		clr.b   (a0,d2.w)                                 ; $025ce
		lea.l   (OnFloor).w,a0                            ; $025d2
		clr.b   (a0,d2.w)                                 ; $025d6
		jsr     (StartMove).l                             ; $025da
		move.b  #$57,d0                                   ; $025e0
		lea.l   (FighterFrame).w,a0                       ; $025e4
		move.b  d0,(a0,d2.w)                              ; $025e8
		subq.b  #$1,d2                                    ; $025ec
		bpl.b   GS8_Attract_Loop6                         ; $025ee

;-----------------------------------------------------------------------------
; AttractFrame - the foreground loop of attract mode, once a frame:
; empty the erase list, clear the outline mask, then fight a computer
; bout between the three fighters on the hidden screen ($78000),
; recording their outlines (AttractJoinIn decides who). Then make
; this frame's echoes (AttractEchoes). Once the title has finished,
; after 18 more frames the demo game starts (AttractStartDemo).
;-----------------------------------------------------------------------------
AttractFrame:
		jsr     (ClearEraseList).l                        ; $025f0  only empties the list: the hidden screen is never erased
		move.l  #EraseListA,(EraseList).w                 ; $025f6
		move.l  #EraseListA,(EraseListWrite).w            ; $025fe
		move.w  #$1b7,d1                                  ; $02606
		lea.l   (MaskRam+$1180).l,a0                      ; $0260a  clear the 88 outline-mask lines from line 112
		clr.l   d0                                        ; $02610
AttractFrame_Loop:
		move.l  d0,(a0)+                                  ; $02612
		move.l  d0,(a0)+                                  ; $02614
		dbra    d1,AttractFrame_Loop                      ; $02616
		jsr     (SetDemoSkill).l                          ; $0261a
		move.b  #$2,(CurrentFighter).w                    ; $02620
AttractFighterLoop:
		jsr     (ComputerOpponent).l                      ; $02626
		jsr     (AnimateFighter).l                        ; $0262c
		tst.w   (TitleFinished).w                         ; $02632
		beq.w   AttractJoinIn                             ; $02636
		clr.w   d2                                        ; $0263a
		bra.w   AttractSetRecord                          ; $0263c

;-----------------------------------------------------------------------------
; AttractJoinIn - first 64 frames: fighter n records its outline only
; from frame 16n, so the echoes join in one by one.
;-----------------------------------------------------------------------------
AttractJoinIn:
		move.w  (EchoFrame).w,d0                          ; $02640
		move.w  #$1,d2                                    ; $02644
		lsr.w   #$4,d0                                    ; $02648
		cmpi.w  #$4,d0                                    ; $0264a
		bge.w   AttractSetRecord                          ; $0264e
		andi.w  #$3,d0                                    ; $02652
		clr.w   d1                                        ; $02656
		move.b  (CurrentFighter).w,d1                     ; $02658
		cmp.w   d0,d1                                     ; $0265c
		ble.w   AttractSetRecord                          ; $0265e
		clr.w   d2                                        ; $02662
AttractSetRecord:
		move.w  d2,(RecordFighterMask).l                  ; $02664  record this fighter's outline (or not) while drawing it
		jsr     (DrawCurrentFighter).l                    ; $0266a
		subq.b  #$1,(CurrentFighter).w                    ; $02670
		bpl.b   AttractFighterLoop                        ; $02674
		tst.w   (TitleFinished).w                         ; $02676
		beq.w   AttractEchoes                             ; $0267a
		addq.w  #$1,(DemoCountdown).w                     ; $0267e
		cmpi.w  #$12,(DemoCountdown).w                    ; $02682
		bgt.w   AttractStartDemo                          ; $02688

;-----------------------------------------------------------------------------
; AttractEchoes - shrink this frame's outlines into history slot
; EchoFrame & 15 (big and small), draw the 22 echoes, next frame.
;-----------------------------------------------------------------------------
AttractEchoes:
		move.w  (EchoFrame).w,d0                          ; $0268c
		andi.w  #$f,d0                                    ; $02690
		asl.w   #$2,d0                                    ; $02694
		lea.l   (EchoBigSlots).l,a2                       ; $02696
		movea.l (a2,d0.w),a1                              ; $0269c
		jsr     (MakeBigEcho).l                           ; $026a0
		movea.l a1,a0                                     ; $026a6
		lea.l   (EchoSmallSlots).l,a2                     ; $026a8
		movea.l (a2,d0.w),a1                              ; $026ae
		jsr     (MakeSmallEcho).l                         ; $026b2
		jsr     (DrawEchoes).l                            ; $026b8
		addq.w  #$1,(EchoFrame).w                         ; $026be  next echo history slot (EchoFrame & 15)
		move.w  #$1,d1                                    ; $026c2
		jsr     (WaitFrames).l                            ; $026c6
		jmp     (AttractFrame).w                          ; $026cc

;-----------------------------------------------------------------------------
; AttractStartDemo - arena back on the screens, AI and mask recording
; off, and start the demo game (StartGame).
;-----------------------------------------------------------------------------
AttractStartDemo:
		nop                                               ; $026d0
		move.w  #$1,(TitleDisplay).w                      ; $026d2
		jsr     (CopyArenaToScreens).w                    ; $026d8
		clr.b   (AiInAttract).w                           ; $026dc
		clr.w   (RecordFighterMask).l                     ; $026e0
		jsr     (StartGame).l                             ; $026e6
		rts                                               ; $026ec

;-----------------------------------------------------------------------------
; EchoBigSlots - screen addresses of the 16 big echo history slots (40
; lines each, in the hidden screen). docs/TITLE_GFX.md.
;-----------------------------------------------------------------------------
EchoBigSlots:
		dc.l	MaskRam+$2000,MaskRam+$2320,MaskRam+$2640,MaskRam+$2960 ; $026ee
		dc.l	MaskRam+$2c80,MaskRam+$2fa0,MaskRam+$32c0,MaskRam+$35e0 ; $026fe
		dc.l	MaskRam+$3900,MaskRam+$3c20,MaskRam+$3f40,MaskRam+$4260 ; $0270e
		dc.l	MaskRam+$4580,MaskRam+$48a0,MaskRam+$4bc0,MaskRam+$4ee0 ; $0271e

;-----------------------------------------------------------------------------
; EchoSmallSlots - the 16 small (half-size) echo history slots.
;-----------------------------------------------------------------------------
EchoSmallSlots:
		dc.l	MaskRam+$5200,MaskRam+$52c8,MaskRam+$5390,MaskRam+$5458 ; $0272e
		dc.l	MaskRam+$5520,MaskRam+$55e8,MaskRam+$56b0,MaskRam+$5778 ; $0273e
		dc.l	MaskRam+$5840,MaskRam+$5908,MaskRam+$59d0,MaskRam+$5a98 ; $0274e
		dc.l	MaskRam+$5b60,MaskRam+$5c28,MaskRam+$5cf0,MaskRam+$5db8 ; $0275e

;-----------------------------------------------------------------------------
; EchoDelay - for each of the 22 echoes on screen, which history
; slot it shows: EchoFrame + this, mod 16 (so how old it is). With
; EchoMirror, EchoSize and EchoScreenPos: one column per echo.
;-----------------------------------------------------------------------------
EchoDelay:
		dc.b	0,-1,-2,-1,-8,-15,4,-5,-7,-9,3               ; $0276e
		dc.b	0,-1,-2,-1,-8,-15,4,-5,-7,-9,3               ; $02779
		dc.b	0                                            ; $02784

;-----------------------------------------------------------------------------
; EchoMirror - $80 = draw that echo mirrored.
;-----------------------------------------------------------------------------
EchoMirror:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00  ; $02785
		dc.b	$80,$80,$80,$80,$80,$80,$80,$80,$80,$80,$80  ; $02790

;-----------------------------------------------------------------------------
; EchoSize - that echo's size: $28 = big (40 lines), $14 = small, 0 =
; end of the list.
;-----------------------------------------------------------------------------
EchoSize:
		dc.b	$28,$28,$28,$28,$28,$28,$14,$14,$14,$14,$14  ; $0279b
		dc.b	$28,$28,$28,$28,$28,$28,$14,$14,$14,$14,$14  ; $027a6
		dc.b	$00                                          ; $027b1

;-----------------------------------------------------------------------------
; EchoScreenPos - screen address of each echo.
;-----------------------------------------------------------------------------
EchoScreenPos:
		dc.l	$00070000,$00070028,$00070050,$00076400      ; $027b2
		dc.l	$00076428,$00076450,$000725a8,$00073840      ; $027c2
		dc.l	$00073868,$00073890,$00074b50,$00070014      ; $027d2
		dc.l	$0007003c,$00070064,$00076414,$0007643c      ; $027e2
		dc.l	$00076464,$000725c6,$0007385e,$00073886      ; $027f2
		dc.l	$000738ae,$00074b6e                          ; $02802

;-----------------------------------------------------------------------------
; DrawEchoes - 22 echoes: EchoBigSlots/EchoSmallSlots[(EchoFrame +
; EchoDelay[n]) & 15], EchoSize $28 (big, 40 lines) or $14 (small,
; 20 lines), EchoMirror bit 7 = mirrored copy, at EchoScreenPos[n]
;-----------------------------------------------------------------------------
; Called from AttractEchoes
DrawEchoes:
		moveq   #0,d5                                     ; $0280a
		moveq   #0,d6                                     ; $0280c
		moveq   #21,d7                                    ; $0280e
DrawEchoes_Loop:
		lea.l   (EchoDelay).w,a3                          ; $02810
		move.w  (EchoFrame).w,d0                          ; $02814
		add.b   (a3,d5.w),d0                              ; $02818
		andi.w  #$f,d0                                    ; $0281c
		lea.l   (EchoSize).w,a3                           ; $02820
		clr.w   d4                                        ; $02824
		move.b  (a3,d5.w),d4                              ; $02826
		lea.l   (EchoBigSlots).w,a3                       ; $0282a
		cmpi.w  #$28,d4                                   ; $0282e
		beq.w   DrawEchoes_Big                            ; $02832
		lea.l   (EchoSmallSlots).w,a3                     ; $02836
DrawEchoes_Big:
		asl.w   #$2,d0                                    ; $0283a
		movea.l (a3,d0.w),a1                              ; $0283c
		lea.l   (EchoMirror).w,a2                         ; $02840
		tst.b   (a2,d5.w)                                 ; $02844
		bpl.w   DrawEchoes_Place                          ; $02848
		adda.l  #$78000-(MaskRam+$2000),a1                ; $0284c
DrawEchoes_Place:
		lea.l   (EchoScreenPos).w,a2                      ; $02852
		movea.l (a2,d6.w),a0                              ; $02856
		jsr     (CopyEchoBlock).l                         ; $0285a
		addq.w  #$1,d5                                    ; $02860
		addq.w  #$4,d6                                    ; $02862
		dbra    d7,DrawEchoes_Loop                        ; $02864
		rts                                               ; $02868

;-----------------------------------------------------------------------------
; DrawOneEchoUnused - never called: one big echo, 3 frames behind, at
; $70002 (an early version of DrawEchoes).
;-----------------------------------------------------------------------------
DrawOneEchoUnused:
		move.w  (EchoFrame).w,d0                          ; $0286a
		addq.w  #$3,d0                                    ; $0286e
		andi.w  #$f,d0                                    ; $02870
		asl.w   #$2,d0                                    ; $02874
		lea.l   (EchoBigSlots).w,a0                       ; $02876
		movea.l (a0,d0.w),a1                              ; $0287a
		lea.l   $70002.l,a0                               ; $0287e
		move.w  #$27,d4                                   ; $02884
		jsr     (CopyEchoBlock).l                         ; $02888
		rts                                               ; $0288e

;-----------------------------------------------------------------------------
; SetDemoSkill - demo fighters at Difficulty 5; target mode and
; reaction skill chosen from FrameCounter bits
;-----------------------------------------------------------------------------
; Called from AttractFrame
SetDemoSkill:
		move.b  #$5,(Difficulty).w                        ; $02890
		move.w  #$6,d0                                    ; $02896
		btst.b  #$3,(FrameCounter).w                      ; $0289a
		beq.w   SetDemoSkill_Target                       ; $028a0
		clr.w   d0                                        ; $028a4
SetDemoSkill_Target:
		move.b  d0,(AiTargetMode).w                       ; $028a6
		move.w  #$1,d0                                    ; $028aa
		btst.b  #$6,(FrameCounter).w                      ; $028ae
		beq.w   SetDemoSkill_React                        ; $028b4
		move.w  #$5,d0                                    ; $028b8
SetDemoSkill_React:
		move.b  d0,(AiReactSkill).w                       ; $028bc
		move.b  #$5,(AiAggression).w                      ; $028c0
		rts                                               ; $028c6

;-----------------------------------------------------------------------------
; MakeBigEcho - shrink the recorded outlines to half width into a1,
; and a mirrored copy (ReverseWord) after it
;-----------------------------------------------------------------------------
; Called from AttractEchoes
MakeBigEcho:
		movem.l d0-d7/a0-a6,-(a7)                         ; $028c8
		movea.l a1,a2                                     ; $028cc
		adda.l  #$78000-(MaskRam+$2000)+$14,a2            ; $028ce
		lea.l   (MaskRam+$1180).l,a0                      ; $028d4
		move.w  #$27,d6                                   ; $028da
MakeBigEcho_Loop:
		move.w  #$9,d7                                    ; $028de
MakeBigEcho_Loop2:
		move.w  (a0)+,d0                                  ; $028e2
		move.w  (a0)+,d1                                  ; $028e4
		jsr     (HalveWidth).l                            ; $028e6
		move.w  d0,(a1)+                                  ; $028ec
		jsr     (ReverseWord).l                           ; $028ee
		move.w  d0,-(a2)                                  ; $028f4
		dbra    d7,MakeBigEcho_Loop2                      ; $028f6
		lea.l   $28(a0),a0                                ; $028fa
		lea.l   $28(a2),a2                                ; $028fe
		dbra    d6,MakeBigEcho_Loop                       ; $02902
		movem.l (a7)+,d0-d7/a0-a6                         ; $02906
		rts                                               ; $0290a

;-----------------------------------------------------------------------------
; MakeSmallEcho - shrink a big echo to half again (small echo)
;-----------------------------------------------------------------------------
; Called from AttractEchoes
MakeSmallEcho:
		movem.l d0-d7/a0-a6,-(a7)                         ; $0290c
		movea.l a1,a2                                     ; $02910
		adda.l  #$78000-(MaskRam+$2000)+$a,a2             ; $02912
		move.w  #$13,d7                                   ; $02918
MakeSmallEcho_Loop:
		move.w  #$4,d6                                    ; $0291c
MakeSmallEcho_Loop2:
		move.w  (a0)+,d0                                  ; $02920
		move.w  (a0)+,d1                                  ; $02922
		jsr     (HalveWidth).l                            ; $02924
		move.w  d0,(a1)+                                  ; $0292a
		jsr     (ReverseWord).l                           ; $0292c
		move.w  d0,-(a2)                                  ; $02932
		dbra    d6,MakeSmallEcho_Loop2                    ; $02934
		lea.l   $14(a0),a0                                ; $02938
		lea.l   $14(a2),a2                                ; $0293c
		dbra    d7,MakeSmallEcho_Loop                     ; $02940
		movem.l (a7)+,d0-d7/a0-a6                         ; $02944
		rts                                               ; $02948

;-----------------------------------------------------------------------------
; HalveWidth - d0:d1 = 32 pixels; returns 16 of them (every other
; pixel) in d0
;-----------------------------------------------------------------------------
; Called from MakeBigEcho, MakeSmallEcho
HalveWidth:
		lsr.w   #$1,d0                                    ; $0294a
		roxr.l  #$1,d0                                    ; $0294c
		lsr.w   #$1,d0                                    ; $0294e
		roxr.l  #$1,d0                                    ; $02950
		lsr.w   #$1,d0                                    ; $02952
		roxr.l  #$1,d0                                    ; $02954
		lsr.w   #$1,d0                                    ; $02956
		roxr.l  #$1,d0                                    ; $02958
		lsr.w   #$1,d0                                    ; $0295a
		roxr.l  #$1,d0                                    ; $0295c
		lsr.w   #$1,d0                                    ; $0295e
		roxr.l  #$1,d0                                    ; $02960
		lsr.w   #$1,d0                                    ; $02962
		roxr.l  #$1,d0                                    ; $02964
		lsr.w   #$1,d0                                    ; $02966
		roxr.l  #$1,d0                                    ; $02968
		swap    d0                                        ; $0296a
		lsr.w   #$1,d1                                    ; $0296c
		roxr.l  #$1,d1                                    ; $0296e
		lsr.w   #$1,d1                                    ; $02970
		roxr.l  #$1,d1                                    ; $02972
		lsr.w   #$1,d1                                    ; $02974
		roxr.l  #$1,d1                                    ; $02976
		lsr.w   #$1,d1                                    ; $02978
		roxr.l  #$1,d1                                    ; $0297a
		lsr.w   #$1,d1                                    ; $0297c
		roxr.l  #$1,d1                                    ; $0297e
		lsr.w   #$1,d1                                    ; $02980
		roxr.l  #$1,d1                                    ; $02982
		lsr.w   #$1,d1                                    ; $02984
		roxr.l  #$1,d1                                    ; $02986
		lsr.w   #$1,d1                                    ; $02988
		roxr.l  #$1,d1                                    ; $0298a
		swap    d1                                        ; $0298c
		lsr.w   #$8,d1                                    ; $0298e
		andi.w  #$ff00,d0                                 ; $02990
		andi.w  #$ff,d1                                   ; $02994
		or.w    d1,d0                                     ; $02998
		rts                                               ; $0299a

;-----------------------------------------------------------------------------
; ReverseWord - d0 = d0 with its 16 bits in reverse order (for the
; mirrored echoes).
;-----------------------------------------------------------------------------
; Called from MakeBigEcho, MakeSmallEcho
ReverseWord:
		lsr.w   #$1,d0                                    ; $0299c
		roxl.w  #$1,d1                                    ; $0299e
		lsr.w   #$1,d0                                    ; $029a0
		roxl.w  #$1,d1                                    ; $029a2
		lsr.w   #$1,d0                                    ; $029a4
		roxl.w  #$1,d1                                    ; $029a6
		lsr.w   #$1,d0                                    ; $029a8
		roxl.w  #$1,d1                                    ; $029aa
		lsr.w   #$1,d0                                    ; $029ac
		roxl.w  #$1,d1                                    ; $029ae
		lsr.w   #$1,d0                                    ; $029b0
		roxl.w  #$1,d1                                    ; $029b2
		lsr.w   #$1,d0                                    ; $029b4
		roxl.w  #$1,d1                                    ; $029b6
		lsr.w   #$1,d0                                    ; $029b8
		roxl.w  #$1,d1                                    ; $029ba
		lsr.w   #$1,d0                                    ; $029bc
		roxl.w  #$1,d1                                    ; $029be
		lsr.w   #$1,d0                                    ; $029c0
		roxl.w  #$1,d1                                    ; $029c2
		lsr.w   #$1,d0                                    ; $029c4
		roxl.w  #$1,d1                                    ; $029c6
		lsr.w   #$1,d0                                    ; $029c8
		roxl.w  #$1,d1                                    ; $029ca
		lsr.w   #$1,d0                                    ; $029cc
		roxl.w  #$1,d1                                    ; $029ce
		lsr.w   #$1,d0                                    ; $029d0
		roxl.w  #$1,d1                                    ; $029d2
		lsr.w   #$1,d0                                    ; $029d4
		roxl.w  #$1,d1                                    ; $029d6
		lsr.w   #$1,d0                                    ; $029d8
		roxl.w  #$1,d1                                    ; $029da
		move.w  d1,d0                                     ; $029dc
		rts                                               ; $029de

;-----------------------------------------------------------------------------
; CopyEchoBlock - copy an echo slot to the screen at a0, d4 lines: big
; (40) = 5 longwords a line, small = 5 words. A plain move, so each copy
; replaces its plane across its rectangle and needs no erasing.
;-----------------------------------------------------------------------------
; Called from DrawEchoes, DrawOneEchoUnused
CopyEchoBlock:
		movem.l d0-d7/a0-a1,-(a7)                         ; $029e0
		move.w  d4,d7                                     ; $029e4
		subq.w  #$1,d7                                    ; $029e6
		cmpi.w  #$27,d7                                   ; $029e8
		bne.w   CopyEchoBlock_Loop2                       ; $029ec
CopyEchoBlock_Loop:
		movem.l (a1)+,d0-d4                               ; $029f0
		movem.l d0-d4,(a0)                                ; $029f4
		lea.l   $a0(a0),a0                                ; $029f8
		dbra    d7,CopyEchoBlock_Loop                     ; $029fc
		bra.w   CopyEchoBlock_Exit                        ; $02a00
CopyEchoBlock_Loop2:
		movem.w (a1)+,d0-d4                               ; $02a04
		movem.w d0-d4,(a0)                                ; $02a08
		lea.l   $a0(a0),a0                                ; $02a0c
		dbra    d7,CopyEchoBlock_Loop2                    ; $02a10
CopyEchoBlock_Exit:
		movem.l (a7)+,d0-d7/a0-a1                         ; $02a14
		rts                                               ; $02a18
