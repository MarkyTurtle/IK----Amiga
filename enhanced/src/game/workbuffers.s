; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Work buffers used by the title effects
; $0312c-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; WorkBuffers - $1cf4 bytes of zeros on disk: run-time buffers
;-----------------------------------------------------------------------------
WorkBuffers:
		dcb.b	7412,0			; $0312c-$04e1f
