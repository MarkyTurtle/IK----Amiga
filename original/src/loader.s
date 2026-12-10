;=============================================================================
; IK+ (International Karate+) - Amiga, System 3 / Archer Maclean, 1988
; Stage-2 loader: disk sectors 2-6 (byte offset $400-$dff, $a00 bytes)
;
; Hand-commented source. Rebuilds byte-identical to the original sectors:
;     vasmm68k_mot -Fbin -no-opt -o loader.bin loader.s
; See docs/LOADER.md for diagrams of the stack frame, the MFM buffer and the
; two-pass track read.
;
; HOW IT GETS HERE
;   The boot block AllocMem()s $a00 bytes of chip RAM, reads sectors 2-6 into
;   it with trackdisk.device, calls Forbid() and SuperState(), and jumps to
;   offset 0. So we start in supervisor mode with the OS still in memory.
;
; WHAT IT DOES
;   1. Stage2_Start  - shuts the OS out (interrupts, copper, palette, sprites)
;                      and copies itself to $7c066, just below the top of
;                      512K chip RAM, so low memory is free for the game.
;   2. LoadGame      - reads sectors 100-807 (708 x 512 = 362,496 bytes) to
;                      $600 with RN_DiskIO, retrying forever, then jmp $600.
;   3. RN_DiskIO     - Rob Northen Computing's general-purpose trackloader:
;                      read, write and format of standard AmigaDOS-format
;                      tracks (11 x 512-byte sectors, $4489 sync), driving the
;                      hardware directly (CIA drive control, disk DMA, blitter
;                      MFM decode/encode, CIA-B timer for delays/timeouts).
;                      This game only ever uses the read command.
;
; The code is position-independent (all PC-relative or absolute hardware
; addresses), which is what lets it be relocated before it runs.
;=============================================================================

;-----------------------------------------------------------------------------
; Hardware
;-----------------------------------------------------------------------------
CUSTOM		equ	$dff000
DMACONR		equ	$002
INTREQR		equ	$01e		; byte $1f holds bits 0-7 (bit 1 = DSKBLK)
DSKPTH		equ	$020
DSKLEN		equ	$024
BLTCON0		equ	$040
BLTCON1		equ	$042
BLTAFWM		equ	$044		; + BLTALWM at $046 (written as one long)
BLTBPTH		equ	$04c
BLTAPTH		equ	$050
BLTDPTH		equ	$054
BLTSIZE		equ	$058
BLTBMOD		equ	$062
BLTAMOD		equ	$064
BLTDMOD		equ	$066
BLTCDAT		equ	$070
DSKSYNC		equ	$07e
DMACON		equ	$096
INTENA		equ	$09a
INTREQ		equ	$09c
ADKCON		equ	$09e
SPR0DATA	equ	$144
COLOR00		equ	$180

CIAA_PRA	equ	$bfe001		; bit 2 /CHNG  bit 3 /WPRO  bit 4 /TK0
CIAB_PRB	equ	$bfd100		; bit 7 /MTR  bits 6-3 /SEL3-/SEL0
					; bit 2 /SIDE  bit 1 DIR  bit 0 /STEP
CIAB_TALO	equ	$bfd400
CIAB_TAHI	equ	$bfd500
CIAB_CRA	equ	$bfde00		; bit 0 START  bit 3 RUNMODE (one-shot)

;-----------------------------------------------------------------------------
; RN_DiskIO stack frame - "link a6,#-FRAME_SIZE"
;
;   higher addresses
;   $38(a6)  return address into the caller
;   $04(a6)  d1-d7/a0-a5 saved by movem (13 longs; d1 lowest, at $04(a6))
;   $00(a6)  caller's a6 (pushed by link)
;   -$02 .. -$24(a6)  locals below, $24 bytes; a7 = a6-$24 while running
;
; All state lives here, so the routine needs no variables of its own.
;-----------------------------------------------------------------------------
FRAME_SIZE	equ	$24
FR_DRIVE	equ	-$24		; .w drive 0-3 (d0 bits 0-1)
FR_START	equ	-$22		; .w first sector requested (d1)
FR_REMAIN	equ	-$20		; .w sectors still to transfer (d2)
FR_CMD		equ	-$1e		; .w d3: bit 15 = motor off when done
FR_CMDCODE	equ	-$1d		; .b     low byte = 0 read, 1 write, 2 format
FR_DATA		equ	-$1c		; .l data buffer pointer, moves on per track
FR_MFMBUF	equ	-$18		; .l MFM work buffer (a1)
FR_STEP		equ	-$14		; .w track step: 1 = both sides (AmigaDOS
					;    numbering), 2 = side 0 only (d0 bit 2)
FR_TRACK	equ	-$12		; .w current track = cylinder*2 + side
FR_FIRST	equ	-$10		; .w first wanted sector within this track
FR_WANT		equ	-$0e		; .w sectors wanted from this track
FR_PART1	equ	-$0c		; .w sectors before the track gap (1st DMA)
FR_PART2	equ	-$0a		; .w sectors after the track gap (2nd DMA)
FR_SLOT		equ	-$08		; .w buffer slot being decoded (0-10)
FR_SLOTLO	equ	-$07		; .b   low byte of FR_SLOT
FR_DONE		equ	-$06		; .w sectors transferred from this track
FR_DONEMAP	equ	-$04		; .w bit n set = sector n done
FR_NODMA	equ	-$02		; .w always 0: a fake INTREQR for pass 2
SAVED_D1	equ	FRAME_SIZE+4	; caller's saved d1, relative to a7

;-----------------------------------------------------------------------------
; MFM work buffer layout (needs $32c6 bytes of chip RAM)
;
;   +$0000  $400 bytes of gap ($aaaa = MFM zeros). Only used for writes: it
;           is written first so the end of the track can overlap it.
;   +$0400  11 sector slots of $440 bytes, one standard MFM sector each:
;
;   slot+$00  $aaaaaaaa   gap word; also the "done" marker of the slot before
;   slot+$04  $4489       the sync word the DMA matched (put back by code)
;   slot+$06  $4489       second sync - disk DMA writes from here
;   slot+$08  info        odd/even longs: $ff, track, sector, sectors-to-gap
;   slot+$10  label       16 bytes odd/even (unused, zero)
;   slot+$30  header sum  odd/even long over info+label
;   slot+$38  data sum    odd/even long over the data
;   slot+$40  data        512 odd bits, then 512 even bits
;-----------------------------------------------------------------------------
TRACK_GAP	equ	$400
SLOT_SIZE	equ	$440
MFMBUF_SIZE	equ	TRACK_GAP+11*SLOT_SIZE	; $32c0
SL_SYNC		equ	$04
SL_DMA		equ	$06
SL_INFO		equ	$08
SL_HDRSUM	equ	$30
SL_DATASUM	equ	$38
SL_DATA		equ	$40

; Error codes returned in d0 (0 = OK, and Z is set on return)
ERR_NOHEADER	equ	$18		; no valid sector header found on the track
ERR_DATASUM	equ	$19		; data checksum wrong
ERR_MISSING	equ	$1a		; not all wanted sectors found on the track
ERR_BADHEADER	equ	$1b		; header: format byte not $ff, wrong track,
					; or bad sector / gap count
ERR_PROTECTED	equ	$1c		; disk is write-protected
ERR_NODISK	equ	$1d		; no disk in the drive
ERR_RANGE	equ	$1e		; start+count beyond sector 1759, or track 0
					; not found when recalibrating
; -1 = timeout (disk DMA never finished, or a sector never arrived)

		section	loader,code_c
		org	$0

;=============================================================================
; Stage2_Start - entered from the boot block with jmp (a3)
;=============================================================================
Stage2_Start:
		lea.l   Supervisor_Entry(pc),a0		; point the TRAP #0 vector
		move.l  a0,$80.w			; at the next instruction
		trap    #$0				; and take it. We are already
							; in supervisor mode (boot block
							; SuperState), so this just
							; guarantees it.
Supervisor_Entry:
		ori.w   #$700,sr			; CPU interrupt mask = 7
		move.w  #$7fff,CUSTOM+INTENA		; disable every interrupt source
		move.w  #$80,CUSTOM+DMACON		; copper DMA off (OS display stops)
		lea.l   $80000.l,a7			; supervisor stack at the top of
							; 512K chip RAM
		lea.l   CUSTOM+COLOR00,a0		; all 16 colours black
		move.w  #$f,d0
.black:		move.w  #$0,(a0)+
		dbra    d0,.black
		move.w  #$c020,CUSTOM+INTENA		; INTEN + VERTB enabled in Paula,
							; but the CPU mask stays at 7 so
							; nothing is serviced yet
		lea.l   CUSTOM+SPR0DATA,a0		; clear SPRxDATA/SPRxDATB of all 8
		moveq   #7,d0				; sprites (registers 8 bytes
.sprites:	clr.l   (a0)				; apart) so no OS sprite junk
		addq.w  #$8,a0				; stays on screen
		dbra    d0,.sprites

; Relocate. a0 = end of the code ($8fe in the AllocMem buffer); copy the $89a
; bytes below it (LoadGame..DriveTrackTable, $64-$8fd) down to end just under
; $80000-$3700 = $7c900, so LoadGame lands at $7c066. The MFM buffer then
; starts at $7c900 and ends at $7fbc6, leaving about 1K of stack under $80000.
		lea.l   MFMBuffer(pc),a0		; source end
		lea.l   -$3700(a7),a1			; destination end = $7c900
		move.l  #$899,d0			; $89a bytes
.copy:		move.b  -(a0),-(a1)			; copy downwards
		dbra    d0,.copy
		jmp     (a1)				; a1 = $7c066 = LoadGame

;=============================================================================
; LoadGame - (runs at $7c066)
; Read the whole game, drive 0 sectors 100-807 (tracks 9-73), to $600 and
; start it. A failed read is simply retried for ever.
;=============================================================================
LoadGame:
		moveq   #0,d0				; drive 0, both sides
		move.w  #$64,d1				; first sector: 100 (track 9, sector 1)
		move.w  #$2c4,d2			; 708 sectors = 362,496 bytes
		move.w  #$8000,d3			; read, motor off when done
		lea.l   $600.l,a0			; destination
		lea.l   MFMBuffer(pc),a1		; MFM work buffer ($7c900)
		bsr.w   RN_DiskIO
		bne.b   LoadGame			; error -> start again
		jmp     (a0)				; a0 preserved: jmp $600

;=============================================================================
; RN_DiskIO - Rob Northen Computing trackloader
;
; in:   d0.w  bits 0-1 drive (0-3); bit 2 set = use side 0 only (tracks
;             step by 2; sector numbers count cylinders), clear = normal
;             AmigaDOS numbering across both sides
;       d1.w  first sector (0-1759)
;       d2.w  number of sectors (0 = do nothing, return OK)
;       d3.w  bit 15 = switch the motor off when finished
;             low byte = command: 0 read, 1 write, 2 format
;       a0.l  data buffer (read: destination, write: source)
;       a1.l  MFM work buffer, $32c6 bytes of chip RAM
; out:  d0.l  0 = OK (Z set), else an error code (Z clear)
;       d1.l  on error: the sector number being worked on
;       all other registers preserved
;=============================================================================
RN_DiskIO:
		movem.l d1-d7/a0-a5,-(a7)		; save 13 registers
		link.w  a6,#-FRAME_SIZE			; a6 = frame, $24 bytes of locals
		move.w  d0,d4				; drive = d0 & 3
		andi.w  #$3,d4
		move.w  d4,FR_DRIVE(a6)
		move.w  d1,FR_START(a6)			; keep all the arguments
		move.w  d2,FR_REMAIN(a6)
		move.w  d3,FR_CMD(a6)
		move.l  a0,FR_DATA(a6)
		move.l  a1,FR_MFMBUF(a6)
		ror.w   #$2,d0				; step = (d0 bit 2) + 1
		andi.w  #$1,d0
		addq.w  #$1,d0
		move.w  d0,FR_STEP(a6)
		moveq   #0,d0				; result 0
		move.w  d2,d3
		beq.w   DIO_Finish			; 0 sectors: nothing to do
		moveq   #ERR_RANGE,d0
		add.w   d1,d3				; start + count must not pass
		cmp.w   #$6e0,d3			; 1760 (80 cyl x 2 sides x 11)
		bgt.w   DIO_Exit			; (motor not touched yet)
		andi.l  #$ffff,d1			; d1 = start / 11:
		divu.w  #$b,d1				;   low word = track, high = sector
		cmpi.w  #$1,FR_STEP(a6)
		beq.b   .gottrack
		add.w   d1,d1				; side 0 only: track = cylinder*2
.gottrack:	move.w  d1,FR_TRACK(a6)
		swap    d1
		move.w  d1,FR_FIRST(a6)			; sector within the first track
		bsr.w   MotorOn				; select drive, motor on, 200ms
		tst.b   FR_CMDCODE(a6)
		beq.b   DIO_TrackLoop
		bsr.w   FillMFMBuffer			; write/format: pre-fill with gap

; One track per pass round this loop.
DIO_TrackLoop:
		move.w  FR_FIRST(a6),d0			; wanted = min(11 - first,
		moveq   #11,d1				;              remaining)
		sub.w   d0,d1
		cmp.w   FR_REMAIN(a6),d1
		ble.b   .setwant
		move.w  FR_REMAIN(a6),d1
.setwant:	move.w  d1,FR_WANT(a6)
		bsr.w   ReadTrack			; read (and, for write, encode)
		bne.b   DIO_Finish
		tst.b   FR_CMDCODE(a6)
		beq.b   .next
		bsr.w   WriteTrack			; write/format: write it back
		bne.b   DIO_Finish
.next:		move.w  FR_REMAIN(a6),d0		; remaining -= wanted
		sub.w   FR_WANT(a6),d0
		beq.b   DIO_Finish			; all done (d0 = 0)
		move.w  d0,FR_REMAIN(a6)
		move.w  FR_WANT(a6),d0			; data += wanted * 512
		lsl.l   #$8,d0
		add.l   d0,d0
		add.l   d0,FR_DATA(a6)
		clr.w   FR_FIRST(a6)			; later tracks start at sector 0
		move.w  FR_STEP(a6),d0			; next track (+1, or +2 when
		add.w   d0,FR_TRACK(a6)			; using side 0 only)
		bra.b   DIO_TrackLoop

; d0 = result. Motor off if asked, let the blitter finish, and on an error
; work out the sector number and put it in the caller's saved d1.
DIO_Finish:
		move.l  d0,-(a7)
		bsr.w   MotorOffIfAsked
		bsr.w   WaitBlitter
		move.l  (a7)+,d0
		beq.b   DIO_Exit
		moveq   #0,d1				; sector = cylinder-or-track * 11
		move.w  FR_TRACK(a6),d1			;        + first + done
		cmpi.w  #$1,FR_STEP(a6)
		beq.b   .mul
		lsr.w   #$1,d1
.mul:		mulu.w  #$b,d1
		add.w   FR_FIRST(a6),d1
		add.w   FR_DONE(a6),d1
		move.l  d1,SAVED_D1(a7)			; a7 = a6-$24, so this is the
							; d1 that movem restores below
DIO_Exit:
		unlk    a6				; drop the locals
		tst.l   d0				; Z = success (movem keeps flags)
		movem.l (a7)+,d1-d7/a0-a5
		rts

;=============================================================================
; ReadTrack - get the current track into the MFM buffer
;
; For read: decode the wanted sectors to the data buffer.
; For write: read the whole track and encode the new sectors into it (read-
;            modify-write), so the other sectors are written back unchanged.
; For format: nothing to read.
;
; The track is read in two disk DMA transfers so the code never waits a full
; revolution:
;   1. a short probe read tells which sector is under the head and how many
;      sectors are left before the track gap (FindFirstSector);
;   2. DMA #1 reads those sectors (FR_PART1), and is decoded while it runs;
;   3. DMA #2, started as soon as #1 ends, picks up the sectors after the gap
;      (FR_PART2 = 11 - FR_PART1), again decoded as they arrive.
; A sector's slot is complete when the DMA has overwritten the zeroed long
; at the start of the next slot, so decoding can follow the DMA closely.
; Five attempts; between attempts the head is moved away and recalibrated.
;=============================================================================
ReadTrack:
		moveq   #4,d4				; 5 attempts
RT_Attempt:
		clr.w   FR_DONEMAP(a6)
		clr.w   FR_DONE(a6)
		clr.w   FR_SLOT(a6)
		move.w  FR_TRACK(a6),d2
		bsr.w   SeekCylinder
		bne.w   RT_Retry
		moveq   #ERR_NODISK,d0
		btst.b  #$2,CIAA_PRA			; /CHNG low = disk removed
		beq.w   RT_Retry
		moveq   #0,d0
		cmpi.b  #$2,FR_CMDCODE(a6)
		beq.w   RT_Done				; format: no need to read
		movea.l FR_MFMBUF(a6),a5		; a5 = slot 0
		lea.l   TRACK_GAP(a5),a5
		move.l  #$aaaaaaaa,(a5)			; gap + the sync the DMA will
		move.w  #$4489,SL_SYNC(a5)		; consume, so slot 0 is complete
		bsr.w   ClearSectorSlots		; zero the "slot done" markers
		bsr.w   WaitBlitter
		bsr.w   FindFirstSector			; -> FR_PART1 / FR_PART2
		bne.w   RT_Retry
; DMA #1: the sectors up to the gap
		move.w  FR_PART1(a6),d0
		beq.b   RT_Part2			; probe hit the last one: skip
		mulu.w  #SLOT_SIZE,d0			; bytes = sectors * $440
		lea.l   SL_DMA(a5),a0			; DMA from slot 0 + 6
		bsr.w   StartDiskRead
		lea.l   CUSTOM+INTREQR,a4		; decode until DSKBLK says done
		bsr.w   DecodeSectors
		bne.b   RT_Fail
		cmpi.b  #$1,FR_CMDCODE(a6)		; write needs every sector, so
		beq.b   .setup2				; always does the second part
		move.w  FR_DONE(a6),d0			; read: got them all already?
		sub.w   FR_WANT(a6),d0
		beq.b   RT_Done
.setup2:	movea.l FR_MFMBUF(a6),a5		; a5 = first slot after the gap
		lea.l   TRACK_GAP(a5),a5
		move.w  FR_PART1(a6),d0
		mulu.w  #SLOT_SIZE,d0
		adda.l  d0,a5
		move.l  #$aaaaaaaa,(a5)			; DMA #1 ran 6 bytes into this
		move.w  #$4489,SL_SYNC(a5)		; slot: put the gap and sync back
		movea.l a5,a0
		bsr.w   FixClockBit			; and keep the MFM clocks valid
; DMA #2: the sectors after the gap
RT_Part2:
		move.w  FR_PART2(a6),d0
		beq.b   RT_Check
		mulu.w  #SLOT_SIZE,d0
		lea.l   SL_DMA(a5),a0
		bsr.w   StartDiskRead
		lea.l   FR_NODMA(a6),a4			; fake INTREQR that never shows
		clr.w   (a4)				; DSKBLK: decode right to the end
		bsr.w   DecodeSectors			; (continues from FR_SLOT)
		bne.b   RT_Fail
RT_Check:	move.w  FR_DONE(a6),d0			; every wanted sector found?
		sub.w   FR_WANT(a6),d0
		beq.b   RT_Done
		moveq   #ERR_MISSING,d0
RT_Retry:	move.l  d0,-(a7)			; keep the error
		moveq   #2,d2				; move to cylinder 1 and then
		bsr.w   SeekCylinder			; recalibrate on track 0
		bsr.w   SeekTrack0
		move.l  (a7)+,d0
RT_Fail:	dbra    d4,RT_Attempt			; try again (5 in all)
RT_Done:	bsr.w   StopDiskDMA			; returns d0, Z if 0
		rts

;=============================================================================
; WriteTrack - write the whole MFM buffer as one track (write and format)
;=============================================================================
WriteTrack:
		moveq   #4,d4				; 5 attempts
		clr.w   FR_DONE(a6)
		cmpi.b  #$2,FR_CMDCODE(a6)
		bne.b   WT_Attempt
		move.w  FR_TRACK(a6),d0			; format: build 11 empty sectors
		movea.l FR_MFMBUF(a6),a0
		bsr.w   BuildFormatTrack
WT_Attempt:
		bsr.w   SelectDrive
		move.l  #$64,d0				; let the drive settle: 100ms
		bsr.w   DelayMs
		moveq   #ERR_PROTECTED,d0
		btst.b  #$3,CIAA_PRA			; /WPRO low = write-protected
		beq.b   WT_Exit
		lea.l   CUSTOM,a0
		move.w  #$4000,DSKLEN(a0)		; disk DMA off
		move.l  FR_MFMBUF(a6),DSKPTH(a0)	; write from buffer start
		move.w  #$6600,ADKCON(a0)		; clear precomp, MSBSYNC, WORDSYNC
		move.w  #$9100,ADKCON(a0)		; set MFMPREC + FAST (2us cells)
		cmpi.w  #$50,FR_TRACK(a6)		; cylinder 40 onwards (track $50):
		bcs.b   .nopre
		move.w  #$a000,ADKCON(a0)		; 140ns write precompensation
.nopre:		move.w  #$8010,DMACON(a0)		; disk DMA enable
		move.w  #$2,INTREQ(a0)			; clear DSKBLK
		move.w  #$d961,DSKLEN(a0)		; DMAEN + WRITE + $1961 words
		move.w  #$d961,DSKLEN(a0)		; (must be written twice)
		bsr.w   WaitDiskDMA			; $32c2 bytes - more than one
		beq.b   WT_Exit				; revolution; the end overlaps the
		dbra    d4,WT_Attempt			; leading gap
WT_Exit:	move.l  d0,-(a7)
		moveq   #2,d0				; 2ms for the head after writing
		bsr.w   DelayMs
		move.l  (a7)+,d0
		rts

;=============================================================================
; BuildFormatTrack - d0 = track, a0 = MFM buffer (already filled with $aaaa)
; Writes sync, header and header checksum for sectors 0-10. Labels, data and
; data checksums stay $aaaa, which is the MFM encoding of zero.
;=============================================================================
BuildFormatTrack:
		move.l  d0,d3				; d3 = info long:
		ori.w   #$ff00,d3			;   $ff, track, sector 0, 11 to gap
		swap    d3
		move.w  #$b,d3
		lea.l   TRACK_GAP(a0),a0		; slot 0
BF_Sector:	addq.w  #$4,a0				; skip the gap long
		move.l  #$44894489,(a0)+		; two sync words
		move.l  d3,d0
		bsr.w   MFMEncodeOddEven		; info at +$08
		lea.l   -$8(a0),a0
		bsr.w   FixClockBit			; clock after the sync
		moveq   #40,d1				; checksum info + label
		bsr.w   MFMChecksum
		bsr.w   MFMEncodeOddEven		; header checksum at +$30
		lea.l   -$8(a0),a0
		bsr.w   FixClockBit
		lea.l   $410(a0),a0			; +$30 -> next slot
		addi.w  #$100,d3			; next sector number,
		subq.b  #$1,d3				; one fewer to the gap
		bne.b   BF_Sector
		rts

;=============================================================================
; FindFirstSector - which sector is under the head?
; Reads $40 bytes after the next sync (enough for info, label and header
; checksum), up to 11 times until the header checksum is good. Then:
;   FR_PART1 = sectors-to-gap - 1  (sectors left before the gap, after this one)
;   FR_PART2 = 11 - FR_PART1       (sectors after the gap, this one included)
; a5 = slot 0. Returns d0 = 0 / ERR_NOHEADER / ERR_BADHEADER / -1 timeout.
;=============================================================================
FindFirstSector:
		moveq   #10,d2				; 11 tries
FF_Try:		lea.l   SL_DMA(a5),a0
		move.w  #$40,d0				; 64 bytes
		bsr.w   StartDiskRead
		bsr.w   WaitDiskDMA
		bne.b   FF_Return			; timeout (d0 = -1)
		bsr.w   CheckHeaderSum
		beq.b   FF_Good
		dbra    d2,FF_Try
		bra.b   Err_NoHeader
FF_Good:	bsr.w   GetHeaderInfo			; d0 format, d1 track,
		bne.b   Err_BadHeader			; d2 sector, d3 sectors-to-gap
		cmp.w   FR_TRACK(a6),d1			; on the right track?
		bne.b   Err_BadHeader
		cmp.b   #$b,d2				; sector 0-10
		bge.b   Err_BadHeader
		cmp.b   #$b,d3				; to-gap 1-11
		bgt.b   Err_BadHeader
		subq.b  #$1,d3
		move.w  d3,FR_PART1(a6)
		move.w  #$b,FR_PART2(a6)
		sub.w   d3,FR_PART2(a6)
		moveq   #0,d0
FF_Return:	rts

; error exits shared with DecodeSectors
Err_NoHeader:	moveq   #ERR_NOHEADER,d0
		rts
Err_BadHeader:	moveq   #ERR_BADHEADER,d0
		rts
Err_DataSum:	moveq   #ERR_DATASUM,d0
		rts

;=============================================================================
; DecodeSectors - process slots from FR_SLOT onwards as the DMA fills them
; a4 -> INTREQR (pass 1) or FR_NODMA (pass 2). In pass 1 the routine returns
; as soon as the DMA has finished, so ReadTrack can start DMA #2 at once; the
; slots not yet done are picked up by pass 2.
; Read:  check header and data checksums, blitter-decode wanted sectors to
;        FR_DATA + (sector - FR_FIRST) * 512.
; Write: rewrite every header (sectors-to-gap = 11 - slot, since the written
;        track starts at slot 0), blitter-encode the wanted sectors' data and
;        recompute their data checksums.
; Returns d0 = 0, -1 (timeout) or an error code.
;=============================================================================
DecodeSectors:
		movea.l FR_MFMBUF(a6),a5		; a5 = slot FR_SLOT
		lea.l   TRACK_GAP(a5),a5
		move.w  FR_SLOT(a6),d0
		mulu.w  #SLOT_SIZE,d0
		adda.l  d0,a5
		move.l  #$1770,d0			; 6000ms for this sector to arrive
		bsr.w   StartTimer1ms
DS_Wait:	btst.b  #$1,$1(a4)			; DMA finished? -> hand back
		bne.w   DS_Ok
		bsr.w   TimerTick
		beq.w   DS_Timeout
		tst.l   SLOT_SIZE(a5)			; next slot's marker still zero:
		beq.b   DS_Wait				; this sector not complete yet
		bsr.w   CheckHeaderSum
		bne.b   Err_NoHeader
		bsr.w   GetHeaderInfo
		bne.b   Err_BadHeader
		cmp.w   FR_TRACK(a6),d1
		bne.b   Err_BadHeader
		move.w  d2,d3				; d3 = sector number
; rebuild the header (needed for write; harmless for read)
		lea.l   SL_INFO(a5),a0
		bsr.w   MFMDecodeLong			; d0 = info long
		move.b  #$b,d0				; sectors-to-gap = 11 - slot
		sub.b   FR_SLOTLO(a6),d0
		lea.l   SL_INFO(a5),a0
		bsr.w   MFMEncodeOddEven
		bsr.w   HeaderChecksum
		lea.l   SL_HDRSUM(a5),a0
		bsr.w   MFMEncodeOddEven
; wanted?  FR_FIRST <= sector < FR_FIRST + FR_WANT, and not already done
		cmp.w   FR_FIRST(a6),d3
		blt.w   DS_NextSlot
		move.w  FR_WANT(a6),d0
		add.w   FR_FIRST(a6),d0
		cmp.w   d0,d3
		bge.w   DS_NextSlot
		btst.b  #$1,$1(a4)			; DMA finished meanwhile?
		bne.w   DS_Ok
		move.w  FR_DONEMAP(a6),d0
		btst.l  d3,d0
		bne.w   DS_NextSlot
		cmpi.b  #$1,FR_CMDCODE(a6)
		bne.b   DS_Read
; write: encode the caller's data into this slot
		bsr.w   SectorDestOffset		; d1 = offset, d0 = 512
		movea.l FR_DATA(a6),a0
		adda.l  d1,a0
		lea.l   SL_DATA(a5),a1
		bsr.w   BlitEncodeSector
		btst.b  #$1,$1(a4)
		bne.w   DS_Ok
		lea.l   SL_DATA(a5),a0			; new data checksum
		move.w  #$400,d1
		bsr.w   MFMChecksum
		lea.l   SL_DATASUM(a5),a0
		bsr.w   MFMEncodeOddEven
		bsr.w   MarkSectorDone
		bra.b   DS_NextSlot
; read: check the data checksum, then decode to the caller's buffer
DS_Read:	lea.l   SL_DATA(a5),a0
		move.w  #$400,d1
		bsr.w   MFMChecksum
		move.l  d0,-(a7)
		lea.l   SL_DATASUM(a5),a0
		bsr.w   MFMDecodeLong
		cmp.l   (a7)+,d0
		bne.w   Err_DataSum
		btst.b  #$1,$1(a4)
		bne.b   DS_Ok
		bsr.b   SectorDestOffset		; d1 = offset, d0 = 512
		lea.l   SL_DATA(a5),a0
		movea.l FR_DATA(a6),a1
		adda.l  d1,a1
		bsr.w   BlitDecodeSector
		bsr.w   MarkSectorDone
		move.w  FR_DONE(a6),d0			; all wanted sectors done?
		cmp.w   FR_WANT(a6),d0
		beq.b   DS_Ok
DS_NextSlot:	addq.w  #$1,FR_SLOT(a6)
		cmpi.w  #$b,FR_SLOT(a6)
		bne.w   DecodeSectors
DS_Ok:		moveq   #0,d0
		rts
DS_Timeout:	moveq   #-1,d0
		rts

; SectorDestOffset - d1 = (d3 - FR_FIRST) * 512; d0 = 512
SectorDestOffset:
		move.l  d3,d1
		sub.w   FR_FIRST(a6),d1
		move.l  #$200,d0
		mulu.w  d0,d1
		rts

; MarkSectorDone - set bit d3 in FR_DONEMAP, count it in FR_DONE
MarkSectorDone:
		move.w  FR_DONEMAP(a6),d0
		bset.l  d3,d0
		move.w  d0,FR_DONEMAP(a6)
		addq.w  #$1,FR_DONE(a6)
		rts

; ClearSectorSlots - zero the first long of slots 1-11 (a5 = slot 0). These
; are the "previous slot complete" markers the DMA overwrites.
ClearSectorSlots:
		movea.l a5,a0
		moveq   #10,d1
		moveq   #0,d0
.clear:		lea.l   SLOT_SIZE(a0),a0
		move.l  d0,(a0)
		dbra    d1,.clear
		rts

; GetHeaderInfo - decode the info long of slot a5:
;   d0 = format byte, d1 = track, d2 = sector, d3 = sectors to gap
;   Z set if the format byte is $ff
GetHeaderInfo:
		lea.l   SL_INFO(a5),a0
		bsr.w   MFMDecodeLong
		move.w  d0,d3
		andi.w  #$ff,d3
		move.w  d0,d2
		lsr.w   #$8,d2
		swap    d0
		move.w  d0,d1
		andi.w  #$ff,d1
		lsr.w   #$8,d0
		cmp.b   #$ff,d0
		rts

; MFMDecodeLong - (a0)+ odd-bits long, (a0)+ even-bits long -> d0 (uses d1)
MFMDecodeLong:
		move.l  (a0)+,d0
		move.l  (a0)+,d1
		andi.l  #$55555555,d0			; drop the clock bits
		andi.l  #$55555555,d1
		add.l   d0,d0				; odd bits up one place
		or.l    d1,d0
		rts

; CheckHeaderSum - Z set if slot a5's header checksum is right
CheckHeaderSum:
		bsr.w   HeaderChecksum
		move.l  d0,-(a7)
		lea.l   SL_HDRSUM(a5),a0
		bsr.b   MFMDecodeLong
		cmp.l   (a7)+,d0
		rts

; HeaderChecksum - d0 = checksum of slot a5's info + label (40 MFM bytes)
HeaderChecksum:
		lea.l   SL_INFO(a5),a0
		moveq   #40,d1

; MFMChecksum - d0 = EOR of d1/4 longs from (a0)+, AND $55555555
MFMChecksum:
		move.l  d2,-(a7)
		lsr.w   #$2,d1
		subq.w  #$1,d1
		moveq   #0,d0
.eor:		move.l  (a0)+,d2
		eor.l   d2,d0
		dbra    d1,.eor
		move.l  (a7)+,d2
		andi.l  #$55555555,d0
		rts

; FillMFMBuffer - fill with $aaaa (MFM gap / zero): the $400-byte lead-in for
; write (the sectors come from reading the track), the whole $32c0 for format.
FillMFMBuffer:
		movea.l FR_MFMBUF(a6),a0
		move.l  #$aaaaaaaa,d0
		move.l  d0,d1
		move.l  d0,d2
		move.l  d0,d3
		move.l  d0,d4
		move.l  d0,d5
		move.l  d0,d6
		move.l  d0,d7
		lea.l   TRACK_GAP(a0),a1
		cmpi.b  #$1,FR_CMDCODE(a6)
		beq.b   .fill
		lea.l   MFMBUF_SIZE(a0),a1
.fill:		movem.l d0-d7,-(a1)			; 32 bytes at a time, downwards
		cmpa.l  a1,a0
		bne.b   .fill
		rts

;=============================================================================
; BlitDecodeSector - a0 = 1024 MFM bytes (512 odd-bit, 512 even-bit),
; a1 = 512-byte destination, d0 = 512. One descending blit:
;   A = odd half (shifted left 1 - descending mode shifts left)
;   B = even half,  C = $5555 (BLTCDAT, set in BlitterSetup)
;   D = (B & C) | (A & ~C)            minterm $d8
; i.e. data = ((odd << 1) & $aaaa) | (even & $5555). The blit is left running;
; whoever uses the blitter next waits for it.
;=============================================================================
BlitDecodeSector:
		move.l  a2,-(a7)
		bsr.w   BlitterSetup
		adda.l  d0,a0				; descending: start at the last
		subq.l  #$1,a0				; word of each area (bit 0 of
		move.l  a0,BLTAPTH(a2)			; the address is ignored)
		adda.l  d0,a0
		move.l  a0,BLTBPTH(a2)
		adda.l  d0,a1
		subq.l  #$1,a1
		move.l  a1,BLTDPTH(a2)
		move.w  #$1dd8,BLTCON0(a2)		; ASH 1, use A B D, minterm $d8
		move.w  #$2,BLTCON1(a2)			; descending
		lsl.w   #$2,d0				; BLTSIZE = 32 lines x 8 words
		ori.w   #$8,d0				; ($808) = 256 words
		move.w  d0,BLTSIZE(a2)
		movea.l (a7)+,a2
		rts

;=============================================================================
; BlitEncodeSector - a0 = 512 data bytes, a1 = 1024-byte MFM destination,
; d0 = 512. Four blits (C = $5555 selects data-bit positions):
;   1. odd half:  D = C ? A>>1 : ~B          data bits + "not next data"
;   2. odd half:  D = C ? B : B & ~(A>>2)    clock = also "not previous data"
;   3. even half: D = C ? A : ~(B<<1)        (descending, so B shifts left)
;   4. even half: D = C ? B : B & ~(A>>1)
; Clock bit = NOR of its two neighbouring data bits. Then the clock bits at
; the three byte boundaries the blits can't see are fixed with FixClockBit.
;=============================================================================
BlitEncodeSector:
		movem.l d1-d3/a2,-(a7)
		bsr.w   BlitterSetup
		move.w  d0,d1				; d1 = BLTSIZE for 512 bytes
		lsl.w   #$2,d1
		ori.w   #$8,d1
; 1
		move.l  a0,BLTAPTH(a2)
		move.l  a0,BLTBPTH(a2)
		move.l  a1,BLTDPTH(a2)
		move.w  #$1db1,BLTCON0(a2)		; ASH 1, minterm $b1
		move.w  #$0,BLTCON1(a2)
		move.w  d1,BLTSIZE(a2)
		bsr.w   WaitBlitter
; 2
		move.l  a0,BLTAPTH(a2)
		move.l  a1,BLTBPTH(a2)
		move.l  a1,BLTDPTH(a2)
		move.w  #$2d8c,BLTCON0(a2)		; ASH 2, minterm $8c
		move.w  d1,BLTSIZE(a2)
		bsr.w   WaitBlitter
; 3 (descending: last words)
		move.l  a0,d2
		add.l   d0,d2
		subq.l  #$2,d2
		move.l  a1,d3
		add.l   d0,d3
		add.l   d0,d3
		subq.l  #$2,d3
		move.l  d2,BLTAPTH(a2)
		move.l  d2,BLTBPTH(a2)
		move.l  d3,BLTDPTH(a2)
		move.w  #$db1,BLTCON0(a2)		; ASH 0, minterm $b1
		move.w  #$1002,BLTCON1(a2)		; BSH 1, descending
		move.w  d1,BLTSIZE(a2)
		bsr.w   WaitBlitter
; 4
		move.l  a1,d3
		add.l   d0,d3
		move.l  a0,BLTAPTH(a2)
		move.l  d3,BLTBPTH(a2)
		move.l  d3,BLTDPTH(a2)
		move.w  #$1d8c,BLTCON0(a2)		; ASH 1, minterm $8c
		move.w  #$0,BLTCON1(a2)
		move.w  d1,BLTSIZE(a2)
		bsr.w   WaitBlitter
; boundary clock bits: start of odd half, start of even half, next slot
		move.l  d0,d1
		movea.l a1,a0
		bsr.w   FixClockBit
		adda.l  d1,a0
		bsr.w   FixClockBit
		adda.l  d1,a0
		bsr.b   FixClockBit
		movem.l (a7)+,d1-d3/a2
		rts

; WaitBlitter - until DMACONR BBUSY (bit 14 = bit 6 of the high byte) clears
WaitBlitter:
		btst.b  #$6,CUSTOM+DMACONR
		bne.b   WaitBlitter
		rts

; BlitterSetup - a2 = CUSTOM, blitter DMA on, masks $ffff, C data $5555,
; all modulos 0
BlitterSetup:
		lea.l   CUSTOM,a2
		bsr.b   WaitBlitter
		move.w  #$8040,DMACON(a2)		; blitter DMA on
		move.l  #$ffffffff,BLTAFWM(a2)		; first/last word masks
		move.w  #$5555,BLTCDAT(a2)		; data-bit positions
		clr.w   BLTAMOD(a2)
		clr.w   BLTBMOD(a2)
		clr.w   BLTDMOD(a2)
		rts

; MFMEncodeOddEven - write d0 as two MFM longs at (a0)+: odd bits, then even
; bits, then fix the clock bit of the byte that follows.
MFMEncodeOddEven:
		move.l  d0,-(a7)
		lsr.l   #$1,d0				; odd bits
		bsr.w   MFMEncodeLong
		move.l  (a7)+,d0			; even bits
		bsr.w   MFMEncodeLong

; FixClockBit - make bit 7 of (a0), a clock bit, follow the MFM rule:
; 0 if the data bit before it (bit 0 of -1(a0)) is 1; 1 if both neighbouring
; data bits are 0. (If the next data bit is 1 it is left as it is.)
FixClockBit:
		move.b  (a0),d0
		btst.b  #$0,-$1(a0)
		bne.b   .clr
		btst.l  #$6,d0
		bne.b   .done
		bset.l  #$7,d0
		bra.b   .store
.clr:		bclr.l  #$7,d0
.store:		move.b  d0,(a0)
.done:		rts

; MFMEncodeLong - encode the data bits (mask $55555555) of d0 with clocks,
; store at (a0)+. Clock = NOR(next data, previous data); the top clock bit
; is cleared if the previous byte in memory ends in a 1.
MFMEncodeLong:
		andi.l  #$55555555,d0			; data bits
		move.l  d0,d2
		eori.l  #$55555555,d2			; inverted data
		move.l  d2,d1
		add.l   d2,d2				; ~next data in clock positions
		lsr.l   #$1,d1				; ~previous data in clock positions
		bset.l  #$1f,d1				; (none before bit 31: assume 0)
		and.l   d2,d1				; clocks = NOR
		or.l    d1,d0
		btst.b  #$0,-$1(a0)			; previous byte ends in a 1?
		beq.b   .store
		bclr.l  #$1f,d0				; then the first clock is 0
.store:		move.l  d0,(a0)+
		rts

;=============================================================================
; StartDiskRead - start disk DMA: d0 = byte count, a0 = destination
; DMA starts after the next $4489 sync. DSKLEN is written twice, as the
; hardware requires.
;=============================================================================
StartDiskRead:
		lea.l   CUSTOM,a1
		move.w  #$4000,DSKLEN(a1)		; DMA off first
		move.w  #$8010,DMACON(a1)		; disk DMA enable
		move.w  #$6600,ADKCON(a1)		; clear precomp, MSBSYNC, WORDSYNC
		move.w  #$9500,ADKCON(a1)		; set MFMPREC + WORDSYNC + FAST
		move.w  #$4489,DSKSYNC(a1)
		move.l  a0,DSKPTH(a1)
		move.w  #$2,INTREQ(a1)			; clear DSKBLK
		lsr.w   #$1,d0				; words, with DMAEN
		ori.w   #$8000,d0
		move.w  d0,DSKLEN(a1)
		move.w  d0,DSKLEN(a1)
		rts

; WaitDiskDMA - wait up to 6000ms for DSKBLK. d0 = 0 OK / -1 timeout; then
; falls into StopDiskDMA.
WaitDiskDMA:
		lea.l   CUSTOM,a1
		move.l  #$1770,d0			; 6000 x 1ms
		bsr.w   StartTimer1ms
.wait:		btst.b  #$1,INTREQR+1(a1)		; DSKBLK?
		bne.b   .ok
		bsr.w   TimerTick
		bne.b   .wait
		moveq   #-1,d0
		bra.b   StopDiskDMA
.ok:		moveq   #0,d0

; StopDiskDMA - clear DSKBLK, disk DMA off; returns with tst.l d0
StopDiskDMA:
		move.w  #$2,CUSTOM+INTREQ
		move.w  #$4000,CUSTOM+DSKLEN
		tst.l   d0
		rts

;=============================================================================
; Drive control (CIA-B port B, all signals active low)
;=============================================================================

; MotorOffIfAsked - WORDSYNC off; if FR_CMD bit 15 is set, latch motor off
; into the drive.
MotorOffIfAsked:
		move.w  #$400,CUSTOM+ADKCON		; clear WORDSYNC
		tst.w   FR_CMD(a6)
		bpl.b   MO_Return
		moveq   #-1,d1				; /MTR high = motor off

; PulseDriveSelect - d1 = port value (bit 7 = /MTR). A drive latches /MTR on
; the falling edge of its /SELx, so: write, pulse /SELx low, then high.
PulseDriveSelect:
		move.b  d1,CIAB_PRB
		move.w  FR_DRIVE(a6),d0
		addq.l  #$3,d0				; /SEL0 is bit 3
		bclr.l  d0,d1
		move.b  d1,CIAB_PRB
		bset.l  d0,d1
		move.b  d1,CIAB_PRB
MO_Return:	rts

; MotorOn - latch the motor on into the drive and wait 200ms to spin up
MotorOn:
		moveq   #-1,d1				; everything deselected
		move.b  d1,CIAB_PRB
		bclr.l  #$7,d1				; /MTR low = motor on
		bsr.b   PulseDriveSelect
		move.l  #$c8,d0				; 200ms
		bsr.w   DelayMs
		rts

;=============================================================================
; SeekCylinder - d2 = track (cylinder*2 + side). Steps the head to the
; cylinder, then reselects the drive so /SIDE matches the track's side.
; An unknown position ($ffff in DriveTrackTable) is first recalibrated.
;=============================================================================
SeekCylinder:
		movem.l d2-d3,-(a7)
		move.l  d2,d3				; d3 = target track
		bsr.w   SelectDrive
		move.w  FR_DRIVE(a6),d0
		add.w   d0,d0
		lea.l   DriveTrackTable(pc),a0
		move.w  (a0,d0.w),d0			; d0 = current track
		bpl.b   .known
		bsr.w   SeekTrack0			; unknown: find track 0 first
		bne.b   SC_Return
.known:		lsr.w   #$1,d0				; current cylinder
		lsr.w   #$1,d2				; target cylinder
		moveq   #1,d1				; direction: inwards
		sub.w   d0,d2				; d2 = steps
		beq.b   .there
		bpl.b   .step
		moveq   #-1,d1				; outwards
		neg.w   d2
.step:		moveq   #3,d0				; 3ms per step
		bsr.w   StepHead
		subq.w  #$1,d2
		bne.b   .step
.there:		move.w  FR_DRIVE(a6),d0			; remember the new track
		add.w   d0,d0
		lea.l   DriveTrackTable(pc),a0
		move.w  d3,(a0,d0.w)
		bsr.w   SelectDrive			; picks /SIDE from the table
		moveq   #0,d0
SC_Return:	movem.l (a7)+,d2-d3
		rts

; SeekTrack0 - step outwards (up to 86 times) until /TK0 goes low
SeekTrack0:
		movem.l d2,-(a7)
		moveq   #85,d2
.check:		btst.b  #$4,CIAA_PRA			; /TK0 low = on cylinder 0
		beq.b   .found
		moveq   #3,d0				; 3ms
		moveq   #-1,d1				; outwards
		bsr.w   StepHead
		dbra    d2,.check
		moveq   #ERR_RANGE,d0			; never found track 0
		bra.b   .exit
.found:		move.w  FR_DRIVE(a6),d0
		add.w   d0,d0
		lea.l   DriveTrackTable(pc),a0
		clr.w   (a0,d0.w)			; now on track 0
		moveq   #0,d0
.exit:		movem.l (a7)+,d2
		rts

; StepHead - one step: d1 >= 0 inwards (DIR low), < 0 outwards (DIR high);
; pulse /STEP low then high; wait d0 ms.
StepHead:
		move.l  d0,-(a7)
		bsr.w   DriveSelectBits			; d0 = port value for this drive
		tst.b   d1
		bmi.b   .pulse
		bclr.l  #$1,d0				; DIR low = towards the centre
.pulse:		bclr.l  #$0,d0				; /STEP low
		move.b  d0,CIAB_PRB
		bset.l  #$0,d0				; /STEP high
		move.b  d0,CIAB_PRB
		move.l  (a7)+,d0
		bsr.w   DelayMs
		rts

; SelectDrive - put the drive's select/side bits on CIA-B port B
SelectDrive:
		bsr.w   DriveSelectBits
		move.b  d0,CIAB_PRB
		rts

; DriveSelectBits - d0.b = port B value: current /MTR kept, /SELx low for our
; drive, /SIDE low (upper head) if the drive's current track is odd, DIR and
; /STEP high.
DriveSelectBits:
		movem.w d1-d2,-(a7)
		move.w  FR_DRIVE(a6),d0
		move.b  CIAB_PRB,d2
		ori.b   #$7f,d2				; all high except /MTR
		addi.b  #$3,d0
		bclr.l  d0,d2				; /SELx low
		subi.b  #$3,d0
		add.w   d0,d0
		move.w  DriveTrackTable(pc,d0.w),d1
		btst.l  #$0,d1				; odd track = side 1
		beq.b   .side0
		bclr.l  #$2,d2				; /SIDE low = upper head
.side0:		move.b  d2,d0
		movem.w (a7)+,d1-d2
		rts

;=============================================================================
; Timing - CIA-B timer A in one-shot mode, $02cc ticks = 716 / 709,379 Hz
; = 1.009ms on a PAL machine.
;=============================================================================

; DelayMs - busy-wait d0 milliseconds
DelayMs:
		bsr.w   StartTimer1ms
.wait:		btst.b  #$0,CIAB_CRA			; START clears when it runs out
		bne.b   .wait
		subq.l  #$1,d0
		bne.b   DelayMs
		rts

; TimerTick - for polling loops with d0 = milliseconds left. Returns Z clear
; while time remains; when a 1ms period has ended, counts d0 down and starts
; the next. Z set = timed out.
TimerTick:
		btst.b  #$0,CIAB_CRA			; still running: Z clear
		bne.b   TT_Return
		subq.l  #$1,d0
		beq.b   TT_Return			; Z set: time up

; StartTimer1ms - one-shot, load $02cc; writing TAHI starts it (Z clear)
StartTimer1ms:
		move.b  #$8,CIAB_CRA			; RUNMODE = one-shot
		move.b  #$cc,CIAB_TALO
		move.b  #$2,CIAB_TAHI
TT_Return:	rts

; Current track of drives 0-3; $ffff = unknown, forces a recalibrate
DriveTrackTable:
		dc.w	$ffff,$ffff,$ffff,$ffff

;-----------------------------------------------------------------------------
; End of the relocated code ($8fe). Everything from here to $9ff is leftover
; mastering data that was never copied. MFMBuffer only marks where the MFM
; work buffer starts in relocated memory ($7c900).
;-----------------------------------------------------------------------------
MFMBuffer:
		dc.w	$0000,$0000,$0000,$0006,$8da8,$0000,$0000,$0000
		dc.w	$0000,$0000,$0003,$3000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0003,$9800,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0003,$e180,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0003,$c0c0,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0003,$ffc0
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
		dc.w	$0000
