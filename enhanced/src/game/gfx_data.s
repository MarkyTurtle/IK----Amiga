; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Fixed-frame set-up, erase lists, sprite sheet
; $1c18e-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; FixFrameTable - never called: a one-off development fix-up left in.
; Subtracts $20 from both words of 96 longwords from FighterFrameTable
; and from the word $4000 past each, resets the stack, clears
; its own first 40 bytes and restarts the game at $600.
;-----------------------------------------------------------------------------
FixFrameTable:
		movea.l #FighterFrameTable,a2                     ; $1c18e
		move.w  #$5f,d7                                   ; $1c194
		move.w  #$20,d6                                   ; $1c198
FixFrameTable_Loop:
		sub.w   d6,(a2)+                                  ; $1c19c
		sub.w   d6,(a2)+                                  ; $1c19e
		sub.w   d6,$4000(a2)                              ; $1c1a0
		dbra    d7,FixFrameTable_Loop                     ; $1c1a4
		nop                                               ; $1c1a8
		movea.l #$528,a7                                  ; $1c1aa
		lea.l   (CopperInterrupt_Go).w,a2                 ; $1c1b0
		lea.l   (FixFrameTable).l,a3                      ; $1c1b4
		move.w  #$9,d0                                    ; $1c1ba
FixFrameTable_Loop2:
		clr.l   (a3)+                                     ; $1c1be
		dbra    d0,FixFrameTable_Loop2                    ; $1c1c0
		jmp     (GameEntry).w                             ; $1c1c4
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $1c1c8  not used
		dc.b	$00,$00,$00,$00	; $1c1d8
EraseListA:
		dcb.b	1024,0			; $1c1dc-$1c5db
EraseListB:
		dcb.b	1152,0			; $1c5dc-$1ca5b

;-----------------------------------------------------------------------------
; SpriteSheetPicture - 320x200x4, ST layout (converted at start-up)
;-----------------------------------------------------------------------------
SpriteSheetPicture:
		incbin	"../original/data/bin/sprite_sheet_st.bin"		; $1ca5c-$2475b (32000 bytes)
