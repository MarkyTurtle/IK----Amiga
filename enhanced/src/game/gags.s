; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Background gags, and the mask of what is in front of them
; $191f4-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; GagStates - one routine per gag (GagState).
;-----------------------------------------------------------------------------
GagStates:
		dc.l	GagIdle		; $191f4
		dc.l	GagBirdFly		; $191f8
		dc.l	GagSpider		; $191fc
		dc.l	GagCaterpillar		; $19200
		dc.l	GagFishJump		; $19204
		dc.l	GagLeaf		; $19208
		dc.l	GagPacMan		; $1920c
		dc.l	GagPeriscope		; $19210

;-----------------------------------------------------------------------------
; GagTick - run gag GagState through GagStates: 0 idle (GagIdle
; picks the next), 1 bird, 2 spider on a thread, 3 caterpillar, 4 fish
; jumping, 5 falling leaves, 6 Pac-Man, 7 periscope
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
GagTick:
		addq.b  #$1,(GagFrame).l                          ; $19214
		move.b  (GagState).l,d0                           ; $1921a
		andi.w  #$7,d0                                    ; $19220
		asl.w   #$2,d0                                    ; $19224
		movea.l GagStates(pc,d0.w),a0                     ; $19226
		jmp     (a0)                                      ; $1922a

;-----------------------------------------------------------------------------
; GagIdle - no gags in the bonus rounds or name entry. A typed
; PAC/PERI/FISH/BIRD forces that gag. Otherwise, twice every 256
; frames: half the time a random bird/spider/caterpillar/fish (start
; position and direction from GagSetup), half the time
; GagPickRare: RareGagTable - leaf 13/16, Pac-Man 1/16,
; periscope 2/16.
;-----------------------------------------------------------------------------
GagIdle:
		clr.b   (GagState).l                              ; $1922c
		move.b  (GameState).w,d0                          ; $19232
		cmpi.b  #$5,d0                                    ; $19236
		beq.w   GagIdle_Exit                              ; $1923a
		cmpi.b  #$7,d0                                    ; $1923e
		beq.w   GagIdle_Exit                              ; $19242
		tst.w   (BorderOn).w                              ; $19246
		bne.w   GagIdle_Exit                              ; $1924a
		tst.w   (GagPac).l                                ; $1924e
		bne.w   GagPickRare                               ; $19254
		tst.w   (GagPeri).l                               ; $19258
		bne.w   GagPickRare                               ; $1925e
		move.w  #$18,d0                                   ; $19262
		tst.w   (GagFish).l                               ; $19266
		bne.w   GagIdle_Pick                              ; $1926c
		jsr     (Random).w                                ; $19270
		andi.w  #$7,d0                                    ; $19274
		tst.w   (GagBird).l                               ; $19278
		bne.w   GagIdle_Pick                              ; $1927e
		move.b  (GagFrame).l,d0                           ; $19282
		andi.w  #$fd,d0                                   ; $19288
		bne.w   GagIdle_Exit                              ; $1928c
		jsr     (Random).w                                ; $19290
		cmpi.w  #$80,d0                                   ; $19294
		bge.w   GagPickRare                               ; $19298
		andi.w  #$1f,d0                                   ; $1929c
GagIdle_Pick:
		move.b  #$1,(GagJustPicked).l                     ; $192a0
		move.b  d0,(GagPick).l                            ; $192a8
		move.b  d0,d2                                     ; $192ae
		addq.b  #$1,(GagCount).l                          ; $192b0
		move.b  d0,(GagVariant).l                         ; $192b6
		andi.b  #$7,(GagVariant).l                        ; $192bc
		lsr.b   #$3,d0                                    ; $192c4
		lea.l   (GagSetup).l,a0                           ; $192c6
		move.b  (a0,d0.w),(GagParam).l                    ; $192cc
		move.b  -$4(a0,d0.w),(GagState).l                 ; $192d4  GagState = GagPickGag[pick]
		cmpi.b  #$3,(GagState).l                          ; $192dc
		bne.w   GagIdle_Setup                             ; $192e4
		move.b  (CaterpillarPath).l,d0                    ; $192e8
		addi.b  #$10,d0                                   ; $192ee
		move.b  d0,d2                                     ; $192f2
		andi.b  #$7,d0                                    ; $192f4
		move.b  d0,(GagVariant).l                         ; $192f8
		addq.b  #$1,(CaterpillarPath).l                   ; $192fe
		andi.b  #$7,(CaterpillarPath).l                   ; $19304
GagIdle_Setup:
		andi.w  #$ff,d2                                   ; $1930c
		move.b  $c(a0,d2.w),(GagX).l                      ; $19310  GagStartX[gag, variant]
		move.b  $2c(a0,d2.w),(GagY).l                     ; $19318  GagStartY
		move.b  $4c(a0,d2.w),(GagColour).l                ; $19320  GagStartColour
		clr.b   (Unused1885A).l                           ; $19328
		clr.b   (GagMirror).l                             ; $1932e
		clr.b   (GagAnimStep).l                           ; $19334
		move.b  #$1,(FishLeaps).l                         ; $1933a
		clr.b   (BirdKind).l                              ; $19342
		jsr     (Random).w                                ; $19348
		move.w  d0,d1                                     ; $1934c
		andi.w  #$40,d1                                   ; $1934e
		bne.w   GagIdle_Exit                              ; $19352
		andi.w  #$3,d0                                    ; $19356
		mulu.w  #$28,d0                                   ; $1935a
		move.b  d0,(BirdKind).l                           ; $1935e
GagIdle_Exit:
		rts                                               ; $19364

;-----------------------------------------------------------------------------
; GagPickGag - GagIdle picks a common gag with a random 0-31: bits
; 3-4 pick the gag from here (1 bird, 2 spider, 3 caterpillar, 4 fish),
; bits 0-2 its variant. GagSetup is the gag's GagParam (all 0).
; GagIdle reads these with offsets from GagSetup (-4, +$0C, +$2C, +$4C).
;-----------------------------------------------------------------------------
GagPickGag:
		dc.b	$01,$02,$03,$04                              ; $19366
GagSetup:
		dc.b	$00,$00,$00,$00                              ; $1936a

;-----------------------------------------------------------------------------
; SpiderSteps - per spider variant: the step where it stops going down.
;-----------------------------------------------------------------------------
SpiderSteps:
		dc.b	$23,$27,$13,$1d,$13,$13,$13,$13              ; $1936e

;-----------------------------------------------------------------------------
; GagStartX - start x of each gag and variant (one row per gag).
;-----------------------------------------------------------------------------
GagStartX:
		dc.b	$00,$ae,$ae,$00,$00,$00,$ae,$ae              ; $19376  bird, by variant 0-7
		dc.b	$3c,$84,$95,$a2,$72,$5a,$62,$50              ; $1937e  spider
		dc.b	$10,$4c,$60,$73,$a4,$4f,$73,$a4              ; $19386  caterpillar
		dc.b	$1e,$3c,$5a,$7c,$76,$a8,$14,$18              ; $1938e  fish

;-----------------------------------------------------------------------------
; GagStartY - start y.
;-----------------------------------------------------------------------------
GagStartY:
		dc.b	$14,$12,$45,$20,$25,$44,$3d,$2f              ; $19396  bird, by variant 0-7
		dc.b	$2a,$2a,$43,$3e,$3a,$3a,$39,$2b              ; $1939e  spider
		dc.b	$6c,$32,$32,$6c,$64,$6c,$6c,$62              ; $193a6  caterpillar
		dc.b	$5a,$56,$56,$5a,$55,$50,$52,$50              ; $193ae  fish

;-----------------------------------------------------------------------------
; GagStartColour - GagColour: the bird's or spider's colour (0 = colour 0,
; black; non-zero = colour 1). The fish and caterpillar don't read it.
;-----------------------------------------------------------------------------
GagStartColour:
		dc.b	$00,$01,$00,$01,$01,$01,$01,$00              ; $193b6  bird, by variant 0-7
		dc.b	$00,$01,$01,$01,$00,$00,$00,$00              ; $193be  spider
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00              ; $193c6  caterpillar
		dc.b	$0f,$00,$00,$0e,$0f,$0f,$0c,$0f              ; $193ce  fish

;-----------------------------------------------------------------------------
; BirdPath - per bird variant: direction, then end x.
;-----------------------------------------------------------------------------
BirdPath:
		dc.b	$00,$01,$01,$00,$00,$00,$01,$01              ; $193d6  direction per variant: 0 = right, 1 = left
		dc.b	$b2,$04,$04,$b2,$b2,$b2,$04,$04              ; $193de  end x

;-----------------------------------------------------------------------------
; GagBirdFly - gag 1: every 4th frame move the bird a step along
; BirdPath[GagVariant] (left or right) until its end x, then erase
; it and stop.
;-----------------------------------------------------------------------------
GagBirdFly:
		move.b  (GagFrame).l,d0                           ; $193e6
		andi.b  #$3,d0                                    ; $193ec
		bne.w   GagBirdFly_Exit                           ; $193f0
		clr.w   d2                                        ; $193f4
		move.b  (GagVariant).l,d2                         ; $193f6
		lea.l   (BirdPath).l,a0                           ; $193fc
		move.b  (a0,d2.w),d0                              ; $19402
		beq.w   GagBirdFly_Right                          ; $19406
		subq.b  #$1,(GagX).l                              ; $1940a
		jmp     (GagBirdFly_Check).l                      ; $19410
GagBirdFly_Right:
		addq.b  #$1,(GagX).l                              ; $19416
GagBirdFly_Check:
		move.b  (GagX).l,d0                               ; $1941c
		cmp.b   $8(a0,d2.w),d0                            ; $19422
		bne.w   GagBirdFly_Draw                           ; $19426
		clr.b   (GagState).l                              ; $1942a
		clr.w   (GagBird).l                               ; $19430
		jsr     (RestoreUnderBird).l                      ; $19436
		jmp     (GagBirdFly_Exit).l                       ; $1943c
GagBirdFly_Draw:
		jsr     (DrawBird).l                              ; $19442
GagBirdFly_Exit:
		rts                                               ; $19448

;-----------------------------------------------------------------------------
; BirdFrames - four birds (BirdKind = 0, $28, $50, $78) of four wing
; frames each (GagX & 3), 5 lines of one 16-pixel word: the bird's
; shape, drawn in colour 0 or 1 (GagColour) over all four planes.
;-----------------------------------------------------------------------------
BirdFrames:
		dc.w	%1100110000000000                            ; $1944a  bird 0, frame 0
		dc.w	%0011000000000000                            ; $1944c
		dc.w	%0000000000000000                            ; $1944e
		dc.w	%0000000000000000                            ; $19450
		dc.w	%0000000000000000                            ; $19452
		dc.w	%0000000000000000                            ; $19454  bird 0, frame 1
		dc.w	%1111110000000000                            ; $19456
		dc.w	%0000000000000000                            ; $19458
		dc.w	%0000000000000000                            ; $1945a
		dc.w	%0000000000000000                            ; $1945c
		dc.w	%0000000000000000                            ; $1945e  bird 0, frame 2
		dc.w	%0011000000000000                            ; $19460
		dc.w	%1100110000000000                            ; $19462
		dc.w	%0000000000000000                            ; $19464
		dc.w	%0000000000000000                            ; $19466
		dc.w	%0000000000000000                            ; $19468  bird 0, frame 3
		dc.w	%1111110000000000                            ; $1946a
		dc.w	%0000000000000000                            ; $1946c
		dc.w	%0000000000000000                            ; $1946e
		dc.w	%0000000000000000                            ; $19470
		dc.w	%1100110000000000                            ; $19472  bird 1, frame 0
		dc.w	%0011000000000000                            ; $19474
		dc.w	%0000000000000000                            ; $19476
		dc.w	%0000000000111111                            ; $19478
		dc.w	%0000000000000000                            ; $1947a
		dc.w	%0000000000000000                            ; $1947c  bird 1, frame 1
		dc.w	%1111110000000000                            ; $1947e
		dc.w	%0000000000110011                            ; $19480
		dc.w	%0000000000001100                            ; $19482
		dc.w	%0000000000000000                            ; $19484
		dc.w	%0000000000000000                            ; $19486  bird 1, frame 2
		dc.w	%0011000000000000                            ; $19488
		dc.w	%1100110000000000                            ; $1948a
		dc.w	%0000000000111111                            ; $1948c
		dc.w	%0000000000000000                            ; $1948e
		dc.w	%0000000000000000                            ; $19490  bird 1, frame 3
		dc.w	%1111110000000000                            ; $19492
		dc.w	%0000000000000000                            ; $19494
		dc.w	%0000000000001100                            ; $19496
		dc.w	%0000000000110011                            ; $19498
		dc.w	%1100110000000000                            ; $1949a  bird 2, frame 0
		dc.w	%0011000000000000                            ; $1949c
		dc.w	%0000001111110000                            ; $1949e
		dc.w	%0000000011000000                            ; $194a0
		dc.w	%0000000000000000                            ; $194a2
		dc.w	%0000000000000000                            ; $194a4  bird 2, frame 1
		dc.w	%1111110000000000                            ; $194a6
		dc.w	%0000000000000000                            ; $194a8
		dc.w	%0000001111110000                            ; $194aa
		dc.w	%0000000000000000                            ; $194ac
		dc.w	%0000000000000000                            ; $194ae  bird 2, frame 2
		dc.w	%0011000000000000                            ; $194b0
		dc.w	%1100110000000000                            ; $194b2
		dc.w	%0000000011000000                            ; $194b4
		dc.w	%0000001100110000                            ; $194b6
		dc.w	%0000000000000000                            ; $194b8  bird 2, frame 3
		dc.w	%1111110000000000                            ; $194ba
		dc.w	%0000000000000000                            ; $194bc
		dc.w	%0000001111110000                            ; $194be
		dc.w	%0000000000000000                            ; $194c0
		dc.w	%0000000000000000                            ; $194c2  bird 3, frame 0
		dc.w	%0000000000001100                            ; $194c4
		dc.w	%1100110000110011                            ; $194c6
		dc.w	%0011000000000000                            ; $194c8
		dc.w	%0000000000000000                            ; $194ca
		dc.w	%0000000000000000                            ; $194cc  bird 3, frame 1
		dc.w	%0000000000111111                            ; $194ce
		dc.w	%0000000000000000                            ; $194d0
		dc.w	%1111110000000000                            ; $194d2
		dc.w	%0000000000000000                            ; $194d4
		dc.w	%0000000000110011                            ; $194d6  bird 3, frame 2
		dc.w	%0000000000001100                            ; $194d8
		dc.w	%0000000000000000                            ; $194da
		dc.w	%0011000000000000                            ; $194dc
		dc.w	%1100110000000000                            ; $194de
		dc.w	%0000000000000000                            ; $194e0  bird 3, frame 3
		dc.w	%0000000000111111                            ; $194e2
		dc.w	%0000000000000000                            ; $194e4
		dc.w	%1111110000000000                            ; $194e6
		dc.w	%0000000000000000                            ; $194e8

;-----------------------------------------------------------------------------
; RestoreUnderBird - put back 5 lines, 32 pixels, of the arena picture
; under last frame's bird on both screens.
;-----------------------------------------------------------------------------
; Called from DrawBird, GagBirdFly
RestoreUnderBird:
		move.l  (BirdErasePos).l,d0                       ; $194ea
		beq.w   RestoreUnderBird_Exit                     ; $194f0
		andi.l  #$7ffe,d0                                 ; $194f4
		lea.l   $78000.l,a0                               ; $194fa
		lea.l   $70000.l,a1                               ; $19500
		lea.l   (ArenaPicture).l,a2                       ; $19506
		adda.l  d0,a0                                     ; $1950c
		adda.l  d0,a1                                     ; $1950e
		adda.l  d0,a2                                     ; $19510
		moveq   #4,d6                                     ; $19512
RestoreUnderBird_Loop:
		move.l  (a2),(a0)                                 ; $19514
		move.l  (a2),(a1)                                 ; $19516
		move.l  $28(a2),$28(a0)                           ; $19518
		move.l  $28(a2),$28(a1)                           ; $1951e
		move.l  $50(a2),$50(a0)                           ; $19524
		move.l  $50(a2),$50(a1)                           ; $1952a
		move.l  $78(a2),$78(a0)                           ; $19530
		move.l  $78(a2),$78(a1)                           ; $19536
		lea.l   $a0(a0),a0                                ; $1953c
		lea.l   $a0(a1),a1                                ; $19540
		lea.l   $a0(a2),a2                                ; $19544
		dbra    d6,RestoreUnderBird_Loop                  ; $19548
RestoreUnderBird_Exit:
		rts                                               ; $1954c

;-----------------------------------------------------------------------------
; DrawBird - erase the old bird, then draw frame (GagX & 3) of
; BirdKind at GagX, GagY on both screens, behind the tree and gate
; (SceneryMask) and clipped at the screen edges.
;-----------------------------------------------------------------------------
; Called from GagBirdFly
DrawBird:
		jsr     (RestoreUnderBird).l                      ; $1954e
		clr.l   d7                                        ; $19554
		move.b  (GagX).l,d7                               ; $19556
		move.l  d7,d0                                     ; $1955c
		andi.w  #$7,d7                                    ; $1955e
		add.w   d7,d7                                     ; $19562
		andi.w  #$f8,d0                                   ; $19564
		lsr.w   #$2,d0                                    ; $19568
		clr.l   d1                                        ; $1956a
		move.b  (GagY).l,d1                               ; $1956c
		mulu.w  #$a0,d1                                   ; $19572
		add.w   d1,d0                                     ; $19576
		move.l  d0,d1                                     ; $19578
		addi.l  #$77ffc,d0                                ; $1957a
		movea.l d0,a1                                     ; $19580
		move.l  d0,(BirdErasePos).l                       ; $19582
		addi.l  #$6fffc,d1                                ; $19588
		movea.l d1,a2                                     ; $1958e
		clr.l   d0                                        ; $19590
		move.b  (GagY).l,d0                               ; $19592
		clr.l   d1                                        ; $19598
		move.b  (GagX).l,d1                               ; $1959a
		andi.w  #$f8,d1                                   ; $195a0
		subi.w  #$10,d0                                   ; $195a4
		mulu.w  #$28,d0                                   ; $195a8
		lsr.w   #$2,d1                                    ; $195ac
		add.w   d0,d1                                     ; $195ae
		lea.l   (SceneryMask-4).l,a4                      ; $195b0
		adda.l  d1,a4                                     ; $195b6
		clr.l   d0                                        ; $195b8
		move.b  (GagX).l,d0                               ; $195ba
		move.w  #$ffff,d1                                 ; $195c0
		move.w  d1,d2                                     ; $195c4
		cmpi.w  #$10,d0                                   ; $195c6
		bge.w   DrawBird_Right                            ; $195ca
		clr.w   d1                                        ; $195ce
		cmpi.w  #$8,d0                                    ; $195d0
		blt.w   DrawBird_Exit                             ; $195d4
DrawBird_Right:
		cmpi.w  #$a8,d0                                   ; $195d8
		blt.w   DrawBird_Kind                             ; $195dc
		clr.w   d2                                        ; $195e0
		cmpi.w  #$b0,d0                                   ; $195e2
		bge.w   DrawBird_Exit                             ; $195e6
DrawBird_Kind:
		clr.w   d5                                        ; $195ea
		tst.b   (GagColour).l                             ; $195ec
		beq.w   DrawBird_Frame                            ; $195f2
		not.w   d5                                        ; $195f6
DrawBird_Frame:
		move.b  (GagX).l,d0                               ; $195f8
		andi.w  #$3,d0                                    ; $195fe
		mulu.w  #$a,d0                                    ; $19602
		add.b   (BirdKind).l,d0                           ; $19606
		lea.l   (BirdFrames).l,a0                         ; $1960c
		lea.l   (a0,d0.w),a0                              ; $19612
		move.w  #$4,d6                                    ; $19616
DrawBird_Loop:
		moveq   #0,d0                                     ; $1961a
		move.w  (a0)+,d0                                  ; $1961c
		ror.l   d7,d0                                     ; $1961e
		and.w   (a4),d0                                   ; $19620
		and.w   d1,d0                                     ; $19622
		swap    d0                                        ; $19624
		and.w   $2(a4),d0                                 ; $19626
		and.w   d2,d0                                     ; $1962a
		swap    d0                                        ; $1962c
		move.l  d0,d3                                     ; $1962e
		not.l   d3                                        ; $19630
		move.w  d3,d4                                     ; $19632
		and.w   (a1),d4                                   ; $19634
		and.w   d5,d0                                     ; $19636
		or.w    d0,d4                                     ; $19638
		move.w  d4,(a1)                                   ; $1963a
		move.w  d4,(a2)                                   ; $1963c
		and.w   d3,$28(a1)                                ; $1963e
		and.w   d3,$50(a1)                                ; $19642
		and.w   d3,$78(a1)                                ; $19646
		and.w   d3,$28(a2)                                ; $1964a
		and.w   d3,$50(a2)                                ; $1964e
		and.w   d3,$78(a2)                                ; $19652
		swap    d0                                        ; $19656
		swap    d3                                        ; $19658
		move.w  d3,d4                                     ; $1965a
		and.w   $2(a1),d4                                 ; $1965c
		and.w   d5,d0                                     ; $19660
		or.w    d0,d4                                     ; $19662
		move.w  d4,$2(a1)                                 ; $19664
		move.w  d4,$2(a2)                                 ; $19668
		and.w   d3,$2a(a1)                                ; $1966c
		and.w   d3,$52(a1)                                ; $19670
		and.w   d3,$7a(a1)                                ; $19674
		and.w   d3,$2a(a2)                                ; $19678
		and.w   d3,$52(a2)                                ; $1967c
		and.w   d3,$7a(a2)                                ; $19680
		lea.l   $a0(a1),a1                                ; $19684
		lea.l   $a0(a2),a2                                ; $19688
		lea.l   $28(a4),a4                                ; $1968c
		dbra    d6,DrawBird_Loop                          ; $19690
DrawBird_Exit:
		rts                                               ; $19694

;-----------------------------------------------------------------------------
; EdgeMaskMid - sprite masks for clipping at the screen edges: none,
; left half, right half.
;-----------------------------------------------------------------------------
EdgeMaskMid:
		dc.l	$ffffffff                                    ; $19696
EdgeMaskLeft:
		dc.l	$0000ffff                                    ; $1969a
EdgeMaskRight:
		dc.l	$ffff0000                                    ; $1969e

;-----------------------------------------------------------------------------
; GagSpider - gag 2: every 4th frame the spider goes down its thread
; to SpiderSteps[GagVariant], then climbs back up; done when it is
; back at the top.
;-----------------------------------------------------------------------------
GagSpider:
		move.b  (GagFrame).l,d0                           ; $196a2
		andi.b  #$3,d0                                    ; $196a8
		bne.w   GagSpider_Exit                            ; $196ac
		move.b  (FrameCounter).w,d0                       ; $196b0
		andi.b  #$c0,d0                                   ; $196b4
		bne.w   GagSpider_Move                            ; $196b8
		cmpi.b  #$f,(WavePhase+17).l                      ; $196bc
		bge.w   GagSpider_Draw                            ; $196c4
		eori.b  #$1,(GagMirror).l                         ; $196c8
		bra.b   GagSpider_Draw                            ; $196d0
GagSpider_Move:
		btst.b  #$0,(GagMirror).l                         ; $196d2
		beq.w   GagSpider_Down                            ; $196da
		subq.b  #$1,(GagAnimStep).l                       ; $196de
		bpl.w   GagSpider_Draw                            ; $196e4
		clr.b   (GagState).l                              ; $196e8
		jmp     (GagSpider_Exit).l                        ; $196ee
GagSpider_Down:
		addq.b  #$1,(GagAnimStep).l                       ; $196f4
		lea.l   (SpiderSteps).l,a0                        ; $196fa
		clr.l   d0                                        ; $19700
		clr.l   d1                                        ; $19702
		move.b  (GagAnimStep).l,d1                        ; $19704
		move.b  (GagVariant).l,d0                         ; $1970a
		cmp.b   (a0,d0.w),d1                              ; $19710
		blt.w   GagSpider_Draw                            ; $19714
		move.b  #$1,(GagMirror).l                         ; $19718
GagSpider_Draw:
		clr.l   d0                                        ; $19720
		move.b  (GagAnimStep).l,d0                        ; $19722
		move.w  d0,d1                                     ; $19728
		andi.w  #$1,d0                                    ; $1972a
		eori.w  #$1,d0                                    ; $1972e
		asl.w   #$5,d0                                    ; $19732
		lea.l   (SpiderOffsets).l,a0                      ; $19734
		add.w   d1,d1                                     ; $1973a
		add.w   $52(a0,d1.w),d0                           ; $1973c
		move.w  (a0,d1.w),d2                              ; $19740
		move.w  d0,d1                                     ; $19744
		clr.l   d7                                        ; $19746
		move.b  (GagX).l,d7                               ; $19748
		move.w  d7,d4                                     ; $1974e
		andi.w  #$7,d7                                    ; $19750
		add.w   d7,d7                                     ; $19754
		andi.w  #$f8,d4                                   ; $19756
		lsr.w   #$2,d4                                    ; $1975a
		clr.l   d5                                        ; $1975c
		move.b  (GagY).l,d5                               ; $1975e
		mulu.w  #$a0,d5                                   ; $19764
		add.w   d4,d5                                     ; $19768
		add.w   d2,d5                                     ; $1976a
		lea.l   $77ffe.l,a1                               ; $1976c
		lea.l   $6fffe.l,a2                               ; $19772
		lea.l   (TitlePicture+$7cfe).l,a3                 ; $19778
		adda.l  d5,a1                                     ; $1977e
		adda.l  d5,a2                                     ; $19780
		adda.l  d5,a3                                     ; $19782
		clr.w   d5                                        ; $19784
		tst.b   (GagColour).l                             ; $19786
		beq.w   GagSpider_Thread                          ; $1978c
		not.w   d5                                        ; $19790
GagSpider_Thread:
		move.w  #$6,d6                                    ; $19792
GagSpider_ThreadLine:
		moveq   #0,d0                                     ; $19796
		move.w  -$40(a0,d1.w),d0                          ; $19798
		bne.w   GagSpider_Plot                            ; $1979c
		move.w  (a3),(a1)                                 ; $197a0
		move.w  (a3),(a2)                                 ; $197a2
		move.w  $28(a3),$28(a1)                           ; $197a4
		move.w  $28(a3),$28(a2)                           ; $197aa
		move.w  $50(a3),$50(a1)                           ; $197b0
		move.w  $50(a3),$50(a2)                           ; $197b6
		move.w  $78(a3),$78(a1)                           ; $197bc
		move.w  $78(a3),$78(a2)                           ; $197c2
		bra.b   GagSpider_NextLine                        ; $197c8
GagSpider_Plot:
		ror.l   d7,d0                                     ; $197ca
		move.w  d0,d3                                     ; $197cc
		not.w   d3                                        ; $197ce
		move.w  d3,d4                                     ; $197d0
		and.w   (a3),d4                                   ; $197d2
		and.w   d5,d0                                     ; $197d4
		or.w    d0,d4                                     ; $197d6
		move.w  d4,(a1)                                   ; $197d8
		move.w  d4,(a2)                                   ; $197da
		move.w  d3,d4                                     ; $197dc
		and.w   $28(a3),d4                                ; $197de
		move.w  d4,$28(a1)                                ; $197e2
		move.w  d4,$28(a2)                                ; $197e6
		move.w  d3,d4                                     ; $197ea
		and.w   $50(a3),d4                                ; $197ec
		move.w  d4,$50(a1)                                ; $197f0
		move.w  d4,$50(a2)                                ; $197f4
		move.w  d3,d4                                     ; $197f8
		and.w   $78(a3),d4                                ; $197fa
		move.w  d4,$78(a1)                                ; $197fe
		move.w  d4,$78(a2)                                ; $19802
GagSpider_NextLine:
		lea.l   $a0(a1),a1                                ; $19806
		lea.l   $a0(a2),a2                                ; $1980a
		lea.l   $a0(a3),a3                                ; $1980e
		addq.w  #$2,d1                                    ; $19812
		dbra    d6,GagSpider_ThreadLine                   ; $19814
GagSpider_Exit:
		rts                                               ; $19818

;-----------------------------------------------------------------------------
; Unused1981A - nothing reads this: 32 words, which look like x and y
; pairs ($10, $38, $54 ...), perhaps an older spider or bird path.
;-----------------------------------------------------------------------------
Unused1981A:
		dc.w	$1000,$3800,$5400,$5400,$2800,$0000,$0000,$0000 ; $1981a
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $1982a
		dc.w	$1000,$5400,$3800,$5400,$1000,$0000,$0000,$0000 ; $1983a
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $1984a

;-----------------------------------------------------------------------------
; SpiderOffsets - screen offsets for the spider and its thread, by step.
;-----------------------------------------------------------------------------
SpiderOffsets:
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$00a0 ; $1985a
		dc.w	$0140,$01e0,$0280,$0320,$03c0,$0460,$0500,$05a0 ; $1986a
		dc.w	$0640,$06e0,$0780,$0820,$08c0,$0960,$0a00,$0aa0 ; $1987a
		dc.w	$0b40,$0be0,$0c80,$0d20,$0dc0,$0e60,$0f00,$0fa0 ; $1988a
		dc.w	$1040,$10e0,$1180,$1220,$12c0,$1360,$1400,$14a0 ; $1989a
		dc.w	$1540,$000c,$000a,$0008,$0006,$0004,$0002,$0000 ; $198aa
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $198ba
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $198ca
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $198da
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; $198ea
		dc.w	$0000,$0000,$0000,$0000,$0000                ; $198fa

;-----------------------------------------------------------------------------
; EraseCaterpillar - caterpillar gag only: restore 5 lines under it.
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
EraseCaterpillar:
		cmpi.b  #$3,(GagState).l                          ; $19904
		bne.w   EraseCaterpillar_Exit                     ; $1990c
		move.l  (CaterpillarErasePos).l,d1                ; $19910
		beq.w   EraseCaterpillar_Exit                     ; $19916
		move.w  #$4,d6                                    ; $1991a
		jsr     (RestoreBackground).l                     ; $1991e
		clr.l   (CaterpillarErasePos).l                   ; $19924
EraseCaterpillar_Exit:
		rts                                               ; $1992a

;-----------------------------------------------------------------------------
; GagCaterpillar - gag 3: every 4th frame the next of 12 animation
; frames; after the 12th it moves 3 (2-pixel units). Drawn behind the
; scenery, until GagX reaches CaterpillarLengths[GagVariant].
;-----------------------------------------------------------------------------
GagCaterpillar:
		move.b  (GagFrame).l,d0                           ; $1992c
		andi.b  #$3,d0                                    ; $19932
		bne.w   GagCaterpillar_Erase                      ; $19936
		addq.b  #$1,(GagAnimStep).l                       ; $1993a
		cmpi.b  #$c,(GagAnimStep).l                       ; $19940
		blt.w   GagCaterpillar_Draw                       ; $19948
		addq.b  #$3,(GagX).l                              ; $1994c
		clr.b   (GagAnimStep).l                           ; $19952
GagCaterpillar_Draw:
		clr.w   d0                                        ; $19958
		clr.w   d1                                        ; $1995a
		clr.w   d2                                        ; $1995c
		move.b  (GagVariant).l,d0                         ; $1995e
		move.b  (GagX).l,d1                               ; $19964
		lea.l   (CaterpillarLengths).l,a0                 ; $1996a
		move.b  (a0,d0.w),d2                              ; $19970
		cmp.w   d2,d1                                     ; $19974
		blt.w   GagCaterpillar_Erase                      ; $19976
		clr.b   (GagState).l                              ; $1997a
		jmp     (GagCaterpillar_Exit).l                   ; $19980
GagCaterpillar_Erase:
		move.w  #$0,d0                                    ; $19986
		clr.w   d1                                        ; $1998a
		clr.w   d2                                        ; $1998c
		move.b  (GagX).l,d1                               ; $1998e
		move.b  (GagY).l,d2                               ; $19994
		move.w  #$4,d6                                    ; $1999a
		clr.l   d3                                        ; $1999e
		move.b  (GagAnimStep).l,d3                        ; $199a0
		lsl.w   #$1,d3                                    ; $199a6
		movea.l #SpriteSheetPicture+$1360,a0              ; $199a8
		adda.l  d3,a0                                     ; $199ae
		movea.l (ScreenFront).w,a1                        ; $199b0
		movea.l #$28,a5                                   ; $199b4
		jsr     (DrawSpriteW).l                           ; $199ba
		move.l  (LastSpritePos).l,(CaterpillarErasePos).l ; $199c0
GagCaterpillar_Exit:
		rts                                               ; $199ca

;-----------------------------------------------------------------------------
; CaterpillarLengths - per caterpillar variant: the x where it stops.
;-----------------------------------------------------------------------------
CaterpillarLengths:
		dc.b	$4b,$5c,$70,$a0,$ae,$70,$9b,$ae              ; $199cc

;-----------------------------------------------------------------------------
; FishSpots - where a fish can jump: x, y and number of leaps per spot.
;-----------------------------------------------------------------------------
FishSpots:
		dc.b	$14,$14,$20,$24,$30,$40,$54,$70,$7a,$84,$90,$a4,$46,$68,$80,$24 ; $199d4  x (2-pixel units), one per spot
		dc.b	$4a,$55,$4e,$5a,$54,$50,$51,$4f,$50,$55,$4c,$4e,$52,$52,$58,$5b ; $199e4  y
		dc.b	$00,$00,$01,$01,$01,$02,$01,$02,$01,$02,$01,$00,$03,$02,$02,$01 ; $199f4  leaps

;-----------------------------------------------------------------------------
; GagFishJump - gag 4: a fish jumps out of the sea at one of
; FishSpots, frames from the sprite sheet.
;-----------------------------------------------------------------------------
GagFishJump:
		cmpi.b  #$4,(GagState).l                          ; $19a04
		bne.w   GagFishJump_Exit                          ; $19a0c
		tst.b   (GagJustPicked).l                         ; $19a10
		beq.w   GagFishJump_Frame                         ; $19a16
		clr.b   (GagJustPicked).l                         ; $19a1a
		clr.w   (GagFish).l                               ; $19a20
		jsr     (Random).w                                ; $19a26
		andi.w  #$1,d0                                    ; $19a2a
		addq.w  #$3,d0                                    ; $19a2e
		move.b  d0,(FishFrameDelay).l                     ; $19a30
		jsr     (Random).w                                ; $19a36
		move.w  d0,d1                                     ; $19a3a
		andi.w  #$f,d0                                    ; $19a3c
		lea.l   (FishSpots).l,a0                          ; $19a40
		move.b  (a0,d0.w),(GagX).l                        ; $19a46
		move.b  $10(a0,d0.w),(GagY).l                     ; $19a4e
		move.w  d1,d2                                     ; $19a56
		andi.w  #$20,d2                                   ; $19a58
		lsr.w   #$5,d2                                    ; $19a5c
		move.b  d2,(GagMirror).l                          ; $19a5e
		clr.b   (FishLeaps).l                             ; $19a64
		andi.w  #$c0,d1                                   ; $19a6a
		beq.w   GagFishJump_Frame                         ; $19a6e
		move.b  $20(a0,d0.w),(FishLeaps).l                ; $19a72
GagFishJump_Frame:
		addq.b  #$1,(FishFrameTime).l                     ; $19a7a
		move.b  (FishFrameDelay).l,d0                     ; $19a80
		move.b  (FishFrameTime).l,d1                      ; $19a86
		cmp.b   d0,d1                                     ; $19a8c
		blt.w   GagFishJump_Step                          ; $19a8e
		addq.b  #$1,(GagAnimStep).l                       ; $19a92
		clr.b   (FishFrameTime).l                         ; $19a98
GagFishJump_Step:
		cmpi.b  #$14,(GagAnimStep).l                      ; $19a9e
		blt.w   GagFishJump_Splash                        ; $19aa6
		subq.b  #$1,(FishLeaps).l                         ; $19aaa
		bmi.w   GagFishJump_End                           ; $19ab0
		clr.b   (GagAnimStep).l                           ; $19ab4
		clr.b   (FishFrameTime).l                         ; $19aba
		subq.b  #$8,(GagX).l                              ; $19ac0
		tst.b   (GagMirror).l                             ; $19ac6
		beq.w   GagFishJump_Exit                          ; $19acc
		addi.b  #$10,(GagX).l                             ; $19ad0
		bra.w   GagFishJump_Exit                          ; $19ad8
GagFishJump_End:
		clr.b   (GagState).l                              ; $19adc
		jmp     (GagFishJump_Exit).l                      ; $19ae2
GagFishJump_Splash:
		cmpi.b  #$6,(GagAnimStep).l                       ; $19ae8
		bne.w   GagFishJump_Draw                          ; $19af0
		tst.b   (FishFrameTime).l                         ; $19af4
		bne.w   GagFishJump_Draw                          ; $19afa
		subq.b  #$4,(GagX).l                              ; $19afe
		tst.b   (GagMirror).l                             ; $19b04
		beq.w   GagFishJump_Draw                          ; $19b0a
		addq.b  #$8,(GagX).l                              ; $19b0e
GagFishJump_Draw:
		move.w  #$0,d0                                    ; $19b14
		clr.w   d1                                        ; $19b18
		clr.w   d2                                        ; $19b1a
		move.b  (GagX).l,d1                               ; $19b1c
		move.b  (GagY).l,d2                               ; $19b22
		move.w  #$e,d6                                    ; $19b28
		clr.l   d3                                        ; $19b2c
		move.b  (GagAnimStep).l,d3                        ; $19b2e
		lsl.w   #$1,d3                                    ; $19b34
		movea.l #SpriteSheetPicture,a0                    ; $19b36
		adda.l  d3,a0                                     ; $19b3c
		tst.b   (GagMirror).l                             ; $19b3e
		beq.w   GagFishJump_Sprite                        ; $19b44
		adda.l  #$8c0,a0                                  ; $19b48
GagFishJump_Sprite:
		movea.l (ScreenFront).w,a1                        ; $19b4e
		movea.l #$28,a5                                   ; $19b52
		jsr     (DrawSpriteW).l                           ; $19b58
		move.l  (LastSpritePos).l,(FishErasePos).l        ; $19b5e
GagFishJump_Exit:
		rts                                               ; $19b68

;-----------------------------------------------------------------------------
; EraseFish - fish gag only: restore 15 lines under it.
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
EraseFish:
		cmpi.b  #$4,(GagState).l                          ; $19b6a
		bne.w   EraseFish_Exit                            ; $19b72
		move.l  (FishErasePos).l,d1                       ; $19b76
		beq.w   EraseFish_Exit                            ; $19b7c
		move.w  #$e,d6                                    ; $19b80
		jsr     (RestoreBackground).l                     ; $19b84
		clr.l   (FishErasePos).l                          ; $19b8a
EraseFish_Exit:
		rts                                               ; $19b90

;-----------------------------------------------------------------------------
; RestoreBackground - copy d6+1 lines, 32 pixels, of the arena picture
; to the screen address d1.
;-----------------------------------------------------------------------------
; Called from EraseCaterpillar, EraseFish, ErasePeriscope, GagLeaf, GagPacMan
RestoreBackground:
		movem.l d0-d3/d6/a0-a1,-(a7)                      ; $19b92
		movea.l d1,a1                                     ; $19b96
		andi.l  #$7ffe,d1                                 ; $19b98
		addi.l  #ArenaPicture,d1                          ; $19b9e
		movea.l d1,a0                                     ; $19ba4
RestoreBackground_Loop:
		move.l  (a0),(a1)                                 ; $19ba6
		move.l  $28(a0),$28(a1)                           ; $19ba8
		move.l  $50(a0),$50(a1)                           ; $19bae
		move.l  $78(a0),$78(a1)                           ; $19bb4
		lea.l   $a0(a0),a0                                ; $19bba
		lea.l   $a0(a1),a1                                ; $19bbe
		dbra    d6,RestoreBackground_Loop                 ; $19bc2
		movem.l (a7)+,d0-d3/d6/a0-a1                      ; $19bc6
		rts                                               ; $19bca
GagErasePos:
		dc.l	$00000000                                    ; $19bcc
GagPosX:
		dc.w	$0000                                        ; $19bd0
GagPosY:
		dc.w	$0000                                        ; $19bd2
GagInit:
		dc.w	$0000                                        ; $19bd4
PacCount:
		dc.w	$0000                                        ; $19bd6
LeafErase:
		dcb.b	64,0			; $19bd8-$19c17
LeafIndex:
		dc.w	$0000                                        ; $19c18

;-----------------------------------------------------------------------------
; GagPickRare - choose a rare gag: Pac-Man or the periscope if forced
; (GagPac / GagPeri, typed PAC / PERI), otherwise RareGagTable: leaf
; 13/16, Pac-Man 1/16, periscope 2/16. GagInit starts it fresh.
;-----------------------------------------------------------------------------
GagPickRare:
		clr.l   (GagErasePos).l                           ; $19c1a
		tst.w   (GagPac).l                                ; $19c20
		beq.w   GagPickRare_Peri                          ; $19c26
		clr.w   (GagPac).l                                ; $19c2a
		move.b  #$6,(GagState).l                          ; $19c30
		bra.w   GagPickRare_Set                           ; $19c38
GagPickRare_Peri:
		tst.w   (GagPeri).l                               ; $19c3c
		beq.w   GagPickRare_Random                        ; $19c42
		clr.w   (GagPeri).l                               ; $19c46
		move.b  #$7,(GagState).l                          ; $19c4c
		bra.w   GagPickRare_Set                           ; $19c54
GagPickRare_Random:
		jsr     (Random).w                                ; $19c58
		andi.w  #$f,d0                                    ; $19c5c
		move.b  RareGagTable(pc,d0.w),d0                  ; $19c60
		move.b  d0,(GagState).l                           ; $19c64
GagPickRare_Set:
		move.w  #$1,(GagInit).l                           ; $19c6a
		rts                                               ; $19c72

;-----------------------------------------------------------------------------
; RareGagTable - the rare gag picked by a random 0-15: 5 = leaf, 6 =
; Pac-Man, 7 = periscope.
;-----------------------------------------------------------------------------
RareGagTable:
		dc.b	$05,$05,$05,$05,$05,$05,$05,$05,$06,$05,$05,$05,$07,$07,$05,$05 ; $19c74

;-----------------------------------------------------------------------------
; LeafDrift - sideways drift of a falling leaf, per step (signed).
;-----------------------------------------------------------------------------
LeafDrift:
		dc.w	0,0,-2,-1,-1,-1,-1,-1                        ; $19c84
		dc.w	1,1,1,1,1,2,0,0                              ; $19c94

;-----------------------------------------------------------------------------
; LeafStart - start x and y of each of the 16 leaves.
;-----------------------------------------------------------------------------
LeafStart:
		dc.w	$00eb,$00fa,$0104,$0122,$0127,$0130,$0134,$0136,$0133,$012f,$0131,$0118,$00ff,$0106,$010e,$0116 ; $19ca4  start x (+32), one per leaf
		dc.w	$001e,$0019,$0014,$0019,$001e,$0028,$002c,$002f,$0032,$002d,$0028,$0023,$0028,$004b,$004e,$0053 ; $19cc4  start y

;-----------------------------------------------------------------------------
; GagLeaf - gag 5: a leaf drifts down from the tree on the right
; (LeafStart, LeafDrift), leaving a trail of its last 16 positions
; (LeafErase).
;-----------------------------------------------------------------------------
GagLeaf:
		tst.w   (GagInit).l                               ; $19ce4
		beq.w   GagLeaf_Erase                             ; $19cea
		clr.w   (GagInit).l                               ; $19cee
		jsr     (Random).w                                ; $19cf4
		andi.w  #$1e,d0                                   ; $19cf8
		lea.l   (LeafStart).l,a0                          ; $19cfc
		move.w  (a0,d0.w),(GagPosX).l                     ; $19d02
		move.w  $20(a0,d0.w),(GagPosY).l                  ; $19d0a
		addi.w  #$20,(GagPosX).l                          ; $19d12
		clr.l   (GagErasePos).l                           ; $19d1a
GagLeaf_Erase:
		move.l  (GagErasePos).l,d1                        ; $19d20
		beq.w   GagLeaf_Drift                             ; $19d26
		andi.l  #$7ffe,d1                                 ; $19d2a
		addi.l  #$78000,d1                                ; $19d30
		move.w  #$2,d6                                    ; $19d36
		jsr     (RestoreBackground).l                     ; $19d3a
		addi.l  #$ffff8000,d1                             ; $19d40
		jsr     (RestoreBackground).l                     ; $19d46
		clr.l   (GagErasePos).l                           ; $19d4c
GagLeaf_Drift:
		jsr     (Random).w                                ; $19d52
		andi.w  #$1e,d0                                   ; $19d56
		lea.l   (LeafDrift).l,a0                          ; $19d5a
		move.w  (GagPosX).l,d1                            ; $19d60
		add.w   (a0,d0.w),d1                              ; $19d66
		move.w  d1,(GagPosX).l                            ; $19d6a
		cmpi.w  #$f2,(GagPosX).l                          ; $19d70
		bge.w   GagLeaf_Fall                              ; $19d78
		addq.w  #$3,(GagPosX).l                           ; $19d7c
GagLeaf_Fall:
		btst.b  #$0,(FrameCounter).w                      ; $19d82
		beq.w   GagLeaf_Draw                              ; $19d88
		addq.w  #$1,(GagPosY).l                           ; $19d8c
		jsr     (Random).w                                ; $19d92
		andi.w  #$7,d0                                    ; $19d96
		cmpi.w  #$5,d0                                    ; $19d9a
		blt.w   GagLeaf_Ground                            ; $19d9e
		andi.w  #$3,d0                                    ; $19da2
GagLeaf_Ground:
		addi.w  #$6c,d0                                   ; $19da6
		move.w  (GagPosY).l,d1                            ; $19daa
		cmp.w   d0,d1                                     ; $19db0
		blt.w   GagLeaf_Draw                              ; $19db2
		clr.b   (GagState).l                              ; $19db6
GagLeaf_Draw:
		clr.w   d0                                        ; $19dbc
		move.w  (GagPosX).l,d1                            ; $19dbe
		move.w  (GagPosY).l,d2                            ; $19dc4
		move.w  #$2,d6                                    ; $19dca
		movea.l #SpriteSheetPicture+$6550,a0              ; $19dce
		suba.l  a5,a5                                     ; $19dd4
		tst.b   (GagState).l                              ; $19dd6
		bne.w   GagLeaf_DrawNew                           ; $19ddc
		movea.l #$78000,a1                                ; $19de0
		jsr     (DrawSprite).l                            ; $19de6
		movea.l #$70000,a1                                ; $19dec
		jsr     (DrawSprite).l                            ; $19df2
		move.w  (LeafIndex).l,d0                          ; $19df8
		andi.w  #$f,d0                                    ; $19dfe
		asl.w   #$2,d0                                    ; $19e02
		lea.l   (LeafErase).l,a0                          ; $19e04
		move.l  (a0,d0.w),d1                              ; $19e0a
		beq.w   GagLeaf_Save                              ; $19e0e
		move.w  #$2,d6                                    ; $19e12
		andi.l  #$7ffe,d1                                 ; $19e16
		addi.l  #$78000,d1                                ; $19e1c
		jsr     (RestoreBackground).l                     ; $19e22
		addi.l  #$ffff8000,d1                             ; $19e28
		jsr     (RestoreBackground).l                     ; $19e2e
GagLeaf_Save:
		move.l  (LastSpritePos).l,(a0,d0.w)               ; $19e34
		addq.w  #$1,(LeafIndex).l                         ; $19e3c
		andi.w  #$f,(LeafIndex).l                         ; $19e42
		clr.l   (GagErasePos).l                           ; $19e4a
		bra.b   GagLeaf_Exit                              ; $19e50
GagLeaf_DrawNew:
		movea.l (ScreenFront).w,a1                        ; $19e52
		jsr     (DrawSprite).l                            ; $19e56
		move.l  (LastSpritePos).l,(GagErasePos).l         ; $19e5c
GagLeaf_Exit:
		rts                                               ; $19e66

;-----------------------------------------------------------------------------
; PacStart - Pac-Man's four runs: step, start x, end x, y.
;-----------------------------------------------------------------------------
PacStart:
		dc.w	1,-1,-1,1                                    ; $19e68  step: +1 right, -1 left
		dc.w	16,96,352,306                                ; $19e70  start x
		dc.w	96,16,322,352                                ; $19e78  end x
		dc.w	108,108,100,100                              ; $19e80  y

;-----------------------------------------------------------------------------
; PacSpritesRight - Pac-Man's frames facing right (then left).
;-----------------------------------------------------------------------------
PacSpritesRight:
		dc.l	SpriteSheetPicture+$5a20		; $19e88
		dc.l	SpriteSheetPicture+$5a20		; $19e8c
		dc.l	SpriteSheetPicture+$5a22		; $19e90
		dc.l	SpriteSheetPicture+$5a24		; $19e94
		dc.l	SpriteSheetPicture+$5a26		; $19e98
		dc.l	SpriteSheetPicture+$6424		; $19e9c
		dc.l	SpriteSheetPicture+$6424		; $19ea0
		dc.l	SpriteSheetPicture+$5a26		; $19ea4
		dc.l	SpriteSheetPicture+$5a24		; $19ea8
		dc.l	SpriteSheetPicture+$5a22		; $19eac
PacSpritesLeft:
		dc.l	SpriteSheetPicture+$5f26		; $19eb0
		dc.l	SpriteSheetPicture+$5f26		; $19eb4
		dc.l	SpriteSheetPicture+$5f24		; $19eb8
		dc.l	SpriteSheetPicture+$5f22		; $19ebc
		dc.l	SpriteSheetPicture+$5f20		; $19ec0
		dc.l	SpriteSheetPicture+$6426		; $19ec4
		dc.l	SpriteSheetPicture+$6426		; $19ec8
		dc.l	SpriteSheetPicture+$5f20		; $19ecc
		dc.l	SpriteSheetPicture+$5f22		; $19ed0
		dc.l	SpriteSheetPicture+$5f24		; $19ed4

;-----------------------------------------------------------------------------
; GagPacMan - gag 6: Pac-Man (PacStart, PacStep).
;-----------------------------------------------------------------------------
GagPacMan:
		tst.w   (GagInit).l                               ; $19ed8
		beq.w   GagPacMan_Erase                           ; $19ede
		clr.w   (GagInit).l                               ; $19ee2
		clr.w   (PacCount).l                              ; $19ee8
		move.w  (PacStep).l,d0                            ; $19eee
		lsl.w   #$1,d0                                    ; $19ef4
		andi.w  #$6,d0                                    ; $19ef6
		lea.l   (PacStart).l,a0                           ; $19efa
		move.w  $8(a0,d0.w),(GagPosX).l                   ; $19f00
		move.w  $18(a0,d0.w),(GagPosY).l                  ; $19f08
		clr.l   (GagErasePos).l                           ; $19f10
GagPacMan_Erase:
		move.l  (GagErasePos).l,d1                        ; $19f16
		beq.w   GagPacMan_Move                            ; $19f1c
		move.w  #$8,d6                                    ; $19f20
		jsr     (RestoreBackground).l                     ; $19f24
		clr.l   (GagErasePos).l                           ; $19f2a
GagPacMan_Move:
		move.b  (FrameCounter).w,d0                       ; $19f30
		andi.w  #$1,d0                                    ; $19f34
		bne.w   GagPacMan_Step                            ; $19f38
		addq.w  #$1,(PacCount).l                          ; $19f3c
		cmpi.w  #$a,(PacCount).l                          ; $19f42
		blt.w   GagPacMan_Step                            ; $19f4a
		clr.w   (PacCount).l                              ; $19f4e
GagPacMan_Step:
		lea.l   (PacStart).l,a0                           ; $19f54
		move.w  (PacStep).l,d5                            ; $19f5a
		lsl.w   #$1,d5                                    ; $19f60
		andi.w  #$6,d5                                    ; $19f62
		move.w  (a0,d5.w),d4                              ; $19f66
		move.b  (FrameCounter).w,d0                       ; $19f6a
		andi.w  #$1,d0                                    ; $19f6e
		bne.w   GagPacMan_Sprite                          ; $19f72
		add.w   d4,(GagPosX).l                            ; $19f76
		move.w  (GagPosX).l,d1                            ; $19f7c
		cmp.w   $10(a0,d5.w),d1                           ; $19f82
		bne.w   GagPacMan_Sprite                          ; $19f86
		addq.w  #$1,(PacStep).l                           ; $19f8a
		andi.w  #$3,(PacStep).l                           ; $19f90
		clr.b   (GagState).l                              ; $19f98
		bra.w   GagPacMan_Exit                            ; $19f9e
GagPacMan_Sprite:
		move.w  (PacCount).l,d0                           ; $19fa2
		lsl.w   #$2,d0                                    ; $19fa8
		lea.l   (PacSpritesRight).l,a2                    ; $19faa
		tst.w   d4                                        ; $19fb0
		bmi.w   GagPacMan_Draw                            ; $19fb2
		lea.l   (PacSpritesLeft).l,a2                     ; $19fb6
GagPacMan_Draw:
		movea.l (a2,d0.w),a0                              ; $19fbc
		movea.l (VBlankScreen).w,a1                       ; $19fc0
		move.w  #$8,d6                                    ; $19fc4
		move.w  (GagPosX).l,d1                            ; $19fc8
		move.w  (GagPosY).l,d2                            ; $19fce
		movea.l #$0,a5                                    ; $19fd4
		cmpi.w  #$22,(GagPosX).l                          ; $19fda
		blt.w   GagPacMan_Plot                            ; $19fe2
		cmpi.w  #$154,(GagPosX).l                         ; $19fe6
		bge.w   GagPacMan_Plot                            ; $19fee
		movea.l #$28,a5                                   ; $19ff2
GagPacMan_Plot:
		clr.w   d0                                        ; $19ff8
		jsr     (DrawSprite).l                            ; $19ffa
		move.l  (LastSpritePos).l,(GagErasePos).l         ; $1a000
GagPacMan_Exit:
		rts                                               ; $1a00a

;-----------------------------------------------------------------------------
; PeriSprites - periscope frames.
;-----------------------------------------------------------------------------
PeriSprites:
		dc.l	SpriteSheetPicture+$29f2		; $1a00c
		dc.l	SpriteSheetPicture+$29f4		; $1a010
		dc.l	SpriteSheetPicture+$29f6		; $1a014
		dc.l	SpriteSheetPicture+$29f8		; $1a018
		dc.l	SpriteSheetPicture+$29fa		; $1a01c
		dc.l	SpriteSheetPicture+$29fc		; $1a020
		dc.l	SpriteSheetPicture+$29fe		; $1a024
		dc.l	SpriteSheetPicture+$2a00		; $1a028
		dc.l	SpriteSheetPicture+$2a02		; $1a02c
		dc.l	SpriteSheetPicture+$2a04		; $1a030
		dc.l	SpriteSheetPicture+$2a06		; $1a034
		dc.l	SpriteSheetPicture+$2f92		; $1a038
		dc.l	SpriteSheetPicture+$2f94		; $1a03c
		dc.l	SpriteSheetPicture+$2f96		; $1a040
		dc.l	SpriteSheetPicture+$2f98		; $1a044
		dc.l	SpriteSheetPicture+$2f9a		; $1a048
		dc.l	SpriteSheetPicture+$2f9c		; $1a04c
		dc.l	SpriteSheetPicture+$2f9e		; $1a050
		dc.l	SpriteSheetPicture+$2fa0		; $1a054
		dc.l	SpriteSheetPicture+$2fa2		; $1a058
		dc.l	SpriteSheetPicture+$2fa4		; $1a05c
		dc.l	SpriteSheetPicture+$2fa6		; $1a060

;-----------------------------------------------------------------------------
; WakeSprites - the periscope's wake.
;-----------------------------------------------------------------------------
WakeSprites:
		dc.l	SpriteSheetPicture+$35d2		; $1a064
		dc.l	SpriteSheetPicture+$35d4		; $1a068
		dc.l	SpriteSheetPicture+$35d6		; $1a06c
		dc.l	SpriteSheetPicture+$35d8		; $1a070
		dc.l	SpriteSheetPicture+$35da		; $1a074
		dc.l	SpriteSheetPicture+$35dc		; $1a078
		dc.l	SpriteSheetPicture+$35de		; $1a07c

;-----------------------------------------------------------------------------
; PeriPath0 - the 8 periscope paths: frame numbers ($80+n = hold
; frame n), $FE = turn, $FF = end. PeriPaths points at them.
;-----------------------------------------------------------------------------
PeriPath0:
		dc.b	$fe,$00,$01,$02,$03,$84,$84,$84,$05,$06,$07,$08,$09,$8a,$8a,$8a	; $1a080
		dc.b	$09,$08,$07,$06,$05,$04,$0f,$0e,$0d,$0c,$0b,$0c,$0d,$0d,$10,$0d	; $1a090
		dc.b	$11,$12,$fe,$ff	; $1a0a0
PeriPath1:
		dc.b	$fe,$00,$01,$02,$03,$84,$84,$84,$05,$06,$87,$87,$87,$08,$09,$8a	; $1a0a4
		dc.b	$8a,$8a,$13,$14,$15,$fe,$ff	; $1a0b4
PeriPath2:
		dc.b	$fe,$15,$14,$13,$8a,$8a,$8a,$09,$08,$07,$06,$05,$04,$0f,$0e,$0d	; $1a0bb
		dc.b	$0c,$0b,$0a,$09,$08,$07,$06,$05,$84,$84,$03,$02,$01,$00,$fe,$ff	; $1a0cb
PeriPath3:
		dc.b	$fe,$00,$01,$02,$03,$04,$0f,$0e,$0d,$0c,$0b,$0c,$0d,$0d,$10,$11	; $1a0db
		dc.b	$12,$fe,$ff	; $1a0eb
PeriPath4:
		dc.b	$fe,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0a,$0b,$0c,$0d,$0e	; $1a0ee
		dc.b	$0f,$0e,$0d,$0d,$10,$11,$12,$fe,$ff	; $1a0fe
PeriPath5:
		dc.b	$fe,$12,$11,$8d,$10,$11,$12,$fe,$ff	; $1a107
PeriPath6:
		dc.b	$fe,$00,$01,$02,$03,$84,$05,$06,$07,$08,$09,$8a,$13,$14,$15,$fe	; $1a110
		dc.b	$ff	; $1a120
PeriPath7:
		dc.b	$fe,$15,$14,$13,$0a,$09,$08,$07,$06,$05,$04,$0f,$0e,$0d,$0c,$0b	; $1a121
		dc.b	$0a,$09,$08,$87,$87,$87,$06,$05,$84,$84,$84,$03,$02,$01,$00,$fe	; $1a131
		dc.b	$ff	; $1a141
PeriPaths:
		dc.l	PeriPath0		; $1a142
		dc.l	PeriPath1		; $1a146
		dc.l	PeriPath2		; $1a14a
		dc.l	PeriPath3		; $1a14e
		dc.l	PeriPath4		; $1a152
		dc.l	PeriPath5		; $1a156
		dc.l	PeriPath6		; $1a15a
		dc.l	PeriPath7		; $1a15e

;-----------------------------------------------------------------------------
; PeriStart - start x and y of each periscope path.
;-----------------------------------------------------------------------------
PeriStart:
		dc.w	$0020,$0000,$0060,$0080,$00d0,$00e0,$00f0,$012a ; $1a162  start x (halved, +16), one per path
		dc.w	$0058,$0054,$0058,$005a,$0052,$005a,$0056,$0054 ; $1a172  start y

;-----------------------------------------------------------------------------
; GagPeriscope - gag 7: a periscope moves through the sea along one
; of 8 PeriPaths, with pauses and a wake.
;-----------------------------------------------------------------------------
GagPeriscope:
		tst.w   (GagInit).l                               ; $1a182
		beq.w   GagPeriscope_Pause                        ; $1a188
		clr.w   (GagInit).l                               ; $1a18c
		clr.w   (PeriPathPos).l                           ; $1a192
		clr.w   (PeriPause).l                             ; $1a198
		clr.w   (PeriFrame).l                             ; $1a19e
		clr.w   (WakeFrame).l                             ; $1a1a4
		clr.w   (WakeTimer).l                             ; $1a1aa
		jsr     (Random).w                                ; $1a1b0
		andi.w  #$7,d0                                    ; $1a1b4
		move.w  d0,(PeriPath).l                           ; $1a1b8
		jsr     (Random).w                                ; $1a1be
		andi.w  #$e,d0                                    ; $1a1c2
		lea.l   (PeriStart).l,a0                          ; $1a1c6
		move.w  (a0,d0.w),(GagPosX).l                     ; $1a1cc
		lsr.w   (GagPosX).l                               ; $1a1d4
		addi.w  #$10,(GagPosX).l                          ; $1a1da
		move.w  $10(a0,d0.w),(GagPosY).l                  ; $1a1e2
		clr.l   (GagErasePos).l                           ; $1a1ea
GagPeriscope_Pause:
		tst.w   (PeriPause).l                             ; $1a1f0
		beq.w   GagPeriscope_Path                         ; $1a1f6
		subq.w  #$1,(PeriPause).l                         ; $1a1fa
		bra.w   GagPeriscope_Wake                         ; $1a200
GagPeriscope_Path:
		lea.l   (PeriPaths).l,a0                          ; $1a204
		move.w  (PeriPath).l,d0                           ; $1a20a
		lsl.w   #$2,d0                                    ; $1a210
		movea.l (a0,d0.w),a0                              ; $1a212
		move.w  (PeriPathPos).l,d0                        ; $1a216
		clr.w   d7                                        ; $1a21c
		move.b  (a0,d0.w),d7                              ; $1a21e
		cmpi.w  #$ff,d7                                   ; $1a222
		bne.w   GagPeriscope_Command                      ; $1a226
		clr.b   (GagState).l                              ; $1a22a
		bra.w   GagPeriscope_Exit                         ; $1a230
GagPeriscope_Command:
		cmpi.w  #$80,d7                                   ; $1a234
		blt.w   GagPeriscope_Frame                        ; $1a238
		move.w  #$a,(PeriPause).l                         ; $1a23c
		cmpi.w  #$fe,d7                                   ; $1a244
		beq.w   GagPeriscope_SetFrame                     ; $1a248
GagPeriscope_Frame:
		andi.w  #$1f,d7                                   ; $1a24c
GagPeriscope_SetFrame:
		move.w  d7,(PeriFrame).l                          ; $1a250
		move.b  (FrameCounter).w,d0                       ; $1a256
		andi.w  #$3,d0                                    ; $1a25a
		bne.w   GagPeriscope_Wake                         ; $1a25e
		addq.w  #$1,(PeriPathPos).l                       ; $1a262
GagPeriscope_Wake:
		subq.w  #$1,(WakeTimer).l                         ; $1a268
		bpl.w   GagPeriscope_Draw                         ; $1a26e
		move.w  #$5,(WakeTimer).l                         ; $1a272
		addq.w  #$1,(WakeFrame).l                         ; $1a27a
		cmpi.w  #$7,(WakeFrame).l                         ; $1a280
		blt.w   GagPeriscope_Draw                         ; $1a288
		clr.w   (WakeFrame).l                             ; $1a28c
GagPeriscope_Draw:
		move.w  (GagPosX).l,d1                            ; $1a292
		move.w  (GagPosY).l,d2                            ; $1a298
		move.w  #$9,d6                                    ; $1a29e
		clr.w   d0                                        ; $1a2a2
		movea.l #$28,a5                                   ; $1a2a4
		movea.l (ScreenFront).w,a1                        ; $1a2aa
		move.w  (PeriFrame).l,d7                          ; $1a2ae
		cmp.w   #$fe,d7                                   ; $1a2b4
		bne.w   GagPeriscope_Sprite                       ; $1a2b8
		move.w  #$1,d6                                    ; $1a2bc
		move.w  #$0,d7                                    ; $1a2c0
GagPeriscope_Sprite:
		lsl.w   #$2,d7                                    ; $1a2c4
		lea.l   (PeriSprites).l,a6                        ; $1a2c6
		movea.l (a6,d7.w),a0                              ; $1a2cc
		jsr     (DrawSpriteW).l                           ; $1a2d0
		move.l  (LastSpritePos).l,(GagErasePos).l         ; $1a2d6
		move.w  (WakeFrame).l,d7                          ; $1a2e0
		lsl.w   #$2,d7                                    ; $1a2e6
		lea.l   (WakeSprites).l,a6                        ; $1a2e8
		movea.l (a6,d7.w),a0                              ; $1a2ee
		addq.w  #$7,d2                                    ; $1a2f2
		move.w  #$4,d6                                    ; $1a2f4
		jsr     (DrawSpriteW).l                           ; $1a2f8
GagPeriscope_Exit:
		rts                                               ; $1a2fe

;-----------------------------------------------------------------------------
; ErasePeriscope - periscope gag only: restore 12 lines under it.
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
ErasePeriscope:
		cmpi.b  #$7,(GagState).l                          ; $1a300
		bne.w   ErasePeriscope_Exit                       ; $1a308
		move.l  (GagErasePos).l,d1                        ; $1a30c
		beq.w   ErasePeriscope_Exit                       ; $1a312
		move.w  #$b,d6                                    ; $1a316
		jsr     (RestoreBackground).l                     ; $1a31a
		clr.l   (GagErasePos).l                           ; $1a320
ErasePeriscope_Exit:
		rts                                               ; $1a326

;-----------------------------------------------------------------------------
; SceneryMask - 1 bit per pixel, 40 bytes a line, screen lines 16-118:
; set where sky or sea shows, clear where the gate, the tree or the
; land is in front. DrawSpriteW with a5 = 40 ANDs a sprite with it,
; so gags pass behind the scenery. The code points at SceneryMask-4:
; the first 4 bytes of line 16 are the end of the instruction before
; (those 32 pixels are never drawn over).
;-----------------------------------------------------------------------------
SceneryMask:
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a328
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fd	; $1a338
		dc.b	$37,$26,$bf,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a348
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a358
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$8b,$48,$b4,$4a,$5b,$ff,$ff,$ff,$ff	; $1a368
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a378
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$dc,$e1	; $1a388
		dc.b	$72,$15,$50,$82,$4f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a398
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a3a8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$f4,$18,$2a,$e6,$4a,$8a,$b4,$ff,$ff,$ff	; $1a3b8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a3c8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fe,$13,$81	; $1a3d8
		dc.b	$0e,$49,$b4,$15,$12,$23,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a3e8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a3f8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$a6,$05,$c4,$a0,$5a,$c8,$aa,$b5,$ff,$ff	; $1a408
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a418
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$f9,$4a,$ab	; $1a428
		dc.b	$0a,$40,$c1,$92,$90,$4e,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a438
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a448
		dc.b	$ff,$ff,$ff,$ff,$ff,$fb,$04,$63,$50,$a4,$2d,$63,$30,$a0,$bf,$ff	; $1a458
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a468
		dc.b	$ff,$0f,$ff,$fc,$3f,$ff,$f0,$ff,$ff,$ff,$ff,$ff,$ff,$28,$52,$18	; $1a478
		dc.b	$f0,$88,$54,$19,$11,$32,$2f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a488
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$0f,$f0,$0f,$f0,$00,$ff	; $1a498
		dc.b	$ff,$ff,$ff,$ff,$ff,$ca,$61,$86,$49,$bb,$15,$16,$34,$84,$d1,$75	; $1a4a8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a4b8
		dc.b	$ff,$00,$00,$00,$00,$00,$00,$ff,$ff,$ff,$ff,$ff,$fe,$a9,$49,$d8	; $1a4c8
		dc.b	$a2,$0a,$31,$c8,$14,$42,$2a,$bb,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a4d8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$00,$00,$00,$00,$00,$ff	; $1a4e8
		dc.b	$ff,$ff,$ff,$ff,$ff,$b9,$41,$82,$ed,$36,$38,$54,$15,$02,$cc,$35	; $1a4f8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a508
		dc.b	$ff,$00,$00,$03,$c0,$00,$00,$ff,$ff,$ff,$ff,$ff,$fa,$10,$83,$76	; $1a518
		dc.b	$10,$49,$40,$b8,$0c,$a1,$65,$57,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a528
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$00,$00,$00,$00,$00,$ff	; $1a538
		dc.b	$ff,$ff,$ff,$ff,$fd,$2d,$9a,$9b,$bc,$8e,$02,$08,$70,$5d,$08,$23	; $1a548
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a558
		dc.b	$ff,$00,$00,$00,$00,$00,$00,$ff,$ff,$ff,$ff,$ff,$fe,$c9,$1c,$76	; $1a568
		dc.b	$6b,$63,$e0,$28,$ad,$b1,$82,$d7,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a578
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$c0,$00,$00,$00,$00,$03,$ff	; $1a588
		dc.b	$ff,$ff,$ff,$ff,$fa,$7a,$64,$ca,$64,$86,$b9,$08,$60,$49,$05,$0b	; $1a598
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a5a8
		dc.b	$ff,$fc,$0f,$fc,$3f,$f0,$3f,$ff,$ff,$ff,$ff,$ff,$fd,$a8,$b6,$15	; $1a5b8
		dc.b	$44,$48,$0f,$58,$09,$ed,$ae,$43,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a5c8
		dc.b	$ff,$ff,$ff,$ff,$c0,$ff,$ff,$ff,$ff,$fc,$0f,$fc,$3f,$f0,$3f,$ff	; $1a5d8
		dc.b	$ff,$ff,$ff,$03,$fb,$2a,$41,$5b,$6b,$80,$43,$b0,$08,$72,$b2,$94	; $1a5e8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$c0,$03,$ff,$ff	; $1a5f8
		dc.b	$ff,$fc,$0f,$fc,$3f,$f0,$3f,$ff,$ff,$ff,$00,$03,$f8,$45,$b5,$12	; $1a608
		dc.b	$42,$be,$42,$ce,$08,$13,$a6,$a3,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a618
		dc.b	$ff,$ff,$ff,$ff,$c0,$00,$00,$3f,$ff,$fc,$0f,$f0,$0f,$f0,$3f,$ff	; $1a628
		dc.b	$fc,$00,$00,$03,$ff,$1a,$a2,$48,$f5,$c5,$40,$14,$09,$99,$02,$e0	; $1a638
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$c0,$00,$00,$00	; $1a648
		dc.b	$00,$fc,$0f,$c0,$03,$f0,$3f,$00,$00,$00,$00,$03,$fe,$6c,$cd,$77	; $1a658
		dc.b	$10,$82,$f0,$ec,$0c,$a8,$a4,$80,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a668
		dc.b	$ff,$ff,$ff,$ff,$c0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1a678
		dc.b	$00,$00,$00,$03,$ff,$b0,$b0,$48,$d8,$20,$80,$17,$04,$a3,$bc,$13	; $1a688
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$c0,$00,$00,$00	; $1a698
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$03,$ff,$d0,$b2,$cf	; $1a6a8
		dc.b	$2e,$f0,$48,$0f,$86,$f4,$84,$71,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a6b8
		dc.b	$ff,$ff,$ff,$ff,$c0,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1a6c8
		dc.b	$00,$00,$00,$07,$ff,$fa,$c0,$74,$72,$84,$b8,$42,$06,$3e,$03,$50	; $1a6d8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$e0,$00,$00,$00	; $1a6e8
		dc.b	$00,$00,$00,$03,$c0,$00,$00,$00,$00,$00,$00,$07,$ff,$f0,$07,$55	; $1a6f8
		dc.b	$a8,$76,$1e,$23,$87,$88,$32,$af,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a708
		dc.b	$ff,$ff,$ff,$ff,$e0,$00,$00,$00,$00,$00,$00,$03,$c0,$00,$00,$00	; $1a718
		dc.b	$00,$00,$00,$07,$ff,$fb,$b4,$28,$fe,$28,$07,$81,$01,$1c,$31,$50	; $1a728
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$f0,$00,$00,$00	; $1a738
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0f,$ff,$ff,$92,$d8	; $1a748
		dc.b	$a1,$ff,$85,$c1,$85,$e0,$7c,$23,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a758
		dc.b	$ff,$ff,$ff,$ff,$fc,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1a768
		dc.b	$00,$00,$00,$3f,$ff,$ff,$54,$0b,$06,$0c,$10,$f0,$81,$41,$d7,$2c	; $1a778
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$00,$00	; $1a788
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$ff,$ff,$ff,$ee,$f9	; $1a798
		dc.b	$95,$17,$83,$18,$01,$81,$48,$3b,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a7a8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$f0,$0f,$ff,$ff,$ff	; $1a7b8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$d8,$a2,$e1,$c8,$e1,$08,$01,$83,$9f,$d5	; $1a7c8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1a7d8
		dc.b	$ff,$ff,$ff,$c0,$03,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$fe,$a4	; $1a7e8
		dc.b	$48,$a8,$7f,$04,$04,$26,$0a,$50,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a7f8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$cf,$f3,$ff,$ff,$ff	; $1a808
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$fc,$80,$a1,$c2,$0d,$00,$00,$07,$b8,$b0	; $1a818
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1a828
		dc.b	$ff,$ff,$ff,$00,$00,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ac	; $1a838
		dc.b	$78,$07,$03,$00,$80,$1c,$71,$b4,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a848
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$33,$cc,$ff,$ff,$ff	; $1a858
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$e7,$91,$f9,$49,$c0,$00,$10,$93,$e9	; $1a868
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1a878
		dc.b	$ff,$ff,$ff,$00,$00,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$fa	; $1a888
		dc.b	$60,$52,$a8,$02,$00,$38,$64,$d4,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a898
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$cf,$f3,$ff,$ff,$ff	; $1a8a8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$b6,$d7,$51,$52,$00,$30,$93,$08	; $1a8b8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$3c,$00	; $1a8c8
		dc.b	$f3,$ff,$ff,$c0,$03,$ff,$ff,$cf,$00,$3c,$ff,$ff,$ff,$ff,$ff,$ff	; $1a8d8
		dc.b	$dd,$1c,$bc,$24,$80,$31,$bc,$92,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a8e8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$00,$00,$03,$ff,$ff,$f0,$0f,$ff,$ff,$00	; $1a8f8
		dc.b	$00,$00,$ff,$ff,$ff,$ff,$ff,$ff,$f5,$ab,$01,$11,$40,$03,$93,$3f	; $1a908
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$00,$00	; $1a918
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$3f,$ff,$ff,$ff,$ff	; $1a928
		dc.b	$fd,$d0,$84,$e4,$80,$03,$3c,$d4,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a938
		dc.b	$ff,$ff,$ff,$ff,$fc,$00,$00,$00,$00,$00,$00,$01,$80,$00,$00,$00	; $1a948
		dc.b	$00,$00,$00,$3f,$ff,$ff,$ff,$ff,$ff,$2d,$41,$43,$70,$03,$0a,$33	; $1a958
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$00,$00	; $1a968
		dc.b	$00,$00,$00,$03,$c0,$00,$00,$00,$00,$00,$00,$3f,$ff,$ff,$ff,$ff	; $1a978
		dc.b	$ff,$fc,$30,$03,$50,$00,$f0,$8f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a988
		dc.b	$ff,$ff,$ff,$ff,$fc,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1a998
		dc.b	$00,$00,$00,$3f,$ff,$ff,$ff,$ff,$ff,$b3,$60,$78,$68,$00,$c0,$03	; $1a9a8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$00,$00	; $1a9b8
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$ff,$ff,$ff,$ff,$ff	; $1a9c8
		dc.b	$ff,$fc,$84,$de,$d4,$00,$04,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1a9d8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$00,$00,$00,$ff,$ff,$f0,$0f,$ff,$ff,$00	; $1a9e8
		dc.b	$00,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fb,$73,$39,$36,$00,$00,$40	; $1a9f8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$0c,$00	; $1aa08
		dc.b	$f0,$ff,$ff,$fc,$3f,$ff,$ff,$0f,$00,$30,$ff,$ff,$ff,$ff,$ff,$ff	; $1aa18
		dc.b	$ff,$ff,$40,$4a,$d4,$00,$00,$cc,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aa28
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aa38
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$f8,$03,$cc,$00,$07,$83	; $1aa48
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1aa58
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1aa68
		dc.b	$ff,$ff,$fe,$19,$70,$00,$03,$fc,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aa78
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aa88
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$40,$00,$00,$0f,$ff	; $1aa98
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1aaa8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1aab8
		dc.b	$ff,$ff,$ff,$c0,$7c,$00,$1f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aac8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aad8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$e8,$08,$00,$1f,$ff	; $1aae8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1aaf8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ab08
		dc.b	$ff,$ff,$ff,$f4,$00,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ab18
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ab28
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$00,$3f,$ff	; $1ab38
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ab48
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ab58
		dc.b	$ff,$ff,$ff,$ff,$80,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ab68
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ab78
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$c0,$00,$7f,$ff	; $1ab88
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ab98
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1aba8
		dc.b	$ff,$ff,$ff,$ff,$f0,$00,$7f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1abb8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1abc8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ed,$3f,$ff,$e0,$00,$ff,$ff	; $1abd8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1abe8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1abf8
		dc.b	$ff,$52,$4b,$ff,$e0,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ac08
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ac18
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$fe,$ca,$b5,$ff,$e0,$00,$ff,$ff	; $1ac28
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ac38
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ac48
		dc.b	$fd,$29,$41,$7f,$c0,$01,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ac58
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ac68
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$f4,$96,$92,$bf,$c0,$01,$ff,$ff	; $1ac78
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ac88
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ac98
		dc.b	$e9,$29,$29,$3f,$80,$03,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aca8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1acb8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ea,$52,$10,$5f,$80,$03,$ff,$ff	; $1acc8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1acd8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ace8
		dc.b	$f5,$29,$04,$bf,$80,$07,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1acf8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ad08
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$f2,$84,$42,$0f,$80,$07,$ff,$ff	; $1ad18
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ad28
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ad38
		dc.b	$e9,$2a,$00,$2f,$80,$07,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ad48
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ad58
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$f2,$90,$40,$07,$00,$07,$ff,$ff	; $1ad68
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ad78
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ad88
		dc.b	$f8,$a5,$18,$01,$00,$07,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ad98
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ada8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$fe,$2a,$a4,$01,$00,$0f,$ff,$ff	; $1adb8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1adc8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1add8
		dc.b	$fd,$52,$0a,$00,$00,$0f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ade8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1adf8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$d5,$55,$80,$00,$0f,$ff,$ff	; $1ae08
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ae18
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ae28
		dc.b	$ff,$ff,$b7,$e3,$00,$0f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ae38
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ae48
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$f8,$00,$0f,$ff,$ff	; $1ae58
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1ae68
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1ae78
		dc.b	$ff,$ff,$ff,$fc,$00,$0f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ae88
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1ae98
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$0f,$ff,$ff	; $1aea8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1aeb8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff	; $1aec8
		dc.b	$ff,$ff,$ff,$ff,$00,$0f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aed8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1aee8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$0f,$fc,$00	; $1aef8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1af08
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$00	; $1af18
		dc.b	$7f,$ff,$ff,$ff,$00,$0f,$fc,$00,$ff,$f0,$ff,$ff,$ff,$ff,$ff,$ff	; $1af28
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1af38
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$fc,$00,$00,$ff,$ff,$ff,$00,$0f,$fc,$00	; $1af48
		dc.b	$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1af58
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$fc,$00	; $1af68
		dc.b	$00,$03,$ff,$ff,$00,$0f,$fc,$00,$00,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1af78
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1af88
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$fc,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1af98
		dc.b	$00,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00	; $1afa8
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$fc,$00	; $1afb8
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1afc8
		dc.b	$fc,$03,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1afd8
		dc.b	$00,$3f,$ff,$ff,$ff,$ff,$fc,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1afe8
		dc.b	$00,$00,$ff,$ff,$ff,$ff,$ff,$ff,$f0,$00,$00,$ff,$ff,$ff,$fc,$00	; $1aff8
		dc.b	$ff,$ff,$c0,$0f,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$fc,$00	; $1b008
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1b018
		dc.b	$00,$00,$00,$00,$ff,$ff,$fc,$00,$ff,$f0,$00,$00,$00,$00,$00,$ff	; $1b028
		dc.b	$00,$3c,$03,$ff,$ff,$ff,$fc,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b038
		dc.b	$00,$00,$ff,$ff,$ff,$ff,$ff,$c0,$00,$00,$00,$00,$00,$00,$00,$00	; $1b048
		dc.b	$00,$00,$00,$00,$00,$00,$00,$c0,$00,$00,$00,$0f,$ff,$ff,$fc,$00	; $1b058
		dc.b	$00,$00,$00,$00,$00,$03,$ff,$ff,$00,$00,$ff,$fc,$00,$00,$00,$00	; $1b068
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b078
		dc.b	$00,$00,$00,$00,$ff,$ff,$fc,$00,$00,$00,$00,$00,$00,$03,$ff,$ff	; $1b088
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b098
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$cc,$00,$00	; $1b0a8
		dc.b	$00,$00,$00,$00,$00,$01,$ff,$ff,$00,$00,$00,$00,$00,$00,$00,$00	; $1b0b8
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b0c8
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$ff,$ff	; $1b0d8
		dcb.b	38,0			; $1b0e8-$1b10d
		dc.b	$7f,$ff,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b10e
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b11e
		dc.b	$00,$00,$03,$ff,$f0,$00,$00,$00,$0f,$ff,$00,$00,$00,$00,$00,$00	; $1b12e
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b13e
		dc.b	$00,$00,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$80,$00,$00,$00	; $1b14e
		dc.b	$07,$ff,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1b15e
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$3f,$ff,$ff,$ff,$ff	; $1b16e
		dc.b	$ff,$ff,$ff,$ff,$fe,$00,$00,$00,$00,$7f,$ff,$ff,$ff,$ff,$ff,$ff	; $1b17e
		dc.b	$ff,$f0,$00,$03,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1b18e
		dc.b	$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$00,$00	; $1b19e
		dc.b	$00,$5f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$c0,$00,$03,$ff,$ff,$ff,$ff	; $1b1ae
		dc.b	$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff	; $1b1be
		dc.b	$ff,$ff,$ff,$ff,$ff,$00,$00,$00,$00,$01,$ff,$ff,$ff,$ff,$ff,$ff	; $1b1ce
		dc.b	$ff,$00,$00,$03,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1b1de
		dc.b	$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$e0,$00,$00	; $1b1ee
		dc.b	$00,$20,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$00,$07,$ff,$ff,$ff,$ff	; $1b1fe
		dc.b	$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff	; $1b20e
		dc.b	$ff,$ff,$ff,$ff,$ff,$fe,$c0,$00,$00,$02,$ff,$ff,$ff,$ff,$ff,$ff	; $1b21e
		dc.b	$f0,$00,$00,$0f,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1b22e
		dc.b	$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$80	; $1b23e
		dc.b	$02,$00,$ff,$ff,$ff,$ff,$ff,$ff,$c0,$00,$00,$3f,$ff,$ff,$ff,$ff	; $1b24e
		dc.b	$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff	; $1b25e
		dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$fc,$00,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1b26e
		dc.b	$00,$00,$00,$ff,$ff,$ff,$ff,$ff,$fc,$00,$ff,$ff,$ff,$ff,$ff,$ff	; $1b27e
		dc.b	$ff,$ff,$00,$3f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff	; $1b28e
		dc.b	$f0,$80,$ff,$ff,$ff,$ff,$ff,$ff,$00,$00,$00,$00,$00,$00,$00,$00	; $1b29e
		dcb.b	146,0			; $1b2ae-$1b33f
