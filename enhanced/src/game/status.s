; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; The status line: round, clock, speed, player icons
; $06ad8-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; DrawStatusLine - the top line of the score panel: "LV" and the
; level (RoundNumber), "TIME=" (or "DEMO" with no players, or a
; flashing "PAUSE" in pause mode) and the clock, which flashes in the
; last 6 seconds. Characters through DrawPanelChar in PanelColour.
;-----------------------------------------------------------------------------
; Called from ClearGameVariables, SwapScreens
DrawStatusLine:
		nop                                               ; $06ad8
		jsr     (DrawLevel).l                             ; $06ada
		jsr     (DrawTimeLabel).l                         ; $06ae0
		jsr     (DrawClock).l                             ; $06ae6
		rts                                               ; $06aec

;-----------------------------------------------------------------------------
; DrawLevel - status line: "LV" and the round number (BCD).
;-----------------------------------------------------------------------------
; Called from DrawStatusLine
DrawLevel:
		move.w  #$1c,d1                                   ; $06aee
		move.w  #$1c,d0                                   ; $06af2
		move.b  #$c,(PanelColour).w                       ; $06af6
		jsr     (DrawPanelChar).l                         ; $06afc
		addq.b  #$1,d1                                    ; $06b02
		move.w  #$26,d0                                   ; $06b04
		jsr     (DrawPanelChar).l                         ; $06b08
		move.w  #$44,d1                                   ; $06b0e
		move.b  (RoundNumber).w,d0                        ; $06b12
		lsr.w   #$4,d0                                    ; $06b16
		jsr     (DrawPanelChar).l                         ; $06b18
		addq.w  #$1,d1                                    ; $06b1e
		move.b  (RoundNumber).w,d0                        ; $06b20
		andi.w  #$f,d0                                    ; $06b24
		jsr     (DrawPanelChar).l                         ; $06b28
		rts                                               ; $06b2e

;-----------------------------------------------------------------------------
; PauseColours - colours of the flashing "PAUSE".
;-----------------------------------------------------------------------------
PauseColours:
		dc.b	$0f,$05	; $06b30
TextPause:
		dc.b	"PAUSE"                                      ; $06b32
TextDemo:
		dc.b	"DEMO "                                      ; $06b37
TextTime:
		dc.b	"TIME=",$00                                  ; $06b3c

;-----------------------------------------------------------------------------
; DrawTimeLabel - status line: "TIME=" (German text if set), "DEMO"
; in colour 3 when no one is playing, or "PAUSE" flashing 15/5
; every 16 frames in pause mode.
;-----------------------------------------------------------------------------
; Called from DrawStatusLine
DrawTimeLabel:
		cmpi.b  #$6,(GameState).w                         ; $06b42
		beq.w   DrawTimeLabel_Pause                       ; $06b48
		lea.l   (TextTime).w,a0                           ; $06b4c
		tst.w   (Language).w                              ; $06b50
		beq.w   DrawTimeLabel_Colour                      ; $06b54
		lea.l   (TextTimeGerman).l,a0                     ; $06b58
DrawTimeLabel_Colour:
		move.b  #$6,(PanelColour).w                       ; $06b5e
		move.b  (HumanControlled).w,d0                    ; $06b64
		or.b    (HumanControlled+1).w,d0                  ; $06b68
		bne.w   DrawTimeLabel_Demo                        ; $06b6c
		lea.l   (TextDemo).w,a0                           ; $06b70
		move.b  #$3,(PanelColour).w                       ; $06b74
DrawTimeLabel_Demo:
		move.w  #$20,d1                                   ; $06b7a
		bra.b   DrawTimeLabel_Draw                        ; $06b7e
DrawTimeLabel_Pause:
		move.b  (FrameCounter).w,d0                       ; $06b80
		lsr.w   #$4,d0                                    ; $06b84
		andi.w  #$1,d0                                    ; $06b86
		lea.l   (PauseColours).w,a0                       ; $06b8a
		move.b  (a0,d0.w),(PanelColour).w                 ; $06b8e
		move.w  #$20,d1                                   ; $06b94
		lea.l   (TextPause).w,a0                          ; $06b98
DrawTimeLabel_Draw:
		clr.w   d2                                        ; $06b9c
DrawTimeLabel_Loop:
		move.b  (a0,d2.w),d0                              ; $06b9e
		subi.w  #$30,d0                                   ; $06ba2
		jsr     (DrawPanelChar).l                         ; $06ba6
		addq.w  #$1,d1                                    ; $06bac
		addq.w  #$1,d2                                    ; $06bae
		cmpi.w  #$5,d2                                    ; $06bb0
		blt.b   DrawTimeLabel_Loop                        ; $06bb4
		rts                                               ; $06bb6

;-----------------------------------------------------------------------------
; ClockWarnColours - colours of the flashing clock under 6 seconds.
;-----------------------------------------------------------------------------
ClockWarnColours:
		dc.b	$01,$07	; $06bb8

;-----------------------------------------------------------------------------
; DrawClock - status line: RoundClock (BCD); in the fight under 6 it
; flashes colours 1/7.
;-----------------------------------------------------------------------------
; Called from DrawStatusLine, GS3_BoutOver
DrawClock:
		move.b  #$6,(PanelColour).w                       ; $06bba
		cmpi.b  #$1,(GameState).w                         ; $06bc0
		bne.w   DrawClock_Digits                          ; $06bc6
		cmpi.b  #$6,(RoundClock).w                        ; $06bca
		bge.w   DrawClock_Digits                          ; $06bd0
		move.b  (FrameCount).w,d0                         ; $06bd4
		lsr.w   #$2,d0                                    ; $06bd8
		andi.w  #$1,d0                                    ; $06bda
		lea.l   (ClockWarnColours).w,a0                   ; $06bde
		move.b  (a0,d0.w),(PanelColour).w                 ; $06be2
DrawClock_Digits:
		move.w  #$26,d1                                   ; $06be8
		move.b  (RoundClock).w,d0                         ; $06bec
		lsr.w   #$4,d0                                    ; $06bf0
		andi.w  #$f,d0                                    ; $06bf2
		jsr     (DrawPanelChar).l                         ; $06bf6
		move.b  (RoundClock).w,d0                         ; $06bfc
		andi.w  #$f,d0                                    ; $06c00
		addq.w  #$1,d1                                    ; $06c04
		jsr     (DrawPanelChar).l                         ; $06c06
		rts                                               ; $06c0c

;-----------------------------------------------------------------------------
; SpeedNameSprites - the speed label pictures (BORING ... TURBO).
;-----------------------------------------------------------------------------
SpeedNameSprites:
		dc.l	SpriteSheetPicture+$6a48		; $06c0e
		dc.l	SpriteSheetPicture+$6a44		; $06c12
		dc.l	SpriteSheetPicture+$672c		; $06c16
		dc.l	SpriteSheetPicture+$6724		; $06c1a
		dc.l	SpriteSheetPicture+$6728		; $06c1e

;-----------------------------------------------------------------------------
; DrawSpeedName - "BORING" ... "TURBO" for GameSpeed (SpeedNameSprites);
; DrawSpeedLabel draws "SPEED =" in front of it
;-----------------------------------------------------------------------------
; Called from ClearGameVariables, KeyCommands
DrawSpeedName:
		clr.w   d0                                        ; $06c22
		move.b  (GameSpeed).w,d0                          ; $06c24
		clr.w   d1                                        ; $06c28
		move.b  (MusicSlowFlag).w,d1                      ; $06c2a
		sub.w   d1,d0                                     ; $06c2e
		lsl.w   #$2,d0                                    ; $06c30
		lea.l   (SpeedNameSprites).w,a0                   ; $06c32
		movea.l (a0,d0.w),a0                              ; $06c36
		move.w  #$a0,d1                                   ; $06c3a
		bra.w   DrawSpeedLabel_Draw                       ; $06c3e

;-----------------------------------------------------------------------------
; DrawSpeedLabel - the speed label sprite (two halves) on both screens.
;-----------------------------------------------------------------------------
; Called from ClearGameVariables
DrawSpeedLabel:
		movea.l #SpriteSheetPicture+$6720,a0              ; $06c42
		move.w  #$90,d1                                   ; $06c48
DrawSpeedLabel_Draw:
		move.w  #$a,d2                                    ; $06c4c
		move.w  #$0,d0                                    ; $06c50
		move.w  #$5,d6                                    ; $06c54
		movea.l #$78000,a1                                ; $06c58
		suba.l  a5,a5                                     ; $06c5e
		jsr     (DrawSpriteW).l                           ; $06c60
		movea.l #$70000,a1                                ; $06c66
		jsr     (DrawSpriteW).l                           ; $06c6c
		addq.w  #$8,d1                                    ; $06c72
		lea.l   $2(a0),a0                                 ; $06c74
		jsr     (DrawSpriteW).l                           ; $06c78
		movea.l #$78000,a1                                ; $06c7e
		jsr     (DrawSpriteW).l                           ; $06c84
		rts                                               ; $06c8a

;-----------------------------------------------------------------------------
; FlashPlayerIcons - from VBlank: while PlayerIconFlash runs (30
; frames from the start of a bout) each player's fist icon in the
; panel flashes (DrawIconLit / DrawIconPlain)
;-----------------------------------------------------------------------------
; Called from VBlank
FlashPlayerIcons:
		moveq   #1,d2                                     ; $06c8c
FlashPlayerIcons_Next:
		lea.l   (HumanControlled).w,a0                    ; $06c8e
		tst.b   (a0,d2.w)                                 ; $06c92
		beq.w   FlashPlayerIcons_Skip                     ; $06c96
		lea.l   (PlayerIconFlash).w,a0                    ; $06c9a
		tst.b   (a0,d2.w)                                 ; $06c9e
		beq.w   FlashPlayerIcons_Skip                     ; $06ca2
		subq.b  #$1,(a0,d2.w)                             ; $06ca6
		btst.b  #$2,(a0,d2.w)                             ; $06caa
		bne.w   FlashPlayerIcons_Plain                    ; $06cb0
		jsr     (DrawIconLit).l                           ; $06cb4
		bra.b   FlashPlayerIcons_Skip                     ; $06cba
FlashPlayerIcons_Plain:
		jsr     (DrawIconPlain).l                         ; $06cbc
FlashPlayerIcons_Skip:
		dbra    d2,FlashPlayerIcons_Next                  ; $06cc2
		rts                                               ; $06cc6

;-----------------------------------------------------------------------------
; PlayerIconTable - per player: screen offsets and pictures of the icons.
;-----------------------------------------------------------------------------
PlayerIconTable:
		dc.l	$00000028		; $06cc8
		dc.l	$00000050		; $06ccc
		dc.l	SpriteSheetPicture+$5f12		; $06cd0
		dc.l	SpriteSheetPicture+$5f14		; $06cd4
		dc.l	SpriteSheetPicture+$5f16		; $06cd8
		dc.l	SpriteSheetPicture+$5f16		; $06cdc

;-----------------------------------------------------------------------------
; DrawIconLit - player icon d2, lit picture, on both screens.
;-----------------------------------------------------------------------------
; Called from FlashPlayerIcons
DrawIconLit:
		move.l  d2,-(a7)                                  ; $06ce0
		lea.l   (PlayerIconTable).w,a1                    ; $06ce2
		lsl.w   #$2,d2                                    ; $06ce6
		movea.l $8(a1,d2.w),a0                            ; $06ce8
		bra.b   DrawIconPlain_Draw                        ; $06cec

;-----------------------------------------------------------------------------
; DrawIconPlain - player icon d2, plain picture, on both screens.
;-----------------------------------------------------------------------------
; Called from FlashPlayerIcons, GS3_BoutOver, GS4_HallOfFame, ResetBout
DrawIconPlain:
		move.l  d2,-(a7)                                  ; $06cee
		lea.l   (PlayerIconTable).w,a1                    ; $06cf0
		lsl.w   #$2,d2                                    ; $06cf4
		movea.l $10(a1,d2.w),a0                           ; $06cf6
DrawIconPlain_Draw:
		move.l  (a1,d2.w),d1                              ; $06cfa
		clr.w   d0                                        ; $06cfe
		clr.w   d2                                        ; $06d00
		move.w  #$f,d6                                    ; $06d02
		movea.l #$78000,a1                                ; $06d06
		suba.l  a5,a5                                     ; $06d0c
		jsr     (DrawSpriteW).l                           ; $06d0e
		movea.l #$70000,a1                                ; $06d14
		jsr     (DrawSpriteW).l                           ; $06d1a
		move.l  (a7)+,d2                                  ; $06d20
		rts                                               ; $06d22
