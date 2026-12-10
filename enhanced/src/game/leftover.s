; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Leftover memory from the development machine
; $57810-  (enhanced copy: edit this file)
;=============================================================================

LeftoverMemory:
		incbin	"../original/data/bin/leftover.bin"		; $57810-$58dff (5616 bytes)
FighterFrameTableMirrored		equ	LeftoverMemory+$10	; $57820
