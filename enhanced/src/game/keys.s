; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Keyboard commands and code words
; $06674-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; SpeedKeys - the F6-F10 game key codes for speeds 0-4.
;-----------------------------------------------------------------------------
SpeedKeys:
		dc.b	"@ABCD",$00                                  ; $06674

;-----------------------------------------------------------------------------
; KeyCommands - from VBlank: act on the keyboard (see docs/KEYS.md)
; LastKey holds the last four keys as PC/ST scan codes (KeyMap
; converts Amiga codes); a key press shifts them along, its release
; sets bit 7 of the newest. PackLastKeys makes LastKeys4 = the four
; as a long, first typed in the top byte, so a typed word is
; matched while its last letter is still held.
; Words: FREZ pause, FAST music x4 (while T held), FILT filter, PAC/FISH/BIRD/PERI
; background gags, TITL restart, GERM/UK language, and 20 CodeWords
; that show a message (two rude words: "TUT TUT", a second time
; restarts the game). Keys: F1/F2 start, F3 music, F4 sfx, F6-F10
; speed, S shadow colour, * or 8 ripple colour, +/- music volume,
; J judge's robe, B shield (balls round), P pause-mode sounds, HELP
; belt status.
;-----------------------------------------------------------------------------
; Called from VBlank
KeyCommands:
		cmpi.b  #$5,(GameState).w                         ; $0667a
		beq.w   KeyCommands_Bombs                         ; $06680
		cmpi.b  #$7,(GameState).w                         ; $06684
		bne.w   KeyCommands_Read                          ; $0668a
KeyCommands_Bombs:
		btst.b  #$0,(FrameCounter).w                      ; $0668e
		beq.w   KeyCommands_Exit                          ; $06694
KeyCommands_Read:
		lea.l   (LastKey).w,a1                            ; $06698
		jsr     (PackLastKeys).l                          ; $0669c
		tst.w   (PauseFlag).w                             ; $066a2
		beq.w   KeyCommands_TryFreeze                     ; $066a6
		tst.b   (a1)                                      ; $066aa
		beq.w   KeyCommands_Exit                          ; $066ac
		clr.w   (PauseFlag).w                             ; $066b0
		bra.w   KeyCommands_Done                          ; $066b4
KeyCommands_TryFreeze:
		cmpi.l  #$a19392ac,(LastKeys4).w                  ; $066b8  typed "FREZ" (scan codes)
		bne.w   KeyCommands_Speed                         ; $066c0
		move.w  #$1,(PauseFlag).w                         ; $066c4
		bra.w   KeyCommands_Done                          ; $066ca
KeyCommands_Speed:
		clr.w   d0                                        ; $066ce
		cmpi.b  #$3,(KeyDelay).w                          ; $066d0
		bge.w   KeyCommands_SpeedKeys                     ; $066d6
		addq.b  #$1,(KeyDelay).w                          ; $066da
		jmp     (KeyCommands_Exit).l                      ; $066de
; unreachable leftover code: cmpi.b #$19,($608).w / blt.w / bra.w
		dc.b	$0c,$38,$00,$19,$06,$08,$6d,$00,$03,$5e,$60,$00,$03,$3e	; $066e4
KeyCommands_SpeedKeys:
		cmpi.b  #$5,(GameState).w                         ; $066f2
		beq.w   KeyCommands_Ripple                        ; $066f8
		cmpi.b  #$7,(GameState).w                         ; $066fc
		beq.w   KeyCommands_Ripple                        ; $06702
		cmpi.b  #$8,(GameState).w                         ; $06706
		beq.w   KeyCommands_Ripple                        ; $0670c
		move.w  #$4,d2                                    ; $06710
		lea.l   (SpeedKeys).w,a0                          ; $06714
		move.b  (a1),d0                                   ; $06718
KeyCommands_Loop:
		cmp.b   (a0,d2.w),d0                              ; $0671a
		beq.w   KeyCommands_SetSpeed                      ; $0671e
		dbra    d2,KeyCommands_Loop                       ; $06722
		jmp     (KeyCommands_Ripple).l                    ; $06726
KeyCommands_SetSpeed:
		move.b  d2,(GameSpeed).w                          ; $0672c
		jsr     (DrawSpeedName).l                         ; $06730
		bra.w   KeyCommands_Done                          ; $06736
KeyCommands_Ripple:
		cmpi.b  #$66,(a1)                                 ; $0673a  key keypad *
		bne.w   KeyCommands_TryFast                       ; $0673e
KeyCommands_RippleStep:
		addq.b  #$2,(RippleColour).w                      ; $06742
		andi.b  #$6,(RippleColour).w                      ; $06746
		bra.w   KeyCommands_Done                          ; $0674c
KeyCommands_TryFast:
		cmpi.b  #$9,(a1)                                  ; $06750  key 8
		beq.b   KeyCommands_RippleStep                    ; $06754
		cmpi.l  #$a19e9f14,(LastKeys4).w                  ; $06756  typed "FAST" (scan codes)
		bne.w   KeyCommands_TryFilter                     ; $0675e
		jsr     (MusicTick).w                             ; $06762
		jsr     (MusicTick).w                             ; $06766
		jsr     (MusicTick).w                             ; $0676a
KeyCommands_TryFilter:
		cmpi.l  #$a197a614,(LastKeys4).w                  ; $0676e  typed "FILT" (scan codes)
		bne.w   KeyCommands_TryPac                        ; $06776
		tst.w   (FilterOff).w                             ; $0677a
		beq.w   KeyCommands_FilterOff                     ; $0677e
		clr.w   (FilterOff).w                             ; $06782
		bset.b  #$1,(CIAA+CIAPRA).l                       ; $06786
		bra.w   KeyCommands_Done                          ; $0678e
KeyCommands_FilterOff:
		move.w  #$1,(FilterOff).w                         ; $06792
		bclr.b  #$1,(CIAA+CIAPRA).l                       ; $06798
		bra.w   KeyCommands_Done                          ; $067a0
KeyCommands_TryPac:
		move.l  (LastKeys4).w,d0                          ; $067a4
		andi.l  #$ffffff,d0                               ; $067a8
		cmpi.l  #$999e2e,d0                               ; $067ae  typed "PAC" (scan codes)
		bne.w   KeyCommands_TryFish                       ; $067b4
		move.w  #$ffff,(GagPac).l                         ; $067b8
		bra.w   KeyCommands_Done                          ; $067c0
KeyCommands_TryFish:
		cmpi.l  #$a1979f23,(LastKeys4).w                  ; $067c4  typed "FISH" (scan codes)
		bne.w   KeyCommands_TryBird                       ; $067cc
		move.w  #$ffff,(GagFish).l                        ; $067d0
		bra.w   KeyCommands_Done                          ; $067d8
KeyCommands_TryBird:
		cmpi.l  #$b0979320,(LastKeys4).w                  ; $067dc  typed "BIRD" (scan codes)
		bne.w   KeyCommands_TryPeri                       ; $067e4
		move.w  #$ffff,(GagBird).l                        ; $067e8
		bra.w   KeyCommands_Done                          ; $067f0
KeyCommands_TryPeri:
		cmpi.l  #$99929397,(LastKeys4).w                  ; $067f4  typed "PERI" (scan codes)
		bne.w   KeyCommands_TryTitle                      ; $067fc
		move.w  #$ffff,(GagPeri).l                        ; $06800
		bra.w   KeyCommands_Done                          ; $06808
KeyCommands_TryTitle:
		cmpi.l  #$94979426,(LastKeys4).w                  ; $0680c  typed "TITL" (scan codes)
		beq.w   Init                                      ; $06814
		cmpi.b  #$1f,(a1)                                 ; $06818  key S
		bne.w   KeyCommands_TryVolUp                      ; $0681c
		move.l  #$4440333,d0                              ; $06820
		move.w  (ShadowColour).w,d1                       ; $06826
		cmp.w   d0,d1                                     ; $0682a
		bne.b   KeyCommands_SetShadow                     ; $0682c
		swap    d0                                        ; $0682e
KeyCommands_SetShadow:
		move.w  d0,(ShadowColour).w                       ; $06830
		bra.w   KeyCommands_Done                          ; $06834
KeyCommands_TryVolUp:
		cmpi.b  #$d,(a1)                                  ; $06838  key =
		beq.w   KeyCommands_VolUp                         ; $0683c
		cmpi.b  #$4e,(a1)                                 ; $06840  key keypad +
		bne.w   KeyCommands_TryVolDown                    ; $06844
KeyCommands_VolUp:
		cmpi.w  #$f,(MusicVolume).w                       ; $06848
		beq.w   KeyCommands_TryGerman                     ; $0684e
		addq.w  #$1,(MusicVolume).w                       ; $06852
		bra.w   KeyCommands_Done                          ; $06856
KeyCommands_TryVolDown:
		cmpi.b  #$c,(a1)                                  ; $0685a  key -
		beq.w   KeyCommands_VolDown                       ; $0685e
		cmpi.b  #$4a,(a1)                                 ; $06862  key keypad -
		bne.w   KeyCommands_TryGerman                     ; $06866
KeyCommands_VolDown:
		tst.w   (MusicVolume).w                           ; $0686a
		beq.w   KeyCommands_TryGerman                     ; $0686e
		subq.w  #$1,(MusicVolume).w                       ; $06872
		bra.w   KeyCommands_Done                          ; $06876
KeyCommands_TryGerman:
		move.l  (LastKeys4).w,d0                          ; $0687a
		cmpi.l  #$a2929332,d0                             ; $0687e  typed "GERM" (scan codes)
		bne.w   KeyCommands_TryUK                         ; $06884
		move.w  #$1,(Language).w                          ; $06888
		bra.w   KeyCommands_Done                          ; $0688e
KeyCommands_TryUK:
		andi.l  #$ffff,d0                                 ; $06892
		cmpi.l  #$9625,d0                                 ; $06898  typed "UK" (scan codes)
		bne.w   KeyCommands_TryShield                     ; $0689e
		clr.w   (Language).w                              ; $068a2
		bra.w   KeyCommands_Done                          ; $068a6
KeyCommands_TryShield:
		cmpi.b  #$30,(a1)                                 ; $068aa  key B
		bne.b   KeyCommands_TryPauseSfx                   ; $068ae
		cmpi.b  #$5,(GameState).w                         ; $068b0
		bne.w   KeyCommands_TryPauseSfx                   ; $068b6
		eori.w  #$1,(AltShield).w                         ; $068ba
		andi.w  #$1,(AltShield).w                         ; $068c0
		bra.w   KeyCommands_Done                          ; $068c6
KeyCommands_TryPauseSfx:
		cmpi.b  #$19,(a1)                                 ; $068ca  key P
		bne.w   KeyCommands_TryJudge                      ; $068ce
		cmpi.b  #$6,(GameState).w                         ; $068d2
		bne.w   KeyCommands_TryJudge                      ; $068d8
		eori.w  #$1,(PauseSfx).w                          ; $068dc
		andi.w  #$1,(PauseSfx).w                          ; $068e2
		bra.w   KeyCommands_Done                          ; $068e8
KeyCommands_TryJudge:
		cmpi.b  #$24,(a1)                                 ; $068ec  key J
		bne.w   KeyCommands_TryCodes                      ; $068f0
		move.b  #$c,d0                                    ; $068f4
		tst.b   (JudgeRobe).w                             ; $068f8
		beq.w   KeyCommands_SetJudge                      ; $068fc
		move.b  #$0,d0                                    ; $06900
KeyCommands_SetJudge:
		move.b  d0,(JudgeRobe).w                          ; $06904
		bra.w   KeyCommands_Done                          ; $06908
KeyCommands_TryCodes:
		tst.w   (CodeMsgTimer).w                          ; $0690c
		bne.w   KeyCommands_TryMusic                      ; $06910
		cmpi.b  #$1,(GameState).w                         ; $06914
		beq.w   KeyCommands_CodeWords                     ; $0691a
		cmpi.b  #$3,(GameState).w                         ; $0691e
		bne.w   KeyCommands_TryMusic                      ; $06924
KeyCommands_CodeWords:
		clr.w   d0                                        ; $06928
		add.b   (HumanCount).w,d0                         ; $0692a
		add.b   (HumanControlled+1).w,d0                  ; $0692e
		cmpi.b  #$62,(a1)                                 ; $06932  key Help
		beq.w   KeyCommands_CodeFound                     ; $06936
		move.w  #$4,d0                                    ; $0693a
		lea.l   (CodeWords).l,a2                          ; $0693e
		move.l  (LastKeys4).w,d1                          ; $06944
		move.w  #$1,d3                                    ; $06948
KeyCommands_Loop2:
		cmp.l   (a2)+,d1                                  ; $0694c
		beq.w   KeyCommands_CodeFound                     ; $0694e
		addq.w  #$1,d0                                    ; $06952
		addq.w  #$1,d3                                    ; $06954
		cmpi.w  #$14,d3                                   ; $06956
		ble.b   KeyCommands_Loop2                         ; $0695a
		bra.w   KeyCommands_TryMusic                      ; $0695c
KeyCommands_CodeFound:
		move.w  d0,(CodeMsgNumber).w                      ; $06960
		lea.l   (CodeRude).l,a0                           ; $06964
		clr.w   d2                                        ; $0696a
		move.b  (a0,d0.w),d2                              ; $0696c
		add.w   d2,(RudeCount).w                          ; $06970
		cmpi.w  #$1,(RudeCount).w                         ; $06974
		bgt.w   Init                                      ; $0697a
		move.w  #$fa,(CodeMsgTimer).w                     ; $0697e
		move.b  #$2,(GameSpeed).w                         ; $06984
		jsr     (DrawSpeedName).l                         ; $0698a
		bra.w   KeyCommands_Done                          ; $06990
KeyCommands_TryMusic:
		cmpi.b  #$3d,(a1)                                 ; $06994  key F3
		bne.w   KeyCommands_TrySfx                        ; $06998
		tst.b   (MusicEnabled).w                          ; $0699c
		beq.w   KeyCommands_MusicOn                       ; $069a0
		jsr     (StopAllAudio).w                          ; $069a4
		bra.w   KeyCommands_Done                          ; $069a8
KeyCommands_MusicOn:
		move.b  #$1,(MusicEnabled).w                      ; $069ac
		jsr     (MusicOn).w                               ; $069b2
		bra.w   KeyCommands_Done                          ; $069b6
KeyCommands_TrySfx:
		cmpi.b  #$3e,(a1)                                 ; $069ba  key F4
		bne.w   KeyCommands_TryPlayers                    ; $069be
		eori.b  #$1,(SfxEnabled).w                        ; $069c2
		andi.b  #$1,(SfxEnabled).w                        ; $069c8
		bra.w   KeyCommands_Done                          ; $069ce
KeyCommands_TryPlayers:
		move.b  (FrameCounter).w,d0                       ; $069d2
		andi.w  #$ff,d0                                   ; $069d6
		cmpi.w  #$19,d0                                   ; $069da
		blt.w   KeyCommands_Exit                          ; $069de
		cmpi.b  #$3c,(a1)                                 ; $069e2  key F2
		bne.w   KeyCommands_TryF1                         ; $069e6
KeyCommands_F2:
		move.w  #$1,d1                                    ; $069ea
		move.w  #$1,d2                                    ; $069ee
		jmp     (KeyCommands_SetPlayers).l                ; $069f2
KeyCommands_TryF1:
		cmpi.b  #$3b,(a1)                                 ; $069f8  key F1
		bne.w   KeyCommands_Fire                          ; $069fc
KeyCommands_F1:
		move.w  #$1,d1                                    ; $06a00
		clr.w   d2                                        ; $06a04
KeyCommands_SetPlayers:
		move.b  d1,(HumanControlled).w                    ; $06a06
		move.b  d2,(HumanControlled+1).w                  ; $06a0a
		move.b  #$1,(StartFromKeys).w                     ; $06a0e
		clr.b   (KeyDelay).w                              ; $06a14
		clr.b   (LastKey).w                               ; $06a18
		clr.b   (LastKey+1).w                             ; $06a1c
		jmp     (KeyCommands_Exit).l                      ; $06a20
KeyCommands_Done:
		clr.b   (KeyDelay).w                              ; $06a26
		clr.b   (LastKey).w                               ; $06a2a
KeyCommands_Fire:
		move.b  (HumanControlled).w,d0                    ; $06a2e
		or.b    (HumanControlled+1).w,d0                  ; $06a32
		bne.w   KeyCommands_Exit                          ; $06a36
		btst.b  #$4,(Joy1State).w                         ; $06a3a
		bne.b   KeyCommands_F1                            ; $06a40
		btst.b  #$4,(Joy0State).w                         ; $06a42
		bne.b   KeyCommands_F2                            ; $06a48
KeyCommands_Exit:
		rts                                               ; $06a4a

;-----------------------------------------------------------------------------
; PackLastKeys - LastKeys4 = the four bytes at a1, a1[0] lowest.
;-----------------------------------------------------------------------------
; Called from KeyCommands
PackLastKeys:
		clr.l   d0                                        ; $06a4c
		move.b  $3(a1),d0                                 ; $06a4e
		lsl.l   #$8,d0                                    ; $06a52
		move.b  $2(a1),d0                                 ; $06a54
		lsl.l   #$8,d0                                    ; $06a58
		move.b  $1(a1),d0                                 ; $06a5a
		lsl.l   #$8,d0                                    ; $06a5e
		move.b  (a1),d0                                   ; $06a60
		move.l  d0,(LastKeys4).w                          ; $06a62
		rts                                               ; $06a66

;-----------------------------------------------------------------------------
; CodeWords - 20 typed words (scan codes, release bit on the first
; three); word n shows CodeMessages[n + 4]. CodeRude[n + 4] = 1 for
; the two that count towards RudeCount.
;-----------------------------------------------------------------------------
CodeWords:
		dc.b	$9e,$93,$ae,$23                              ; $06a68  "ARCH" -> CodeMessages[4]
		dc.b	$a1,$96,$ae,$25                              ; $06a6c  "FUCK" -> CodeMessages[5]
		dc.b	$ae,$96,$b1,$14                              ; $06a70  "CUNT" -> CodeMessages[6]
		dc.b	$92,$a0,$a3,$25                              ; $06a74  "EDHK" -> CodeMessages[7]
		dc.b	$a1,$98,$98,$25                              ; $06a78  "FOOK" -> CodeMessages[8]
		dc.b	$9e,$b1,$a2,$26                              ; $06a7c  "ANGL" -> CodeMessages[9]
		dc.b	$9f,$a3,$9e,$23                              ; $06a80  "SHAH" -> CodeMessages[10]
		dc.b	$9e,$b1,$b0,$25                              ; $06a84  "ANBK" -> CodeMessages[11]
		dc.b	$9f,$94,$92,$11                              ; $06a88  "STEW" -> CodeMessages[12]
		dc.b	$94,$98,$94,$18                              ; $06a8c  "TOTO" -> CodeMessages[13]
		dc.b	$a2,$99,$ac,$19                              ; $06a90  "GPZP" -> CodeMessages[14]
		dc.b	$a2,$a6,$ac,$19                              ; $06a94  "GLZP" -> CodeMessages[15]
		dc.b	$9f,$97,$b2,$13                              ; $06a98  "SIMR" -> CodeMessages[16]
		dc.b	$9f,$96,$b1,$26                              ; $06a9c  "SUNL" -> CodeMessages[17]
		dc.b	$a4,$9e,$ae,$10                              ; $06aa0  "JACQ" -> CodeMessages[18]
		dc.b	$9f,$a6,$9e,$31                              ; $06aa4  "SLAN" -> CodeMessages[19]
		dc.b	$a0,$9e,$94,$12                              ; $06aa8  "DATE" -> CodeMessages[20]
		dc.b	$91,$9e,$b1,$25                              ; $06aac  "WANK" -> CodeMessages[21]
		dc.b	$a0,$97,$ae,$25                              ; $06ab0  "DICK" -> CodeMessages[22]
		dc.b	$a4,$96,$b2,$19                              ; $06ab4  "JUMP" -> CodeMessages[23]
		dc.b	$ff,$ff,$ff,$ff                              ; $06ab8
CodeRude:
		dc.b	$00,$00,$00,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $06abc
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $06acc
