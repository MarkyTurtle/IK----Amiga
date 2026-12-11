; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Start, soft restart, exception vectors, main loop
; $00ac0-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; Start
; Clears a flag and goes to Init. SoftRestart ($ad4) is where every
; CPU exception lands (see InstallExceptionVectors): it restarts the game.
;-----------------------------------------------------------------------------
Start:
		clr.l   (WarmStartMagic).w                        ; $00ac0
		jmp     (Init).l                                  ; $00ac4

;-----------------------------------------------------------------------------
; StartAttract - run the title and attract sequence, then the main
; loop.
;-----------------------------------------------------------------------------
StartAttract:
		jsr     (GS8_Attract).l                           ; $00aca
		bra.w   SoftRestart_Go                            ; $00ad0

;-----------------------------------------------------------------------------
; SoftRestart - every CPU exception (InstallExceptionVectors) lands
; here: from attract mode put the arena back on both screens; then
; GameState 0, speed 2, a new game (StartGame), sound $0F, and back
; into MainLoop. The stack is not reset.
;-----------------------------------------------------------------------------
SoftRestart:
		cmpi.b  #$8,(GameState).w                         ; $00ad4
		bne.w   SoftRestart_Reset                         ; $00ada
		move.w  #$1,(TitleDisplay).w                      ; $00ade
		jsr     (CopyArenaToScreens).l                    ; $00ae4
SoftRestart_Reset:
		move.b  #$0,(GameState).w                         ; $00aea
		clr.b   (KeyDelay).w                              ; $00af0
		clr.b   (FrameCounter).w                          ; $00af4
		move.b  #$2,(GameSpeed).w                         ; $00af8
		jsr     (StartGame).l                             ; $00afe
		move.w  #$f,d1                                    ; $00b04
		jsr     (PlaySfx).l                               ; $00b08
SoftRestart_Go:
		nop                                               ; $00b0e
		jmp     (MainLoop).l                              ; $00b10

;-----------------------------------------------------------------------------
; InstallExceptionVectors - vectors $08-$3C (bus error up to the
; uninitialised interrupt) all go to SoftRestart: a crash restarts the game.
;-----------------------------------------------------------------------------
; Called from InitSupervisor
InstallExceptionVectors:
		movem.l d7/a0-a1,-(a7)                            ; $00b16
		move.w  #$d,d7                                    ; $00b1a
		lea.l   $8.w,a0                                   ; $00b1e
InstallExceptionVectors_Loop:
		move.l  #SoftRestart,(a0)+                        ; $00b22
		dbra    d7,InstallExceptionVectors_Loop           ; $00b28
		movem.l (a7)+,d7/a0-a1                            ; $00b2c
		rts                                               ; $00b30
		dc.b	$4e,$71,$4e,$75,$4e,$75	; $00b32  nop, rts, rts: never reached

; ENHANCED: Init's movecs land here on a CPU without that register: skip the
; 4-byte instruction (the PC is at 2(a7) in a 68000 frame and a 68010+ one)
SkipIllegal:
		addq.l  #$4,$2(a7)
		rte

;-----------------------------------------------------------------------------
; MainLoop - foreground dispatcher on GameState ($678)
;   1 GS1_Fight        a fight between the three karateka
;   3 GS3_BoutOver     rank the fighters when a bout ends
;   4 GS4_HallOfFame   high-score table / name entry
;   5 GS5_BonusBalls   bonus round: deflect bouncing balls with the shield
;   6 GS6_PauseMode    pause (space bar): the fighters do a kata
;   7 GS7_BonusBombs   bonus round: kick the bombs away
;   8 GS8_Attract      title sequence and attract mode
; States 4, 5 and 7 are followed by ResetBout. Most per-frame work
; (display, sound, input, clock) happens in the VBlank interrupt.
;-----------------------------------------------------------------------------
MainLoop:
		move.w  #$0,(RecordFighterMask).l                 ; $00b38
		move.w  #$0,(RecordSpriteMask).l                  ; $00b40
		clr.w   d0                                        ; $00b48
		move.b  (GameState).w,d0                          ; $00b4a
		cmpi.b  #$1,d0                                    ; $00b4e
		bne.w   MainLoop_State3                           ; $00b52
		jsr     (GS1_Fight).l                             ; $00b56
		jmp     (MainLoop_Next).l                         ; $00b5c
MainLoop_State3:
		cmpi.b  #$3,d0                                    ; $00b62
		bne.w   MainLoop_State6                           ; $00b66
		jsr     (GS3_BoutOver).l                          ; $00b6a
		jmp     (MainLoop_Next).l                         ; $00b70
MainLoop_State6:
		cmpi.b  #$6,d0                                    ; $00b76
		bne.w   MainLoop_State4                           ; $00b7a
		jsr     (GS6_PauseMode).l                         ; $00b7e
		bra.b   MainLoop_Next                             ; $00b84
MainLoop_State4:
		cmpi.b  #$4,d0                                    ; $00b86
		bne.w   MainLoop_State5                           ; $00b8a
		jsr     (GS4_HallOfFame).l                        ; $00b8e
		jsr     (ResetBout).l                             ; $00b94
		bra.b   MainLoop_Next                             ; $00b9a
MainLoop_State5:
		cmpi.b  #$5,d0                                    ; $00b9c
		bne.w   MainLoop_State7                           ; $00ba0
		jsr     (GS5_BonusBalls).l                        ; $00ba4
		addq.b  #$1,(BallsRoundCount).w                   ; $00baa
		andi.b  #$7,(BallsRoundCount).w                   ; $00bae
		jsr     (ResetBout).l                             ; $00bb4
		bra.b   MainLoop_Next                             ; $00bba
MainLoop_State7:
		cmpi.b  #$7,d0                                    ; $00bbc
		bne.b   MainLoop_State8                           ; $00bc0
		jsr     (GS7_BonusBombs).l                        ; $00bc2
		addq.b  #$1,(BombsRoundCount).w                   ; $00bc8
		andi.b  #$7,(BombsRoundCount).w                   ; $00bcc
		jsr     (ResetBout).l                             ; $00bd2
		bra.b   MainLoop_Next                             ; $00bd8
MainLoop_State8:
		cmpi.b  #$8,d0                                    ; $00bda
		bne.b   MainLoop_Other                            ; $00bde
MainLoop_Attract:
		jsr     (GS8_Attract).l                           ; $00be0
		bra.w   MainLoop_Next                             ; $00be6
MainLoop_Other:
		nop                                               ; $00bea
MainLoop_Next:
		jmp     (MainLoop).w                              ; $00bec
