; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Leftover memory from the development machine
; $57810-  (enhanced copy: edit this file)
;=============================================================================
; ENHANCED: the original image ends with 5,616 bytes left over from the
; development machine ($57810-$58DFF, original/data/bin/leftover.bin). Nothing
; reads them: BuildMirroredFighters writes the mirrored frames over them from
; $57820 at start-up. (Checked: with them zeroed, memory outside that area is
; the same as the original's over 7,000 frames of attract mode and a game.) So
; the enhanced image stops here and they are not on the disk: the space is for
; new code. The loader's zero padding (enhanced/tools/build_disk.py) fills the
; rest of what it reads.
;
; The mirrored frames take $F5E0 bytes from FighterFrameTableMirrored
; ($57820-$66DFF in the original), and must stay below the screens at $70000.

LeftoverMemory:
; the code finds a mirrored frame at its frame's address + $F600 (gfxsetup.s)
FighterFrameTableMirrored		equ	FighterFrameTable+$f600	; $57820
MIRRORED_END				equ	FighterFrameTableMirrored+$f5e0

	iflt	FighterFrameTableMirrored-LeftoverMemory
	fail	"the mirrored fighter frames would overlap the end of the image"
	endif

	ifgt	MIRRORED_END-$70000
	fail	"the mirrored fighter frames would overlap the screen at $70000"
	endif
