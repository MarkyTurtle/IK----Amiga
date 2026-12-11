; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Fixed-frame set-up, erase lists, sprite sheet
; $1c18e-  (enhanced copy: edit this file)
;=============================================================================


; ENHANCED: FixFrameTable removed (never called; see enhanced/TODO.md)
EraseListA:
		dcb.b	1024,0			; $1c1dc-$1c5db
EraseListB:
		dcb.b	1152,0			; $1c5dc-$1ca5b

;-----------------------------------------------------------------------------
; SpriteSheetPicture - 320x200x4, ST layout (converted at start-up)
;-----------------------------------------------------------------------------
SpriteSheetPicture:
		incbin	"../original/data/bin/sprite_sheet_st.bin"		; $1ca5c-$2475b (32000 bytes)
