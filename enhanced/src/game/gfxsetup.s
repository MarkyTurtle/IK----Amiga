; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; ST picture conversion, mirrored fighter frames
; $01bca-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; ConvertPictures - one-off: the three pictures are stored in Atari ST
; layout (per line 20 x [plane0..3 word]) and converted in place to
; Amiga interleaved bitplanes.
;-----------------------------------------------------------------------------
; Called from InitSupervisor
ConvertPictures:
		tst.w   (PicturesConverted).w                     ; $01bca
		bne.w   ConvertPictures_Exit                      ; $01bce
		move.w  #$ffff,(PicturesConverted).w              ; $01bd2
		lea.l   (ArenaPicture).l,a0                       ; $01bd8
		bsr.w   ConvertPictureST                          ; $01bde
		lea.l   (SpriteSheetPicture).l,a0                 ; $01be2
		bsr.w   ConvertPictureST                          ; $01be8
		lea.l   (TitlePicture).l,a0                       ; $01bec
		bsr.w   ConvertPictureST                          ; $01bf2
ConvertPictures_Exit:
		rts                                               ; $01bf6

;-----------------------------------------------------------------------------
; ConvertPictureST - convert 200 lines of an Atari ST picture (4
; planes word-interleaved, 8 bytes per 16 pixels) in place to Amiga
; line-interleaved (40 bytes a plane), a line at a time through
; ConvertLineBuffer.
;-----------------------------------------------------------------------------
; Called from ConvertPictures
ConvertPictureST:
		move.w  #$c7,d6                                   ; $01bf8
		movea.l a0,a5                                     ; $01bfc
ConvertPictureST_Loop:
		lea.l   (ConvertLineBuffer).l,a1                  ; $01bfe
		lea.l   $28(a1),a2                                ; $01c04
		lea.l   $50(a1),a3                                ; $01c08
		lea.l   $78(a1),a4                                ; $01c0c
		move.w  #$13,d7                                   ; $01c10
ConvertPictureST_Loop2:
		move.w  (a0)+,(a1)+                               ; $01c14
		move.w  (a0)+,(a2)+                               ; $01c16
		move.w  (a0)+,(a3)+                               ; $01c18
		move.w  (a0)+,(a4)+                               ; $01c1a
		dbra    d7,ConvertPictureST_Loop2                 ; $01c1c
		move.w  #$4f,d7                                   ; $01c20
		lea.l   (ConvertLineBuffer).l,a1                  ; $01c24
ConvertPictureST_Loop3:
		move.w  (a1)+,(a5)+                               ; $01c2a
		dbra    d7,ConvertPictureST_Loop3                 ; $01c2c
		dbra    d6,ConvertPictureST_Loop                  ; $01c30
		rts                                               ; $01c34
ConvertLineBuffer:
		dcb.b	160,0			; $01c36-$01cd5

;-----------------------------------------------------------------------------
; CopyArenaToScreens - copy the arena picture to both screens.
;-----------------------------------------------------------------------------
; Called from AttractStartDemo, InitSupervisor, SoftRestart
CopyArenaToScreens:
		lea.l   $78000.l,a1                               ; $01cd6
		lea.l   $70000.l,a2                               ; $01cdc
		lea.l   (ArenaPicture).l,a0                       ; $01ce2
		move.w  #$3e7f,d0                                 ; $01ce8
CopyArenaToScreens_Loop:
		move.w  (a0),(a1)+                                ; $01cec
		move.w  (a0)+,(a2)+                               ; $01cee
		dbra    d0,CopyArenaToScreens_Loop                ; $01cf0
		rts                                               ; $01cf4

;-----------------------------------------------------------------------------
; BuildMirroredFighters - convert frame run offsets in place, then build
; left-facing copies of all frames and shadows at FighterFrameTableMirrored
; (+$f600): bit-reversed words, mirrored column offsets.
;-----------------------------------------------------------------------------
; Called from InitSupervisor
BuildMirroredFighters:
		lea.l   (FighterFrameTable).l,a0                  ; $01cf6
		lea.l   (FighterFrameTableMirrored).l,a1          ; $01cfc
		move.w  #$5f,d7                                   ; $01d02
BuildMirroredFighters_Loop:
		clr.l   d0                                        ; $01d06
		move.l  (a0)+,d0                                  ; $01d08
		tst.l   d0                                        ; $01d0a
		beq.w   BuildMirrored_Store                       ; $01d0c
		addi.l  #$f600,d0                                 ; $01d10
BuildMirrored_Store:
		move.l  d0,(a1)+                                  ; $01d16
		dbra    d7,BuildMirroredFighters_Loop             ; $01d18
		lea.l   (ShadowFrames).l,a0                       ; $01d1c
		lea.l   (FighterFrameTableMirrored+$180).l,a1     ; $01d22  ENHANCED: was LeftoverMemory+$190
		move.w  #$2ff,d7                                  ; $01d28
BuildMirroredFighters_Loop2:
		move.w  (a0)+,d0                                  ; $01d2c
		jsr     (ReverseBits16).l                         ; $01d2e
		move.w  d0,$8(a1)                                 ; $01d34
		move.w  (a0)+,d0                                  ; $01d38
		jsr     (ReverseBits16).l                         ; $01d3a
		move.w  d0,$6(a1)                                 ; $01d40
		move.w  (a0)+,d0                                  ; $01d44
		jsr     (ReverseBits16).l                         ; $01d46
		move.w  d0,$4(a1)                                 ; $01d4c
		move.w  (a0)+,d0                                  ; $01d50
		jsr     (ReverseBits16).l                         ; $01d52
		move.w  d0,$2(a1)                                 ; $01d58
		move.w  (a0)+,d0                                  ; $01d5c
		jsr     (ReverseBits16).l                         ; $01d5e
		move.w  d0,(a1)                                   ; $01d64
		lea.l   $a(a1),a1                                 ; $01d66
		dbra    d7,BuildMirroredFighters_Loop2            ; $01d6a
		move.w  #$0,d6                                    ; $01d6e
BuildMirrored_Frame:
		lea.l   (FighterFrameTable).l,a0                  ; $01d72
		movea.l (a0,d6.w),a0                              ; $01d78
		move.l  a0,d0                                     ; $01d7c
		tst.l   d0                                        ; $01d7e
		beq.w   BuildMirrored_NextFrame                   ; $01d80
		adda.l  #FighterFrameTable,a0                     ; $01d84
		movea.l a0,a1                                     ; $01d8a
		adda.l  #$f600,a1                                 ; $01d8c
BuildMirrored_Run:
		clr.l   d0                                        ; $01d92
		move.w  (a0)+,d0                                  ; $01d94
		jsr     (ConvertRunOffset).l                      ; $01d96
		move.w  d0,-$2(a0)                                ; $01d9c
		move.w  (a0)+,d7                                  ; $01da0
		andi.w  #$7f,d7                                   ; $01da2
		bne.w   BuildMirrored_Copy                        ; $01da6
		move.w  #$0,(a1)+                                 ; $01daa
		move.w  #$0,(a1)+                                 ; $01dae
		jmp     (BuildMirrored_NextFrame).l               ; $01db2
BuildMirrored_Copy:
		jsr     (MirrorRunOffset).l                       ; $01db8
		move.w  d0,(a1)+                                  ; $01dbe
		move.w  d7,(a1)+                                  ; $01dc0
		subq.w  #$1,d7                                    ; $01dc2
BuildMirroredFighters_Loop3:
		move.w  (a0)+,d0                                  ; $01dc4
		jsr     (ReverseBits16).l                         ; $01dc6
		move.w  d0,(a1)+                                  ; $01dcc
		move.w  (a0)+,d0                                  ; $01dce
		jsr     (ReverseBits16).l                         ; $01dd0
		move.w  d0,(a1)+                                  ; $01dd6
		move.w  (a0)+,d0                                  ; $01dd8
		jsr     (ReverseBits16).l                         ; $01dda
		move.w  d0,(a1)+                                  ; $01de0
		dbra    d7,BuildMirroredFighters_Loop3            ; $01de2
		jmp     (BuildMirrored_Run).w                     ; $01de6
BuildMirrored_NextFrame:
		addq.w  #$4,d6                                    ; $01dea
		cmpi.w  #$180,d6                                  ; $01dec
		blt.b   BuildMirrored_Frame                       ; $01df0
		rts                                               ; $01df2

;-----------------------------------------------------------------------------
; MirrorRunOffset - d0 = a screen offset mirrored within its line:
; line x 160 - column + 8.
;-----------------------------------------------------------------------------
; Called from BuildMirroredFighters
MirrorRunOffset:
		move.w  d1,-(a7)                                  ; $01df4
		andi.w  #$ffff,d0                                 ; $01df6
		divu.w  #$a0,d0                                   ; $01dfa
		move.l  d0,d1                                     ; $01dfe
		mulu.w  #$a0,d0                                   ; $01e00
		swap    d1                                        ; $01e04
		sub.w   d1,d0                                     ; $01e06
		addi.w  #$8,d0                                    ; $01e08
		move.w  (a7)+,d1                                  ; $01e0c
		rts                                               ; $01e0e

;-----------------------------------------------------------------------------
; ReverseBits16 - d0 = d0 with its 16 bits in reverse order.
;-----------------------------------------------------------------------------
; Called from BuildMirroredFighters
ReverseBits16:
		movem.w d1-d2,-(a7)                               ; $01e10
		move.w  #$f,d2                                    ; $01e14
		clr.w   d1                                        ; $01e18
ReverseBits16_Loop:
		roxr.w  #$1,d0                                    ; $01e1a
		roxl.w  #$1,d1                                    ; $01e1c
		dbra    d2,ReverseBits16_Loop                     ; $01e1e
		move.w  d1,d0                                     ; $01e22
		movem.w (a7)+,d1-d2                               ; $01e24
		rts                                               ; $01e28

;-----------------------------------------------------------------------------
; ConvertRunOffset - d0 = an ST screen offset (8 bytes per 16 pixels)
; as an Amiga one (2 bytes per 16 pixels): line x 160 + column / 4.
;-----------------------------------------------------------------------------
; Called from BuildMirroredFighters
ConvertRunOffset:
		movem.l d1-d4,-(a7)                               ; $01e2a
		andi.l  #$ffff,d0                                 ; $01e2e
		divu.w  #$a0,d0                                   ; $01e34
		move.l  d0,d2                                     ; $01e38
		swap    d2                                        ; $01e3a
		lsr.w   #$2,d2                                    ; $01e3c
		mulu.w  #$a0,d0                                   ; $01e3e
		add.w   d2,d0                                     ; $01e42
		movem.l (a7)+,d1-d4                               ; $01e44
		rts                                               ; $01e48
