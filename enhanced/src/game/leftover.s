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
; The mirrored frames take $F5F8 bytes from FighterFrameTableMirrored (the last
; byte BuildMirroredFighters writes; 8 bytes short of MaskRam in the original)
; ($57820-$66E17 in the original); MaskRam follows them (below).

LeftoverMemory:
; the code finds a mirrored frame at its frame's address + $F600 (gfxsetup.s)
FighterFrameTableMirrored		equ	FighterFrameTable+$f600	; $57820
MIRRORED_END				equ	FighterFrameTableMirrored+$f5f8

	iflt	FighterFrameTableMirrored-LeftoverMemory
	fail	"the mirrored fighter frames would overlap the end of the image"
	endif

; MaskRam, the four one-plane 8,000-byte masks ($2000 apart: the hit masks in a
; bout, the outline mask and echo history in attract mode), follows the mirrored
; frames. In the original they were at $66E20, 32 bytes after them, and the
; image's first enhanced growth ran the mirrored frames into them. The last
; byte in use is MaskRam+$7F5B ($6ED7B in the original: the fourth mask, then
; the echo history's tail), and the screens start at $70000. So the image can
; grow by about 4.7 KB, on a 512K machine, before something has to move.
MaskRam					equ	(MIRRORED_END+$1f)&~$1f

	ifgt	MaskRam+$7f5c-$70000
	fail	"the masks after the mirrored fighter frames would reach the screen at $70000"
	endif
