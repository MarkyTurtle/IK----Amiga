; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Title and arena pictures
; $248ca-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; TitlePicture - 320x200x4, ST layout
;-----------------------------------------------------------------------------
TitlePicture:
		incbin	"../original/data/bin/title_st.bin"		; $248ca-$2c5c9 (32000 bytes)
TitleHelpPage		equ	TitlePicture+$14	; $248de
TitleCredits		equ	TitlePicture+$4b00	; $293ca
TitleStudioPanel		equ	TitlePicture+$4b14	; $293de
TitleMusicCredit		equ	TitlePicture+$6400	; $2acca

;-----------------------------------------------------------------------------
; ArenaPicture - 320x200x4, ST layout
;-----------------------------------------------------------------------------
ArenaPicture:
		incbin	"../original/data/bin/arena_st.bin"		; $2c5ca-$342c9 (32000 bytes)
