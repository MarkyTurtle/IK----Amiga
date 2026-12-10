; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Sprite routines for the gags and the bonus rounds
; $1bafe-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; DrawSprite - a0 = 16-pixel 4-plane image in the sprite sheet
; (planes $28 apart, lines $A0), a1 = screen, d1 = x (pixels),
; d2 = y, d6 = lines. Colour 0 is transparent. a5 = 0: clip at
; the screen edges (EdgeMask*); a5 = $28: also mask with the
; scenery mask so the sprite goes behind the gate and tree.
; d0 <> 0: also list it for erasing (DrawSpriteList). With
; RecordSpriteMask set, the outline goes into HitMaskSpritesNext.
; DrawSpriteW takes x in 2-pixel units.
;-----------------------------------------------------------------------------
; Called from DrawBalls, DrawBomb, DrawShield, GagLeaf, GagPacMan
DrawSprite:
		movem.l d0-d7/a0-a6,-(a7)                         ; $1bafe
		andi.l  #$1ff,d1                                  ; $1bb02
		move.w  d1,d7                                     ; $1bb08
		andi.w  #$f,d7                                    ; $1bb0a
		lsr.w   #$1,d1                                    ; $1bb0e
		bra.b   DrawSpriteW_Clip                          ; $1bb10

;-----------------------------------------------------------------------------
; DrawSpriteW - DrawSprite with x in 2-pixel units. From the VBlank
; (InVBlank) nothing is listed for erasing.
;-----------------------------------------------------------------------------
; Called from DrawBubbleTail, DrawDazedStars, DrawFootMark, DrawIconPlain, DrawImpactFlash, DrawJudgeDust (+5 more)
DrawSpriteW:
		movem.l d0-d7/a0-a6,-(a7)                         ; $1bb12
		andi.l  #$ff,d1                                   ; $1bb16
		move.w  d1,d7                                     ; $1bb1c
		andi.w  #$7,d7                                    ; $1bb1e
		add.w   d7,d7                                     ; $1bb22
DrawSpriteW_Clip:
		andi.l  #$fff,d2                                  ; $1bb24
		cmpi.w  #$c8,d2                                   ; $1bb2a
		bge.w   DrawSpriteW_Off                           ; $1bb2e
		move.w  d2,d3                                     ; $1bb32
		add.w   d6,d3                                     ; $1bb34
		cmpi.w  #$c9,d3                                   ; $1bb36
		blt.w   DrawSpriteW_Lines                         ; $1bb3a
		move.w  #$c8,d6                                   ; $1bb3e
		sub.w   d2,d6                                     ; $1bb42
DrawSpriteW_Lines:
		subq.w  #$1,d6                                    ; $1bb44
		move.w  d2,d3                                     ; $1bb46
		mulu.w  #$a0,d2                                   ; $1bb48
		andi.w  #$f8,d1                                   ; $1bb4c
		move.w  d1,d5                                     ; $1bb50
		lsr.w   #$2,d5                                    ; $1bb52
		add.w   d5,d2                                     ; $1bb54
		andi.w  #$7ffe,d2                                 ; $1bb56
		adda.l  d2,a1                                     ; $1bb5a
		suba.l  #$4,a1                                    ; $1bb5c
		cmpa.w  #$0,a5                                    ; $1bb62
		bne.w   DrawSpriteW_Mask                          ; $1bb66
		lea.l   (EdgeMaskMid).l,a4                        ; $1bb6a
		cmpi.w  #$10,d1                                   ; $1bb70
		bge.w   DrawSpriteW_RightEdge                     ; $1bb74
		lea.l   (EdgeMaskLeft).l,a4                       ; $1bb78
		cmpi.w  #$8,d1                                    ; $1bb7e
		blt.w   DrawSpriteW_Off                           ; $1bb82
		bra.b   DrawSpriteW_Go                            ; $1bb86
DrawSpriteW_RightEdge:
		cmpi.w  #$a8,d1                                   ; $1bb88
		blt.w   DrawSpriteW_Go                            ; $1bb8c
		lea.l   (EdgeMaskRight).l,a4                      ; $1bb90
		cmpi.w  #$b0,d1                                   ; $1bb96
		bge.w   DrawSpriteW_Off                           ; $1bb9a
		bra.b   DrawSpriteW_Go                            ; $1bb9e
DrawSpriteW_Mask:
		subi.w  #$10,d3                                   ; $1bba0
		mulu.w  #$28,d3                                   ; $1bba4
		lsr.w   #$2,d1                                    ; $1bba8
		add.w   d3,d1                                     ; $1bbaa
		lea.l   (SceneryMask-4).l,a4                      ; $1bbac
		adda.w  d1,a4                                     ; $1bbb2
DrawSpriteW_Go:
		move.l  a1,(LastSpritePos).l                      ; $1bbb4
		movea.l #$0,a6                                    ; $1bbba
		tst.b   (InVBlank).w                              ; $1bbc0
		beq.w   DrawSpriteW_Record                        ; $1bbc4
		clr.w   d0                                        ; $1bbc8
		bra.b   DrawSpriteW_Draw                          ; $1bbca
DrawSpriteW_Record:
		tst.w   (RecordSpriteMask).l                      ; $1bbcc
		beq.w   DrawSpriteW_Draw                          ; $1bbd2
		move.l  a1,d5                                     ; $1bbd6
		andi.l  #$7ffe,d5                                 ; $1bbd8
		divu.w  #$a0,d5                                   ; $1bbde
		move.l  d5,d1                                     ; $1bbe2
		mulu.w  #$28,d5                                   ; $1bbe4
		swap    d1                                        ; $1bbe8
		add.w   d1,d5                                     ; $1bbea
		add.l   (HitMaskSpritesNext).l,d5                 ; $1bbec
		movea.l d5,a6                                     ; $1bbf2
DrawSpriteW_Draw:
		tst.w   d0                                        ; $1bbf4
		beq.w   DrawSpriteW_Lines2                        ; $1bbf6
		jsr     (DrawSpriteList).l                        ; $1bbfa
		bra.b   DrawSpriteW_Exit                          ; $1bc00
DrawSpriteW_Lines2:
		jsr     (DrawSpriteLines).l                       ; $1bc02
		bra.b   DrawSpriteW_Exit                          ; $1bc08
DrawSpriteW_Off:
		clr.l   (LastSpritePos).l                         ; $1bc0a
DrawSpriteW_Exit:
		movem.l (a7)+,d0-d7/a0-a6                         ; $1bc10
		rts                                               ; $1bc14

;-----------------------------------------------------------------------------
; DrawSpriteList - add the sprite (address, lines + 1) to the erase
; list.
;-----------------------------------------------------------------------------
; Called from DrawSpriteW
DrawSpriteList:
		movea.l (EraseListWrite).w,a3                     ; $1bc16
		move.l  a1,(a3)+                                  ; $1bc1a
		move.w  d6,(a3)+                                  ; $1bc1c
		addq.w  #$1,-$2(a3)                               ; $1bc1e
		move.l  a3,(EraseListWrite).w                     ; $1bc22

;-----------------------------------------------------------------------------
; DrawSpriteLines - the drawing loop: colour 0 is see-through; the
; outline goes into the collision mask at a6 if any.
;-----------------------------------------------------------------------------
; Called from DrawSpriteW
DrawSpriteLines:
		moveq   #0,d0                                     ; $1bc26
		moveq   #0,d1                                     ; $1bc28
		moveq   #0,d2                                     ; $1bc2a
		moveq   #0,d3                                     ; $1bc2c
		move.w  (a0),d0                                   ; $1bc2e
		move.w  $28(a0),d1                                ; $1bc30
		move.w  $50(a0),d2                                ; $1bc34
		move.w  $78(a0),d3                                ; $1bc38
		swap    d0                                        ; $1bc3c
		swap    d1                                        ; $1bc3e
		swap    d2                                        ; $1bc40
		swap    d3                                        ; $1bc42
		move.l  (a4),d4                                   ; $1bc44
		adda.l  a5,a4                                     ; $1bc46
		ror.l   d7,d0                                     ; $1bc48
		ror.l   d7,d1                                     ; $1bc4a
		ror.l   d7,d2                                     ; $1bc4c
		ror.l   d7,d3                                     ; $1bc4e
		and.l   d4,d0                                     ; $1bc50
		and.l   d4,d1                                     ; $1bc52
		and.l   d4,d2                                     ; $1bc54
		and.l   d4,d3                                     ; $1bc56
		move.l  d0,d4                                     ; $1bc58
		or.l    d1,d4                                     ; $1bc5a
		or.l    d2,d4                                     ; $1bc5c
		or.l    d3,d4                                     ; $1bc5e
		cmpa.l  #$0,a6                                    ; $1bc60
		beq.b   DrawSpriteLines_NoMask                    ; $1bc66
		or.l    d4,(a6)                                   ; $1bc68
		lea.l   $28(a6),a6                                ; $1bc6a
DrawSpriteLines_NoMask:
		not.l   d4                                        ; $1bc6e
		move.l  d4,d5                                     ; $1bc70
		and.l   (a1),d5                                   ; $1bc72
		or.l    d0,d5                                     ; $1bc74
		move.l  d5,(a1)                                   ; $1bc76
		move.l  d4,d5                                     ; $1bc78
		and.l   $28(a1),d5                                ; $1bc7a
		or.l    d1,d5                                     ; $1bc7e
		move.l  d5,$28(a1)                                ; $1bc80
		move.l  d4,d5                                     ; $1bc84
		and.l   $50(a1),d5                                ; $1bc86
		or.l    d2,d5                                     ; $1bc8a
		move.l  d5,$50(a1)                                ; $1bc8c
		and.l   $78(a1),d4                                ; $1bc90
		or.l    d3,d4                                     ; $1bc94
		move.l  d4,$78(a1)                                ; $1bc96
		lea.l   $a0(a1),a1                                ; $1bc9a
		lea.l   $a0(a0),a0                                ; $1bc9e
		dbra    d6,DrawSpriteLines                        ; $1bca2
		rts                                               ; $1bca6

;-----------------------------------------------------------------------------
; EraseSprite - put the arena picture back under a sprite's outline
; (all four planes OR-ed) at d1 = x in pixels (EraseSpriteW: x in
; 2-pixel units). EraseSpriteB/BW are different: see there.
;-----------------------------------------------------------------------------
; Called from BallCollisions, KickBomb
EraseSprite:
		movem.l d0-d7/a0-a6,-(a7)                         ; $1bca8
		andi.l  #$1ff,d1                                  ; $1bcac
		move.w  d1,d7                                     ; $1bcb2
		andi.w  #$f,d7                                    ; $1bcb4
		lsr.w   #$1,d1                                    ; $1bcb8
		bra.b   EraseSpriteW_Clip                         ; $1bcba

;-----------------------------------------------------------------------------
; EraseSpriteW - EraseSprite with x in 2-pixel units.
;-----------------------------------------------------------------------------
; Called from EraseBubbleTail
EraseSpriteW:
		movem.l d0-d7/a0-a6,-(a7)                         ; $1bcbc
		andi.l  #$ff,d1                                   ; $1bcc0
		move.w  d1,d7                                     ; $1bcc6
		andi.w  #$7,d7                                    ; $1bcc8
		add.w   d7,d7                                     ; $1bccc
EraseSpriteW_Clip:
		andi.l  #$fff,d2                                  ; $1bcce
		cmpi.w  #$c8,d2                                   ; $1bcd4
		bge.w   EraseSpriteW_Exit                         ; $1bcd8
		move.w  d2,d3                                     ; $1bcdc
		add.w   d6,d3                                     ; $1bcde
		cmpi.w  #$c9,d3                                   ; $1bce0
		blt.w   EraseSpriteW_Lines                        ; $1bce4
		move.w  #$c8,d6                                   ; $1bce8
		sub.w   d2,d6                                     ; $1bcec
EraseSpriteW_Lines:
		subq.w  #$1,d6                                    ; $1bcee
		mulu.w  #$a0,d2                                   ; $1bcf0
		andi.w  #$f8,d1                                   ; $1bcf4
		move.w  d1,d5                                     ; $1bcf8
		lsr.w   #$2,d5                                    ; $1bcfa
		add.w   d5,d2                                     ; $1bcfc
		andi.w  #$7ffe,d2                                 ; $1bcfe
		adda.l  d2,a1                                     ; $1bd02
		suba.l  #$4,a1                                    ; $1bd04
		move.l  a1,d4                                     ; $1bd0a
		andi.l  #$7ffe,d4                                 ; $1bd0c
		addi.l  #$2c5ca,d4                                ; $1bd12
		movea.l d4,a2                                     ; $1bd18
		move.l  (EdgeMaskMid).l,d5                        ; $1bd1a
		cmpi.w  #$10,d1                                   ; $1bd20
		bge.w   EraseSpriteW_RightEdge                    ; $1bd24
		move.l  (EdgeMaskLeft).l,d5                       ; $1bd28
		cmpi.w  #$8,d1                                    ; $1bd2e
		blt.w   EraseSpriteW_Exit                         ; $1bd32
		bra.b   EraseSpriteW_Go                           ; $1bd36
EraseSpriteW_RightEdge:
		cmpi.w  #$a8,d1                                   ; $1bd38
		blt.w   EraseSpriteW_Go                           ; $1bd3c
		move.l  (EdgeMaskRight).l,d5                      ; $1bd40
		cmpi.w  #$b0,d1                                   ; $1bd46
		bge.w   EraseSpriteW_Exit                         ; $1bd4a
EraseSpriteW_Go:
		swap    d5                                        ; $1bd4e
		jsr     (EraseSpriteLines).l                      ; $1bd50
EraseSpriteW_Exit:
		movem.l (a7)+,d0-d7/a0-a6                         ; $1bd56
		rts                                               ; $1bd5a

;-----------------------------------------------------------------------------
; EraseSpriteLines - the loop: put the arena picture (a2) back under
; the outline at a1.
;-----------------------------------------------------------------------------
; Called from EraseSpriteW
EraseSpriteLines:
		moveq   #0,d0                                     ; $1bd5c
		move.w  (a0),d0                                   ; $1bd5e
		or.w    $28(a0),d0                                ; $1bd60
		or.w    $50(a0),d0                                ; $1bd64
		or.w    $78(a0),d0                                ; $1bd68
		ror.l   d7,d0                                     ; $1bd6c
		and.l   d5,d0                                     ; $1bd6e
		swap    d0                                        ; $1bd70
		move.l  d0,d1                                     ; $1bd72
		not.l   d1                                        ; $1bd74
		move.l  d0,d4                                     ; $1bd76
		and.l   (a2),d4                                   ; $1bd78
		and.l   d1,(a1)                                   ; $1bd7a
		or.l    d4,(a1)                                   ; $1bd7c
		move.l  d0,d4                                     ; $1bd7e
		and.l   $28(a2),d4                                ; $1bd80
		and.l   d1,$28(a1)                                ; $1bd84
		or.l    d4,$28(a1)                                ; $1bd88
		move.l  d0,d4                                     ; $1bd8c
		and.l   $50(a2),d4                                ; $1bd8e
		and.l   d1,$50(a1)                                ; $1bd92
		or.l    d4,$50(a1)                                ; $1bd96
		move.l  d0,d4                                     ; $1bd9a
		and.l   $78(a2),d4                                ; $1bd9c
		and.l   d1,$78(a1)                                ; $1bda0
		or.l    d4,$78(a1)                                ; $1bda4
		lea.l   $a0(a2),a2                                ; $1bda8
		lea.l   $a0(a1),a1                                ; $1bdac
		lea.l   $a0(a0),a0                                ; $1bdb0
		dbra    d6,EraseSpriteLines                       ; $1bdb4
		rts                                               ; $1bdb8

;-----------------------------------------------------------------------------
; DrawSpriteHit - test a sprite's outline against last frame's
; collision masks: d0 = overlap with the fighters
; (HitMaskFighters), d1 = with other sprites such as the shield
; (HitMaskSprites). EraseSpriteHit erases and returns them in
; d3/d4.
;-----------------------------------------------------------------------------
; Called from BallCollisions
DrawSpriteHit:
		movem.l d0-d7/a0-a6,-(a7)                         ; $1bdba
		andi.l  #$1ff,d1                                  ; $1bdbe
		move.w  d1,d7                                     ; $1bdc4
		andi.w  #$f,d7                                    ; $1bdc6
		lsr.w   #$1,d1                                    ; $1bdca
		bra.b   DrawSpriteHit_Clip                        ; $1bdcc

;-----------------------------------------------------------------------------
; DrawSpriteHitW - never called: DrawSpriteHit with x in 2-pixel
; units, like DrawSpriteW (DrawSpriteHit takes whole pixels),
; joining it at DrawSpriteHit_Clip.
;-----------------------------------------------------------------------------
DrawSpriteHitW:
		movem.l d0-d7/a0-a6,-(a7)                         ; $1bdce
		andi.l  #$ff,d1                                   ; $1bdd2
		move.w  d1,d7                                     ; $1bdd8
		andi.w  #$7,d7                                    ; $1bdda
		add.w   d7,d7                                     ; $1bdde
DrawSpriteHit_Clip:
		andi.l  #$ff,d2                                   ; $1bde0
		cmpi.w  #$c8,d2                                   ; $1bde6
		bge.w   DrawSpriteHit_Miss                        ; $1bdea
		move.w  d2,d3                                     ; $1bdee
		add.w   d6,d3                                     ; $1bdf0
		cmpi.w  #$c9,d3                                   ; $1bdf2
		blt.w   DrawSpriteHit_Lines                       ; $1bdf6
		move.w  #$c8,d6                                   ; $1bdfa
		sub.w   d2,d6                                     ; $1bdfe
DrawSpriteHit_Lines:
		subq.w  #$1,d6                                    ; $1be00
		move.w  d2,d3                                     ; $1be02
		mulu.w  #$a0,d2                                   ; $1be04
		andi.w  #$f8,d1                                   ; $1be08
		move.w  d1,d5                                     ; $1be0c
		lsr.w   #$2,d5                                    ; $1be0e
		add.w   d5,d2                                     ; $1be10
		andi.w  #$7ffe,d2                                 ; $1be12
		adda.l  d2,a1                                     ; $1be16
		suba.l  #$4,a1                                    ; $1be18
		cmpa.w  #$0,a5                                    ; $1be1e
		bne.w   DrawSpriteHit_Mask                        ; $1be22
		lea.l   (EdgeMaskMid).l,a4                        ; $1be26
		cmpi.w  #$10,d1                                   ; $1be2c
		bge.w   DrawSpriteHit_RightEdge                   ; $1be30
		lea.l   (EdgeMaskLeft).l,a4                       ; $1be34
		cmpi.w  #$8,d1                                    ; $1be3a
		blt.w   DrawSpriteHit_Miss                        ; $1be3e
		bra.b   DrawSpriteHit_Go                          ; $1be42
DrawSpriteHit_RightEdge:
		cmpi.w  #$a8,d1                                   ; $1be44
		blt.w   DrawSpriteHit_Go                          ; $1be48
		lea.l   (EdgeMaskRight).l,a4                      ; $1be4c
		cmpi.w  #$b0,d1                                   ; $1be52
		bge.w   DrawSpriteHit_Miss                        ; $1be56
		bra.b   DrawSpriteHit_Go                          ; $1be5a
DrawSpriteHit_Mask:
		subi.w  #$10,d3                                   ; $1be5c
		mulu.w  #$28,d3                                   ; $1be60
		lsr.w   #$2,d1                                    ; $1be64
		add.w   d3,d1                                     ; $1be66
		lea.l   (SceneryMask-4).l,a4                      ; $1be68
		adda.w  d1,a4                                     ; $1be6e
DrawSpriteHit_Go:
		move.l  a1,d0                                     ; $1be70
		andi.l  #$7ffe,d0                                 ; $1be72
		divu.w  #$a0,d0                                   ; $1be78
		move.l  d0,d1                                     ; $1be7c
		mulu.w  #$28,d0                                   ; $1be7e
		swap    d1                                        ; $1be82
		add.w   d1,d0                                     ; $1be84
		movea.l (HitMaskFighters).l,a1                    ; $1be86
		movea.l (HitMaskSprites).l,a2                     ; $1be8c
		adda.l  d0,a1                                     ; $1be92
		adda.l  d0,a2                                     ; $1be94
		clr.l   d2                                        ; $1be96
		clr.l   d3                                        ; $1be98
DrawSpriteHitW_Loop:
		moveq   #0,d0                                     ; $1be9a
		move.w  (a0),d0                                   ; $1be9c
		or.w    $28(a0),d0                                ; $1be9e
		or.w    $50(a0),d0                                ; $1bea2
		or.w    $78(a0),d0                                ; $1bea6
		swap    d0                                        ; $1beaa
		move.l  (a4),d1                                   ; $1beac
		adda.l  a5,a4                                     ; $1beae
		ror.l   d7,d0                                     ; $1beb0
		and.l   d1,d0                                     ; $1beb2
		move.l  d0,d4                                     ; $1beb4
		move.l  (a1),d0                                   ; $1beb6
		move.l  (a2),d1                                   ; $1beb8
		and.l   d4,d0                                     ; $1beba
		and.l   d4,d1                                     ; $1bebc
		or.l    d0,d2                                     ; $1bebe
		or.l    d1,d3                                     ; $1bec0
		lea.l   $28(a1),a1                                ; $1bec2
		lea.l   $28(a2),a2                                ; $1bec6
		lea.l   $a0(a0),a0                                ; $1beca
		dbra    d6,DrawSpriteHitW_Loop                    ; $1bece
		move.l  d2,d0                                     ; $1bed2
		move.l  d3,d1                                     ; $1bed4
		or.l    d2,d3                                     ; $1bed6
		bne.w   DrawSpriteHit_Hit                         ; $1bed8
DrawSpriteHit_Miss:
		movem.l (a7)+,d0-d7/a0-a6                         ; $1bedc
		moveq   #0,d0                                     ; $1bee0
		moveq   #0,d1                                     ; $1bee2
		bra.b   DrawSpriteHitW_Exit                       ; $1bee4
DrawSpriteHit_Hit:
		move.l  (a7)+,d2                                  ; $1bee6
		move.l  (a7)+,d2                                  ; $1bee8
		movem.l (a7)+,d2-d7/a0-a6                         ; $1beea
DrawSpriteHitW_Exit:
		rts                                               ; $1beee

;-----------------------------------------------------------------------------
; EraseSpriteB - not an erase: clear the outline of plane 0 of the
; picture to colour 0 in all planes (x in pixels). Bomb bodies and
; fragments are black holes drawn like this. It works out the arena
; address (a2) but never uses it.
;-----------------------------------------------------------------------------
; Called from DrawBomb, DrawFragment
EraseSpriteB:
		andi.l  #$1ff,d1                                  ; $1bef0
		move.w  d1,d7                                     ; $1bef6
		andi.w  #$f,d7                                    ; $1bef8
		lsr.w   #$1,d1                                    ; $1befc
		andi.l  #$fff,d2                                  ; $1befe
		cmpi.w  #$c8,d2                                   ; $1bf04
		bge.w   EraseSpriteB_Exit                         ; $1bf08
		move.w  d2,d3                                     ; $1bf0c
		add.w   d6,d3                                     ; $1bf0e
		cmpi.w  #$c9,d3                                   ; $1bf10
		blt.w   EraseSpriteB_Lines                        ; $1bf14
		move.w  #$c8,d6                                   ; $1bf18
		sub.w   d2,d6                                     ; $1bf1c
EraseSpriteB_Lines:
		subq.w  #$1,d6                                    ; $1bf1e
		mulu.w  #$a0,d2                                   ; $1bf20
		andi.w  #$f8,d1                                   ; $1bf24
		move.w  d1,d5                                     ; $1bf28
		lsr.w   #$2,d5                                    ; $1bf2a
		add.w   d5,d2                                     ; $1bf2c
		andi.w  #$7ffe,d2                                 ; $1bf2e
		adda.l  d2,a1                                     ; $1bf32
		suba.l  #$4,a1                                    ; $1bf34
		move.l  a1,d4                                     ; $1bf3a
		andi.l  #$7ffe,d4                                 ; $1bf3c
		addi.l  #$2c5ca,d4                                ; $1bf42
		movea.l d4,a2                                     ; $1bf48
		move.l  (EdgeMaskMid).l,d5                        ; $1bf4a
		cmpi.w  #$10,d1                                   ; $1bf50
		bge.w   EraseSpriteB_RightEdge                    ; $1bf54
		move.l  (EdgeMaskLeft).l,d5                       ; $1bf58
		cmpi.w  #$8,d1                                    ; $1bf5e
		blt.w   EraseSpriteB_Exit                         ; $1bf62
		bra.b   EraseSpriteB_Go                           ; $1bf66
EraseSpriteB_RightEdge:
		cmpi.w  #$a8,d1                                   ; $1bf68
		blt.w   EraseSpriteB_Go                           ; $1bf6c
		move.l  (EdgeMaskRight).l,d5                      ; $1bf70
		cmpi.w  #$b0,d1                                   ; $1bf76
		bge.w   EraseSpriteB_Exit                         ; $1bf7a
EraseSpriteB_Go:
		swap    d5                                        ; $1bf7e
EraseSpriteB_Loop:
		moveq   #0,d0                                     ; $1bf80
		move.w  (a0),d0                                   ; $1bf82
		ror.l   d7,d0                                     ; $1bf84
		and.l   d5,d0                                     ; $1bf86
		not.l   d0                                        ; $1bf88
		swap    d0                                        ; $1bf8a
		and.l   d0,(a1)                                   ; $1bf8c
		and.l   d0,$28(a1)                                ; $1bf8e
		and.l   d0,$50(a1)                                ; $1bf92
		and.l   d0,$78(a1)                                ; $1bf96
		lea.l   $a0(a1),a1                                ; $1bf9a
		lea.l   $a0(a0),a0                                ; $1bf9e
		dbra    d6,EraseSpriteB_Loop                      ; $1bfa2
EraseSpriteB_Exit:
		rts                                               ; $1bfa6

;-----------------------------------------------------------------------------
; EraseSpriteBW - never called: OR the arena picture back under the
; plane-0 outline (undoes EraseSpriteB). x in pixels despite the W;
; y only 0-255. EraseSpriteHit does the same and also tests.
;-----------------------------------------------------------------------------
EraseSpriteBW:
		andi.l  #$1ff,d1                                  ; $1bfa8
		move.w  d1,d7                                     ; $1bfae
		andi.w  #$f,d7                                    ; $1bfb0
		lsr.w   #$1,d1                                    ; $1bfb4
		andi.l  #$ff,d2                                   ; $1bfb6
		cmpi.w  #$c8,d2                                   ; $1bfbc
		bge.w   EraseSpriteBW_Exit                        ; $1bfc0
		move.w  d2,d3                                     ; $1bfc4
		add.w   d6,d3                                     ; $1bfc6
		cmpi.w  #$c9,d3                                   ; $1bfc8
		blt.w   EraseSpriteBW_Lines                       ; $1bfcc
		move.w  #$c8,d6                                   ; $1bfd0
		sub.w   d2,d6                                     ; $1bfd4
EraseSpriteBW_Lines:
		subq.w  #$1,d6                                    ; $1bfd6
		mulu.w  #$a0,d2                                   ; $1bfd8
		andi.w  #$f8,d1                                   ; $1bfdc
		move.w  d1,d5                                     ; $1bfe0
		lsr.w   #$2,d5                                    ; $1bfe2
		add.w   d5,d2                                     ; $1bfe4
		andi.w  #$7ffe,d2                                 ; $1bfe6
		adda.l  d2,a1                                     ; $1bfea
		suba.l  #$4,a1                                    ; $1bfec
		move.l  a1,d4                                     ; $1bff2
		andi.l  #$7ffe,d4                                 ; $1bff4
		addi.l  #$2c5ca,d4                                ; $1bffa
		movea.l d4,a2                                     ; $1c000
		move.l  (EdgeMaskMid).l,d5                        ; $1c002
		cmpi.w  #$10,d1                                   ; $1c008
		bge.w   EraseSpriteBW_RightEdge                   ; $1c00c
		move.l  (EdgeMaskLeft).l,d5                       ; $1c010
		cmpi.w  #$8,d1                                    ; $1c016
		blt.w   EraseSpriteBW_Exit                        ; $1c01a
		bra.b   EraseSpriteBW_Go                          ; $1c01e
EraseSpriteBW_RightEdge:
		cmpi.w  #$a8,d1                                   ; $1c020
		blt.w   EraseSpriteBW_Go                          ; $1c024
		move.l  (EdgeMaskRight).l,d5                      ; $1c028
		cmpi.w  #$b0,d1                                   ; $1c02e
		bge.w   EraseSpriteBW_Exit                        ; $1c032
EraseSpriteBW_Go:
		swap    d5                                        ; $1c036
EraseSpriteBW_Loop:
		moveq   #0,d0                                     ; $1c038
		move.w  (a0),d0                                   ; $1c03a
		ror.l   d7,d0                                     ; $1c03c
		and.l   d5,d0                                     ; $1c03e
		swap    d0                                        ; $1c040
		move.l  d0,d1                                     ; $1c042
		and.l   (a2),d1                                   ; $1c044
		or.l    d1,(a1)                                   ; $1c046
		move.l  d0,d1                                     ; $1c048
		and.l   $28(a2),d1                                ; $1c04a
		or.l    d1,$28(a1)                                ; $1c04e
		move.l  d0,d1                                     ; $1c052
		and.l   $50(a2),d1                                ; $1c054
		or.l    d1,$50(a1)                                ; $1c058
		and.l   $78(a2),d0                                ; $1c05c
		or.l    d0,$78(a1)                                ; $1c060
		lea.l   $a0(a2),a2                                ; $1c064
		lea.l   $a0(a1),a1                                ; $1c068
		lea.l   $a0(a0),a0                                ; $1c06c
		dbra    d6,EraseSpriteBW_Loop                     ; $1c070
EraseSpriteBW_Exit:
		rts                                               ; $1c074

;-----------------------------------------------------------------------------
; EraseSpriteHit - for the black-hole sprites (EraseSpriteB): OR the
; arena picture back under the plane-0 outline at x (pixels), y,
; undoing the hole, and test the outline against last frame's
; masks: d3 = overlap with the fighters, d4 = with other sprites
; (both 0 if none).
;-----------------------------------------------------------------------------
; Called from FragmentHitsPlayer, KickBomb
EraseSpriteHit:
		andi.l  #$1ff,d1                                  ; $1c076
		move.w  d1,d7                                     ; $1c07c
		andi.w  #$f,d7                                    ; $1c07e
		lsr.w   #$1,d1                                    ; $1c082
		andi.l  #$ff,d2                                   ; $1c084
		cmpi.w  #$c8,d2                                   ; $1c08a
		bge.w   EraseSpriteHit_Miss                       ; $1c08e
		move.w  d2,d3                                     ; $1c092
		add.w   d6,d3                                     ; $1c094
		cmpi.w  #$c9,d3                                   ; $1c096
		blt.w   EraseSpriteHit_Lines                      ; $1c09a
		move.w  #$c8,d6                                   ; $1c09e
		sub.w   d2,d6                                     ; $1c0a2
EraseSpriteHit_Lines:
		subq.w  #$1,d6                                    ; $1c0a4
		mulu.w  #$a0,d2                                   ; $1c0a6
		andi.w  #$f8,d1                                   ; $1c0aa
		move.w  d1,d5                                     ; $1c0ae
		lsr.w   #$2,d5                                    ; $1c0b0
		add.w   d5,d2                                     ; $1c0b2
		andi.w  #$7ffe,d2                                 ; $1c0b4
		adda.l  d2,a1                                     ; $1c0b8
		suba.l  #$4,a1                                    ; $1c0ba
		move.l  a1,d4                                     ; $1c0c0
		andi.l  #$7ffe,d4                                 ; $1c0c2
		addi.l  #$2c5ca,d4                                ; $1c0c8
		movea.l d4,a2                                     ; $1c0ce
		move.l  (EdgeMaskMid).l,d5                        ; $1c0d0
		cmpi.w  #$10,d1                                   ; $1c0d6
		bge.w   EraseSpriteHit_RightEdge                  ; $1c0da
		move.l  (EdgeMaskLeft).l,d5                       ; $1c0de
		cmpi.w  #$8,d1                                    ; $1c0e4
		blt.w   EraseSpriteHit_Miss                       ; $1c0e8
		bra.b   EraseSpriteHit_Go                         ; $1c0ec
EraseSpriteHit_RightEdge:
		cmpi.w  #$a8,d1                                   ; $1c0ee
		blt.w   EraseSpriteHit_Go                         ; $1c0f2
		move.l  (EdgeMaskRight).l,d5                      ; $1c0f6
		cmpi.w  #$b0,d1                                   ; $1c0fc
		bge.w   EraseSpriteHit_Miss                       ; $1c100
EraseSpriteHit_Go:
		swap    d5                                        ; $1c104
		moveq   #0,d3                                     ; $1c106
		move.l  d3,d4                                     ; $1c108
		move.l  a1,d1                                     ; $1c10a
		andi.l  #$7ffe,d1                                 ; $1c10c
		divu.w  #$a0,d1                                   ; $1c112
		move.l  d1,d0                                     ; $1c116
		mulu.w  #$28,d1                                   ; $1c118
		swap    d0                                        ; $1c11c
		add.w   d0,d1                                     ; $1c11e
		movea.l (HitMaskFighters).l,a3                    ; $1c120
		movea.l (HitMaskSprites).l,a4                     ; $1c126
		adda.l  d1,a3                                     ; $1c12c
		adda.l  d1,a4                                     ; $1c12e
EraseSpriteHit_Loop:
		moveq   #0,d0                                     ; $1c130
		move.w  (a0),d0                                   ; $1c132
		ror.l   d7,d0                                     ; $1c134
		and.l   d5,d0                                     ; $1c136
		swap    d0                                        ; $1c138
		move.l  (a3),d2                                   ; $1c13a
		and.l   d0,d2                                     ; $1c13c
		or.l    d2,d3                                     ; $1c13e
		move.l  (a4),d2                                   ; $1c140
		and.l   d0,d2                                     ; $1c142
		or.l    d2,d4                                     ; $1c144
		lea.l   $28(a3),a3                                ; $1c146
		lea.l   $28(a4),a4                                ; $1c14a
		move.l  d0,d1                                     ; $1c14e
		and.l   (a2),d1                                   ; $1c150
		or.l    d1,(a1)                                   ; $1c152
		move.l  d0,d1                                     ; $1c154
		and.l   $28(a2),d1                                ; $1c156
		or.l    d1,$28(a1)                                ; $1c15a
		move.l  d0,d1                                     ; $1c15e
		and.l   $50(a2),d1                                ; $1c160
		or.l    d1,$50(a1)                                ; $1c164
		and.l   $78(a2),d0                                ; $1c168
		or.l    d0,$78(a1)                                ; $1c16c
		lea.l   $a0(a2),a2                                ; $1c170
		lea.l   $a0(a1),a1                                ; $1c174
		lea.l   $a0(a0),a0                                ; $1c178
		dbra    d6,EraseSpriteHit_Loop                    ; $1c17c
		move.l  d3,d2                                     ; $1c180
		or.l    d4,d2                                     ; $1c182
		bne.w   EraseSpriteHit_Exit                       ; $1c184
EraseSpriteHit_Miss:
		clr.l   d3                                        ; $1c188
		clr.l   d4                                        ; $1c18a
EraseSpriteHit_Exit:
		rts                                               ; $1c18c
