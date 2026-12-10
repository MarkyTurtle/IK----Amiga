;=============================================================================
; IK+ (International Karate+) - Amiga, System 3 / Archer Maclean, 1988
; Boot block: disk sectors 0-1 (1024 bytes)
;
; Kickstart reads these two sectors to memory, checks the "DOS" id and the
; checksum, then calls the code at offset 12 with:
;   a1 = trackdisk.device IOStdReq already open on DF0:
;   a6 = ExecBase
; Returning d0=0 / a0=dos.library init would boot AmigaDOS normally; this
; boot block never does that on success - it loads the custom stage-2
; loader (sectors 2-6) and jumps into it, never returning to the OS.
;
; The disk *is* a valid OFS AmigaDOS volume ("IK+", root block 880), so
; Workbench can mount it, but the boot never goes through dos.library.
;
; Rebuild:  vasmm68k_mot -Fbin -no-opt -o bootblock.bin bootblock.s
;           (byte-identical to the original; if the code is changed, the
;            checksum long at offset 4 must be recalculated - see
;            tools/bootsum.py)
;=============================================================================

; exec.library LVOs
_LVOForbid		equ	-$84
_LVOSuperState		equ	-$96
_LVOAllocMem		equ	-$c6
_LVODoIO		equ	-$1c8
; IOStdReq offsets
IO_COMMAND		equ	$1c
IO_ERROR		equ	$1f
IO_LENGTH		equ	$24
IO_DATA			equ	$28
IO_OFFSET		equ	$2c
CMD_READ		equ	2
MEMF_CHIP		equ	$2
MEMF_CLEAR		equ	$10000

STAGE2_OFFSET		equ	$400		; byte offset on disk = sector 2
STAGE2_SIZE		equ	$a00		; 5 sectors (2-6)

		section	bootblock,code_c
		org	$0

BootBlock:
		dc.b	'DOS',0			; DiskType: OFS
		dc.l	$280041d6		; boot block checksum
		dc.l	880			; root block (standard for DD)

;-----------------------------------------------------------------------------
; BootEntry - offset $0c
;-----------------------------------------------------------------------------
BootEntry:
		move.l	a1,-(a7)		; keep the trackdisk IORequest
		move.l	#STAGE2_SIZE,d0		; $a00 bytes
		move.l	#MEMF_CHIP|MEMF_CLEAR,d1 ; chip RAM (disk DMA target), cleared
		movea.l	$4.w,a6
		jsr	_LVOAllocMem(a6)
		movea.l	d0,a3			; a3 = stage-2 buffer
		movea.l	(a7)+,a1
		tst.l	d0
		beq.b	.fail			; no memory -> return error to Kickstart

		movea.l	a1,a2			; a2 = IORequest (DoIO trashes a1)
.retry:
		move.l	a3,IO_DATA(a1)		; read into our buffer
		move.l	#STAGE2_SIZE,IO_LENGTH(a1)
		move.l	#STAGE2_OFFSET,IO_OFFSET(a1)
		move.w	#CMD_READ,IO_COMMAND(a1)
		movea.l	$4.w,a6
		jsr	_LVODoIO(a6)		; synchronous read of sectors 2-6
		movea.l	a2,a1
		move.b	IO_ERROR(a1),d0
		bne.b	.retry			; any error -> just try again (forever)

		movea.l	$4.w,a6
		jsr	_LVOForbid(a6)		; stop task switching
		movea.l	$4.w,a6
		jsr	_LVOSuperState(a6)	; enter supervisor mode
		jmp	(a3)			; -> Stage2_Start (see loader.s)

.fail:
		moveq	#-1,d0			; boot failure
		rts

		dc.l	0			; padding ($6c-$6f)

;-----------------------------------------------------------------------------
; Rob Northen's Copylock copyright string - an identifying label left in the
; boot block by the protection's mastering tools. Nothing in the boot block
; or the stage-2 loader references it.
;-----------------------------------------------------------------------------
		dc.b	'Copylock Amiga (c)1988-90 Rob Northen Computing, U.K. '
		dc.b	'All Rights Reserved.',0

		dcb.b	1024-*,0		; rest of the two sectors is empty
