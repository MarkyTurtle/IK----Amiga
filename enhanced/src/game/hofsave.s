;=============================================================================
; ENHANCED: the hall of fame kept on the disk (new; not in the original)
;=============================================================================
; The table (HofScoreHigh ... HofInitial3: six 51-byte arrays, 306 bytes, see
; original/docs/HALLOFFAME.md) is saved to the first sector of track 1, which
; enhanced/tools/build_disk.py keeps free, as a record:
;
;   +$00  'IKHF'
;   +$04  version.w (1)
;   +$06  saves.w: how many times it has been saved
;   +$08  checksum.l of the 306 bytes (HofChecksum)
;   +$0C  the 306 bytes
;
; Loading: the bootblock loads that sector to HofLoaded (= MaskRam, free until
; the game first draws) as a file that may fail (flag 1). InitSupervisor calls
; HofLoadSaved after it has made the default table: a good record replaces it.
; A new disk has zeros there, so it starts with Archer Maclean's table.
;
; Saving: GS4_HallOfFame calls HofSave once the player has entered a name. It
; is R-Type's SaveHighScores (r-type---amiga/enhanced/src/disk.s) without the
; file system: read the track with the byteloader (which leaves its 11 sectors
; decoded at the start of its MFM buffer), put the record in sector 0, MFM-
; encode the whole track again and write it, unless the disk is write-
; protected or sector 0 holds something that isn't a record or zeros (another
; disk). The buffers are in MaskRam, the masks' memory, which is cleared
; afterwards as ClearMaskBuffer would leave it. Interrupts are off while it
; runs (a second or two), and the sound is turned down.
;-----------------------------------------------------------------------------

SAVE_OFFSET     equ     $1600                   ; track 1 (build_disk.py: SAVE_TRACK)
SAVE_TRACK      equ     1
HOF_BYTES       equ     6*51
HofLoaded       equ     MaskRam                 ; the bootblock's copy of the sector
HofMfmBuf       equ     MaskRam                 ; the byteloader's MFM buffer ($2EC0)
HOF_WRITE_OFF   equ     $3000                   ; (after the MFM buffer)
HofWriteBuf     equ     MaskRam+HOF_WRITE_OFF    ; the track encoded for writing
WRITE_GAP       equ     700                     ; words of gap before sector 0
WRITE_WORDS     equ     WRITE_GAP+11*544+2

	ifgt	HOF_WRITE_OFF+WRITE_WORDS*2-$8000
	fail	"the save's buffers don't fit in MaskRam"
	endif

; the drive booted from, 0-3: the bootblock writes it here (file table +$0C)
BootDrive:
		dc.l	0

;-----------------------------------------------------------------------------
; HofChecksum - a0 = the 306 bytes -> d0. Uses d1-d2, a0.
;-----------------------------------------------------------------------------
HofChecksum:
		move.l  #'IKHF',d0
		move.w  #HOF_BYTES-1,d2
		moveq   #0,d1
HofChecksum_Loop:
		rol.l   #5,d0
		move.b  (a0)+,d1
		add.l   d1,d0
		dbra    d2,HofChecksum_Loop
		rts

;-----------------------------------------------------------------------------
; HofLoadSaved - the saved table over the default one, if the record the
; bootblock loaded is good; then the copy is cleared (the masks' memory).
;-----------------------------------------------------------------------------
HofLoadSaved:
		movem.l d0-d2/a0-a1,-(a7)
		lea.l   (HofLoaded).l,a1
		cmpi.l  #'IKHF',(a1)
		bne.b   HofLoadSaved_Clear
		cmpi.w  #1,4(a1)
		bne.b   HofLoadSaved_Clear
		lea.l   12(a1),a0
		bsr.b   HofChecksum
		cmp.l   8(a1),d0
		bne.b   HofLoadSaved_Clear
		lea.l   12(a1),a0
		lea.l   (HofScoreHigh).w,a1
		move.w  #HOF_BYTES-1,d1
HofLoadSaved_Copy:
		move.b  (a0)+,(a1)+
		dbra    d1,HofLoadSaved_Copy
		lea.l   (HofNewFlag).w,a1               ; no entry is the new one
		moveq   #50,d1
HofLoadSaved_Flags:
		clr.b   (a1)+
		dbra    d1,HofLoadSaved_Flags
HofLoadSaved_Clear:
		lea.l   (HofLoaded).l,a1
		moveq   #127,d1
HofLoadSaved_Zero:
		clr.l   (a1)+
		dbra    d1,HofLoadSaved_Zero
		movem.l (a7)+,d0-d2/a0-a1
		rts

;-----------------------------------------------------------------------------
; HofSave - write the table to the disk (see above). Keeps all registers.
;-----------------------------------------------------------------------------
HofSave:
		movem.l d0-d7/a0-a6,-(a7)
		move.w  sr,-(a7)
		move.w  #$2700,sr                       ; no interrupts while the drive runs
		lea.l   (CUSTOM).l,a6
		moveq   #0,d0
		move.w  d0,AUD0VOL(a6)                  ; quiet (the music's next notes
		move.w  d0,AUD1VOL(a6)                  ;  set the volumes again)
		move.w  d0,AUD2VOL(a6)
		move.w  d0,AUD3VOL(a6)
	; read (a byte of) the track: its 11 sectors end up decoded in HofMfmBuf
		move.l  #SAVE_OFFSET,d0
		moveq   #1,d1
		move.l  (BootDrive).l,d2
		lea.l   (HofWriteBuf).l,a0
		lea.l   (HofMfmBuf).l,a1
		bsr.w   HofByteLoader
		tst.l   d0
		bne.w   HofSave_Exit                    ; unreadable: leave it
		lea.l   (HofMfmBuf).l,a3                ; sector 0
		tst.l   (a3)
		beq.b   HofSave_Ours                    ; zeros: a new disk
		cmpi.l  #'IKHF',(a3)
		bne.w   HofSave_Exit                    ; something else: not our disk
HofSave_Ours:
		move.l  #'IKHF',(a3)
		move.w  #1,4(a3)
		addq.w  #1,6(a3)                        ; saves
		lea.l   (HofScoreHigh).w,a0
		lea.l   12(a3),a1
		move.w  #HOF_BYTES-1,d1
HofSave_Put:
		move.b  (a0)+,(a1)+
		dbra    d1,HofSave_Put
		lea.l   12(a3),a0
		bsr.w   HofChecksum
		move.l  d0,8(a3)
		moveq   #SAVE_TRACK,d7
	; --- MFM-encode the 11 sectors into HofWriteBuf (R-Type's encoder) --------
		lea.l   (HofWriteBuf).l,a1
		move.w  #WRITE_GAP/2-1,d0               ; the gap: zero data bits (their
HofSave_Gap:
		clr.l   (a1)+                           ; clock bits are set below)
		dbra    d0,HofSave_Gap
		lea.l   (HofMfmBuf).l,a3                ; the decoded sectors
		moveq   #0,d6                           ; sector
HofSave_Sector:
		clr.l   (a1)+                           ; two zero bytes, then the sync
		move.l  #$44894489,(a1)+
		moveq   #-1,d0                          ; info: format $FF, track,
		move.b  d7,d0                           ; sector, sectors to the gap
		lsl.l   #8,d0
		move.b  d6,d0
		lsl.l   #8,d0
		moveq   #11,d1
		sub.b   d6,d1
		move.b  d1,d0
		moveq   #0,d5                           ; header checksum
		bsr.w   HofPutLong
		moveq   #3,d4                           ; label: 16 zero bytes
HofSave_Label:
		clr.l   (a1)+
		clr.l   (a1)+
		dbra    d4,HofSave_Label
		move.l  d5,d0                           ; header checksum
		bsr.w   HofPutLong
		movea.l a1,a4                           ; the data checksum goes here
		addq.l  #8,a1
		moveq   #0,d5
		movea.l a1,a5                           ; odd halves
		lea.l   512(a1),a2                      ; even halves
		moveq   #127,d4
HofSave_Data:
		move.l  (a3)+,d0
		move.l  d0,d1
		lsr.l   #1,d0
		andi.l  #$55555555,d0
		andi.l  #$55555555,d1
		move.l  d0,(a5)+
		move.l  d1,(a2)+
		eor.l   d0,d5
		eor.l   d1,d5
		dbra    d4,HofSave_Data
		movea.l a2,a0                           ; after the even halves
		movea.l a4,a1
		move.l  d5,d0
		bsr.w   HofPutLong                      ; the data checksum
		movea.l a0,a1
		addq.b  #1,d6
		cmp.b   #11,d6
		bcs.w   HofSave_Sector
		clr.l   (a1)+                           ; a last gap long
	; --- the clock bits ----------------------------------------------------
		lea.l   (HofWriteBuf).l,a0
		move.w  #WRITE_WORDS/2-1,d1
		moveq   #0,d2                           ; the previous long
HofSave_Clock:
		move.l  (a0),d0
		cmp.l   #$44894489,d0                   ; the sync words stay as they are
		beq.b   HofSave_ClockNext
		andi.l  #$55555555,d0
		move.l  d0,d3
		add.l   d3,d3                           ; neighbour below
		move.l  d0,d4
		lsr.l   #1,d4                           ; neighbour above
		or.l    d4,d3
		ror.l   #1,d2                           ; the previous long's last bit
		andi.l  #$80000000,d2
		or.l    d2,d3
		not.l   d3
		andi.l  #$aaaaaaaa,d3
		or.l    d3,d0
		move.l  d0,(a0)
HofSave_ClockNext:
		move.l  (a0)+,d2
		dbra    d1,HofSave_Clock
	; --- write the track (the byteloader left the head on its cylinder) -----
		lea.l   (CIAB+CIAPRB).l,a4
		move.b  #$ff,(a4)                       ; all deselected, motor off
		bclr.b  #7,(a4)                         ; /MTR on
		moveq   #3,d0
		add.l   (BootDrive).l,d0
		bclr.b  d0,(a4)                         ; select the drive: motor on
		btst    #0,d7                           ; the upper head for odd tracks
		beq.b   HofSave_Side
		bclr.b  #2,(a4)
HofSave_Side:
		move.l  #$80000,d0                      ; wait for /RDY (time-out)
HofSave_Rdy:
		btst.b  #5,(CIAA+CIAPRA).l
		beq.b   HofSave_Ready
		subq.l  #1,d0
		bne.b   HofSave_Rdy
		bra.b   HofSave_Off
HofSave_Ready:
		btst.b  #3,(CIAA+CIAPRA).l              ; /WPRO low: write-protected
		beq.b   HofSave_Off
		lea.l   (CUSTOM).l,a6                   ; (the byteloader used a6)
		move.w  #$8210,DMACON(a6)               ; disk DMA on
		move.w  #$4000,DSKLEN(a6)
		move.w  #$7f00,ADKCON(a6)               ; no word sync,
		move.w  #$9100,ADKCON(a6)               ; MFM, 2 us cells, no precompensation
		move.w  #$0002,INTREQ(a6)
		move.l  #HofWriteBuf,DSKPTH(a6)
		move.w  #$c000+WRITE_WORDS,DSKLEN(a6)
		move.w  #$c000+WRITE_WORDS,DSKLEN(a6)
		move.l  #$100000,d0                     ; wait for DSKBLK (time-out)
HofSave_Blk:
		btst.b  #1,INTREQR+1(a6)
		bne.b   HofSave_Done
		subq.l  #1,d0
		bne.b   HofSave_Blk
HofSave_Done:
		move.w  #$4000,DSKLEN(a6)
		move.w  #$0002,INTREQ(a6)
HofSave_Off:
		or.b    #$f9,(a4)                       ; /MTR high, then select and
		and.b   #$87,(a4)                       ; deselect every drive: motors
		or.b    #$78,(a4)                       ; off (as the byteloader does)
HofSave_Exit:
		lea.l   (MaskRam).l,a0                  ; the masks' memory, as
		move.w  #$8000/4-1,d0                   ; ClearMaskBuffer leaves it
HofSave_Clear:
		clr.l   (a0)+
		dbra    d0,HofSave_Clear
		move.w  (a7)+,sr
		movem.l (a7)+,d0-d7/a0-a6
		rts

; HofPutLong - d0 -> odd bits then even bits at a1 (data bits only), into the
; checksum d5
HofPutLong:
		move.l  d0,d1
		lsr.l   #1,d0
		andi.l  #$55555555,d0
		andi.l  #$55555555,d1
		move.l  d0,(a1)+
		move.l  d1,(a1)+
		eor.l   d0,d5
		eor.l   d1,d5
		rts

; the 4489_byteloader again (src/byteloader.i): the bootblock's copy is gone
; by now (the screen at $78000 is over it)
		cnop	0,4
HofByteLoader:
		include	"src/byteloader.i"
		even
