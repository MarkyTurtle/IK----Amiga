; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Drawing a frame: draw order, frame pacing, screen swap
; $0648c-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; EraseAndDrawFighters - EraseSprites, then DrawFighters: the drawing
; part of a frame of the fight.
;-----------------------------------------------------------------------------
; Called from GS1_Fight
EraseAndDrawFighters:
		jsr     (EraseSprites).l                          ; $0648c

;-----------------------------------------------------------------------------
; DrawFighters - fighter 2 (blue) first, then the one of white and
; red that is not TopFighter, then TopFighter. A step with flag $01
; (attacks and the block) makes its fighter TopFighter, so the
; attacker or blocker is drawn over the other.
;-----------------------------------------------------------------------------
; Called from BoutOverFrame, CodeMessageFrame, DrawPauseFighters, GS3_BoutOver, WaitMessage
DrawFighters:
		move.b  #$2,(CurrentFighter).w                    ; $06492
		jsr     (DrawCurrentFighter).l                    ; $06498
		move.b  (TopFighter).w,d0                         ; $0649e
		andi.w  #$1,d0                                    ; $064a2
		eori.w  #$1,d0                                    ; $064a6
		move.b  d0,(CurrentFighter).w                     ; $064aa
		jsr     (DrawCurrentFighter).l                    ; $064ae
		move.b  (TopFighter).w,d0                         ; $064b4
		andi.w  #$1,d0                                    ; $064b8
		move.b  d0,(CurrentFighter).w                     ; $064bc
		jsr     (DrawCurrentFighter).l                    ; $064c0
		rts                                               ; $064c6

;-----------------------------------------------------------------------------
; DrawPauseFighters - pause mode: draw every fighter twice, the copy moved
; along (blue by $68, red by $44, white by $1E): the row of six.
;-----------------------------------------------------------------------------
; Called from GS6_PauseMode
DrawPauseFighters:
		jsr     (EraseSprites).l                          ; $064c8
		move.b  #$2,(CurrentFighter).w                    ; $064ce
		jsr     (DrawCurrentFighter).l                    ; $064d4
		addi.b  #$68,(FighterX+2).w                       ; $064da
		jsr     (DrawCurrentFighter).l                    ; $064e0
		subi.b  #$68,(FighterX+2).w                       ; $064e6
		move.b  #$1,(CurrentFighter).w                    ; $064ec
		jsr     (DrawCurrentFighter).l                    ; $064f2
		addi.b  #$44,(FighterX+1).w                       ; $064f8
		jsr     (DrawCurrentFighter).l                    ; $064fe
		subi.b  #$44,(FighterX+1).w                       ; $06504
		move.b  #$0,(CurrentFighter).w                    ; $0650a
		jsr     (DrawCurrentFighter).l                    ; $06510
		addi.b  #$1e,(FighterX).w                         ; $06516
		jsr     (DrawCurrentFighter).l                    ; $0651c
		subi.b  #$1e,(FighterX).w                         ; $06522
		jsr     (SlantShadows).l                          ; $06528
		rts                                               ; $0652e
		jsr     (EraseSprites).l                          ; $06530
		jsr     (DrawFighters).w                          ; $06536
		jsr     (SlantShadows).l                          ; $0653a
		jsr     (WaitFrame).l                             ; $06540
		rts                                               ; $06546

;-----------------------------------------------------------------------------
; BoutOverFrame - one frame after the bout: erase, draw, splay shadows,
; code message if any, wait for the frame.
;-----------------------------------------------------------------------------
; Called from GS3_BoutOver
BoutOverFrame:
		jsr     (EraseSprites).l                          ; $06548
		jsr     (DrawFighters).w                          ; $0654e
		jsr     (SlantShadows).l                          ; $06552
		tst.w   (CodeMsgTimer).w                          ; $06558
		beq.w   BoutOverFrame_Wait                        ; $0655c
		jsr     (ShowCodeMessage).w                       ; $06560
BoutOverFrame_Wait:
		jsr     (WaitFrame).l                             ; $06564
		rts                                               ; $0656a

;-----------------------------------------------------------------------------
; WaitMessage - keep drawing frames until MessageTimer runs out
;-----------------------------------------------------------------------------
; Called from CheckPauseKey, GS3_BoutOver, GS4_HallOfFame
WaitMessage:
		tst.w   (CodeMsgTimer).w                          ; $0656c
		beq.w   WaitMessage_Draw                          ; $06570
		jsr     (CodeMessageFrame).w                      ; $06574
		bra.w   WaitMessage_Check                         ; $06578
WaitMessage_Draw:
		jsr     (EraseSprites).l                          ; $0657c
		jsr     (DrawFighters).w                          ; $06582
		jsr     (UpdateJudge).l                           ; $06586
		jsr     (SlantShadows).l                          ; $0658c
		jsr     (WaitFrame).l                             ; $06592
WaitMessage_Check:
		tst.b   (MessageTimer).w                          ; $06598
		bne.b   WaitMessage                               ; $0659c
		rts                                               ; $0659e

;-----------------------------------------------------------------------------
; GameSpeedTable - VBlanks per game frame, minus 1, by GameSpeed.
;-----------------------------------------------------------------------------
GameSpeedTable:
		dc.b	$01,$03,$04,$05,$06,$07	; $065a0

;-----------------------------------------------------------------------------
; WaitFrame - frame pacing: wait until FramesElapsed (counted by the
; VBlank) passes GameSpeedTable[GameSpeed + MusicSlowFlag]: 2, 4, 5,
; 6, 7 or 8 VBlanks a game frame. Normal speed 2 = 5 VBlanks, 10
; frames a second on PAL. The F6-F10 speed keys change GameSpeed.
; Only the drawing runs at this rate; the VBlank work runs every
; frame. docs/DRAWING.md.
;-----------------------------------------------------------------------------
; Called from BallsFrame, BombsFrame, BombsSetup, BoutOverFrame, CodeMessageFrame, DrawPauseFighters (+5 more)
WaitFrame:
		clr.w   d2                                        ; $065a6
		move.b  (GameSpeed).w,d2                          ; $065a8
		add.b   (MusicSlowFlag).w,d2                      ; $065ac
		lea.l   (GameSpeedTable).w,a0                     ; $065b0
		clr.w   d1                                        ; $065b4
		move.b  (a0,d2.w),d1                              ; $065b6
		clr.w   d0                                        ; $065ba
		move.b  (FramesElapsed).w,d0                      ; $065bc
		cmp.w   d0,d1                                     ; $065c0  loop until FramesElapsed > the table entry
		bge.b   WaitFrame                                 ; $065c2

;-----------------------------------------------------------------------------
; SwapScreens - reached by falling through from WaitFrame: wait for
; raster lines $D2-$FA, then swap front and back screens, erase lists
; and collision masks (ScreenSetTable), redraw the status line and
; belt colours
;-----------------------------------------------------------------------------
; Called from StartGame
SwapScreens:
		addq.b  #$1,(FrameCount).w                        ; $065c4
		move.w  #$d2,d0                                   ; $065c8
		move.w  #$fa,d1                                   ; $065cc
		jsr     (WaitRaster).l                            ; $065d0
		clr.b   (FramesElapsed).w                         ; $065d6
		clr.w   (TitleDisplay).w                          ; $065da
		lea.l   (ScreenSetTable).l,a0                     ; $065de
		eori.b  #$4,(ScreenToggle).w                      ; $065e4  flip ScreenToggle between 0 and 4: picks the column of ScreenSetTable
		andi.b  #$4,(ScreenToggle).w                      ; $065ea
		clr.w   d0                                        ; $065f0
		move.b  (ScreenToggle).w,d0                       ; $065f2
		move.l  (a0,d0.w),(ScreenBack).w                  ; $065f6
		move.l  $8(a0,d0.w),(EraseList).w                 ; $065fc
		move.l  (EraseList).w,(EraseListWrite).w          ; $06602
		move.l  $10(a0,d0.w),(ScreenFront).w              ; $06608
		move.l  $18(a0,d0.w),(HitMaskFighters).l          ; $0660e
		move.l  $20(a0,d0.w),(HitMaskSprites).l           ; $06616
		move.l  $28(a0,d0.w),(HitMaskFightersNext).l      ; $0661e
		move.l  $30(a0,d0.w),(HitMaskSpritesNext).l       ; $06626
		jsr     (DrawStatusLine).l                        ; $0662e
		jsr     (SetBeltColours).l                        ; $06634
		rts                                               ; $0663a

;-----------------------------------------------------------------------------
; ScreenSetTable - the two screen sets, swapped by SwapScreens: two
; columns (ScreenToggle 0 or 4) of front screen, back screen, erase
; list, collision masks. docs/DRAWING.md.
;-----------------------------------------------------------------------------
ScreenSetTable:
		dc.l	$00078000		; $0663c
		dc.l	$00070000		; $06640
		dc.l	EraseListA		; $06644
		dc.l	EraseListB		; $06648
		dc.l	$00070000		; $0664c
		dc.l	$00078000		; $06650
		dc.l	MaskRam		; $06654
		dc.l	MaskRam+$2000 ; $06658
		dc.l	MaskRam+$4000 ; $0665c
		dc.l	MaskRam+$6000 ; $06660
		dc.l	MaskRam+$2000 ; $06664
		dc.l	MaskRam		; $06668
		dc.l	MaskRam+$6000 ; $0666c
		dc.l	MaskRam+$4000 ; $06670
