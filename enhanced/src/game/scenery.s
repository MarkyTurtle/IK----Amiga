; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Second code block: its variables; the sea - waves, sun reflection, shore, glints
; $187c8-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; Start of the second code block (the scenery, gags and sprite
; routines; docs/SCENERY.md): 128 unused bytes, then its variables.
; SceneryInit and SceneryTick, its two entry points, follow.
;-----------------------------------------------------------------------------
		dcb.b	128,0			; $187c8-$18847
WaveRoutine:
		dc.b	$00,$00,$00,$00,$00	; $18848
VaryStep:
		dc.b	$00	; $1884d
WaveTick:
		dc.b	$00	; $1884e
VaryCount:
		dc.b	$00	; $1884f
GagState:
		dc.b	$00	; $18850
GagY:
		dc.b	$00	; $18851
GagX:
		dc.b	$00	; $18852
GagAnimStep:
		dc.b	$00	; $18853
GagFrame:
		dc.b	$00,$00,$00,$00	; $18854
GagMirror:
		dc.b	$00	; $18858
GagColour:
		dc.b	$00	; $18859
Unused1885A:
		dc.b	$00	; $1885a
Unused1885B:
		dc.b	$00	; $1885b
Unused1885C:
		dc.b	$00	; $1885c
GagParam:
		dc.b	$00,$00,$00	; $1885d
CaterpillarPath:
		dc.b	$00	; $18860
GagVariant:
		dc.b	$00	; $18861
GagPick:
		dc.b	$00	; $18862
FishLeaps:
		dc.b	$00	; $18863
GagCount:
		dc.b	$00	; $18864
BirdKind:
		dc.b	$00	; $18865
FishFrameTime:
		dc.b	$01	; $18866
FishFrameDelay:
		dc.b	$01	; $18867
GagJustPicked:
		dc.b	$01	; $18868
WavePhase:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $18869
		dc.b	$00,$00,$00,$00,$00	; $18879
WaveSpeed:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1887e
		dc.b	$00,$00,$00,$00,$00	; $1888e
WavePattern:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $18893
		dc.b	$00,$00,$00,$00,$00	; $188a3
WaveShade:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $188a8
		dc.b	$00,$00,$00,$00,$00,$00	; $188b8
GlintPos:
		dcb.b	42,0			; $188be-$188e7
WaveReflect:
		dcb.b	42,0			; $188e8-$18911
GagPac:
		dc.w	$0000                                        ; $18912
GagFish:
		dc.w	$0000                                        ; $18914
GagBird:
		dc.w	$0000                                        ; $18916
GagPeri:
		dc.w	$0000                                        ; $18918
PacStep:
		dc.w	$0000                                        ; $1891a
PeriPath:
		dc.w	$0000                                        ; $1891c
PeriPathPos:
		dc.w	$0000                                        ; $1891e
PeriPause:
		dc.w	$0000                                        ; $18920
PeriFrame:
		dc.w	$0000                                        ; $18922
WakeFrame:
		dc.w	$0000                                        ; $18924
WakeTimer:
		dc.w	$0000                                        ; $18926
BirdErasePos:
		dc.l	$00000000                                    ; $18928
FishErasePos:
		dc.l	$00000000                                    ; $1892c
CaterpillarErasePos:
		dc.l	$00000000                                    ; $18930
LastSpritePos:
		dc.l	$00000000,$00000000,$00000000,$00000000,$00000000,$00000000 ; $18934

;-----------------------------------------------------------------------------
; Second code block (see docs/SCENERY.md) - SceneryInit and
; SceneryTick (called from VBlank): the moving parts of the arena
; picture and the background gags, plus the sprite routines the
; rest of the game borrows. Its variables live at $187c8-$18934.
;-----------------------------------------------------------------------------
; Called from InitSupervisor
SceneryInit:
		jmp     (SceneryInitBody).l                       ; $1894c

;-----------------------------------------------------------------------------
; SceneryTick - per-frame entry of the second code block.
;-----------------------------------------------------------------------------
; Called from VBlank
SceneryTick:
		jmp     (SceneryTickBody).l                       ; $18952

;-----------------------------------------------------------------------------
; SceneryInitBody - reset the waves and every gag variable, and clear
; the leaf erase list.
;-----------------------------------------------------------------------------
SceneryInitBody:
		move.l  #AnimateWaves,(WaveRoutine).l             ; $18958
		clr.b   (VaryStep).l                              ; $18962
		clr.b   (VaryStep).l                              ; $18968
		clr.b   (WaveTick).l                              ; $1896e
		clr.b   (VaryCount).l                             ; $18974
		jsr     (InitWaves).l                             ; $1897a
		clr.b   (GagState).l                              ; $18980
		clr.b   (Unused1885B).l                           ; $18986
		clr.b   (Unused1885C).l                           ; $1898c
		clr.b   (GagColour).l                             ; $18992
		clr.b   (CaterpillarPath).l                       ; $18998
		clr.b   (GagY).l                                  ; $1899e
		clr.b   (GagCount).l                              ; $189a4
		clr.w   (PacStep).l                               ; $189aa
		clr.w   (GagFish).l                               ; $189b0
		clr.w   (GagPac).l                                ; $189b6
		clr.w   (GagBird).l                               ; $189bc
		clr.w   (GagPeri).l                               ; $189c2
		clr.w   (PeriPath).l                              ; $189c8
		clr.w   (PeriPathPos).l                           ; $189ce
		clr.w   (PeriPause).l                             ; $189d4
		clr.l   (BirdErasePos).l                          ; $189da
		clr.l   (FishErasePos).l                          ; $189e0
		clr.l   (CaterpillarErasePos).l                   ; $189e6
		clr.l   (GagErasePos).l                           ; $189ec
		move.w  #$f,d0                                    ; $189f2
		lea.l   (LeafErase).l,a0                          ; $189f6
SceneryInitBody_Loop:
		clr.l   (a0)+                                     ; $189fc
		dbra    d0,SceneryInitBody_Loop                   ; $189fe
		rts                                               ; $18a02

;-----------------------------------------------------------------------------
; WaveStartPhase - start phase of each of the 21 waves.
;-----------------------------------------------------------------------------
WaveStartPhase:
		dc.b	$00,$09,$14,$1e,$06,$0f,$16,$1d,$04,$0a,$10,$16,$1b,$00,$04,$09,$0d,$11,$15,$19,$1c ; $18a04
		dc.b	$1f,$1f,$1f,$1f,$00                          ; $18a19

;-----------------------------------------------------------------------------
; InitWaves - start phases of the 21 waves from WaveStartPhase (their
; second set at $1F); reflections and glints cleared; glints 6 and 7
; start at $20.
;-----------------------------------------------------------------------------
; Called from SceneryInitBody
InitWaves:
		move.w  #$14,d1                                   ; $18a1e
		lea.l   (WaveStartPhase).l,a0                     ; $18a22
		lea.l   (WavePhase).l,a1                          ; $18a28
		lea.l   (WaveReflect).l,a2                        ; $18a2e
		lea.l   (GlintPos).l,a3                           ; $18a34
InitWaves_Loop:
		move.b  (a0,d1.w),(a1,d1.w)                       ; $18a3a
		move.b  #$1f,$15(a1,d1.w)                         ; $18a40
		clr.w   (a2)+                                     ; $18a46
		clr.w   (a3)+                                     ; $18a48
		dbra    d1,InitWaves_Loop                         ; $18a4a
		move.w  #$20,(GlintPos+12).l                      ; $18a4e
		move.w  #$20,(GlintPos+14).l                      ; $18a56
		rts                                               ; $18a5e

;-----------------------------------------------------------------------------
; WaveCurve - wave shape: a height for each phase (0-31).
;-----------------------------------------------------------------------------
WaveCurve:
		dc.b	$06,$07,$08,$09,$0a,$0a,$0b,$0b,$0b,$0b,$0b,$0a,$0a,$09,$08,$07 ; $18a60
		dc.b	$05,$04,$03,$02,$01,$00,$00,$00,$00,$00,$00,$01,$01,$02,$03,$04 ; $18a70
		dc.b	$00,$01,$03,$07,$0f,$1f,$3f,$7f,$ff,$00,$80,$c0,$e0,$f0,$f8,$fc ; $18a80
		dc.b	$fe,$ff                                      ; $18a90

;-----------------------------------------------------------------------------
; WaveSkew - per line of the sea: how much each wave pattern is
; shifted, for the perspective.
;-----------------------------------------------------------------------------
WaveSkew:
		dc.b	$00,$0c,$18,$24,$30,$3c,$48,$54,$60,$6c,$78,$84,$90,$9c,$a8,$b4,$c0,$cc,$d8,$e4,$f0,$f0,$f0,$f0 ; $18a92
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01 ; $18aaa
		dc.b	$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$02,$00,$00,$00,$00,$00,$01,$01,$01,$01,$02,$02,$02 ; $18ac2
		dc.b	$00,$00,$00,$00,$01,$01,$01,$01,$02,$02,$02,$02,$00,$00,$00,$00,$01,$01,$01,$02,$02,$02,$02,$03 ; $18ada
		dc.b	$00,$00,$00,$00,$01,$01,$01,$02,$02,$02,$03,$03,$00,$00,$00,$01,$01,$01,$02,$02,$02,$03,$03,$04 ; $18af2
		dc.b	$00,$00,$00,$01,$01,$02,$02,$02,$03,$03,$04,$04,$00,$00,$00,$01,$01,$02,$02,$03,$03,$03,$04,$04 ; $18b0a
		dc.b	$00,$00,$00,$01,$01,$02,$02,$03,$03,$04,$04,$05,$00,$00,$01,$01,$02,$02,$03,$03,$04,$04,$05,$05 ; $18b22
		dc.b	$00,$00,$01,$01,$02,$02,$03,$03,$04,$04,$05,$05,$00,$00,$01,$01,$02,$02,$03,$04,$04,$05,$05,$06 ; $18b3a
		dc.b	$00,$00,$01,$01,$02,$02,$03,$04,$04,$05,$05,$06,$00,$00,$01,$01,$02,$03,$03,$04,$04,$05,$06,$06 ; $18b52
		dc.b	$00,$00,$01,$01,$02,$03,$03,$04,$05,$05,$06,$07,$00,$00,$01,$02,$02,$03,$04,$04,$05,$06,$06,$07 ; $18b6a
		dc.b	$00,$00,$01,$02,$02,$03,$04,$04,$05,$06,$07,$07,$00,$00,$01,$02,$02,$03,$04,$05,$05,$06,$07,$08 ; $18b82
		dc.b	$00,$01,$01,$02,$03,$03,$04,$05,$06,$07,$07,$08,$00,$01,$02,$02,$03,$04,$04,$05,$06,$07,$08,$08 ; $18b9a

;-----------------------------------------------------------------------------
; ReflectPatterns - the sun's reflection patterns, picked by wave phase.
;-----------------------------------------------------------------------------
ReflectPatterns:
		dc.b	$ff,$ff,$ff,$00,$00,$ff,$ff,$ff,$00,$00,$00,$f0,$0f,$00,$00,$00 ; $18bb2
		dc.b	$ff,$ff,$fc,$00,$00,$3f,$ff,$ff,$00,$00,$03,$e0,$07,$c0,$00,$00 ; $18bc2
		dc.b	$ff,$ff,$f0,$00,$00,$0f,$ff,$ff,$00,$00,$0f,$c0,$03,$f0,$00,$00 ; $18bd2
		dc.b	$ff,$ff,$c0,$00,$00,$03,$ff,$ff,$00,$00,$3f,$80,$01,$fc,$00,$00 ; $18be2
		dc.b	$ff,$ff,$00,$00,$00,$00,$ff,$ff,$00,$00,$ff,$00,$00,$ff,$00,$00 ; $18bf2
		dc.b	$ff,$fc,$00,$00,$00,$00,$3f,$ff,$00,$03,$fe,$00,$00,$7f,$c0,$00 ; $18c02
		dc.b	$ff,$f0,$00,$00,$00,$00,$0f,$ff,$00,$0f,$fc,$00,$00,$3f,$f0,$00 ; $18c12
		dc.b	$ff,$c0,$00,$00,$00,$00,$03,$ff,$00,$3f,$f8,$00,$00,$1f,$fc,$00 ; $18c22
		dc.b	$ff,$00,$00,$00,$00,$00,$00,$ff,$00,$ff,$f0,$00,$00,$0f,$ff,$00 ; $18c32

;-----------------------------------------------------------------------------
; SceneryTickBody - erase last frame's gag sprites, animate the 21
; wave phases (every other frame), sea lights and glints, the sun's
; reflection, then run the current gag (GagTick)
;-----------------------------------------------------------------------------
SceneryTickBody:
		jsr     (EraseFish).l                             ; $18c42
		jsr     (EraseCaterpillar).l                      ; $18c48
		jsr     (ErasePeriscope).l                        ; $18c4e
		btst.b  #$0,(FrameCounter).w                      ; $18c54
		bne.w   SceneryTickBody_Waves                     ; $18c5a
		jsr     (AnimateWaves).l                          ; $18c5e
SceneryTickBody_Waves:
		jsr     (DrawWaterLights).l                       ; $18c64
		jsr     (DrawGlints).l                            ; $18c6a
		jsr     (DrawSunReflection).l                     ; $18c70
		jsr     (GagTick).l                               ; $18c76
		rts                                               ; $18c7c

;-----------------------------------------------------------------------------
; AnimateWaves - 21 phase counters (0-31), each stepping at its own
; speed; VaryWaves changes the speeds slowly
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
AnimateWaves:
		addq.b  #$1,(WaveTick).l                          ; $18c7e
		lea.l   (WavePhase).l,a0                          ; $18c84
		lea.l   (WaveCurve).l,a1                          ; $18c8a
		lea.l   (WavePattern).l,a2                        ; $18c90
		lea.l   (WaveShade).l,a3                          ; $18c96
		lea.l   (WaveReflect).l,a4                        ; $18c9c
		lea.l   (WaveSpeed).l,a5                          ; $18ca2
		lea.l   (WaveSkew).l,a6                           ; $18ca8
		move.w  #$14,d7                                   ; $18cae
		clr.w   d6                                        ; $18cb2
AnimateWaves_Loop:
		move.b  (a0),d0                                   ; $18cb4
		add.b   (a5)+,d0                                  ; $18cb6
		andi.w  #$1f,d0                                   ; $18cb8
		move.b  d0,(a0)+                                  ; $18cbc
		clr.w   d2                                        ; $18cbe
		move.b  (a1,d0.w),d2                              ; $18cc0
		add.b   (a6)+,d2                                  ; $18cc4
		move.b  $4a(a1,d2.w),d0                           ; $18cc6
		move.b  $20(a1,d0.w),(a2)+                        ; $18cca
		move.b  $29(a1,d0.w),(a3)+                        ; $18cce
		lsl.w   #$4,d0                                    ; $18cd2
		move.w  d0,(a4)+                                  ; $18cd4
		dbra    d7,AnimateWaves_Loop                      ; $18cd6
		jsr     (VaryWaves).l                             ; $18cda
		rts                                               ; $18ce0

;-----------------------------------------------------------------------------
; DrawSunReflection - 21 lines under the sun (x 128-191, from line
; 78): plane 1 set, planes 2/3 from a pattern picked by each line's
; wave phase, so the reflection shimmers
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
DrawSunReflection:
		lea.l   (WaveReflect).l,a0                        ; $18ce2
		lea.l   (ReflectPatterns).l,a1                    ; $18ce8
		lea.l   ($30d0).w,a2                              ; $18cee
		adda.l  (ScreenFront).w,a2                        ; $18cf2
		move.l  #$ffffffff,d2                             ; $18cf6
		clr.l   d1                                        ; $18cfc
		move.w  #$0,d7                                    ; $18cfe
DrawSunReflection_Loop:
		move.w  (a0,d7.w),d0                              ; $18d02
		move.l  d1,(a2)                                   ; $18d06
		move.l  d1,$4(a2)                                 ; $18d08
		move.l  d2,$28(a2)                                ; $18d0c
		move.l  d2,$2c(a2)                                ; $18d10
		move.l  (a1,d0.w),$50(a2)                         ; $18d14
		move.l  $4(a1,d0.w),$54(a2)                       ; $18d1a
		move.l  $8(a1,d0.w),$78(a2)                       ; $18d20
		move.l  $c(a1,d0.w),$7c(a2)                       ; $18d26
		lea.l   $a0(a2),a2                                ; $18d2c
		addq.w  #$2,d7                                    ; $18d30
		cmpi.w  #$2a,d7                                   ; $18d32
		blt.b   DrawSunReflection_Loop                    ; $18d36
		lea.l   ($3d52).w,a2                              ; $18d38
		adda.l  (ScreenFront).w,a2                        ; $18d3c
		move.l  #$c00fffc3,d0                             ; $18d40
		and.l   d0,(a2)                                   ; $18d46
		and.l   d0,$28(a2)                                ; $18d48
		and.l   d0,$50(a2)                                ; $18d4c
		and.l   d0,$78(a2)                                ; $18d50
		rts                                               ; $18d54

;-----------------------------------------------------------------------------
; ShoreOffsets - screen offsets of the 18 shore water bytes.
;-----------------------------------------------------------------------------
ShoreOffsets:
		dc.l	$000037a1,$00003702,$00003663                ; $18d56
		dc.l	$000035c4,$00003525,$00003486                ; $18d62
		dc.l	$000033e7,$00003349,$000032aa                ; $18d6e
		dc.l	$0000320b,$0000321b,$000032bc                ; $18d7a
		dc.l	$0000335d,$000033fe,$0000349f                ; $18d86
		dc.l	$00003540,$00003682,$00003726                ; $18d92

;-----------------------------------------------------------------------------
; ShoreWaves - which wave drives each shore byte.
;-----------------------------------------------------------------------------
ShoreWaves:
		dc.w	$0014,$0013,$0012,$0010,$000e,$000d,$000b,$000a,$0008 ; $18d9e
		dc.w	$0005,$0017,$0018,$001b,$001e,$0021,$0023,$0024,$0026 ; $18db0

;-----------------------------------------------------------------------------
; DrawWaterLights - the waves at the shore: 18 bytes along the
; left shore (x 8-88) and right shore (x 216-304), lines 80-89,
; patterns from the wave phases (0 = no water edge there). Front
; screen only.
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
DrawWaterLights:
		movea.l (ScreenFront).w,a3                        ; $18dc2
		lea.l   (WavePattern).l,a4                        ; $18dc6
		lea.l   (ShoreWaves).l,a5                         ; $18dcc
		lea.l   (ShoreOffsets).l,a6                       ; $18dd2
		move.w  #$0,d2                                    ; $18dd8
DrawWaterLights_Loop:
		movea.l (a6)+,a1                                  ; $18ddc
		adda.l  a3,a1                                     ; $18dde
		move.w  (a5,d2.w),d0                              ; $18de0
		move.b  (a4,d0.w),d0                              ; $18de4
		move.w  d0,d3                                     ; $18de8
		not.w   d3                                        ; $18dea
		and.b   d3,(a1)                                   ; $18dec
		move.b  d0,$28(a1)                                ; $18dee
		move.b  d0,$50(a1)                                ; $18df2
		and.b   d3,$78(a1)                                ; $18df6
		addq.w  #$2,d2                                    ; $18dfa
		cmpi.w  #$24,d2                                   ; $18dfc
		blt.b   DrawWaterLights_Loop                      ; $18e00
		rts                                               ; $18e02

;-----------------------------------------------------------------------------
; GlintSpotsA - screen offsets where glints can appear (three sets).
;-----------------------------------------------------------------------------
GlintSpotsA:
		dc.w	$0000,$0001,$0140,$0141,$01e0,$01e1,$0320,$0321 ; $18e04
		dc.w	$03c0,$03c1,$0460,$0461,$0500,$0501,$05a0,$05a1 ; $18e14
		dc.w	$0640,$0641,$06e0,$06e1,$0780,$0781,$0820,$0821 ; $18e24
		dc.w	$08c0,$08c1,$0142,$0143,$01e2,$01e3,$0322,$0323 ; $18e34
		dc.w	$0462,$0463,$05a2,$05a3,$06e2,$06e3,$0782,$0783 ; $18e44
		dc.w	$0822,$0823,$08c2,$08c3,$0962,$0963,$0a02,$0a03 ; $18e54
		dc.w	$0b42,$0b43,$0284,$0285,$0324,$0325,$03c4,$03c5 ; $18e64
		dc.w	$0464,$0465,$0504,$0505,$05a4,$05a5,$05a4,$0465 ; $18e74
GlintSpotsB:
		dc.w	$0a06,$0a07,$0b46,$0b47,$0be6,$0be7,$0d26,$0d27 ; $18e84
		dc.w	$064a,$064b,$06ea,$06eb,$078a,$078b,$082a,$082b ; $18e94
		dc.w	$078a,$078b,$078c,$078d,$082c,$082d,$08cc,$08cd ; $18ea4
		dc.w	$096c,$096d,$06f0,$06f1,$0790,$0791,$06f0,$06f1 ; $18eb4
GlintSpotsC:
		dc.w	$0820,$0821,$0820,$0821,$0782,$0783,$08c2,$08c3 ; $18ec4
		dc.w	$0a02,$0a03,$0b42,$0b43,$0c82,$0c83,$0dc2,$0dc3 ; $18ed4
		dc.w	$0962,$0963,$0d22,$0d23,$06e4,$06e5,$0824,$0825 ; $18ee4
		dc.w	$0964,$0965,$0aa4,$0aa5,$0be4,$0be5,$0d24,$0d25 ; $18ef4
		dc.w	$0506,$0507,$05a6,$05a7,$0646,$0647,$06e6,$06e7 ; $18f04
		dc.w	$06e6,$06e7,$0786,$0787,$08c6,$08c7,$0a06,$0a07 ; $18f14
		dc.w	$0aa6,$0aa7,$0b46,$0b47,$0be6,$0be7,$0c86,$0c87 ; $18f24
		dc.w	$0788,$0789,$0828,$0829,$08c8,$08c9,$0968,$0969 ; $18f34

;-----------------------------------------------------------------------------
; DrawGlints - light dashes on the sea, in mirrored left/right
; pairs, written into both screens. A glint's pattern comes from
; the wave phases; when it reaches 0 the glint moves to a new spot
; from a table of 64 (FrameCounter + a wave phase).
;-----------------------------------------------------------------------------
; Called from SceneryTickBody
DrawGlints:
		lea.l   $7b2ba.l,a0                               ; $18f44
		lea.l   $732ba.l,a1                               ; $18f4a
		lea.l   $7bded.l,a2                               ; $18f50
		lea.l   $73ded.l,a3                               ; $18f56
		lea.l   (WavePattern).l,a4                        ; $18f5c
		lea.l   (GlintSpotsA).l,a5                        ; $18f62
		move.w  #$3f,d7                                   ; $18f68
		move.w  (GlintPos).l,d0                           ; $18f6c
		move.w  d0,d1                                     ; $18f72
		neg.w   d1                                        ; $18f74
		move.b  $13(a4),d2                                ; $18f76
		move.b  $29(a4),d3                                ; $18f7a
		eor.b   d3,d2                                     ; $18f7e
		move.b  d2,(a0,d0.w)                              ; $18f80
		move.b  d2,(a1,d0.w)                              ; $18f84
		move.b  d2,(a2,d1.w)                              ; $18f88
		move.b  d2,(a3,d1.w)                              ; $18f8c
		bne.w   DrawGlints_Pair1                          ; $18f90
		move.b  (FrameCounter).w,d0                       ; $18f94
		add.b   (WavePhase).l,d0                          ; $18f98
		and.w   d7,d0                                     ; $18f9e
		add.w   d0,d0                                     ; $18fa0
		move.w  (a5,d0.w),(GlintPos).l                    ; $18fa2
DrawGlints_Pair1:
		move.w  (GlintPos+2).l,d0                         ; $18faa
		move.w  d0,d1                                     ; $18fb0
		neg.w   d1                                        ; $18fb2
		move.b  #$c3,d5                                   ; $18fb4
		move.b  $11(a4),d2                                ; $18fb8
		move.b  $27(a4),d3                                ; $18fbc
		eor.b   d5,d2                                     ; $18fc0
		eor.b   d3,d2                                     ; $18fc2
		move.b  d2,(a0,d0.w)                              ; $18fc4
		move.b  d2,(a1,d0.w)                              ; $18fc8
		move.b  d2,(a2,d1.w)                              ; $18fcc
		move.b  d2,(a3,d1.w)                              ; $18fd0
		bne.w   DrawGlints_Pair2                          ; $18fd4
		move.b  (FrameCounter).w,d0                       ; $18fd8
		add.b   (WavePhase+1).l,d0                        ; $18fdc
		and.w   d7,d0                                     ; $18fe2
		add.w   d0,d0                                     ; $18fe4
		move.w  (a5,d0.w),(GlintPos+2).l                  ; $18fe6
DrawGlints_Pair2:
		move.w  (GlintPos+4).l,d0                         ; $18fee
		move.w  d0,d1                                     ; $18ff4
		neg.w   d1                                        ; $18ff6
		move.b  $26(a4),d2                                ; $18ff8
		move.b  $28(a4),d3                                ; $18ffc
		eor.b   d3,d2                                     ; $19000
		move.b  d2,(a0,d0.w)                              ; $19002
		move.b  d2,(a1,d0.w)                              ; $19006
		move.b  d2,(a2,d1.w)                              ; $1900a
		move.b  d2,(a3,d1.w)                              ; $1900e
		bne.w   DrawGlints_Pair3                          ; $19012
		move.b  (FrameCounter).w,d0                       ; $19016
		add.b   (WavePhase+2).l,d0                        ; $1901a
		and.w   d7,d0                                     ; $19020
		add.w   d0,d0                                     ; $19022
		move.w  (a5,d0.w),(GlintPos+4).l                  ; $19024
DrawGlints_Pair3:
		move.w  (GlintPos+6).l,d0                         ; $1902c
		move.w  d0,d1                                     ; $19032
		neg.w   d1                                        ; $19034
		move.b  $6(a4),d2                                 ; $19036
		move.b  $20(a4),d3                                ; $1903a
		eor.b   d3,d2                                     ; $1903e
		move.b  d2,(a0,d0.w)                              ; $19040
		move.b  d2,(a1,d0.w)                              ; $19044
		move.b  d2,(a2,d1.w)                              ; $19048
		move.b  d2,(a3,d1.w)                              ; $1904c
		bne.w   DrawGlints_Pair4                          ; $19050
		move.b  (FrameCounter).w,d0                       ; $19054
		add.b   (WavePhase+3).l,d0                        ; $19058
		and.w   d7,d0                                     ; $1905e
		add.w   d0,d0                                     ; $19060
		move.w  (a5,d0.w),(GlintPos+6).l                  ; $19062
DrawGlints_Pair4:
		lea.l   $7b0d6.l,a0                               ; $1906a
		lea.l   $730d6.l,a1                               ; $19070
		lea.l   (WavePattern).l,a4                        ; $19076
		lea.l   (GlintSpotsB).l,a5                        ; $1907c
		move.w  (GlintPos+8).l,d0                         ; $19082
		move.b  $f(a4),d2                                 ; $19088
		move.b  $10(a4),d3                                ; $1908c
		eor.b   d3,d2                                     ; $19090
		move.b  d2,(a0,d0.w)                              ; $19092
		move.b  d2,(a1,d0.w)                              ; $19096
		bne.w   DrawGlints_Pair5                          ; $1909a
		move.b  (FrameCounter).w,d0                       ; $1909e
		rol.b   #$3,d0                                    ; $190a2
		move.b  (WavePhase+5).l,d1                        ; $190a4
		eor.b   d1,d0                                     ; $190aa
		add.b   (WavePhase+6).l,d0                        ; $190ac
		andi.w  #$1f,d0                                   ; $190b2
		add.w   d0,d0                                     ; $190b6
		move.w  (a5,d0.w),(GlintPos+8).l                  ; $190b8
DrawGlints_Pair5:
		move.w  (GlintPos+10).l,d0                        ; $190c0
		move.b  $10(a4),d2                                ; $190c6
		move.b  $11(a4),d3                                ; $190ca
		eor.b   d3,d2                                     ; $190ce
		move.b  d2,(a0,d0.w)                              ; $190d0
		move.b  d2,(a1,d0.w)                              ; $190d4
		bne.w   DrawGlints_Pair6                          ; $190d8
		move.b  (FrameCounter).w,d0                       ; $190dc
		rol.b   #$6,d0                                    ; $190e0
		move.b  (WavePhase+3).l,d1                        ; $190e2
		eor.b   d1,d0                                     ; $190e8
		add.b   (WavePhase+5).l,d0                        ; $190ea
		andi.w  #$1f,d0                                   ; $190f0
		add.w   d0,d0                                     ; $190f4
		move.w  (a5,d0.w),(GlintPos+10).l                 ; $190f6
DrawGlints_Pair6:
		lea.l   $7b0c0.l,a0                               ; $190fe
		lea.l   $730c0.l,a1                               ; $19104
		lea.l   (WavePattern).l,a4                        ; $1910a
		lea.l   (GlintSpotsC).l,a5                        ; $19110
		move.w  (GlintPos+12).l,d0                        ; $19116
		move.b  $10(a4),d2                                ; $1911c
		move.b  $25(a4),d3                                ; $19120
		eor.b   d3,d2                                     ; $19124
		andi.b  #$df,d2                                   ; $19126
		move.b  d2,(a0,d0.w)                              ; $1912a
		move.b  d2,(a1,d0.w)                              ; $1912e
		bne.w   DrawGlints_Pair7                          ; $19132
		move.b  (FrameCounter).w,d0                       ; $19136
		sub.b   (WaveTick).l,d0                           ; $1913a
		add.b   (WavePhase+4).l,d0                        ; $19140
		andi.w  #$3f,d0                                   ; $19146
		add.w   d0,d0                                     ; $1914a
		move.w  (a5,d0.w),(GlintPos+12).l                 ; $1914c
DrawGlints_Pair7:
		move.w  (GlintPos+14).l,d0                        ; $19154
		move.b  $11(a4),d2                                ; $1915a
		move.b  $28(a4),d3                                ; $1915e
		eor.b   d3,d2                                     ; $19162
		move.b  d2,(a0,d0.w)                              ; $19164
		move.b  d2,(a1,d0.w)                              ; $19168
		bne.w   DrawGlints_Exit                           ; $1916c
		move.b  (FrameCounter).w,d0                       ; $19170
		add.b   (WaveTick).l,d0                           ; $19174
		add.b   (WavePhase+2).l,d0                        ; $1917a
		andi.w  #$3f,d0                                   ; $19180
		add.w   d0,d0                                     ; $19184
		move.w  (a5,d0.w),(GlintPos+14).l                 ; $19186
DrawGlints_Exit:
		rts                                               ; $1918e

;-----------------------------------------------------------------------------
; VaryTable - speed changes for VaryWaves (signed, mod 32).
;-----------------------------------------------------------------------------
VaryTable:
		dc.b	31,1,31,31,2,28,6,30,2,30,1,31,31,1,3,29     ; $19190

;-----------------------------------------------------------------------------
; VaryWaves - when WaveTick is 0: VaryStep = VaryCount / 16, and each
; wave's phase moves on by VaryTable[(wave & 3) + VaryStep] (mod 32).
;-----------------------------------------------------------------------------
; Called from AnimateWaves
VaryWaves:
		tst.b   (WaveTick).l                              ; $191a0
		bne.b   VaryWaves_Exit                            ; $191a6
		addq.b  #$1,(VaryCount).l                         ; $191a8
		move.b  (VaryCount).l,d0                          ; $191ae
		lsr.b   #$4,d0                                    ; $191b4
		move.b  d0,(VaryStep).l                           ; $191b6
		lea.l   (WavePhase).l,a0                          ; $191bc
		lea.l   (VaryTable).l,a1                          ; $191c2
		move.w  #$14,d1                                   ; $191c8
VaryWaves_Loop:
		move.w  d1,d0                                     ; $191cc
		andi.w  #$3,d0                                    ; $191ce
		nop                                               ; $191d2
		add.b   (VaryStep).l,d0                           ; $191d4
		andi.w  #$f,d0                                    ; $191da
		move.b  (a1,d0.w),d0                              ; $191de
		add.b   (a0,d1.w),d0                              ; $191e2
		andi.w  #$1f,d0                                   ; $191e6
		move.b  d0,(a0,d1.w)                              ; $191ea
		dbra    d1,VaryWaves_Loop                         ; $191ee
VaryWaves_Exit:
		rts                                               ; $191f2
