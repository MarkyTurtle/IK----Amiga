; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; The disk check (never called; see docs/DISASSEMBLY.md)
; $2475c-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; DiskCheck - never called. A protection check of the track under the
; head: it reads $1D00 raw words with no sync (ADKCON $9100: MFM
; precomp, fast) into $78000, using its own disk-block interrupt, then
; looks at all 16 bit offsets for the word $8944 followed by $2444
; (shifted as found). Found: DiskCheckResult = 0; not found: $FFFF.
; Then it turns the motor off. The VBlank reads DiskCheckResult in
; disguise ($FFFFFE4A + $7D0) and sets off the "BUM COPY" trap
; (BumCopyTrap) if it is non-zero. Nothing calls DiskCheck, so the
; result stays 0 and the trap never fires.
;-----------------------------------------------------------------------------
DiskCheck:
		move.l  #DiskCheckInterrupt,$64.w                 ; $2475c  level 1 autovector: our disk-block handler
		lea.l   $78000.l,a0                               ; $24764  clear the $3000-byte track buffer
		move.w  #$bff,d1                                  ; $2476a
		moveq   #0,d0                                     ; $2476e
DiskCheck_Loop:
		move.l  d0,(a0)+                                  ; $24770
		dbra    d1,DiskCheck_Loop                         ; $24772
		move.w  #$0,(CUSTOM+COLOR00).l                    ; $24776
		lea.l   (CUSTOM).l,a5                             ; $2477e
		clr.w   (DiskBlockDone).l                         ; $24784
		lea.l   (CUSTOM).l,a5                             ; $2478a
		move.w  #$c002,INTENA(a5)                         ; $24790  enable the disk-block interrupt
		move.w  #$7fff,ADKCON(a5)                         ; $24796  clear everything (no WORDSYNC: read raw)
		move.w  #$9100,ADKCON(a5)                         ; $2479c  MFM precompensation, fast (MFM) mode
		move.l  #$78000,DSKPTH(a5)                        ; $247a2
		move.w  #$8210,DMACON(a5)                         ; $247aa  disk DMA on
		move.w  #$0,DSKLEN(a5)                            ; $247b0
		move.w  #$9d00,DSKLEN(a5)                         ; $247b6  written twice to start: read $1D00 words
		move.w  #$9d00,DSKLEN(a5)                         ; $247bc
		move.w  #$14,d2                                   ; $247c2  wait for DiskBlockDone, with a timeout
DiskCheck_Wait:
		tst.w   (DiskBlockDone).l                         ; $247c6
		dbne    d1,DiskCheck_Wait                         ; $247cc
		dbne    d2,DiskCheck_Wait                         ; $247d0
		move.w  #$4000,DSKLEN(a5)                         ; $247d4  stop
		move.w  #$2,INTREQ(a5)                            ; $247da
		move.w  #$10,DMACON(a5)                           ; $247e0
		move.w  #$2,INTENA(a5)                            ; $247e6
		move.l  #$89440000,d0                             ; $247ec  look for $8944 in the top 16 bits...
		move.l  #$ffff0000,d1                             ; $247f2
		moveq   #0,d3                                     ; $247f8
DiskCheck_Shift:
		lea.l   $78000.l,a0                               ; $247fa
		move.w  #$1d00,d2                                 ; $24800
DiskCheck_Search:
		move.l  (a0),d4                                   ; $24804
		addq.w  #$2,a0                                    ; $24806
		and.l   d1,d4                                     ; $24808
		cmp.l   d0,d4                                     ; $2480a
		dbeq    d2,DiskCheck_Search                       ; $2480c
		beq.b   DiskCheck_Found                           ; $24810
		lsr.l   #$1,d0                                    ; $24812  ...one bit further on each pass (16 passes)
		ror.l   #$1,d1                                    ; $24814
		addq.w  #$1,d3                                    ; $24816
		cmp.w   #$10,d3                                   ; $24818
		bne.b   DiskCheck_Shift                           ; $2481c
DiskCheck_Fail:
		lea.l   (DiskCheckResult+$348).w,a0               ; $2481e  DiskCheckResult in disguise: $962 - $348 = $61A
		move.w  #$ffff,-$348(a0)                          ; $24822  $FFFF: failed
		bsr.w   DriveMotorOff                             ; $24828
		rts                                               ; $2482c
DiskCheck_Found:
		subq.w  #$4,a0                                    ; $2482e
		move.l  (a0),d4                                   ; $24830
		and.l   d1,d4                                     ; $24832
		move.l  #$24440000,d0                             ; $24834  found: is the next long $2444, shifted the same?
		lsr.l   d3,d0                                     ; $2483a
		cmp.l   d0,d4                                     ; $2483c
		bne.b   DiskCheck_Fail                            ; $2483e
		lea.l   (DiskCheckResult+$3ac).w,a0               ; $24840  DiskCheckResult in disguise: $9C6 - $3AC = $61A
		move.w  #$0,-$3ac(a0)                             ; $24844  0: passed
		bsr.w   DriveMotorOff                             ; $2484a
		rts                                               ; $2484e

;-----------------------------------------------------------------------------
; DiskCheckInterrupt - level 1 (disk block done): sets DiskBlockDone.
;-----------------------------------------------------------------------------
DiskCheckInterrupt:
		movem.l d0/a6,-(a7)                               ; $24850
		lea.l   (CUSTOM).l,a6                             ; $24854
		move.w  INTREQR(a6),d0                            ; $2485a
		andi.w  #$7fff,d0                                 ; $2485e
		move.w  #$2,d0                                    ; $24862
		move.w  d0,INTREQ(a6)                             ; $24866
		move.w  #$ffff,(DiskBlockDone).l                  ; $2486a
		movem.l (a7)+,d0/a6                               ; $24872
		rte                                               ; $24876

;-----------------------------------------------------------------------------
; DriveMotorOff - deselect drive 0 with the motor bit set, which
; latches the motor off.
;-----------------------------------------------------------------------------
; Called from DiskCheck
DriveMotorOff:
		lea.l   (CIAB+CIAPRB).l,a5                        ; $24878
		bset.b  #$3,(a5)                                  ; $2487e
		bset.b  #$7,(a5)                                  ; $24882
		bclr.b  #$3,(a5)                                  ; $24886
		bset.b  #$3,(a5)                                  ; $2488a
		rts                                               ; $2488e

;-----------------------------------------------------------------------------
; DriveStepIn - never called: select drive 0, motor on, upper side,
; step the head one track inwards (with DriveDelay pauses).
;-----------------------------------------------------------------------------
DriveStepIn:
		lea.l   (CIAB+CIAPRB).l,a5                        ; $24890
		bset.b  #$3,(a5)                                  ; $24896
		bclr.b  #$7,(a5)                                  ; $2489a
		bclr.b  #$3,(a5)                                  ; $2489e
		bset.b  #$2,(a5)                                  ; $248a2
		bclr.b  #$1,(a5)                                  ; $248a6
		bsr.w   DriveDelay                                ; $248aa
		bclr.b  #$0,(a5)                                  ; $248ae
		bsr.w   DriveDelay                                ; $248b2
		bset.b  #$0,(a5)                                  ; $248b6
		bsr.w   DriveDelay                                ; $248ba
		rts                                               ; $248be

;-----------------------------------------------------------------------------
; DriveDelay - a short busy wait (256 loops).
;-----------------------------------------------------------------------------
; Called from DriveStepIn
DriveDelay:
		moveq   #-1,d1                                    ; $248c0
DriveDelay_Loop:
		dbra    d1,DriveDelay_Loop                        ; $248c2
		rts                                               ; $248c6
DiskBlockDone:
		dc.w	$0000                                        ; $248c8
