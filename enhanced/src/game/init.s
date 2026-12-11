; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Default high scores, Init, interrupt installation
; $016f2-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; DefaultHof - the initials of the 51 default hall of fame entries, 3
; letters each, read in order. Together they spell a hint about the
; keys and codes (docs/HALLOFFAME.md), then ADM ADM ...
;-----------------------------------------------------------------------------
DefaultHof:
		dc.b	"WHYNOTTRYPRESSINGTHEASTERISKKE"             ; $016f2
		dc.b	"YORTHETKEYFORTROUSERSTODROPORT"             ; $01710
		dc.b	"HESKEYFORSHADOWS<<<MOSTOFTHETW"             ; $0172e
		dc.b	"ENTYCODESAREFOURLETTERSLONGFOR"             ; $0174c
		dc.b	"EXAMPLETRYTYPINGFISH<ADMADMADM"             ; $0176a
		dc.b	"ADMADMADMADMADMADMADMADM"                   ; $01788

;-----------------------------------------------------------------------------
; Init - one-off start-up
; Supervisor mode, black palette, hardware init. WarmStartMagic ($1010202)
; skips the expensive set-up on a restart: vectors, filter off, mirrored
; fighters, second code block init, ST->Amiga picture conversion,
; interrupts, arena to both screens, default hall of fame.
;-----------------------------------------------------------------------------
Init:
		nop                                               ; $017a0
	; ENHANCED: the vector base and the caches, on whatever CPU this is. The boot
	; block's SuperState() means we are in supervisor mode here. Each movec below is
	; illegal on the CPUs that lack that register, and SkipIllegal (the illegal-
	; instruction vector, $10, for now) steps over it: so no CPU check is needed.
	; InstallExceptionVectors later points $10 at SoftRestart like the rest.
	;  - VBR back to 0 (68010+), so the vectors the game writes at $0-$FF (the trap
	;    #0 below, then the rest) are the ones the CPU uses, even if something
	;    before the game moved it to fast RAM. A 68000's are always at 0.
	;  - 68020/030: clear the instruction cache (the loader has just written the
	;    game where other code may have run) and keep it on; data cache off, so
	;    the CPU never reads stale chip RAM the blitter or disk DMA has written.
	;    A 68040/060 (bit 15 or 31 set in its CACR) is left as it is.
		move.l  #SkipIllegal,($10).w
		moveq   #0,d0
		dc.w    $4e7b,$0801                               ; movec d0,vbr (68010+)
		dc.w    $4e7a,$0002                               ; movec cacr,d0 (68020+; d0 stays 0 before)
		andi.l  #$80008000,d0
		bne.b   Init_CachesDone                           ; a 68040/060: leave its caches alone
		move.l  #$00000809,d0                             ; 68030 CD + CI + EI (a 68020 has only CI + EI)
		dc.w    $4e7b,$0002                               ; movec d0,cacr (68020+)
Init_CachesDone:
		clr.l   -(a7)                                     ; $017a2
		move.w  #$20,-(a7)                                ; $017a4
		movea.l #$500,a0                                  ; $017a8
		lea.l   InitSupervisor(pc),a0                     ; $017ae
		move.l  a0,$80.w                                  ; $017b2
		trap    #$0                                       ; $017b6

;-----------------------------------------------------------------------------
; InitSupervisor - trap #0 lands here, in supervisor mode: stack at
; $500, interrupts off, black palette, hardware off. A cold start
; (no WarmStartMagic) also installs the exception vectors, builds the
; mirrored fighters, starts the scenery, converts the pictures and
; installs the interrupts.
;-----------------------------------------------------------------------------
InitSupervisor:
		nop                                               ; $017b8
		movea.l #$500,a7                                  ; $017ba
		move.w  #$2700,sr                                 ; $017c0
		clr.b   (InVBlank).w                              ; $017c4
		movem.l (Palette).l,d0-d7                         ; $017c8
		movem.l d0-d7,(CUSTOM+COLOR00).l                  ; $017d0
		movem.l d0-d7,(PaletteWork).l                     ; $017d8
		jsr     (HardwareOff).l                           ; $017e0
	; ENHANCED: the AGA display registers to the values an OCS game expects. A boot
	; from the boot block leaves them like this already, but something run before
	; (a launcher, a demo) might not. Harmless on OCS and ECS, which ignore them.
		move.w  #$0000,(CUSTOM+$1fc).l                    ; FMODE: 16-bit fetches (AGA)
		move.w  #$0c00,(CUSTOM+BPLCON3).l                 ; BPLCON3: default playfield/sprite colour banks
		move.w  #$0011,(CUSTOM+$10c).l                    ; BPLCON4: no colour XOR, sprites from colour 16 (AGA)
		clr.b   (MusicSlowFlag).w                         ; $017e6
		cmpi.l  #$1010202,(WarmStartMagic).w              ; $017ea  already initialised? (survives a soft restart)
		beq.w   Init_WarmStart                            ; $017f2
		move.l  #$1010202,(WarmStartMagic).w              ; $017f6
		jsr     (InstallExceptionVectors).w               ; $017fe
		bset.b  #$1,(CIAA+CIAPRA).l                       ; $01802
		nop                                               ; $0180a
		nop                                               ; $0180c
		nop                                               ; $0180e
		jsr     (BuildMirroredFighters).l                 ; $01810
		jsr     (SceneryInit).l                           ; $01816
		jsr     (ConvertPictures).l                       ; $0181c
		jsr     (ClearShadowStripPicture).l               ; $01822
		jsr     (InstallInterrupts).l                     ; $01828
		lea.l   (CUSTOM+COLOR00).l,a0                     ; $0182e
		move.w  #$f,d1                                    ; $01834
InitSupervisor_Loop:
		clr.w   (a0)+                                     ; $01838
		dbra    d1,InitSupervisor_Loop                    ; $0183a
		jsr     (CopyArenaToScreens).l                    ; $0183e
		clr.w   d2                                        ; $01844
		clr.w   d1                                        ; $01846
		clr.w   d0                                        ; $01848
		clr.b   (ScratchA).w                              ; $0184a
		lea.l   (DefaultHof).w,a0                         ; $0184e
		lea.l   (HofInitial1).w,a1                        ; $01852
InitSupervisor_Loop2:
		move.b  (a0,d1.w),d0                              ; $01856
		subi.b  #$30,d0                                   ; $0185a
		move.b  d0,(a1,d2.w)                              ; $0185e
		move.b  $1(a0,d1.w),d0                            ; $01862
		subi.b  #$30,d0                                   ; $01866
		move.b  d0,$33(a1,d2.w)                           ; $0186a
		move.b  $2(a0,d1.w),d0                            ; $0186e
		subi.b  #$30,d0                                   ; $01872
		move.b  d0,$66(a1,d2.w)                           ; $01876
		lea.l   (HofNewFlag).w,a2                         ; $0187a
		clr.b   (a2,d2.w)                                 ; $0187e
		lea.l   (HofScoreHigh).w,a2                       ; $01882
		clr.b   (a2,d2.w)                                 ; $01886
		lea.l   (HofScoreLow).w,a2                        ; $0188a
		move.b  (ScratchA).w,(a2,d2.w)                    ; $0188e
		move.b  (ScratchA).w,d0                           ; $01894
		move.w  #$1,d3                                    ; $01898
		sbcd.b  d3,d0                                     ; $0189c
		move.b  d0,(ScratchA).w                           ; $0189e
		addq.b  #$3,d1                                    ; $018a2
		addq.b  #$1,d2                                    ; $018a4
		cmpi.b  #$33,d2                                   ; $018a6
		blt.b   InitSupervisor_Loop2                      ; $018aa
		clr.b   (HofScoreLow).w                           ; $018ac
		move.b  #$1,(HofScoreHigh).w                      ; $018b0
		jsr     (HofLoadSaved).l                          ; ENHANCED: the table saved on the disk, if there is one
		move.b  #$1,(SfxEnabled).w                        ; $018b6
		move.b  #$1,(MusicEnabled).w                      ; $018bc
Init_WarmStart:
		clr.b   (HumanControlled).w                       ; $018c2
		clr.b   (HumanControlled+1).w                     ; $018c6
		clr.b   (HumanControlled+2).w                     ; $018ca
		move.b  #$2,(GameSpeed).w                         ; $018ce
		clr.b   (RippleColour).w                          ; $018d4
		move.w  #$333,(ShadowColour).w                    ; $018d8
		clr.w   (RudeCount).w                             ; $018de
		clr.w   (TitleGerman).w                           ; $018e2
		clr.b   (JudgeRobe).w                             ; $018e6
		clr.w   (Language).w                              ; $018ea
		move.w  #$ffff,(TextPlaneMask).w                  ; $018ee
		clr.l   (EraseListA).l                            ; $018f4
		clr.w   (EraseListA+4).l                          ; $018fa
		clr.l   (EraseListB).l                            ; $01900
		clr.w   (EraseListB+4).l                          ; $01906
		move.l  #$78000,(VBlankScreen).w                  ; $0190c
		move.l  #SoftRestart,(PausedPC).w                 ; $01914
		jsr     (ClearGameVariables).l                    ; $0191c
		jsr     (MusicOn).w                               ; $01922
		move.b  #$8,(GameState).w                         ; $01926
		jsr     (StartDisplay).l                          ; $0192c
		jmp     (StartAttract).w                          ; $01932

;-----------------------------------------------------------------------------
; InstallInterrupts - disable and clear all interrupts; level 3 =
; Level3Interrupt, level 4 = AudioInterrupt, the rest AckInterrupt.
;-----------------------------------------------------------------------------
; Called from InitSupervisor
InstallInterrupts:
		move.w  #$7fff,(CUSTOM+INTENA).l                  ; $01936
		move.w  #$7fff,(CUSTOM+INTREQ).l                  ; $0193e
		move.l  #Level3Interrupt,$6c.w                    ; $01946
		move.l  #AckInterrupt,$78.w                       ; $0194e
		move.l  #AckInterrupt,$64.w                       ; $01956
		move.l  #AckInterrupt,$68.w                       ; $0195e
		move.l  #AckInterrupt,$74.w                       ; $01966
		move.l  #AudioInterrupt,$70.w                     ; $0196e
		move.l  #AckInterrupt,$7c.w                       ; $01976
		rts                                               ; $0197e
IntEnaCopy:
		dc.w	$0000                                        ; $01980
IntReqCopy:
		dc.w	$0000                                        ; $01982

;-----------------------------------------------------------------------------
; Level3Interrupt - dispatch COPER -> CopperInterrupt, VERTB -> VBlank
;-----------------------------------------------------------------------------
Level3Interrupt:
		move.w  (CUSTOM+INTREQR).l,(IntEnaCopy).w         ; $01984
		move.w  (CUSTOM+INTENAR).l,(IntReqCopy).w         ; $0198c
		andi.w  #$10,(CUSTOM+INTREQR).l                   ; $01994
		bne.w   CopperInterrupt                           ; $0199c
		andi.w  #$20,(CUSTOM+INTREQR).l                   ; $019a0
		bne.w   VBlank                                    ; $019a8
		move.w  (CUSTOM+INTREQR).l,(CUSTOM+INTREQ).l      ; $019ac
		rte                                               ; $019b6

;-----------------------------------------------------------------------------
; AckInterrupt - acknowledge whatever interrupt is pending (INTREQR
; written back to INTREQ) and return.
;-----------------------------------------------------------------------------
AckInterrupt:
		move.w  (CUSTOM+INTREQR).l,(CUSTOM+INTREQ).l      ; $019b8
		rte                                               ; $019c2

;-----------------------------------------------------------------------------
; StartDisplay - with interrupts off: reset sound, filter and frame
; counters, black palette, wait for the top of the screen, set the
; bitplanes and copper list (InitDisplay) and switch on DMA and the
; interrupts
;-----------------------------------------------------------------------------
; Called from InitSupervisor
StartDisplay:
		move.w  #$2700,sr                                 ; $019c4
		jsr     (SfxReset).w                              ; $019c8
		bset.b  #$1,(CIAA+CIAPRA).l                       ; $019cc
		clr.w   (FilterOff).w                             ; $019d4
		clr.b   (FrameCounter).w                          ; $019d8
		clr.b   (FramesElapsed).w                         ; $019dc
		clr.w   (TitleGerman).w                           ; $019e0
		clr.w   (Unused062C).w                            ; $019e4
		movem.l (Palette).l,d0-d7                         ; $019e8
		movem.l d0-d7,(CUSTOM+COLOR00).l                  ; $019f0
		move.l  #$78000,(ScreenFront).w                   ; $019f8
		move.w  #$2,d0                                    ; $01a00
		move.w  #$a,d1                                    ; $01a04
		jsr     (WaitRaster).l                            ; $01a08
		jsr     (SetBitplanePointers).w                   ; $01a0e
		jsr     (InitDisplay).w                           ; $01a12
		move.w  #$8380,(CUSTOM+DMACON).l                  ; $01a16
		move.w  #$c030,(CUSTOM+INTENA).l                  ; $01a1e
		move.w  #$2000,sr                                 ; $01a26
		rts                                               ; $01a2a

;-----------------------------------------------------------------------------
; HardwareOff - disable all interrupts, clear requests, stop all DMA
;-----------------------------------------------------------------------------
; Called from InitSupervisor
HardwareOff:
		nop                                               ; $01a2c
		move.w  #$7fff,(CUSTOM+INTENA).l                  ; $01a2e
		move.w  #$7fff,(CUSTOM+INTREQ).l                  ; $01a36
		move.w  #$7fff,(CUSTOM+DMACON).l                  ; $01a3e
		rts                                               ; $01a46
