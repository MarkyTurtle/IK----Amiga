; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Copper and audio interrupts, sound effects, music tick
; $01228-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; CopperInterrupt - level 3 COPER: the copper list raises it at fixed
; lines, and CopperIntCount (cleared by the VBlank) counts them. With
; a sound pending (SfxPending): the first one stops channel 3 (volume
; 0, period 1, its interrupt and DMA off); the second, some lines
; later so Paula has let go of the old sample, starts the new one
; (SfxStartSample, SfxStartCount = 2); later ones start it again
; unless it has begun, then clear SfxPending. So a sound effect
; always starts at the same place in the frame.
;-----------------------------------------------------------------------------
CopperInterrupt:
		move.w  #$10,(CUSTOM+INTREQ).l                    ; $01228
		move.w  #$2000,sr                                 ; $01230
CopperInterrupt_Go:
		movem.l d0-d7/a0-a6,-(a7)                         ; $01234
		cmpi.w  #$1,(CopperIntCount).l                    ; $01238
		bgt.w   CopperInterrupt_Later                     ; $01240
		beq.w   CopperInterrupt_First                     ; $01244
		tst.w   (SfxPending).l                            ; $01248
		beq.w   CopperInterrupt_Done                      ; $0124e
		move.w  #$0,(CUSTOM+AUD3VOL).l                    ; $01252
		move.w  #$1,(CUSTOM+AUD3PER).l                    ; $0125a
		move.w  #$400,(CUSTOM+INTENA).l                   ; $01262
		move.w  #$8,(CUSTOM+DMACON).l                     ; $0126a
		bra.w   CopperInterrupt_Done                      ; $01272
CopperInterrupt_First:
		tst.w   (SfxPending).l                            ; $01276
		beq.w   CopperInterrupt_Done                      ; $0127c
		move.w  #$2,(SfxStartCount).l                     ; $01280
		jsr     (SfxStartSample).l                        ; $01288
		bra.w   CopperInterrupt_Done                      ; $0128e
CopperInterrupt_Later:
		tst.w   (SfxPending).l                            ; $01292
		beq.w   CopperInterrupt_Done                      ; $01298
		cmpi.w  #$1,(SfxStartCount).l                     ; $0129c
		beq.w   CopperInterrupt_Clear                     ; $012a4
		jsr     (SfxStartSample).l                        ; $012a8
CopperInterrupt_Clear:
		clr.w   (SfxPendingNum).l                         ; $012ae
		clr.w   (SfxPending).l                            ; $012b4
CopperInterrupt_Done:
		addq.w  #$1,(CopperIntCount).l                    ; $012ba
		movem.l (a7)+,d0-d7/a0-a6                         ; $012c0
		rte                                               ; $012c4

;-----------------------------------------------------------------------------
; NullSample - four silent bytes for a channel with nothing to play.
;-----------------------------------------------------------------------------
NullSample:
		dc.b	$80,$80,$80,$80                              ; $012c6
SfxStartCount:
		dc.w	$0000                                        ; $012ca

;-----------------------------------------------------------------------------
; AudioInterrupt - level 4 AUD3. Paula raises it when it takes a sample
; pointer: once when the effect starts (SfxStartCount 2 -> 1, nothing
; more to do) and again when the sample has been read, when it
; silences channel 3: DMA and the interrupt off, pointed at
; NullSample (1 word), SfxBusy cleared. The first thing it does is a
; delay of 13 reads of chip RAM.
;-----------------------------------------------------------------------------
AudioInterrupt:
		movem.l d0-d2,-(a7)                               ; $012cc
		andi.w  #$400,(CUSTOM+INTREQR).l                  ; $012d0  andi.w on a read-only register: a test (the write does nothing)
		beq.w   AudioInterrupt_Done                       ; $012d8
		move.w  #$400,(CUSTOM+INTREQ).l                   ; $012dc
		move.w  #$c,d0                                    ; $012e4  a short delay: 13 reads of chip RAM
AudioInterrupt_Loop:
		move.l  $78000.l,d1                               ; $012e8
		dbra    d0,AudioInterrupt_Loop                    ; $012ee
		subq.w  #$1,(SfxStartCount).w                     ; $012f2
		cmpi.w  #$1,(SfxStartCount).w                     ; $012f6
		beq.w   AudioInterrupt_Done                       ; $012fc
		move.w  #$8,(CUSTOM+DMACON).l                     ; $01300
		move.w  #$400,(CUSTOM+INTENA).l                   ; $01308
		move.w  #$1,(CUSTOM+AUD3PER).l                    ; $01310
		move.l  #NullSample,(CUSTOM+AUD3LCH).l            ; $01318
		move.w  #$1,(CUSTOM+AUD3LEN).l                    ; $01322
		clr.w   (SfxBusy).w                               ; $0132a
AudioInterrupt_Done:
		move.w  #$400,(CUSTOM+INTREQ).l                   ; $0132e
		movem.l (a7)+,d0-d2                               ; $01336
		rte                                               ; $0133a

;-----------------------------------------------------------------------------
; MusicTick - called every VBlank; MusicSlowFlag skips 1 frame in 6
;-----------------------------------------------------------------------------
; Called from KeyCommands, VBlank
MusicTick:
		tst.b   (MusicSlowFlag).w                         ; $0133c
		beq.w   MusicTick_Play                            ; $01340
		addq.b  #$1,(MusicSlowCount).w                    ; $01344
		cmpi.b  #$6,(MusicSlowCount).w                    ; $01348
		blt.w   MusicTick_Play                            ; $0134e
		clr.b   (MusicSlowCount).w                        ; $01352
		bra.b   MusicTick_Exit                            ; $01356
MusicTick_Play:
		tst.b   (MusicEnabled).w                          ; $01358
		beq.w   MusicTick_Exit                            ; $0135c
		jsr     (MusicPlayer).l                           ; $01360
MusicTick_Exit:
		rts                                               ; $01366

;-----------------------------------------------------------------------------
; StopAllAudio - all four channels silent and stopped, audio
; interrupts off, music off.
;-----------------------------------------------------------------------------
; Called from KeyCommands
StopAllAudio:
		move.w  #$0,(CUSTOM+AUD0VOL).l                    ; $01368
		move.w  #$0,(CUSTOM+AUD1VOL).l                    ; $01370
		move.w  #$0,(CUSTOM+AUD2VOL).l                    ; $01378
		move.w  #$0,(CUSTOM+AUD3VOL).l                    ; $01380
		move.w  #$1,(CUSTOM+AUD0PER).l                    ; $01388
		move.w  #$1,(CUSTOM+AUD1PER).l                    ; $01390
		move.w  #$1,(CUSTOM+AUD2PER).l                    ; $01398
		move.w  #$1,(CUSTOM+AUD3PER).l                    ; $013a0
		move.w  #$780,(CUSTOM+INTENA).l                   ; $013a8
		move.w  #$f,(CUSTOM+DMACON).l                     ; $013b0
		clr.b   (MusicEnabled).w                          ; $013b8
		rts                                               ; $013bc

;-----------------------------------------------------------------------------
; MusicOn - music on at full volume (15).
;-----------------------------------------------------------------------------
; Called from InitSupervisor, KeyCommands
MusicOn:
		move.b  #$1,(MusicEnabled).w                      ; $013be
		move.w  #$f,(MusicVolume).w                       ; $013c4
		rts                                               ; $013ca

;-----------------------------------------------------------------------------
; SfxReset - stop channel 3 (the sound effect channel) and its
; interrupt; AudioInterrupt in the level-4 vector.
;-----------------------------------------------------------------------------
; Called from StartDisplay, StartGame
SfxReset:
		move.w  #$0,(CUSTOM+AUD3VOL).l                    ; $013cc
		move.w  #$1,(CUSTOM+AUD3PER).l                    ; $013d4
		move.w  #$8,(CUSTOM+DMACON).l                     ; $013dc
		move.w  #$400,(CUSTOM+INTENA).l                   ; $013e4
		move.l  #AudioInterrupt,$70.w                     ; $013ec
		rts                                               ; $013f4

;-----------------------------------------------------------------------------
; SfxFromAnimation - pick sound effects from the fighters' animation
; frame changes using the tables at SfxEventTable ($145c, 17-entry rows).
;-----------------------------------------------------------------------------
; Called from BombsFrame, GS1_Fight, GS3_BoutOver, GS6_PauseMode
SfxFromAnimation:
		clr.w   d0                                        ; $013f6
		clr.w   d1                                        ; $013f8
		clr.w   d2                                        ; $013fa
		tst.b   (SfxEnabled).w                            ; $013fc
		beq.w   SfxFromAnimation_Exit                     ; $01400
		move.b  #$2,(SfxFighterLoop).w                    ; $01404
		move.b  #$ff,(SfxPick).w                          ; $0140a
SfxFromAnimation_Loop:
		clr.w   d2                                        ; $01410
		move.b  (SfxFighterLoop).w,d2                     ; $01412
		lea.l   (FighterFrame).w,a0                       ; $01416
		move.b  (a0,d2.w),d0                              ; $0141a
		lea.l   (SfxLastFrame).w,a0                       ; $0141e
		move.b  (a0,d2.w),d3                              ; $01422
		move.b  d0,(a0,d2.w)                              ; $01426
		cmp.b   d3,d0                                     ; $0142a
		beq.w   SfxFromAnimation_Next                     ; $0142c
		move.b  d0,(SfxFrame).w                           ; $01430
		lea.l   (StepFlags).w,a0                          ; $01434
		move.b  (a0,d2.w),d0                              ; $01438
		move.b  d0,(SfxStepFlags).w                       ; $0143c
		jsr     (PickFrameSfx).l                          ; $01440
SfxFromAnimation_Next:
		subq.b  #$1,(SfxFighterLoop).w                    ; $01446
		bpl.b   SfxFromAnimation_Loop                     ; $0144a
		move.b  (SfxPick).w,d1                            ; $0144c
		bmi.w   SfxFromAnimation_Exit                     ; $01450
		jsr     (PlaySfx).l                               ; $01454
SfxFromAnimation_Exit:
		rts                                               ; $0145a

;-----------------------------------------------------------------------------
; SfxEventTable - animation frames that make a sound (17), then the
; sounds for each case: four rows of 17.
;-----------------------------------------------------------------------------
SfxEventTable:
		dc.b	$1b,$07,$0e,$06,$10,$12,$14,$15,$45,$20,$2f,$2b,$27,$43,$3d,$44,$3a ; $0145c
		dc.b	$05,$ff,$00,$ff,$02,$01,$02,$ff,$08,$04,$ff,$ff,$ff,$09,$09,$02,$ff ; $0146d
		dc.b	$ff,$01,$ff,$03,$01,$ff,$ff,$03,$ff,$02,$ff,$ff,$ff,$ff,$ff,$ff,$04 ; $0147e
		dc.b	$ff,$08,$ff,$08,$04,$ff,$ff,$07,$ff,$04,$ff,$ff,$ff,$ff,$ff,$ff,$09 ; $0148f
		dc.b	$01,$ff,$05,$ff,$01,$05,$00,$00,$01,$09,$ff,$ff,$ff,$04,$ff,$05,$ff ; $014a0
		dc.b	$04,$ff,$08,$ff,$03,$ff,$ff,$03,$08,$03,$ff,$ff,$ff,$04,$ff,$06,$ff ; $014b1
		dc.b	$01,$ff,$06,$ff,$01,$ff,$ff,$00,$06,$02,$ff,$ff,$ff,$04,$ff,$05,$ff ; $014c2
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$0d,$0c,$0e,$ff,$ff,$ff,$ff ; $014d3
		dc.b	$00,$00                                      ; $014e4

;-----------------------------------------------------------------------------
; PickFrameSfx - the frame that triggered a sound (SfxEventTable,
; 17 entries) picks one of three sounds: a hit (ScoredHit) or a miss
; by the attacker, or the victim's; some are delayed (DelayedSfx)
;-----------------------------------------------------------------------------
; Called from SfxFromAnimation
PickFrameSfx:
		clr.w   d2                                        ; $014e6
		move.b  (SfxFrame).w,d0                           ; $014e8
PickFrameSfx_Loop:
		lea.l   (SfxEventTable).w,a0                      ; $014ec
		cmp.b   (a0,d2.w),d0                              ; $014f0
		beq.w   PickFrameSfx_Hit                          ; $014f4
		addq.b  #$1,d2                                    ; $014f8
		cmpi.b  #$11,d2                                   ; $014fa
		blt.b   PickFrameSfx_Loop                         ; $014fe
		jmp     (PickFrameSfx_Exit).l                     ; $01500
PickFrameSfx_Hit:
		move.b  (SfxFighterLoop).w,d1                     ; $01506
		lea.l   (ScoredHit).w,a0                          ; $0150a
		tst.b   (a0,d1.w)                                 ; $0150e
		beq.w   PickFrameSfx_Taken                        ; $01512
		lea.l   (SfxEventTable+$44).w,a0                  ; $01516
		move.b  (a0,d2.w),d0                              ; $0151a
		lea.l   (SfxEventTable+$55).w,a0                  ; $0151e
		move.b  (a0,d2.w),d3                              ; $01522
		bmi.w   PickFrameSfx_Store                        ; $01526
		beq.w   PickFrameSfx_Store                        ; $0152a
		move.b  d3,(DelayedSfxTimer).w                    ; $0152e
		lea.l   (SfxEventTable+$66).w,a0                  ; $01532
		move.b  (a0,d2.w),(DelayedSfx).w                  ; $01536
		jmp     (PickFrameSfx_Store).l                    ; $0153c
PickFrameSfx_Taken:
		lea.l   (HitTaken).w,a0                           ; $01542
		move.b  (a0,d1.w),d0                              ; $01546
		beq.w   PickFrameSfx_Step                         ; $0154a
		lea.l   (SfxEventTable+$77).w,a0                  ; $0154e
		move.b  (a0,d2.w),d0                              ; $01552
		jmp     (PickFrameSfx_Store).l                    ; $01556
PickFrameSfx_Step:
		move.b  (SfxStepFlags).w,d0                       ; $0155c
		andi.w  #$4d,d0                                   ; $01560
		beq.w   PickFrameSfx_Exit                         ; $01564
		lea.l   (SfxEventTable+$11).w,a0                  ; $01568
		move.b  (a0,d2.w),d0                              ; $0156c
		lea.l   (SfxEventTable+$22).w,a0                  ; $01570
		move.b  (a0,d2.w),d3                              ; $01574
		beq.w   PickFrameSfx_Store                        ; $01578
		bmi.w   PickFrameSfx_Store                        ; $0157c
		move.b  d3,(DelayedSfxTimer).w                    ; $01580
		lea.l   (SfxEventTable+$33).w,a0                  ; $01584
		move.b  (a0,d2.w),(DelayedSfx).w                  ; $01588
PickFrameSfx_Store:
		tst.b   d0                                        ; $0158e
		bmi.w   PickFrameSfx_Exit                         ; $01590
		move.b  d0,(SfxPick).w                            ; $01594
PickFrameSfx_Exit:
		rts                                               ; $01598

;-----------------------------------------------------------------------------
; PlaySfx - d1 = sample number (0-17): queue it for channel 3
;-----------------------------------------------------------------------------
; Called from BallsVBlank, DrawBlast, FragmentHitsPlayer, MoveObject, SfxFromAnimation, SoftRestart (+1 more)
PlaySfx:
		andi.w  #$1f,d1                                   ; $0159a
		cmpi.b  #$12,d1                                   ; $0159e
		bge.w   PlaySfx_Exit                              ; $015a2
		tst.b   (SfxEnabled).w                            ; $015a6
		beq.w   PlaySfx_Exit                              ; $015aa
		tst.b   (InVBlank).w                              ; $015ae
		beq.w   PlaySfx_First                             ; $015b2
		move.w  d1,(SfxQueuedNum2).l                      ; $015b6
		move.w  #$1,(SfxQueued2).l                        ; $015bc
		bra.w   PlaySfx_Exit                              ; $015c4
PlaySfx_First:
		move.w  d1,(SfxQueuedNum).l                       ; $015c8
		move.w  #$1,(SfxQueued).l                         ; $015ce
PlaySfx_Exit:
		rts                                               ; $015d6
CopperIntCount:
		dc.w	$0000                                        ; $015d8
SfxQueued:
		dc.w	$0000                                        ; $015da
SfxPending:
		dc.w	$0000                                        ; $015dc
SfxQueuedNum:
		dc.w	$0000                                        ; $015de
SfxPendingNum:
		dc.w	$0000                                        ; $015e0
SfxQueuedNum2:
		dc.w	$0000                                        ; $015e2
SfxQueued2:
		dc.w	$0000                                        ; $015e4

;-----------------------------------------------------------------------------
; SfxStartQueued - from the VBlank: take the queued sound (or the
; second queue) as pending, mark busy, stop channel 3 so it starts.
;-----------------------------------------------------------------------------
; Called from VBlank
SfxStartQueued:
		move.w  (SfxQueued).w,(SfxPending).w              ; $015e6
		beq.w   SfxStartQueued_Second                     ; $015ec
		clr.w   (SfxQueued).w                             ; $015f0
		move.w  (SfxQueuedNum).w,(SfxPendingNum).w        ; $015f4
SfxStartQueued_Start:
		move.w  #$ffff,(SfxBusy).w                        ; $015fa
		move.w  #$400,(CUSTOM+INTENA).l                   ; $01600
		move.w  #$8,(CUSTOM+DMACON).l                     ; $01608
		bra.w   SfxStartQueued_Exit                       ; $01610
SfxStartQueued_Second:
		move.w  (SfxQueued2).w,(SfxPending).w             ; $01614
		beq.w   SfxStartQueued_Exit                       ; $0161a
		clr.w   (SfxQueued2).w                            ; $0161e
		move.w  (SfxQueuedNum2).w,(SfxPendingNum).w       ; $01622
		bra.b   SfxStartQueued_Start                      ; $01628
SfxStartQueued_Exit:
		rts                                               ; $0162a

;-----------------------------------------------------------------------------
; SfxStartSample - channel 3 = SfxSamples + start..end (SfxStartTable /
; SfxEndTable), period $166 (~9.9 kHz) or randomised for grunts, volume 64,
; AUD3 interrupt enabled.
;-----------------------------------------------------------------------------
; Called from CopperInterrupt
SfxStartSample:
		move.w  (SfxPendingNum).w,d1                      ; $0162c
		andi.w  #$1f,d1                                   ; $01630
		cmpi.b  #$12,d1                                   ; $01634
		blt.w   SfxStartSample_Go                         ; $01638
		clr.w   (SfxPending).w                            ; $0163c
		clr.w   (SfxQueued).w                             ; $01640
		bra.w   SfxStartSample_Exit                       ; $01644
SfxStartSample_Go:
		lsl.w   #$2,d1                                    ; $01648
		lea.l   (SfxStartTable).l,a6                      ; $0164a
		move.l  (a6,d1.w),d3                              ; $01650
		move.l  d3,d4                                     ; $01654
		addi.l  #SfxSamples,d3                            ; $01656
		andi.w  #$fffe,d3                                 ; $0165c  Paula needs an even address
		move.l  d3,(CUSTOM+AUD3LCH).l                     ; $01660
		lea.l   (SfxEndTable).l,a6                        ; $01666
		move.l  (a6,d1.w),d3                              ; $0166c
		sub.l   d4,d3                                     ; $01670
		lsr.w   #$1,d3                                    ; $01672
		andi.l  #$7ffe,d3                                 ; $01674
		move.w  d3,(CUSTOM+AUD3LEN).l                     ; $0167a
		move.w  #$166,d2                                  ; $01680  normal period $166 (~9.9 kHz)
		cmpi.b  #$7,(GameState).w                         ; $01684
		beq.w   SfxStartSample_Play                       ; $0168a
		cmpi.b  #$5,(GameState).w                         ; $0168e
		bne.w   SfxStartSample_Random                     ; $01694
		move.w  #$1a4,d2                                  ; $01698
		clr.w   d0                                        ; $0169c
		move.b  (BonusLaunched).w,d0                      ; $0169e
		add.w   d0,d0                                     ; $016a2
		sub.w   d0,d2                                     ; $016a4
		move.b  (FrameCounter).w,d0                       ; $016a6
		andi.w  #$7,d0                                    ; $016aa
		add.w   d0,d2                                     ; $016ae
		bra.w   SfxStartSample_Play                       ; $016b0
SfxStartSample_Random:
		jsr     (Random).l                                ; $016b4
		andi.w  #$3f,d0                                   ; $016ba
		move.w  d0,d1                                     ; $016be
		jsr     (Random).l                                ; $016c0
		andi.w  #$f,d0                                    ; $016c6
		add.w   d1,d0                                     ; $016ca
		addi.w  #$13a,d0                                  ; $016cc  grunts: random period $13a-$188
		move.w  d0,d2                                     ; $016d0
SfxStartSample_Play:
		move.w  d2,(CUSTOM+AUD3PER).l                     ; $016d2
		move.w  #$40,(CUSTOM+AUD3VOL).l                   ; $016d8
		move.w  #$8400,(CUSTOM+INTENA).l                  ; $016e0
		move.w  #$8208,(CUSTOM+DMACON).l                  ; $016e8
SfxStartSample_Exit:
		rts                                               ; $016f0
