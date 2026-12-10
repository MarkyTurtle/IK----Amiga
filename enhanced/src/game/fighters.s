; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Fighter drawing and animation
; $09366-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; DrawFighterTable - one routine per fighter, chosen by CurrentFighter
;-----------------------------------------------------------------------------
DrawFighterTable:
		dc.l	DrawFighterWhite		; $09366
		dc.l	DrawFighterRed		; $0936a
		dc.l	DrawFighterBlue		; $0936e
		dc.l	DrawFighterBlue		; $09372

;-----------------------------------------------------------------------------
; DrawCurrentFighter - call the draw routine for CurrentFighter
; through DrawFighterTable (white, red, blue), then shadows/effects:
; for frames $24-$2F (hit reactions) also the score pop-up, the
; dazed stars and the impact flash.
;-----------------------------------------------------------------------------
; Called from AttractJoinIn, BallsFrame, BombsFrame, BombsSetup, DrawFighters, DrawPauseFighters (+1 more)
DrawCurrentFighter:
		lea.l   (DrawFighterTable).l,a0                   ; $09376
		move.b  (CurrentFighter).w,d0                     ; $0937c
		andi.w  #$3,d0                                    ; $09380
		move.w  d0,(DrawingFighter).w                     ; $09384
		asl.w   #$2,d0                                    ; $09388
		movea.l (a0,d0.w),a0                              ; $0938a
		jsr     (a0)                                      ; $0938e
		lea.l   (FighterFrame).w,a0                       ; $09390
		move.w  (DrawingFighter).w,d2                     ; $09394
		move.b  (a0,d2.w),d2                              ; $09398
		move.w  d2,(DrawingFrame).w                       ; $0939c
		cmpi.w  #$24,(DrawingFrame).w                     ; $093a0
		blt.w   DrawCurrentFighter_Exit                   ; $093a6
		cmpi.w  #$2f,(DrawingFrame).w                     ; $093aa
		bgt.w   DrawCurrentFighter_Exit                   ; $093b0
		jsr     (DrawScorePopup).l                        ; $093b4
		jsr     (DrawDazedStars).l                        ; $093ba
		jsr     (DrawImpactFlash).l                       ; $093c0
DrawCurrentFighter_Exit:
		rts                                               ; $093c6

;-----------------------------------------------------------------------------
; DrawFighterWhite - CPU-drawn masked fighter
; Frame from FighterFrameTable (or the mirrored table when facing left).
; Each run: screen offset + line count; each line = 3 words (one 16-pixel
; column) shifted by 0-14 (2-pixel steps) with ror.l. Mask = w0|w1|w2.
; White: plane1=w0, plane2=w1, plane3=w2 (plane0 cleared).
; Red (DrawFighterRed) also writes w1 to plane0; blue (DrawFighterBlue)
; w1 to plane0 and nothing to plane2 - one set of frames, three
; colour schemes.
; With RecordFighterMask set, the mask is also OR-ed into the
; collision mask HitMaskFightersNext (40 bytes a line). Every run
; goes into the erase list. docs/DRAWING.md.
;-----------------------------------------------------------------------------
; Called from DrawJudge
DrawFighterWhite:
		clr.w   d0                                        ; $093c8
		suba.l  a1,a1                                     ; $093ca
		move.b  (FighterFrame).w,d0                       ; $093cc
		asl.w   #$2,d0                                    ; $093d0
		lea.l   (FighterFrameTable).l,a0                  ; $093d2
		tst.b   (FighterFacing).w                         ; $093d8
		beq.w   DrawFighterWhite_Frame                    ; $093dc
		lea.l   (FighterFrameTableMirrored).l,a0          ; $093e0
DrawFighterWhite_Frame:
		move.l  (a0,d0.w),d0                              ; $093e6
		tst.l   d0                                        ; $093ea
		beq.w   DrawFighterWhite_Exit                     ; $093ec
		addi.l  #$48220,d0                                ; $093f0
		movea.l d0,a0                                     ; $093f6
		clr.w   d7                                        ; $093f8
		move.b  (FighterX).w,d7                           ; $093fa
		andi.w  #$7,d7                                    ; $093fe
		add.w   d7,d7                                     ; $09402
		movea.l #$a0,a2                                   ; $09404
		move.b  (FighterX).w,d0                           ; $0940a
		andi.l  #$f8,d0                                   ; $0940e
		lsr.w   #$2,d0                                    ; $09414
		addi.w  #$3bfc,d0                                 ; $09416
		add.l   (ScreenBack).w,d0                         ; $0941a
		movea.l d0,a5                                     ; $0941e
		movea.l (EraseListWrite).w,a3                     ; $09420
		move.w  (RecordFighterMask).l,d5                  ; $09424
DrawFighterWhite_Loop:
		movea.w (a0)+,a1                                  ; $0942a
		move.w  (a0)+,d6                                  ; $0942c
		beq.w   DrawFighterWhite_Done                     ; $0942e
		adda.l  a5,a1                                     ; $09432
		move.l  a1,(a3)+                                  ; $09434
		move.w  d6,(a3)+                                  ; $09436
		andi.w  #$7f,d6                                   ; $09438
		subq.w  #$1,d6                                    ; $0943c
		move.l  a1,d0                                     ; $0943e
		sub.l   (ScreenBack).w,d0                         ; $09440
		divu.w  #$a0,d0                                   ; $09444
		move.l  d0,d1                                     ; $09448
		mulu.w  #$28,d0                                   ; $0944a
		swap    d1                                        ; $0944e
		add.w   d1,d0                                     ; $09450
		add.l   (HitMaskFightersNext).l,d0                ; $09452
		movea.l d0,a4                                     ; $09458
DrawFighterWhite_Loop2:
		moveq   #0,d0                                     ; $0945a
		moveq   #0,d1                                     ; $0945c
		moveq   #0,d2                                     ; $0945e
		move.w  (a0)+,d0                                  ; $09460
		move.w  (a0)+,d1                                  ; $09462
		move.w  (a0)+,d2                                  ; $09464
		ror.l   d7,d0                                     ; $09466
		ror.l   d7,d1                                     ; $09468
		ror.l   d7,d2                                     ; $0946a
		move.l  d0,d3                                     ; $0946c
		or.l    d1,d3                                     ; $0946e
		or.l    d2,d3                                     ; $09470
		swap    d0                                        ; $09472
		swap    d1                                        ; $09474
		swap    d2                                        ; $09476
		swap    d3                                        ; $09478
		tst.w   d5                                        ; $0947a
		beq.b   DrawFighterWhite_NoMask                   ; $0947c
		or.l    d3,(a4)                                   ; $0947e
		lea.l   $28(a4),a4                                ; $09480
DrawFighterWhite_NoMask:
		not.l   d3                                        ; $09484
		and.l   d3,(a1)                                   ; $09486
		move.l  d3,d4                                     ; $09488
		and.l   $28(a1),d4                                ; $0948a
		or.l    d0,d4                                     ; $0948e
		move.l  d4,$28(a1)                                ; $09490
		move.l  d3,d4                                     ; $09494
		and.l   $50(a1),d4                                ; $09496
		or.l    d1,d4                                     ; $0949a
		move.l  d4,$50(a1)                                ; $0949c
		and.l   $78(a1),d3                                ; $094a0
		or.l    d2,d3                                     ; $094a4
		move.l  d3,$78(a1)                                ; $094a6
		adda.l  a2,a1                                     ; $094aa
		dbra    d6,DrawFighterWhite_Loop2                 ; $094ac
		bra.w   DrawFighterWhite_Loop                     ; $094b0
DrawFighterWhite_Done:
		move.l  a3,(EraseListWrite).w                     ; $094b4
		move.b  (FighterFrame).w,d0                       ; $094b8
		move.b  (FighterFacing).w,d1                      ; $094bc
		jsr     (DrawShadow).l                            ; $094c0
DrawFighterWhite_Exit:
		rts                                               ; $094c6

;-----------------------------------------------------------------------------
; DrawFighterRed - DrawFighterWhite for slot 1, the red fighter (w1
; also into plane 0).
;-----------------------------------------------------------------------------
DrawFighterRed:
		clr.w   d0                                        ; $094c8
		suba.l  a1,a1                                     ; $094ca
		move.b  (FighterFrame+1).w,d0                     ; $094cc
		asl.w   #$2,d0                                    ; $094d0
		lea.l   (FighterFrameTable).l,a0                  ; $094d2
		tst.b   (FighterFacing+1).w                       ; $094d8
		beq.w   DrawFighterRed_Frame                      ; $094dc
		lea.l   (FighterFrameTableMirrored).l,a0          ; $094e0
DrawFighterRed_Frame:
		move.l  (a0,d0.w),d0                              ; $094e6
		tst.l   d0                                        ; $094ea
		beq.w   DrawFighterRed_Exit                       ; $094ec
		addi.l  #$48220,d0                                ; $094f0
		movea.l d0,a0                                     ; $094f6
		clr.w   d7                                        ; $094f8
		move.b  (FighterX+1).w,d7                         ; $094fa
		andi.w  #$7,d7                                    ; $094fe
		add.w   d7,d7                                     ; $09502
		movea.l #$a0,a2                                   ; $09504
		move.b  (FighterX+1).w,d0                         ; $0950a
		andi.l  #$f8,d0                                   ; $0950e
		lsr.w   #$2,d0                                    ; $09514
		addi.w  #$3bfc,d0                                 ; $09516
		add.l   (ScreenBack).w,d0                         ; $0951a
		movea.l d0,a5                                     ; $0951e
		movea.l (EraseListWrite).w,a3                     ; $09520
		move.w  (RecordFighterMask).l,d5                  ; $09524
DrawFighterRed_Loop:
		movea.w (a0)+,a1                                  ; $0952a
		move.w  (a0)+,d6                                  ; $0952c
		beq.w   DrawFighterRed_Done                       ; $0952e
		adda.l  a5,a1                                     ; $09532
		move.l  a1,(a3)+                                  ; $09534
		move.w  d6,(a3)+                                  ; $09536
		andi.w  #$7f,d6                                   ; $09538
		subq.w  #$1,d6                                    ; $0953c
		move.l  a1,d0                                     ; $0953e
		sub.l   (ScreenBack).w,d0                         ; $09540
		divu.w  #$a0,d0                                   ; $09544
		move.l  d0,d1                                     ; $09548
		mulu.w  #$28,d0                                   ; $0954a
		swap    d1                                        ; $0954e
		add.w   d1,d0                                     ; $09550
		add.l   (HitMaskFightersNext).l,d0                ; $09552
		movea.l d0,a4                                     ; $09558
DrawFighterRed_Loop2:
		moveq   #0,d0                                     ; $0955a
		moveq   #0,d1                                     ; $0955c
		moveq   #0,d2                                     ; $0955e
		move.w  (a0)+,d0                                  ; $09560
		move.w  (a0)+,d1                                  ; $09562
		move.w  (a0)+,d2                                  ; $09564
		ror.l   d7,d0                                     ; $09566
		ror.l   d7,d1                                     ; $09568
		ror.l   d7,d2                                     ; $0956a
		move.l  d0,d3                                     ; $0956c
		or.l    d1,d3                                     ; $0956e
		or.l    d2,d3                                     ; $09570
		swap    d0                                        ; $09572
		swap    d1                                        ; $09574
		swap    d2                                        ; $09576
		swap    d3                                        ; $09578
		tst.w   d5                                        ; $0957a
		beq.b   DrawFighterRed_NoMask                     ; $0957c
		or.l    d3,(a4)                                   ; $0957e
		lea.l   $28(a4),a4                                ; $09580
DrawFighterRed_NoMask:
		not.l   d3                                        ; $09584
		move.l  d3,d4                                     ; $09586
		and.l   (a1),d4                                   ; $09588
		or.l    d1,d4                                     ; $0958a
		move.l  d4,(a1)                                   ; $0958c
		move.l  d3,d4                                     ; $0958e
		and.l   $28(a1),d4                                ; $09590
		or.l    d0,d4                                     ; $09594
		move.l  d4,$28(a1)                                ; $09596
		move.l  d3,d4                                     ; $0959a
		and.l   $50(a1),d4                                ; $0959c
		or.l    d1,d4                                     ; $095a0
		move.l  d4,$50(a1)                                ; $095a2
		and.l   $78(a1),d3                                ; $095a6
		or.l    d2,d3                                     ; $095aa
		move.l  d3,$78(a1)                                ; $095ac
		adda.l  a2,a1                                     ; $095b0
		dbra    d6,DrawFighterRed_Loop2                   ; $095b2
		bra.w   DrawFighterRed_Loop                       ; $095b6
DrawFighterRed_Done:
		move.l  a3,(EraseListWrite).w                     ; $095ba
		move.b  (FighterFrame+1).w,d0                     ; $095be
		move.b  (FighterFacing+1).w,d1                    ; $095c2
		jsr     (DrawShadow).l                            ; $095c6
DrawFighterRed_Exit:
		rts                                               ; $095cc

;-----------------------------------------------------------------------------
; DrawFighterBlue - DrawFighterWhite for slot 2, the blue fighter
; (reached through DrawFighterTable). The bomb blasts call it
; directly, borrowing slot 2 (DrawBlast).
;-----------------------------------------------------------------------------
; Called from DrawBlast
DrawFighterBlue:
		clr.w   d0                                        ; $095ce
		suba.l  a1,a1                                     ; $095d0
		move.b  (FighterFrame+2).w,d0                     ; $095d2
		asl.w   #$2,d0                                    ; $095d6
		lea.l   (FighterFrameTable).l,a0                  ; $095d8
		tst.b   (FighterFacing+2).w                       ; $095de
		beq.w   DrawFighterBlue_Frame                     ; $095e2
		lea.l   (FighterFrameTableMirrored).l,a0          ; $095e6
DrawFighterBlue_Frame:
		move.l  (a0,d0.w),d0                              ; $095ec
		tst.l   d0                                        ; $095f0
		beq.w   DrawFighterBlue_Exit                      ; $095f2
		addi.l  #$48220,d0                                ; $095f6
		movea.l d0,a0                                     ; $095fc
		clr.w   d7                                        ; $095fe
		move.b  (FighterX+2).w,d7                         ; $09600
		andi.w  #$7,d7                                    ; $09604
		add.w   d7,d7                                     ; $09608
		movea.l #$a0,a2                                   ; $0960a
		move.b  (FighterX+2).w,d0                         ; $09610
		andi.l  #$f8,d0                                   ; $09614
		lsr.w   #$2,d0                                    ; $0961a
		addi.w  #$3bfc,d0                                 ; $0961c
		add.l   (ScreenBack).w,d0                         ; $09620
		movea.l d0,a5                                     ; $09624
		movea.l (EraseListWrite).w,a3                     ; $09626
		move.w  (RecordFighterMask).l,d5                  ; $0962a
DrawFighterBlue_Loop:
		movea.w (a0)+,a1                                  ; $09630
		move.w  (a0)+,d6                                  ; $09632
		beq.w   DrawFighterBlue_Done                      ; $09634
		adda.l  a5,a1                                     ; $09638
		move.l  a1,(a3)+                                  ; $0963a
		move.w  d6,(a3)+                                  ; $0963c
		andi.w  #$7f,d6                                   ; $0963e
		subq.w  #$1,d6                                    ; $09642
		move.l  a1,d0                                     ; $09644
		sub.l   (ScreenBack).w,d0                         ; $09646
		divu.w  #$a0,d0                                   ; $0964a
		move.l  d0,d1                                     ; $0964e
		mulu.w  #$28,d0                                   ; $09650
		swap    d1                                        ; $09654
		add.w   d1,d0                                     ; $09656
		add.l   (HitMaskFightersNext).l,d0                ; $09658
		movea.l d0,a4                                     ; $0965e
DrawFighterBlue_Loop2:
		moveq   #0,d0                                     ; $09660
		moveq   #0,d1                                     ; $09662
		moveq   #0,d2                                     ; $09664
		move.w  (a0)+,d0                                  ; $09666
		move.w  (a0)+,d1                                  ; $09668
		move.w  (a0)+,d2                                  ; $0966a
		ror.l   d7,d0                                     ; $0966c
		ror.l   d7,d1                                     ; $0966e
		ror.l   d7,d2                                     ; $09670
		move.l  d0,d3                                     ; $09672
		or.l    d1,d3                                     ; $09674
		or.l    d2,d3                                     ; $09676
		swap    d0                                        ; $09678
		swap    d1                                        ; $0967a
		swap    d2                                        ; $0967c
		swap    d3                                        ; $0967e
		tst.w   d5                                        ; $09680
		beq.b   DrawFighterBlue_NoMask                    ; $09682
		or.l    d3,(a4)                                   ; $09684
		lea.l   $28(a4),a4                                ; $09686
DrawFighterBlue_NoMask:
		not.l   d3                                        ; $0968a
		move.l  d3,d4                                     ; $0968c
		and.l   (a1),d4                                   ; $0968e
		or.l    d1,d4                                     ; $09690
		move.l  d4,(a1)                                   ; $09692
		move.l  d3,d4                                     ; $09694
		and.l   $28(a1),d4                                ; $09696
		or.l    d0,d4                                     ; $0969a
		move.l  d4,$28(a1)                                ; $0969c
		and.l   d3,$50(a1)                                ; $096a0
		and.l   $78(a1),d3                                ; $096a4
		or.l    d2,d3                                     ; $096a8
		move.l  d3,$78(a1)                                ; $096aa
		adda.l  a2,a1                                     ; $096ae
		dbra    d6,DrawFighterBlue_Loop2                  ; $096b0
		bra.w   DrawFighterBlue_Loop                      ; $096b4
DrawFighterBlue_Done:
		move.l  a3,(EraseListWrite).w                     ; $096b8
		move.b  (FighterFrame+2).w,d0                     ; $096bc
		move.b  (FighterFacing+2).w,d1                    ; $096c0
		jsr     (DrawShadow).l                            ; $096c4
DrawFighterBlue_Exit:
		rts                                               ; $096ca
HitMaskFighters:
		dc.l	$00000000                                    ; $096cc
HitMaskSprites:
		dc.l	$00000000                                    ; $096d0
HitMaskFightersNext:
		dc.l	$00000000                                    ; $096d4
HitMaskSpritesNext:
		dc.l	$00000000                                    ; $096d8
RecordFighterMask:
		dc.w	$0000                                        ; $096dc
RecordSpriteMask:
		dc.w	$0000                                        ; $096de

;-----------------------------------------------------------------------------
; ClearHitMasks - clear the four collision-mask buffers ($66E20,
; $68E20, $6AE20, $6CE20; 200 lines of 40 bytes each).
; ShowFighterMask / ShowSpriteMask (unused) copy a mask onto the
; screen, a debugging aid.
;-----------------------------------------------------------------------------
; Called from GS5_BonusBalls, GS7_BonusBombs, ResetBout_Clock
ClearHitMasks:
		lea.l   $66e20.l,a0                               ; $096e0
		move.w  #$c7,d7                                   ; $096e6
		jsr     (ClearMaskBuffer).l                       ; $096ea
		lea.l   $68e20.l,a0                               ; $096f0
		move.w  #$c7,d7                                   ; $096f6
		jsr     (ClearMaskBuffer).l                       ; $096fa
		lea.l   $6ae20.l,a0                               ; $09700
		move.w  #$c7,d7                                   ; $09706
		jsr     (ClearMaskBuffer).l                       ; $0970a
		lea.l   $6ce20.l,a0                               ; $09710
		move.w  #$c7,d7                                   ; $09716
		jsr     (ClearMaskBuffer).l                       ; $0971a
		rts                                               ; $09720

;-----------------------------------------------------------------------------
; ClearMaskBuffer - clear d7+1 lines of 40 bytes at a0.
;-----------------------------------------------------------------------------
; Called from ClearHitMasks
ClearMaskBuffer:
		clr.l   d1                                        ; $09722
ClearMaskBuffer_Loop:
		move.l  d1,(a0)+                                  ; $09724
		move.l  d1,(a0)+                                  ; $09726
		move.l  d1,(a0)+                                  ; $09728
		move.l  d1,(a0)+                                  ; $0972a
		move.l  d1,(a0)+                                  ; $0972c
		move.l  d1,(a0)+                                  ; $0972e
		move.l  d1,(a0)+                                  ; $09730
		move.l  d1,(a0)+                                  ; $09732
		move.l  d1,(a0)+                                  ; $09734
		move.l  d1,(a0)+                                  ; $09736
		dbra    d7,ClearMaskBuffer_Loop                   ; $09738
		rts                                               ; $0973c

;-----------------------------------------------------------------------------
; ShowFighterMask - unused debug: if RecordFighterMask is set, show 80
; lines of the fighters' collision mask on the screen at $78A00.
;-----------------------------------------------------------------------------
ShowFighterMask:
		tst.w   (RecordFighterMask).l                     ; $0973e
		beq.w   ShowFighterMask_Exit                      ; $09744
		movea.l (HitMaskFighters).l,a0                    ; $09748
		lea.l   $1180(a0),a0                              ; $0974e
		move.w  #$4f,d7                                   ; $09752
		lea.l   $78a00.l,a1                               ; $09756
		jsr     (CopyMaskToScreen).l                      ; $0975c
ShowFighterMask_Exit:
		rts                                               ; $09762

;-----------------------------------------------------------------------------
; ShowSpriteMask - unused debug: the same for the sprite mask (the
; shield, the foot mark), at $70A00.
;-----------------------------------------------------------------------------
ShowSpriteMask:
		tst.w   (RecordSpriteMask).l                      ; $09764
		beq.w   ShowSpriteMask_Exit                       ; $0976a
		movea.l (HitMaskSprites).l,a0                     ; $0976e
		lea.l   $1180(a0),a0                              ; $09774
		lea.l   $70a00.l,a1                               ; $09778
		move.w  #$4f,d7                                   ; $0977e
		jsr     (CopyMaskToScreen).l                      ; $09782
ShowSpriteMask_Exit:
		rts                                               ; $09788

;-----------------------------------------------------------------------------
; CopyMaskToScreen - copy d7+1 lines of a one-plane mask to the screen at
; a1, in all four planes (debug display, used by the unused
; ShowFighterMask/ShowSpriteMask).
;-----------------------------------------------------------------------------
; Called from ShowFighterMask, ShowSpriteMask
CopyMaskToScreen:
		move.w  #$13,d6                                   ; $0978a
CopyMaskToScreen_Loop:
		move.w  (a0)+,d0                                  ; $0978e
		move.w  d0,(a1)                                   ; $09790
		move.w  d0,$28(a1)                                ; $09792
		move.w  d0,$50(a1)                                ; $09796
		move.w  d0,$78(a1)                                ; $0979a
		lea.l   $2(a1),a1                                 ; $0979e
		dbra    d6,CopyMaskToScreen_Loop                  ; $097a2
		lea.l   $78(a1),a1                                ; $097a6
		dbra    d7,CopyMaskToScreen                       ; $097aa
		rts                                               ; $097ae

;-----------------------------------------------------------------------------
; NextMove - the current move has finished: start RequestedMove if
; there is one; otherwise count IdleCounter. Idle too long (or T
; pressed in early rounds) gives move 32, trousers falling down.
;-----------------------------------------------------------------------------
; Called from AnimateFighter, ComputerOpponent, PlaceFighters
NextMove:
		nop                                               ; $097b0
		lea.l   (RequestedMove).w,a0                      ; $097b2
		clr.w   d0                                        ; $097b6
		clr.w   d1                                        ; $097b8
		move.b  (a0,d2.w),d0                              ; $097ba
		bne.w   StartMove_Requested                       ; $097be
		move.b  (CurrentFighter).w,d1                     ; $097c2
		lea.l   (IdleCounter).w,a0                        ; $097c6
		addq.b  #$1,(a0,d1.w)                             ; $097ca
		bmi.w   NextMove_Idle                             ; $097ce
		move.b  (RoundNumber).w,d1                        ; $097d2
		cmpi.w  #$5,d1                                    ; $097d6
		bge.w   StartMove_Set                             ; $097da
		lea.l   (LastKey).w,a0                            ; $097de
		cmpi.b  #$14,(a0)                                 ; $097e2
		bne.w   NextMove_Stance                           ; $097e6
		bra.b   NextMove_Trousers                         ; $097ea
NextMove_Stance:
		clr.w   d0                                        ; $097ec
		jmp     (StartMove_Set).l                         ; $097ee
NextMove_Idle:
		move.w  d0,-(a7)                                  ; $097f4
		jsr     (Random).w                                ; $097f6
		move.b  d0,d1                                     ; $097fa
		move.w  (a7)+,d0                                  ; $097fc
		andi.w  #$7f,d1                                   ; $097fe
		cmpi.b  #$8,d1                                    ; $09802
		bge.w   StartMove_Set                             ; $09806
NextMove_Trousers:
		move.w  #$20,d0                                   ; $0980a
		lea.l   (CurrentMove).w,a0                        ; $0980e
		move.b  d0,(a0,d2.w)                              ; $09812
		move.w  d0,d1                                     ; $09816
		jsr     (Random).w                                ; $09818
		andi.w  #$3f,d0                                   ; $0981c
		addq.b  #$1,d0                                    ; $09820
		lea.l   (IdleCounter).w,a0                        ; $09822
		move.b  d0,(a0,d2.w)                              ; $09826
		jmp     (StartMove_Steps).l                       ; $0982a

;-----------------------------------------------------------------------------
; StartMove - d0 = move, d2 = fighter: CurrentMove = d0,
; CurrentStep = MoveFirstStep = MoveStartStep[d0]; clears the hold,
; flag and step-flag variables. (The entry at StartMove_Requested also sets
; IdleCounter to the move number.)
;-----------------------------------------------------------------------------
; Called from AnimateFighter, GS5_BonusBalls, GS6_PauseMode, GS7_BonusBombs, GS8_Attract, HitCheck (+1 more)
StartMove:
		nop                                               ; $09830
StartMove_Requested:
		lea.l   (IdleCounter).w,a0                        ; $09832
		move.b  d0,(a0,d2.w)                              ; $09836
StartMove_Set:
		lea.l   (CurrentMove).w,a0                        ; $0983a
		move.b  d0,(a0,d2.w)                              ; $0983e
		move.w  d0,d1                                     ; $09842
StartMove_Steps:
		lea.l   (MoveStartStep).l,a0                      ; $09844
		move.b  (a0,d1.w),d0                              ; $0984a
		lea.l   (CurrentStep).w,a0                        ; $0984e
		move.b  d0,(a0,d2.w)                              ; $09852
		lea.l   (MoveFirstStep).w,a0                      ; $09856
		move.b  d0,(a0,d2.w)                              ; $0985a
		lea.l   (MoveHeld).w,a0                           ; $0985e
		move.b  #$1,(a0,d2.w)                             ; $09862
		lea.l   (MoveHalted).w,a0                         ; $09868
		clr.b   (a0,d2.w)                                 ; $0986c
		lea.l   (StopPoint).w,a0                          ; $09870
		clr.b   (a0,d2.w)                                 ; $09874
		lea.l   (HoldCounter).w,a0                        ; $09878
		clr.b   (a0,d2.w)                                 ; $0987c
		lea.l   (TurnedRound).w,a0                        ; $09880
		clr.b   (a0,d2.w)                                 ; $09884
		lea.l   (StepFlags).w,a0                          ; $09888
		clr.b   (a0,d2.w)                                 ; $0988c
		lea.l   (PrevStepFlags).w,a0                      ; $09890
		clr.b   (a0,d2.w)                                 ; $09894
		lea.l   (OnFloor).w,a0                            ; $09898
		clr.b   (a0,d2.w)                                 ; $0989c
		rts                                               ; $098a0

;-----------------------------------------------------------------------------
; FrameWidths - width in pixels of each fighter frame (for keeping
; fighters on screen and placing the judge).
;-----------------------------------------------------------------------------
FrameWidths:
		dc.b	$18,$17,$15,$15,$18,$11,$1a,$1a,$19,$18,$10,$18,$15,$12,$22,$12 ; $098a2
		dc.b	$20,$10,$1f,$18,$18,$1c,$14,$15,$17,$16,$17,$16,$12,$0e,$1b,$1d ; $098b2
		dc.b	$24,$14,$18,$18,$14,$13,$1b,$1e,$15,$22,$22,$23,$18,$1f,$22,$23 ; $098c2
		dc.b	$08,$10,$18,$18,$22,$22,$1a,$17,$1e,$1f,$17,$15,$18,$16,$19,$1c ; $098d2
		dc.b	$18,$14,$1c,$23,$23,$1d,$0d,$0d,$00,$00,$00,$00,$00,$00,$00,$00 ; $098e2

;-----------------------------------------------------------------------------
; CpuGetUpAt[Difficulty] - a computer fighter on the floor gets up
; once DownTimer is 0 and RecoverTimer has fallen to this value.
; A human gets up by moving the joystick, or when RecoverTimer runs out.
;-----------------------------------------------------------------------------
CpuGetUpAt:
		dc.b	$7d,$64,$4b,$32,$19,$00	; $098f2

;-----------------------------------------------------------------------------
; AnimateFighter - advance one fighter's move by one step
; FighterFrame = MoveStepFrame[step]; FighterX moves by MoveStepDX in
; the facing direction; MoveStepFlags: $08 hold while the joystick is
; held (HoldCounter, max $78), $40 = attack step (Attacking), $04 sets
; StopPoint, $10 = interruptible. When the step reaches the next move's
; first step, NextMove.
; Get-up moves 35/36/37 follow falls (frame 39 / 43 / other).
;-----------------------------------------------------------------------------
; Called from AttractFrame, BombsFrame, FighterControl, GS5_BonusBalls, GS6_PauseMode, GS7_BonusBombs
AnimateFighter:
		clr.w   d0                                        ; $098f8
		clr.w   d1                                        ; $098fa
		clr.w   d2                                        ; $098fc
		move.b  (CurrentFighter).w,d2                     ; $098fe
		move.b  (GameState).w,d0                          ; $09902
		cmpi.b  #$6,d0                                    ; $09906
		bne.w   AnimateFighter_Down                       ; $0990a
		jmp     (AnimateFighter_Restart).l                ; $0990e
AnimateFighter_Down:
		lea.l   (OnFloor).w,a0                            ; $09914
		move.b  (a0,d2.w),d0                              ; $09918
		beq.w   AnimateFighter_Standing                   ; $0991c
		lea.l   (DownTimer).w,a0                          ; $09920
		move.b  (a0,d2.w),d0                              ; $09924
		bne.w   AnimateFighter_Done                       ; $09928
		lea.l   (HumanControlled).w,a0                    ; $0992c
		move.b  (a0,d2.w),d0                              ; $09930
		bne.w   AnimateFighter_Recover                    ; $09934
		move.b  (Difficulty).w,d1                         ; $09938
		lea.l   (RecoverTimer).w,a0                       ; $0993c
		move.b  (a0,d2.w),d0                              ; $09940
		lea.l   (CpuGetUpAt).l,a0                         ; $09944
		clr.w   d3                                        ; $0994a
		move.b  (a0,d1.w),d3                              ; $0994c
		cmp.w   d3,d0                                     ; $09950
		beq.w   AnimateFighter_GetUp                      ; $09952
		bge.w   AnimateFighter_Done                       ; $09956
AnimateFighter_GetUp:
		move.b  #$23,d1                                   ; $0995a
		lea.l   (FighterFrame).w,a0                       ; $0995e
		move.b  (a0,d2.w),d0                              ; $09962
		cmpi.b  #$27,d0                                   ; $09966
		beq.w   AnimateFighter_GetUpMove                  ; $0996a
		addq.b  #$1,d1                                    ; $0996e
		cmpi.b  #$2b,d0                                   ; $09970
		beq.w   AnimateFighter_GetUpMove                  ; $09974
		addq.b  #$1,d1                                    ; $09978
AnimateFighter_GetUpMove:
		lea.l   (RequestedMove).w,a0                      ; $0997a
		clr.b   (a0,d2.w)                                 ; $0997e
		lea.l   (HitTaken).w,a0                           ; $09982
		clr.b   (a0,d2.w)                                 ; $09986
		move.b  d1,d0                                     ; $0998a
		jsr     (StartMove).l                             ; $0998c
		jmp     (AnimateFighter_Done).l                   ; $09992
AnimateFighter_Recover:
		lea.l   (RequestedMove).w,a0                      ; $09998
		move.b  (a0,d2.w),d0                              ; $0999c
		bne.b   AnimateFighter_GetUp                      ; $099a0
		lea.l   (RecoverTimer).w,a0                       ; $099a2
		move.b  (a0,d2.w),d0                              ; $099a6
		beq.b   AnimateFighter_GetUp                      ; $099aa
AnimateFighter_Done:
		jmp     (AnimateFighter_Exit).l                   ; $099ac
AnimateFighter_Standing:
		lea.l   (FighterFacing).w,a0                      ; $099b2
		move.b  (a0,d2.w),d0                              ; $099b6
		andi.w  #$1,d0                                    ; $099ba
		move.b  d0,(a0,d2.w)                              ; $099be
		lea.l   (HumanControlled).w,a0                    ; $099c2
		move.b  (a0,d2.w),d0                              ; $099c6
		andi.w  #$1,d0                                    ; $099ca
		move.b  d0,(a0,d2.w)                              ; $099ce
		beq.w   AnimateFighter_Restart                    ; $099d2
		lea.l   (RequestedMove).w,a0                      ; $099d6
		move.b  (a0,d2.w),d0                              ; $099da
		lea.l   (CurrentMove).w,a0                        ; $099de
		clr.w   d3                                        ; $099e2
		move.b  (a0,d2.w),d3                              ; $099e4
		cmp.w   d3,d0                                     ; $099e8
		beq.w   AnimateFighter_CheckHeld                  ; $099ea
		clr.w   d0                                        ; $099ee
		lea.l   (MoveHeld).w,a0                           ; $099f0
		move.b  d0,(a0,d2.w)                              ; $099f4
AnimateFighter_CheckHeld:
		lea.l   (MoveHeld).w,a0                           ; $099f8
		move.b  (a0,d2.w),d0                              ; $099fc
		bne.w   AnimateFighter_CheckHalted                ; $09a00
		lea.l   (StopPoint).w,a0                          ; $09a04
		move.b  (a0,d2.w),d0                              ; $09a08
		beq.w   AnimateFighter_CheckHalted                ; $09a0c
		lea.l   (MoveHalted).w,a0                         ; $09a10
		move.b  #$1,(a0,d2.w)                             ; $09a14
AnimateFighter_CheckHalted:
		lea.l   (MoveHalted).w,a0                         ; $09a1a
		move.b  (a0,d2.w),d0                              ; $09a1e
		beq.w   AnimateFighter_Restart                    ; $09a22
		jmp     (AnimateFighter_Halted).l                 ; $09a26
AnimateFighter_Restart:
		lea.l   (MoveFirstStep).w,a0                      ; $09a2c
		lea.l   (CurrentStep).w,a1                        ; $09a30
		move.b  (a0,d2.w),(a1,d2.w)                       ; $09a34
		lea.l   (CurrentMove).w,a0                        ; $09a3a
		move.b  (a0,d2.w),d0                              ; $09a3e
		bne.w   AnimateFighter_Step                       ; $09a42
AnimateFighter_Loop:
		jsr     (NextMove).l                              ; $09a46
AnimateFighter_Step:
		lea.l   (CurrentMove).w,a0                        ; $09a4c
		move.b  (a0,d2.w),d1                              ; $09a50
		lea.l   (CurrentStep).w,a0                        ; $09a54
		move.b  (a0,d2.w),d0                              ; $09a58
		clr.w   d3                                        ; $09a5c
		lea.l   (MoveStartStep+1).l,a0                    ; $09a5e
		move.b  (a0,d1.w),d3                              ; $09a64
		cmp.w   d3,d0                                     ; $09a68
		blt.w   AnimateFighter_Frame                      ; $09a6a
		jmp     (AnimateFighter_Loop).l                   ; $09a6e
AnimateFighter_Frame:
		lea.l   (CurrentStep).w,a0                        ; $09a74
		move.b  (a0,d2.w),d1                              ; $09a78
		lea.l   (MoveStepFrame).l,a0                      ; $09a7c
		move.b  (a0,d1.w),d0                              ; $09a82
		cmpi.b  #$57,d0                                   ; $09a86
		ble.w   AnimateFighter_SetFrame                   ; $09a8a
		move.b  #$57,d0                                   ; $09a8e
AnimateFighter_SetFrame:
		lea.l   (FighterFrame).w,a0                       ; $09a92
		move.b  d0,(a0,d2.w)                              ; $09a96
		lea.l   (StepFlags).w,a0                          ; $09a9a
		lea.l   (PrevStepFlags).w,a1                      ; $09a9e
		move.b  (a0,d2.w),(a1,d2.w)                       ; $09aa2
		lea.l   (MoveStepFlags).l,a2                      ; $09aa8
		move.b  (a2,d1.w),d0                              ; $09aae
		move.b  d0,(a0,d2.w)                              ; $09ab2
		andi.w  #$4,d0                                    ; $09ab6
		lea.l   (StopPoint).w,a1                          ; $09aba
		move.b  d0,(a1,d2.w)                              ; $09abe
		move.b  (a0,d2.w),d0                              ; $09ac2
		andi.w  #$40,d0                                   ; $09ac6
		lea.l   (Attacking).w,a0                          ; $09aca
		move.b  d0,(a0,d2.w)                              ; $09ace
		lea.l   (HumanControlled).w,a0                    ; $09ad2
		move.b  (a0,d2.w),d0                              ; $09ad6
		beq.w   AnimateFighter_TurnFlag                   ; $09ada
		move.b  (GameState).w,d0                          ; $09ade
		cmpi.b  #$6,d0                                    ; $09ae2
		beq.w   AnimateFighter_TurnFlag                   ; $09ae6
		lea.l   (StepFlags).w,a0                          ; $09aea
		move.b  (a0,d2.w),d0                              ; $09aee
		andi.w  #$8,d0                                    ; $09af2
		beq.w   AnimateFighter_Interrupt                  ; $09af6
		lea.l   (RequestedMove).w,a0                      ; $09afa
		move.b  (a0,d2.w),d0                              ; $09afe
		lea.l   (CurrentMove).w,a0                        ; $09b02
		clr.w   d3                                        ; $09b06
		move.b  (a0,d2.w),d3                              ; $09b08
		cmp.w   d3,d0                                     ; $09b0c
		beq.w   AnimateFighter_Hold                       ; $09b0e
		lea.l   (HoldCounter).w,a0                        ; $09b12
		move.b  (a0,d2.w),d0                              ; $09b16
		beq.w   AnimateFighter_Interrupt                  ; $09b1a
		clr.b   (a0,d2.w)                                 ; $09b1e
		lea.l   (MoveHalted).w,a0                         ; $09b22
		clr.b   (a0,d2.w)                                 ; $09b26
		lea.l   (StopPoint).w,a0                          ; $09b2a
		clr.b   (a0,d2.w)                                 ; $09b2e
		lea.l   (CurrentStep).w,a0                        ; $09b32
		move.b  (a0,d2.w),d1                              ; $09b36
		addq.b  #$1,d1                                    ; $09b3a
		move.b  d1,d0                                     ; $09b3c
		lea.l   (MoveFirstStep).w,a0                      ; $09b3e
		move.b  d0,(a0,d2.w)                              ; $09b42
		jmp     (AnimateFighter_Standing).l               ; $09b46
AnimateFighter_Hold:
		lea.l   (HoldCounter).w,a0                        ; $09b4c
		move.b  (a0,d2.w),d0                              ; $09b50
		bne.w   AnimateFighter_HoldCount                  ; $09b54
		jsr     (StepMoveX).l                             ; $09b58
AnimateFighter_HoldCount:
		move.b  (CurrentFighter).w,d1                     ; $09b5e
		lea.l   (HoldCounter).w,a0                        ; $09b62
		clr.w   d7                                        ; $09b66
		move.b  (a0,d1.w),d7                              ; $09b68
		cmpi.w  #$78,d7                                   ; $09b6c
		bge.w   AnimateFighter_Held                       ; $09b70
		addq.b  #$1,(a0,d1.w)                             ; $09b74
AnimateFighter_Held:
		jmp     (AnimateFighter_Exit).l                   ; $09b78
AnimateFighter_Interrupt:
		lea.l   (StepFlags).w,a0                          ; $09b7e
		move.b  (a0,d2.w),d0                              ; $09b82
		andi.w  #$10,d0                                   ; $09b86
		beq.w   AnimateFighter_TurnFlag                   ; $09b8a
		lea.l   (MoveHeld).w,a0                           ; $09b8e
		move.b  (a0,d2.w),d0                              ; $09b92
		bne.w   AnimateFighter_TurnFlag                   ; $09b96
		lea.l   (CurrentMove).w,a0                        ; $09b9a
		move.b  (a0,d2.w),d0                              ; $09b9e
		cmpi.b  #$3,d0                                    ; $09ba2
		beq.w   AnimateFighter_NewMove                    ; $09ba6
		cmpi.b  #$7,d0                                    ; $09baa
		beq.w   AnimateFighter_WalkBackStop               ; $09bae
		lea.l   (RequestedMove).w,a0                      ; $09bb2
		move.b  (a0,d2.w),d0                              ; $09bb6
		beq.w   AnimateFighter_TurnFlag                   ; $09bba
AnimateFighter_NewMove:
		jmp     (AnimateFighter_Loop).l                   ; $09bbe
AnimateFighter_WalkBackStop:
		move.w  #$3,d0                                    ; $09bc4
		lea.l   (FighterFacing).w,a0                      ; $09bc8
		move.b  (a0,d2.w),d1                              ; $09bcc
		bne.w   AnimateFighter_WalkBackX                  ; $09bd0
		move.w  #$fd,d0                                   ; $09bd4
AnimateFighter_WalkBackX:
		lea.l   (FighterX).w,a0                           ; $09bd8
		add.b   d0,(a0,d2.w)                              ; $09bdc
		jmp     (AnimateFighter_Loop).l                   ; $09be0
AnimateFighter_TurnFlag:
		lea.l   (StepFlags).w,a0                          ; $09be6
		move.b  (a0,d2.w),d0                              ; $09bea
		andi.w  #$2,d0                                    ; $09bee
		beq.w   AnimateFighter_TopFlag                    ; $09bf2
		lea.l   (FighterFacing).w,a0                      ; $09bf6
		eori.b  #$1,(a0,d2.w)                             ; $09bfa
		lea.l   (TurnedRound).w,a0                        ; $09c00
		move.b  #$1,(a0,d2.w)                             ; $09c04
AnimateFighter_TopFlag:
		lea.l   (StepFlags).w,a0                          ; $09c0a
		move.b  (a0,d2.w),d0                              ; $09c0e
		andi.w  #$1,d0                                    ; $09c12
		beq.w   AnimateFighter_FloorFlag                  ; $09c16
		cmpi.b  #$2,d2                                    ; $09c1a
		bge.w   AnimateFighter_FloorFlag                  ; $09c1e
		move.b  d2,(TopFighter).w                         ; $09c22
AnimateFighter_FloorFlag:
		lea.l   (StepFlags).w,a0                          ; $09c26
		move.b  (a0,d2.w),d0                              ; $09c2a
		andi.w  #$20,d0                                   ; $09c2e
		beq.w   AnimateFighter_NextStep                   ; $09c32
		lea.l   (OnFloor).w,a0                            ; $09c36
		move.b  #$1,(a0,d2.w)                             ; $09c3a
		lea.l   (ImpactFlash).w,a0                        ; $09c40
		clr.b   (a0,d2.w)                                 ; $09c44
AnimateFighter_NextStep:
		jsr     (StepMoveX).l                             ; $09c48
		lea.l   (CurrentStep).w,a0                        ; $09c4e
		move.b  (a0,d2.w),d1                              ; $09c52
		addq.b  #$1,d1                                    ; $09c56
		lea.l   (MoveFirstStep).w,a0                      ; $09c58
		move.b  d1,(a0,d2.w)                              ; $09c5c
AnimateFighter_Exit:
		rts                                               ; $09c60
AnimateFighter_Halted:
		lea.l   (CurrentStep).w,a0                        ; $09c62
		move.b  (a0,d2.w),d1                              ; $09c66
		subq.b  #$1,d1                                    ; $09c6a
		move.b  d1,d0                                     ; $09c6c
		move.b  d0,(a0,d2.w)                              ; $09c6e
		lea.l   (CurrentMove).w,a0                        ; $09c72
		move.b  (a0,d2.w),d1                              ; $09c76
		clr.w   d3                                        ; $09c7a
		lea.l   (MoveStartStep).l,a0                      ; $09c7c
		move.b  (a0,d1.w),d3                              ; $09c82
		cmp.w   d3,d0                                     ; $09c86
		bge.w   AnimateFighter_HaltedFrame                ; $09c88
		jmp     (AnimateFighter_Loop).l                   ; $09c8c
AnimateFighter_HaltedFrame:
		lea.l   (CurrentStep).w,a0                        ; $09c92
		move.b  (a0,d2.w),d1                              ; $09c96
		lea.l   (MoveStepFrame).l,a0                      ; $09c9a
		move.b  (a0,d1.w),d0                              ; $09ca0
		lea.l   (FighterFrame).w,a0                       ; $09ca4
		move.b  d0,(a0,d2.w)                              ; $09ca8
		lea.l   (MoveHalted).w,a0                         ; $09cac
		move.b  (a0,d2.w),d0                              ; $09cb0
		lea.l   (FighterFacing).w,a0                      ; $09cb4
		move.b  (a0,d2.w),d3                              ; $09cb8
		eor.b   d3,d0                                     ; $09cbc
		jsr     (StepMoveXFacing).l                       ; $09cbe
		rts                                               ; $09cc4

;-----------------------------------------------------------------------------
; StepMoveX - move fighter d2 by MoveStepDX[CurrentStep] in the
; direction it faces, then keep its frame (FrameWidths) between x 17
; and 174.
;-----------------------------------------------------------------------------
; Called from AnimateFighter
StepMoveX:
		lea.l   (CurrentStep).w,a0                        ; $09cc6
		clr.w   d1                                        ; $09cca
		move.b  (a0,d2.w),d1                              ; $09ccc
		lea.l   (FighterFacing).w,a0                      ; $09cd0
		move.b  (a0,d2.w),d0                              ; $09cd4

;-----------------------------------------------------------------------------
; StepMoveXFacing - StepMoveX entered with the facing already tested.
;-----------------------------------------------------------------------------
; Called from AnimateFighter
StepMoveXFacing:
		beq.w   StepMoveX_Forward                         ; $09cd8
		lea.l   (FighterX).w,a0                           ; $09cdc
		move.b  (a0,d2.w),d0                              ; $09ce0
		lea.l   (MoveStepDX).l,a1                         ; $09ce4
		sub.b   (a1,d1.w),d0                              ; $09cea
		move.b  d0,(a0,d2.w)                              ; $09cee
		lea.l   (FighterFrame).w,a0                       ; $09cf2
		clr.w   d1                                        ; $09cf6
		move.b  (a0,d2.w),d1                              ; $09cf8
		addi.b  #$28,d0                                   ; $09cfc
		move.b  d0,(ScratchB).w                           ; $09d00
		lea.l   (FrameWidths).l,a0                        ; $09d04
		sub.b   (a0,d1.w),d0                              ; $09d0a
		move.b  d0,(ScratchA).w                           ; $09d0e
		jmp     (StepMoveX_Clamp).l                       ; $09d12
StepMoveX_Forward:
		lea.l   (FighterX).w,a0                           ; $09d18
		move.b  (a0,d2.w),d0                              ; $09d1c
		lea.l   (MoveStepDX).l,a1                         ; $09d20
		add.b   (a1,d1.w),d0                              ; $09d26
		move.b  d0,(a0,d2.w)                              ; $09d2a
		move.b  d0,(ScratchA).w                           ; $09d2e
		lea.l   (FighterFrame).w,a0                       ; $09d32
		move.b  (a0,d2.w),d1                              ; $09d36
		lea.l   (FrameWidths).l,a0                        ; $09d3a
		add.b   (a0,d1.w),d0                              ; $09d40
		move.b  d0,(ScratchB).w                           ; $09d44
StepMoveX_Clamp:
		move.w  #$11,d0                                   ; $09d48
		move.b  d0,(ScratchC).w                           ; $09d4c
		clr.w   d0                                        ; $09d50
		clr.w   d3                                        ; $09d52
		move.b  (ScratchC).w,d0                           ; $09d54
		move.b  (ScratchA).w,d3                           ; $09d58
		cmp.w   d3,d0                                     ; $09d5c
		blt.w   StepMoveX_Right                           ; $09d5e
		lea.l   (FighterFacing).w,a0                      ; $09d62
		move.b  (a0,d2.w),d0                              ; $09d66
		bne.w   StepMoveX_Left                            ; $09d6a
		move.b  (ScratchC).w,d0                           ; $09d6e
		lea.l   (FighterX).w,a0                           ; $09d72
		move.b  d0,(a0,d2.w)                              ; $09d76
		jmp     (StepMoveX_Check).l                       ; $09d7a
StepMoveX_Left:
		clr.w   d0                                        ; $09d80
		move.b  (ScratchC).w,d0                           ; $09d82
		lea.l   (FrameWidths).l,a0                        ; $09d86
		add.b   (a0,d1.w),d0                              ; $09d8c
		subi.w  #$28,d0                                   ; $09d90
		bpl.w   StepMoveX_SetLeft                         ; $09d94
		clr.w   d0                                        ; $09d98
StepMoveX_SetLeft:
		lea.l   (FighterX).w,a0                           ; $09d9a
		move.b  d0,(a0,d2.w)                              ; $09d9e
		jmp     (StepMoveX_Check).l                       ; $09da2
StepMoveX_Right:
		move.w  #$ae,d0                                   ; $09da8
		clr.w   d3                                        ; $09dac
		move.b  (ScratchB).w,d3                           ; $09dae
		cmp.w   d3,d0                                     ; $09db2
		bge.w   StepMoveX_Check                           ; $09db4
		lea.l   (FighterFacing).w,a0                      ; $09db8
		move.b  (a0,d2.w),d0                              ; $09dbc
		bne.w   StepMoveX_SetRight                        ; $09dc0
		move.w  #$ae,d0                                   ; $09dc4
		lea.l   (FrameWidths).l,a0                        ; $09dc8
		sub.b   (a0,d1.w),d0                              ; $09dce
		lea.l   (FighterX).w,a0                           ; $09dd2
		move.b  d0,(a0,d2.w)                              ; $09dd6
		jmp     (StepMoveX_Check).l                       ; $09dda
StepMoveX_SetRight:
		move.w  #$86,d0                                   ; $09de0
		lea.l   (FighterX).w,a0                           ; $09de4
		move.b  d0,(a0,d2.w)                              ; $09de8
StepMoveX_Check:
		lea.l   (FighterX).w,a0                           ; $09dec
		clr.w   d0                                        ; $09df0
		move.b  (a0,d2.w),d0                              ; $09df2
		cmpi.w  #$d0,d0                                   ; $09df6
		blt.w   StepMoveXFacing_Exit                      ; $09dfa
		lea.l   (FighterX).w,a0                           ; $09dfe
		move.b  #$10,(a0,d2.w)                            ; $09e02
StepMoveXFacing_Exit:
		rts                                               ; $09e08

;-----------------------------------------------------------------------------
; Move tables - 42 moves (names in docs/FIGHT.md)
; MoveStartStep[move] = first step; a move runs to the next move's
; first step - 1. Per step: MoveStepFrame (fighter frame),
; MoveStepDX (signed, 2-pixel units, forward), MoveStepFlags.
; tools/extract_moves.py draws them (data/assets/gfx/moves).
;-----------------------------------------------------------------------------
MoveStartStep:
		dc.b	$00,$02,$08,$0c,$12,$16,$1a,$1e,$24,$29,$30,$34,$3a,$40,$45,$4d	; $09e0a
		dc.b	$58,$5f,$66,$6d,$75,$79,$7b,$7f,$87,$88,$8b,$90,$95,$a3,$a4,$a6	; $09e1a
		dc.b	$ae,$bd,$c2,$ca,$d2,$dc,$e5,$e9,$ed,$f3	; $09e2a
MoveStepFrame:
		dc.b	$00,$00,$05,$16,$17,$16,$05,$00,$0f,$14,$0f,$00,$01,$02,$03,$3b	; $09e34
		dc.b	$0c,$00,$0d,$15,$0d,$00,$21,$20,$21,$00,$11,$12,$11,$00,$0c,$3b	; $09e44
		dc.b	$03,$02,$01,$00,$3a,$0f,$14,$0f,$00,$05,$16,$45,$45,$17,$05,$00	; $09e54
		dc.b	$19,$1b,$1a,$00,$0d,$07,$0e,$07,$0d,$00,$0d,$06,$10,$06,$0d,$00	; $09e64
		dc.b	$3a,$21,$20,$21,$00,$3c,$3d,$3e,$10,$10,$06,$0d,$00,$1d,$1e,$1f	; $09e74
		dc.b	$08,$09,$0a,$0b,$04,$1c,$05,$00,$41,$42,$43,$44,$42,$41,$00,$2c	; $09e84
		dc.b	$2d,$2e,$2f,$2f,$2f,$2f,$28,$29,$2a,$2b,$2b,$2b,$2b,$24,$24,$25	; $09e94
		dc.b	$26,$27,$27,$27,$27,$13,$13,$13,$13,$3a,$3a,$3a,$0f,$14,$0f,$07	; $09ea4
		dc.b	$0e,$07,$0d,$06,$10,$06,$07,$00,$3a,$3a,$00,$01,$02,$03,$3b,$0c	; $09eb4
		dc.b	$0c,$3b,$03,$02,$01,$30,$30,$30,$30,$30,$31,$31,$31,$31,$31,$30	; $09ec4
		dc.b	$30,$30,$30,$01,$01,$00,$28,$29,$2a,$2b,$2b,$2b,$2b,$2b,$00,$32	; $09ed4
		dc.b	$33,$33,$33,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$16,$17,$16	; $09ee4
		dc.b	$05,$00,$21,$20,$21,$20,$11,$12,$11,$00,$36,$37,$22,$22,$22,$22	; $09ef4
		dc.b	$22,$00,$39,$38,$36,$37,$22,$22,$22,$22,$22,$00,$35,$35,$34,$22	; $09f04
		dc.b	$22,$22,$22,$22,$00,$2c,$2d,$2e,$2f,$28,$29,$2a,$2b,$16,$45,$45	; $09f14
		dc.b	$17,$05,$00,$00	; $09f24
MoveStepDX:
		dc.b	$00,$00,$01,$02,$01,$01,$00,$01,$06,$ff,$01,$fb,$05,$06,$02,$04	; $09f28
		dc.b	$05,$02,$04,$00,$00,$00,$02,$00,$00,$ff,$08,$fc,$06,$fc,$fe,$fb	; $09f38
		dc.b	$fa,$fc,$fa,$fb,$00,$15,$ff,$01,$fe,$00,$04,$05,$05,$04,$02,$02	; $09f48
		dc.b	$00,$06,$fd,$fd,$00,$f9,$fe,$01,$04,$04,$00,$fa,$00,$00,$06,$00	; $09f58
		dc.b	$00,$16,$00,$00,$fd,$fb,$f6,$fc,$11,$00,$00,$06,$00,$fe,$f3,$f9	; $09f68
		dc.b	$ff,$fc,$fd,$f1,$03,$fc,$f8,$fa,$02,$fb,$fd,$00,$03,$05,$fe,$04	; $09f78
		dc.b	$fe,$08,$04,$00,$00,$00,$fa,$f6,$fc,$fb,$ff,$00,$00,$fd,$fe,$fc	; $09f88
		dc.b	$f9,$fc,$ff,$ff,$00,$00,$00,$00,$00,$00,$00,$00,$15,$ff,$02,$f9	; $09f98
		dc.b	$fe,$02,$06,$fa,$00,$00,$00,$00,$00,$13,$00,$05,$06,$02,$04,$06	; $09fa8
		dc.b	$fe,$fb,$fa,$fc,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $09fb8
		dc.b	$00,$00,$00,$04,$00,$fd,$fa,$fa,$00,$fe,$00,$00,$00,$00,$00,$00	; $09fc8
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$03,$00,$00	; $09fd8
		dc.b	$fe,$ff,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $09fe8
		dc.b	$00,$04,$02,$ff,$00,$00,$01,$00,$00,$00,$00,$04,$ff,$00,$00,$09	; $09ff8
		dc.b	$00,$00,$00,$00,$04,$00,$fe,$08,$00,$00,$fe,$00,$fe,$05,$05,$03	; $0a008
		dc.b	$03,$02,$02,$00	; $0a018
MoveStepFlags:
		dc.b	$10,$10,$04,$00,$00,$00,$00,$10,$45,$09,$00,$10,$00,$10,$10,$10	; $0a01c
		dc.b	$10,$10,$45,$08,$10,$10,$45,$08,$10,$10,$45,$08,$10,$10,$10,$10	; $0a02c
		dc.b	$10,$10,$10,$10,$41,$43,$08,$00,$10,$45,$40,$40,$41,$01,$00,$10	; $0a03c
		dc.b	$45,$08,$10,$10,$45,$41,$08,$00,$10,$10,$44,$40,$08,$00,$10,$10	; $0a04c
		dc.b	$45,$46,$08,$10,$10,$40,$40,$40,$42,$08,$00,$00,$10,$00,$00,$00	; $0a05c
		dc.b	$00,$00,$00,$00,$00,$00,$10,$10,$45,$45,$40,$40,$40,$10,$10,$00	; $0a06c
		dc.b	$00,$00,$00,$00,$00,$20,$00,$00,$00,$00,$00,$00,$20,$00,$00,$00	; $0a07c
		dc.b	$00,$00,$00,$00,$20,$01,$00,$00,$10,$00,$20,$01,$02,$01,$10,$01	; $0a08c
		dc.b	$01,$01,$01,$01,$01,$01,$10,$00,$00,$02,$00,$10,$10,$10,$10,$10	; $0a09c
		dc.b	$10,$10,$10,$10,$10,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $0a0ac
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$20,$10,$10	; $0a0bc
		dc.b	$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$00,$00,$00	; $0a0cc
		dc.b	$00,$10,$01,$01,$01,$01,$01,$01,$01,$10,$00,$00,$00,$10,$10,$10	; $0a0dc
		dc.b	$10,$10,$00,$00,$00,$00,$00,$10,$10,$10,$10,$10,$00,$00,$00,$00	; $0a0ec
		dc.b	$10,$10,$10,$10,$10,$00,$00,$00,$20,$00,$00,$00,$20,$41,$40,$00	; $0a0fc
		dc.b	$00,$00,$10,$00	; $0a10c
