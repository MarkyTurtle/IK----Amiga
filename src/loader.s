;=============================================================================
; IK+ (International Karate+) - Amiga, System 3 / Archer Maclean, 1988
; Stage-2 loader: disk sectors 2-6 (byte offset $400-$dff, $a00 bytes)
;
; Loaded by the boot block into a $a00-byte MEMF_CHIP buffer and entered in
; supervisor mode with interrupts still enabled (Forbid only). The code is
; fully position-independent (all PC-relative), which is why it can be
; relocated to the top of 512K chip RAM before running.
;
; Contents:
;   $0000  Stage2_Start    - take over the machine, relocate self, jump
;   $0064  LoadGame        - read 708 sectors (100..807) to $600, jmp $600
;   $0084  RN_DiskIO       - Rob Northen Computing trackloader (read/write/
;                            format, 11 x 512 byte AmigaDOS-format sectors)
;   $08f6  DriveTrackTable - current cylinder per drive ($ffff = unknown)
;   $08fe  (end of relocated code; MFM work buffer is placed here)
;
; Rebuild:  vasmm68k_mot -Fbin -no-opt -o loader.bin loader.s
;           (byte-identical to sectors 2-6 of the original disk)
;
; RN_DiskIO calling convention (from the code):
;   d0.w  bits 0-1 = drive (0-3); bit 2 selects how d1 maps to tracks
;                    (bit clear: sector numbers run across both sides as
;                     AmigaDOS does; bit set: one side only, step 2)
;   d1.w  start sector (0-1759)   d2.w  sector count (0 = just seek/check)
;   d3.w  bit 15 = turn motor off when finished
;         low byte = command: 0 = read, 1 = write, 2 = format
;   a0.l  data buffer             a1.l  MFM work buffer (chip RAM)
;   out:  d0.l = 0 ok, else error code; Z flag set on success
;   errors: $18 no sync/sector not found  $19 data checksum
;           $1a seek/track 0 not found    $1b header mismatch
;           $1c write protected  $1d no disk in drive  $1e bad sector range
;=============================================================================

		section	loader,code_c
		org	$0


;-----------------------------------------------------------------------------
; Stage2_Start - entered from the boot block (jmp (a3)).
; Points the TRAP #0 vector at Supervisor_Entry and executes TRAP #0 so the
; rest of the loader runs in supervisor mode with full hardware control.
;-----------------------------------------------------------------------------
Stage2_Start:
		lea.l   Supervisor_Entry(pc),a0           ; $0000  a0 = Supervisor_Entry
		move.l  a0,$80.w                          ; $0004  TRAP #0 vector
		trap    #$0                               ; $0008  -> supervisor mode

; Kill the OS: mask all interrupts, stop copper DMA, put the stack at the top
; of 512K chip RAM, black out the palette and the sprites.
Supervisor_Entry:
		ori.w   #$700,sr                          ; $000a  SR = $2700, all CPU interrupts masked
		move.w  #$7fff,$dff09a.l                  ; $000e  INTENA: disable all
		move.w  #$80,$dff096.l                    ; $0016  DMACON: copper DMA off
		lea.l   $80000.l,a7                       ; $001e  SSP = top of 512K chip
		lea.l   $dff180.l,a0                      ; $0024  COLOR00..
		move.w  #$f,d0                            ; $002a
L_002e:
		move.w  #$0,(a0)+                         ; $002e  ..COLOR15 = black
		dbra    d0,L_002e                         ; $0032
		move.w  #$c020,$dff09a.l                  ; $0036  INTENA: master + VERTB enable
		lea.l   $dff144.l,a0                      ; $003e  SPR0DATA
		moveq   #7,d0                             ; $0044
L_0046:
		clr.l   (a0)                              ; $0046  clear SPRxDATA/DATB
		addq.w  #$8,a0                            ; $0048
		dbra    d0,L_0046                         ; $004a

; Relocate $64..$8fd (the loader proper, $89a bytes) to just below
; $80000-$3700 = $7c900, copying backwards, then run it from there.
; This frees all of low memory for the game image which loads at $600.
		lea.l   MFMBuffer(pc),a0                  ; $004e  a0 = end of loader code
		lea.l   -$3700(a7),a1                     ; $0052  a1 = $7c900
		move.l  #$899,d0                          ; $0056  $89a bytes
L_005c:
		move.b  -(a0),-(a1)                       ; $005c  copy down
		dbra    d0,L_005c                         ; $005e
		jmp     (a1)                              ; $0062  run relocated LoadGame ($7c066)

;-----------------------------------------------------------------------------
; LoadGame - (runs from the relocated copy at $7c066)
; Reads the whole game: drive 0, sectors 100..807 (708 x 512 = 362,496 bytes,
; tracks 9-73) into $600. Retries forever on error, then jumps to $600.
; 362,496 is exactly the size of the decoy DOS file 'ik.bin' on this disk.
;-----------------------------------------------------------------------------
LoadGame:
		moveq   #0,d0                             ; $0064  drive 0
		move.w  #$64,d1                           ; $0066  start sector 100 (track 9, sector 1)
		move.w  #$2c4,d2                          ; $006a  708 sectors
		move.w  #$8000,d3                         ; $006e  motor off afterwards, command 0 = read
		lea.l   $600.l,a0                         ; $0072  load address
		lea.l   MFMBuffer(pc),a1                  ; $0078  MFM work buffer
		bsr.w   $84                               ; $007c
		bne.b   $64                               ; $0080  error -> try again
		jmp     (a0)                              ; $0082  start the game ($600: jmp $ac0)

;-----------------------------------------------------------------------------
; RN_DiskIO - Rob Northen Computing disk routine (see header for interface)
; Stack frame (link a6,#-$24):
;   -$24 drive   -$22 start sector  -$20 sectors left  -$1e d3 (flags/cmd)
;   -$1c data ptr  -$18 MFM buffer  -$14 track step (1/2) -$12 current track
;   -$10 first sector in track  -$0e sectors wanted this track
;   -$0c/-$0a sector split around track gap  -$08 sector index
;   -$06 sectors done this track  -$04 done-bitmap (bit per sector)
;-----------------------------------------------------------------------------
RN_DiskIO:
		movem.l d1-d7/a0-a5,-(a7)                 ; $0084
		link.w  a6,#$ffdc                         ; $0088
		move.w  d0,d4                             ; $008c
		andi.w  #$3,d4                            ; $008e
		move.w  d4,-$24(a6)                       ; $0092
		move.w  d1,-$22(a6)                       ; $0096
		move.w  d2,-$20(a6)                       ; $009a
		move.w  d3,-$1e(a6)                       ; $009e
		move.l  a0,-$1c(a6)                       ; $00a2
		move.l  a1,-$18(a6)                       ; $00a6
		ror.w   #$2,d0                            ; $00aa
		andi.w  #$1,d0                            ; $00ac
		addq.w  #$1,d0                            ; $00b0
		move.w  d0,-$14(a6)                       ; $00b2
		moveq   #0,d0                             ; $00b6
		move.w  d2,d3                             ; $00b8
		beq.w   $146                              ; $00ba
		moveq   #30,d0                            ; $00be
		add.w   d1,d3                             ; $00c0
		cmp.w   #$6e0,d3                          ; $00c2  1760 sectors on a DD disk
		bgt.w   $174                              ; $00c6
		andi.l  #$ffff,d1                         ; $00ca
		divu.w  #$b,d1                            ; $00d0  d1 = track (lo), sector (hi)
		cmpi.w  #$1,-$14(a6)                      ; $00d4
		beq.b   $de                               ; $00da
		add.w   d1,d1                             ; $00dc
		move.w  d1,-$12(a6)                       ; $00de
		swap    d1                                ; $00e2
		move.w  d1,-$10(a6)                       ; $00e4
		bsr.w   $7ac                              ; $00e8
		tst.b   -$1d(a6)                          ; $00ec
		beq.b   $f6                               ; $00f0
		bsr.w   $55e                              ; $00f2
DIO_TrackLoop:
		move.w  -$10(a6),d0                       ; $00f6
		moveq   #11,d1                            ; $00fa
		sub.w   d0,d1                             ; $00fc
		cmp.w   -$20(a6),d1                       ; $00fe
		ble.b   $108                              ; $0102
		move.w  -$20(a6),d1                       ; $0104
		move.w  d1,-$e(a6)                        ; $0108
		bsr.w   $17e                              ; $010c
		bne.b   $146                              ; $0110
		tst.b   -$1d(a6)                          ; $0112
		beq.b   $11e                              ; $0116
		bsr.w   $26c                              ; $0118
		bne.b   $146                              ; $011c
		move.w  -$20(a6),d0                       ; $011e
		sub.w   -$e(a6),d0                        ; $0122
		beq.b   $146                              ; $0126
		move.w  d0,-$20(a6)                       ; $0128
		move.w  -$e(a6),d0                        ; $012c
		lsl.l   #$8,d0                            ; $0130
		add.l   d0,d0                             ; $0132
		add.l   d0,-$1c(a6)                       ; $0134
		clr.w   -$10(a6)                          ; $0138
		move.w  -$14(a6),d0                       ; $013c
		add.w   d0,-$12(a6)                       ; $0140
		bra.b   $f6                               ; $0144
DIO_Finish:
		move.l  d0,-(a7)                          ; $0146
		bsr.w   $77e                              ; $0148
		bsr.w   $67a                              ; $014c
		move.l  (a7)+,d0                          ; $0150
		beq.b   $174                              ; $0152
		moveq   #0,d1                             ; $0154
		move.w  -$12(a6),d1                       ; $0156
		cmpi.w  #$1,-$14(a6)                      ; $015a
		beq.b   $164                              ; $0160
		lsr.w   #$1,d1                            ; $0162
		mulu.w  #$b,d1                            ; $0164
		add.w   -$10(a6),d1                       ; $0168
		add.w   -$6(a6),d1                        ; $016c
		move.l  d1,$28(a7)                        ; $0170
DIO_Exit:
		unlk    a6                                ; $0174
		tst.l   d0                                ; $0176
		movem.l (a7)+,d1-d7/a0-a5                 ; $0178
		rts                                       ; $017c

;-----------------------------------------------------------------------------
; ReadTrack - seek, then DMA a track's MFM into the buffer (two DMA reads,
; split at the inter-sector gap) and decode the wanted sectors. 5 attempts;
; re-seeks to track 0 between failed attempts.
;-----------------------------------------------------------------------------
ReadTrack:
		moveq   #4,d4                             ; $017e
L_0180:
		clr.w   -$4(a6)                           ; $0180
		clr.w   -$6(a6)                           ; $0184
		clr.w   -$8(a6)                           ; $0188
		move.w  -$12(a6),d2                       ; $018c
		bsr.w   $7c6                              ; $0190
		bne.w   $254                              ; $0194
		moveq   #29,d0                            ; $0198
		btst.b  #$2,$bfe001.l                     ; $019a  CIA-A /DSKCHANGE
		beq.w   $254                              ; $01a2
		moveq   #0,d0                             ; $01a6
		cmpi.b  #$2,-$1d(a6)                      ; $01a8
		beq.w   $266                              ; $01ae
		movea.l -$18(a6),a5                       ; $01b2
		lea.l   $400(a5),a5                       ; $01b6
		move.l  #$aaaaaaaa,(a5)                   ; $01ba
		move.w  #$4489,$4(a5)                     ; $01c0
		bsr.w   $4e4                              ; $01c6
		bsr.w   $67a                              ; $01ca
		bsr.w   $340                              ; $01ce
		bne.w   $254                              ; $01d2
		move.w  -$c(a6),d0                        ; $01d6
		beq.b   $22a                              ; $01da
		mulu.w  #$440,d0                          ; $01dc
		lea.l   $6(a5),a0                         ; $01e0
		bsr.w   $708                              ; $01e4
		lea.l   $dff01e.l,a4                      ; $01e8
		bsr.w   $398                              ; $01ee
		bne.b   $262                              ; $01f2
		cmpi.b  #$1,-$1d(a6)                      ; $01f4
		beq.b   $206                              ; $01fa
		move.w  -$6(a6),d0                        ; $01fc
		sub.w   -$e(a6),d0                        ; $0200
		beq.b   $266                              ; $0204
		movea.l -$18(a6),a5                       ; $0206
		lea.l   $400(a5),a5                       ; $020a
		move.w  -$c(a6),d0                        ; $020e
		mulu.w  #$440,d0                          ; $0212
		adda.l  d0,a5                             ; $0216
		move.l  #$aaaaaaaa,(a5)                   ; $0218
		move.w  #$4489,$4(a5)                     ; $021e
		movea.l a5,a0                             ; $0224
		bsr.w   $6be                              ; $0226
		move.w  -$a(a6),d0                        ; $022a
		beq.b   $248                              ; $022e
		mulu.w  #$440,d0                          ; $0230
		lea.l   $6(a5),a0                         ; $0234
		bsr.w   $708                              ; $0238
		lea.l   -$2(a6),a4                        ; $023c
		clr.w   (a4)                              ; $0240
		bsr.w   $398                              ; $0242
		bne.b   $262                              ; $0246
		move.w  -$6(a6),d0                        ; $0248
		sub.w   -$e(a6),d0                        ; $024c
		beq.b   $266                              ; $0250
		moveq   #26,d0                            ; $0252
		move.l  d0,-(a7)                          ; $0254
		moveq   #2,d2                             ; $0256
		bsr.w   $7c6                              ; $0258
		bsr.w   $81a                              ; $025c
		move.l  (a7)+,d0                          ; $0260
		dbra    d4,L_0180                         ; $0262
		bsr.w   $76a                              ; $0266
		rts                                       ; $026a

;-----------------------------------------------------------------------------
; WriteTrack - write the MFM buffer back to disk (write and format commands).
; Checks write-protect, uses MFM precompensation from cylinder 80 inward.
;-----------------------------------------------------------------------------
WriteTrack:
		moveq   #4,d4                             ; $026c
		clr.w   -$6(a6)                           ; $026e
		cmpi.b  #$2,-$1d(a6)                      ; $0272
		bne.b   $286                              ; $0278
		move.w  -$12(a6),d0                       ; $027a
		movea.l -$18(a6),a0                       ; $027e
		bsr.w   $2fa                              ; $0282
L_0286:
		bsr.w   $87a                              ; $0286
		move.l  #$64,d0                           ; $028a
		bsr.w   $8ba                              ; $0290
		moveq   #28,d0                            ; $0294
		btst.b  #$3,$bfe001.l                     ; $0296  CIA-A /DSKPROT
		beq.b   $2ee                              ; $029e
		lea.l   $dff000.l,a0                      ; $02a0
		move.w  #$4000,$24(a0)                    ; $02a6
		move.l  -$18(a6),$20(a0)                  ; $02ac
		move.w  #$6600,$9e(a0)                    ; $02b2
		move.w  #$9100,$9e(a0)                    ; $02b8
		cmpi.w  #$50,-$12(a6)                     ; $02be  cylinder 80+ (track>=$50)
		bcs.b   $2cc                              ; $02c4
		move.w  #$a000,$9e(a0)                    ; $02c6  ADKCON: add write precomp
		move.w  #$8010,$96(a0)                    ; $02cc
		move.w  #$2,$9c(a0)                       ; $02d2
		move.w  #$d961,$24(a0)                    ; $02d8  DSKLEN: write, $1961 words
		move.w  #$d961,$24(a0)                    ; $02de  (written twice)
		bsr.w   $746                              ; $02e4
		beq.b   $2ee                              ; $02e8
		dbra    d4,L_0286                         ; $02ea
		move.l  d0,-(a7)                          ; $02ee
		moveq   #2,d0                             ; $02f0
		bsr.w   $8ba                              ; $02f2
		move.l  (a7)+,d0                          ; $02f6
		rts                                       ; $02f8

;-----------------------------------------------------------------------------
; BuildFormatTrack - lay out 11 empty AmigaDOS sectors ($4489 4489 sync,
; info long $ff/track/sector/sectors-to-gap, header checksum) in the buffer.
;-----------------------------------------------------------------------------
BuildFormatTrack:
		move.l  d0,d3                             ; $02fa
		ori.w   #$ff00,d3                         ; $02fc
		swap    d3                                ; $0300
		move.w  #$b,d3                            ; $0302
		lea.l   $400(a0),a0                       ; $0306
		addq.w  #$4,a0                            ; $030a
		move.l  #$44894489,(a0)+                  ; $030c
		move.l  d3,d0                             ; $0312
		bsr.w   $6b0                              ; $0314
		lea.l   -$8(a0),a0                        ; $0318
		bsr.w   $6be                              ; $031c
		moveq   #40,d1                            ; $0320
		bsr.w   $544                              ; $0322
		bsr.w   $6b0                              ; $0326
		lea.l   -$8(a0),a0                        ; $032a
		bsr.w   $6be                              ; $032e
		lea.l   $410(a0),a0                       ; $0332
		addi.w  #$100,d3                          ; $0336
		subq.b  #$1,d3                            ; $033a
		bne.b   $30a                              ; $033c
		rts                                       ; $033e

;-----------------------------------------------------------------------------
; FindFirstSector - short DMA read ($40 words) to see which sector is under
; the head, so the full read can be split exactly at the track gap.
;-----------------------------------------------------------------------------
FindFirstSector:
		moveq   #10,d2                            ; $0340
L_0342:
		lea.l   $6(a5),a0                         ; $0342
		move.w  #$40,d0                           ; $0346
		bsr.w   $708                              ; $034a
		bsr.w   $746                              ; $034e
		bne.b   $38a                              ; $0352
		bsr.w   $52e                              ; $0354
		beq.b   $360                              ; $0358
		dbra    d2,L_0342                         ; $035a
		bra.b   $38c                              ; $035e
		bsr.w   $4f6                              ; $0360
		bne.b   $390                              ; $0364
		cmp.w   -$12(a6),d1                       ; $0366
		bne.b   $390                              ; $036a
		cmp.b   #$b,d2                            ; $036c
		bge.b   $390                              ; $0370
		cmp.b   #$b,d3                            ; $0372
		bgt.b   $390                              ; $0376
		subq.b  #$1,d3                            ; $0378
		move.w  d3,-$c(a6)                        ; $037a
		move.w  #$b,-$a(a6)                       ; $037e
		sub.w   d3,-$a(a6)                        ; $0384
		moveq   #0,d0                             ; $0388
		rts                                       ; $038a
		moveq   #24,d0                            ; $038c
		rts                                       ; $038e
		moveq   #27,d0                            ; $0390
		rts                                       ; $0392
		moveq   #25,d0                            ; $0394
		rts                                       ; $0396

;-----------------------------------------------------------------------------
; DecodeSectors - walk the 11 MFM sectors in the buffer, verify header and
; data checksums, and decode (read) or encode (write) the wanted ones.
;-----------------------------------------------------------------------------
DecodeSectors:
		movea.l -$18(a6),a5                       ; $0398
		lea.l   $400(a5),a5                       ; $039c
		move.w  -$8(a6),d0                        ; $03a0
		mulu.w  #$440,d0                          ; $03a4
		adda.l  d0,a5                             ; $03a8
		move.l  #$1770,d0                         ; $03aa
		bsr.w   $8dc                              ; $03b0
		btst.b  #$1,$1(a4)                        ; $03b4
		bne.w   $4bc                              ; $03ba
		bsr.w   $8ce                              ; $03be
		beq.w   $4c0                              ; $03c2
		tst.l   $440(a5)                          ; $03c6
		beq.b   $3b4                              ; $03ca
		bsr.w   $52e                              ; $03cc
		bne.b   $38c                              ; $03d0
		bsr.w   $4f6                              ; $03d2
		bne.b   $390                              ; $03d6
		cmp.w   -$12(a6),d1                       ; $03d8
		bne.b   $390                              ; $03dc
		move.w  d2,d3                             ; $03de
		lea.l   $8(a5),a0                         ; $03e0
		bsr.w   $518                              ; $03e4
		move.b  #$b,d0                            ; $03e8
		sub.b   -$7(a6),d0                        ; $03ec
		lea.l   $8(a5),a0                         ; $03f0
		bsr.w   $6b0                              ; $03f4
		bsr.w   $53e                              ; $03f8
		lea.l   $30(a5),a0                        ; $03fc
		bsr.w   $6b0                              ; $0400
		cmp.w   -$10(a6),d3                       ; $0404
		blt.w   $4ae                              ; $0408
		move.w  -$e(a6),d0                        ; $040c
		add.w   -$10(a6),d0                       ; $0410
		cmp.w   d0,d3                             ; $0414
		bge.w   $4ae                              ; $0416
		btst.b  #$1,$1(a4)                        ; $041a
		bne.w   $4bc                              ; $0420
		move.w  -$4(a6),d0                        ; $0424
		btst.l  d3,d0                             ; $0428
		bne.w   $4ae                              ; $042a
		cmpi.b  #$1,-$1d(a6)                      ; $042e
		bne.b   $46c                              ; $0434
		bsr.w   $4c4                              ; $0436
		movea.l -$1c(a6),a0                       ; $043a
		adda.l  d1,a0                             ; $043e
		lea.l   $40(a5),a1                        ; $0440
		bsr.w   $5c6                              ; $0444
		btst.b  #$1,$1(a4)                        ; $0448
		bne.w   $4bc                              ; $044e
		lea.l   $40(a5),a0                        ; $0452
		move.w  #$400,d1                          ; $0456
		bsr.w   $544                              ; $045a
		lea.l   $38(a5),a0                        ; $045e
		bsr.w   $6b0                              ; $0462
		bsr.w   $4d4                              ; $0466
		bra.b   $4ae                              ; $046a
		lea.l   $40(a5),a0                        ; $046c
		move.w  #$400,d1                          ; $0470
		bsr.w   $544                              ; $0474
		move.l  d0,-(a7)                          ; $0478
		lea.l   $38(a5),a0                        ; $047a
		bsr.w   $518                              ; $047e
		cmp.l   (a7)+,d0                          ; $0482
		bne.w   $394                              ; $0484
		btst.b  #$1,$1(a4)                        ; $0488
		bne.b   $4bc                              ; $048e
		bsr.b   $4c4                              ; $0490
		lea.l   $40(a5),a0                        ; $0492
		movea.l -$1c(a6),a1                       ; $0496
		adda.l  d1,a1                             ; $049a
		bsr.w   $590                              ; $049c
		bsr.w   $4d4                              ; $04a0
		move.w  -$6(a6),d0                        ; $04a4
		cmp.w   -$e(a6),d0                        ; $04a8
		beq.b   $4bc                              ; $04ac
		addq.w  #$1,-$8(a6)                       ; $04ae
		cmpi.w  #$b,-$8(a6)                       ; $04b2
		bne.w   $398                              ; $04b8
		moveq   #0,d0                             ; $04bc
		rts                                       ; $04be
		moveq   #-1,d0                            ; $04c0
		rts                                       ; $04c2
SectorDestOffset:
		move.l  d3,d1                             ; $04c4
		sub.w   -$10(a6),d1                       ; $04c6
		move.l  #$200,d0                          ; $04ca
		mulu.w  d0,d1                             ; $04d0
		rts                                       ; $04d2
MarkSectorDone:
		move.w  -$4(a6),d0                        ; $04d4
		bset.l  d3,d0                             ; $04d8
		move.w  d0,-$4(a6)                        ; $04da
		addq.w  #$1,-$6(a6)                       ; $04de
		rts                                       ; $04e2
ClearSectorSlots:
		movea.l a5,a0                             ; $04e4
		moveq   #10,d1                            ; $04e6
		moveq   #0,d0                             ; $04e8
L_04ea:
		lea.l   $440(a0),a0                       ; $04ea
		move.l  d0,(a0)                           ; $04ee
		dbra    d1,L_04ea                         ; $04f0
		rts                                       ; $04f4
GetHeaderInfo:
		lea.l   $8(a5),a0                         ; $04f6
		bsr.w   $518                              ; $04fa
		move.w  d0,d3                             ; $04fe
		andi.w  #$ff,d3                           ; $0500
		move.w  d0,d2                             ; $0504
		lsr.w   #$8,d2                            ; $0506
		swap    d0                                ; $0508
		move.w  d0,d1                             ; $050a
		andi.w  #$ff,d1                           ; $050c
		lsr.w   #$8,d0                            ; $0510
		cmp.b   #$ff,d0                           ; $0512
		rts                                       ; $0516

; MFMDecodeLong - (a0)+ = odd bits long, (a0)+ = even bits long -> d0
MFMDecodeLong:
		move.l  (a0)+,d0                          ; $0518
		move.l  (a0)+,d1                          ; $051a
		andi.l  #$55555555,d0                     ; $051c
		andi.l  #$55555555,d1                     ; $0522
		add.l   d0,d0                             ; $0528
		or.l    d1,d0                             ; $052a
		rts                                       ; $052c
CheckHeaderSum:
		bsr.w   $53e                              ; $052e
		move.l  d0,-(a7)                          ; $0532
		lea.l   $30(a5),a0                        ; $0534
		bsr.b   $518                              ; $0538
		cmp.l   (a7)+,d0                          ; $053a
		rts                                       ; $053c
HeaderChecksum:
		lea.l   $8(a5),a0                         ; $053e
		moveq   #40,d1                            ; $0542

; MFMChecksum - EOR of d1/4 raw MFM longs from a0, masked with $55555555
MFMChecksum:
		move.l  d2,-(a7)                          ; $0544
		lsr.w   #$2,d1                            ; $0546
		subq.w  #$1,d1                            ; $0548
		moveq   #0,d0                             ; $054a
L_054c:
		move.l  (a0)+,d2                          ; $054c
		eor.l   d2,d0                             ; $054e
		dbra    d1,L_054c                         ; $0550
		move.l  (a7)+,d2                          ; $0554
		andi.l  #$55555555,d0                     ; $0556
		rts                                       ; $055c
FillMFMBuffer:
		movea.l -$18(a6),a0                       ; $055e
		move.l  #$aaaaaaaa,d0                     ; $0562
		move.l  d0,d1                             ; $0568
		move.l  d0,d2                             ; $056a
		move.l  d0,d3                             ; $056c
		move.l  d0,d4                             ; $056e
		move.l  d0,d5                             ; $0570
		move.l  d0,d6                             ; $0572
		move.l  d0,d7                             ; $0574
		lea.l   $400(a0),a1                       ; $0576
		cmpi.b  #$1,-$1d(a6)                      ; $057a
		beq.b   $586                              ; $0580
		lea.l   $32c0(a0),a1                      ; $0582
		movem.l d0-d7,-(a1)                       ; $0586
		cmpa.l  a1,a0                             ; $058a
		bne.b   $586                              ; $058c
		rts                                       ; $058e

;-----------------------------------------------------------------------------
; BlitDecodeSector - decode 512 bytes of MFM (odd/even halves) with one
; blitter pass: D = ((A >> 15) & $5555) | (B & ~$5555), run descending.
;-----------------------------------------------------------------------------
BlitDecodeSector:
		move.l  a2,-(a7)                          ; $0590
		bsr.w   $686                              ; $0592
		adda.l  d0,a0                             ; $0596
		subq.l  #$1,a0                            ; $0598
		move.l  a0,$50(a2)                        ; $059a
		adda.l  d0,a0                             ; $059e
		move.l  a0,$4c(a2)                        ; $05a0
		adda.l  d0,a1                             ; $05a4
		subq.l  #$1,a1                            ; $05a6
		move.l  a1,$54(a2)                        ; $05a8
		move.w  #$1dd8,$40(a2)                    ; $05ac
		move.w  #$2,$42(a2)                       ; $05b2
		lsl.w   #$2,d0                            ; $05b8
		ori.w   #$8,d0                            ; $05ba
		move.w  d0,$58(a2)                        ; $05be
		movea.l (a7)+,a2                          ; $05c2
		rts                                       ; $05c4

;-----------------------------------------------------------------------------
; BlitEncodeSector - encode 512 data bytes to MFM using four blitter passes:
; odd bits, even bits, then two passes that generate the clock bits.
;-----------------------------------------------------------------------------
BlitEncodeSector:
		movem.l d1-d3/a2,-(a7)                    ; $05c6
		bsr.w   $686                              ; $05ca
		move.w  d0,d1                             ; $05ce
		lsl.w   #$2,d1                            ; $05d0
		ori.w   #$8,d1                            ; $05d2
		move.l  a0,$50(a2)                        ; $05d6
		move.l  a0,$4c(a2)                        ; $05da
		move.l  a1,$54(a2)                        ; $05de
		move.w  #$1db1,$40(a2)                    ; $05e2
		move.w  #$0,$42(a2)                       ; $05e8
		move.w  d1,$58(a2)                        ; $05ee
		bsr.w   $67a                              ; $05f2
		move.l  a0,$50(a2)                        ; $05f6
		move.l  a1,$4c(a2)                        ; $05fa
		move.l  a1,$54(a2)                        ; $05fe
		move.w  #$2d8c,$40(a2)                    ; $0602
		move.w  d1,$58(a2)                        ; $0608
		bsr.w   $67a                              ; $060c
		move.l  a0,d2                             ; $0610
		add.l   d0,d2                             ; $0612
		subq.l  #$2,d2                            ; $0614
		move.l  a1,d3                             ; $0616
		add.l   d0,d3                             ; $0618
		add.l   d0,d3                             ; $061a
		subq.l  #$2,d3                            ; $061c
		move.l  d2,$50(a2)                        ; $061e
		move.l  d2,$4c(a2)                        ; $0622
		move.l  d3,$54(a2)                        ; $0626
		move.w  #$db1,$40(a2)                     ; $062a
		move.w  #$1002,$42(a2)                    ; $0630
		move.w  d1,$58(a2)                        ; $0636
		bsr.w   $67a                              ; $063a
		move.l  a1,d3                             ; $063e
		add.l   d0,d3                             ; $0640
		move.l  a0,$50(a2)                        ; $0642
		move.l  d3,$4c(a2)                        ; $0646
		move.l  d3,$54(a2)                        ; $064a
		move.w  #$1d8c,$40(a2)                    ; $064e
		move.w  #$0,$42(a2)                       ; $0654
		move.w  d1,$58(a2)                        ; $065a
		bsr.w   $67a                              ; $065e
		move.l  d0,d1                             ; $0662
		movea.l a1,a0                             ; $0664
		bsr.w   $6be                              ; $0666
		adda.l  d1,a0                             ; $066a
		bsr.w   $6be                              ; $066c
		adda.l  d1,a0                             ; $0670
		bsr.b   $6be                              ; $0672
		movem.l (a7)+,d1-d3/a2                    ; $0674
		rts                                       ; $0678
WaitBlitter:
		btst.b  #$6,$dff002.l                     ; $067a
		bne.b   $67a                              ; $0682
		rts                                       ; $0684
BlitterSetup:
		lea.l   $dff000.l,a2                      ; $0686
		bsr.b   $67a                              ; $068c
		move.w  #$8040,$96(a2)                    ; $068e
		move.l  #$ffffffff,$44(a2)                ; $0694
		move.w  #$5555,$70(a2)                    ; $069c
		clr.w   $64(a2)                           ; $06a2
		clr.w   $62(a2)                           ; $06a6
		clr.w   $66(a2)                           ; $06aa
		rts                                       ; $06ae
MFMEncodeOddEven:
		move.l  d0,-(a7)                          ; $06b0
		lsr.l   #$1,d0                            ; $06b2
		bsr.w   $6dc                              ; $06b4
		move.l  (a7)+,d0                          ; $06b8
		bsr.w   $6dc                              ; $06ba
FixClockBit:
		move.b  (a0),d0                           ; $06be
		btst.b  #$0,-$1(a0)                       ; $06c0
		bne.b   $6d4                              ; $06c6
		btst.l  #$6,d0                            ; $06c8
		bne.b   $6da                              ; $06cc
		bset.l  #$7,d0                            ; $06ce
		bra.b   $6d8                              ; $06d2
		bclr.l  #$7,d0                            ; $06d4
		move.b  d0,(a0)                           ; $06d8
		rts                                       ; $06da
MFMEncodeLong:
		andi.l  #$55555555,d0                     ; $06dc
		move.l  d0,d2                             ; $06e2
		eori.l  #$55555555,d2                     ; $06e4
		move.l  d2,d1                             ; $06ea
		add.l   d2,d2                             ; $06ec
		lsr.l   #$1,d1                            ; $06ee
		bset.l  #$1f,d1                           ; $06f0
		and.l   d2,d1                             ; $06f4
		or.l    d1,d0                             ; $06f6
		btst.b  #$0,-$1(a0)                       ; $06f8
		beq.b   $704                              ; $06fe
		bclr.l  #$1f,d0                           ; $0700
		move.l  d0,(a0)+                          ; $0704
		rts                                       ; $0706

;-----------------------------------------------------------------------------
; StartDiskRead - d0 = bytes, a0 = buffer. DSKSYNC=$4489, ADKCON: MFM,
; word sync, fast (2us) cells; DSKLEN written twice as the HRM requires.
;-----------------------------------------------------------------------------
StartDiskRead:
		lea.l   $dff000.l,a1                      ; $0708
		move.w  #$4000,$24(a1)                    ; $070e
		move.w  #$8010,$96(a1)                    ; $0714
		move.w  #$6600,$9e(a1)                    ; $071a  ADKCON clr
		move.w  #$9500,$9e(a1)                    ; $0720  ADKCON set MFMPREC|WORDSYNC|FAST
		move.w  #$4489,$7e(a1)                    ; $0726  DSKSYNC = $4489
		move.l  a0,$20(a1)                        ; $072c
		move.w  #$2,$9c(a1)                       ; $0730
		lsr.w   #$1,d0                            ; $0736
		ori.w   #$8000,d0                         ; $0738
		move.w  d0,$24(a1)                        ; $073c
		move.w  d0,$24(a1)                        ; $0740
		rts                                       ; $0744

; WaitDiskDMA - wait for DSKBLK (INTREQR bit 1) with a 6000ms CIA timeout
WaitDiskDMA:
		lea.l   $dff000.l,a1                      ; $0746
		move.l  #$1770,d0                         ; $074c
		bsr.w   $8dc                              ; $0752
		btst.b  #$1,$1f(a1)                       ; $0756
		bne.b   $768                              ; $075c
		bsr.w   $8ce                              ; $075e
		bne.b   $756                              ; $0762
		moveq   #-1,d0                            ; $0764
		bra.b   $76a                              ; $0766
		moveq   #0,d0                             ; $0768
StopDiskDMA:
		move.w  #$2,$dff09c.l                     ; $076a
		move.w  #$4000,$dff024.l                  ; $0772
		tst.l   d0                                ; $077a
		rts                                       ; $077c
MotorOffIfAsked:
		move.w  #$400,$dff09e.l                   ; $077e
		tst.w   -$1e(a6)                          ; $0786
		bpl.b   $7aa                              ; $078a
		moveq   #-1,d1                            ; $078c
PulseDriveSelect:
		move.b  d1,$bfd100.l                      ; $078e
		move.w  -$24(a6),d0                       ; $0794
		addq.l  #$3,d0                            ; $0798
		bclr.l  d0,d1                             ; $079a
		move.b  d1,$bfd100.l                      ; $079c
		bset.l  d0,d1                             ; $07a2
		move.b  d1,$bfd100.l                      ; $07a4
		rts                                       ; $07aa
MotorOn:
		moveq   #-1,d1                            ; $07ac
		move.b  d1,$bfd100.l                      ; $07ae
		bclr.l  #$7,d1                            ; $07b4
		bsr.b   $78e                              ; $07b8
		move.l  #$c8,d0                           ; $07ba
		bsr.w   $8ba                              ; $07c0
		rts                                       ; $07c4

;-----------------------------------------------------------------------------
; SeekCylinder - d2 = track (cylinder*2+side). Uses DriveTrackTable; if the
; position is unknown it first recalibrates with SeekTrack0.
;-----------------------------------------------------------------------------
SeekCylinder:
		movem.l d2-d3,-(a7)                       ; $07c6
		move.l  d2,d3                             ; $07ca
		bsr.w   $87a                              ; $07cc
		move.w  -$24(a6),d0                       ; $07d0
		add.w   d0,d0                             ; $07d4
		lea.l   DriveTrackTable(pc),a0            ; $07d6
		move.w  (a0,d0.w),d0                      ; $07da
		bpl.b   $7e6                              ; $07de
		bsr.w   $81a                              ; $07e0
		bne.b   $814                              ; $07e4
		lsr.w   #$1,d0                            ; $07e6
		lsr.w   #$1,d2                            ; $07e8
		moveq   #1,d1                             ; $07ea
		sub.w   d0,d2                             ; $07ec
		beq.b   $800                              ; $07ee
		bpl.b   $7f6                              ; $07f0
		moveq   #-1,d1                            ; $07f2
		neg.w   d2                                ; $07f4
		moveq   #3,d0                             ; $07f6
		bsr.w   $850                              ; $07f8
		subq.w  #$1,d2                            ; $07fc
		bne.b   $7f6                              ; $07fe
		move.w  -$24(a6),d0                       ; $0800
		add.w   d0,d0                             ; $0804
		lea.l   DriveTrackTable(pc),a0            ; $0806
		move.w  d3,(a0,d0.w)                      ; $080a
		bsr.w   $87a                              ; $080e
		moveq   #0,d0                             ; $0812
		movem.l (a7)+,d2-d3                       ; $0814
		rts                                       ; $0818

; SeekTrack0 - step outward (max $56 steps) until CIA-A /TRK0 goes low
SeekTrack0:
		movem.l d2,-(a7)                          ; $081a
		moveq   #85,d2                            ; $081e
L_0820:
		btst.b  #$4,$bfe001.l                     ; $0820  CIA-A /TRK0
		beq.b   $83a                              ; $0828
		moveq   #3,d0                             ; $082a
		moveq   #-1,d1                            ; $082c
		bsr.w   $850                              ; $082e
		dbra    d2,L_0820                         ; $0832
		moveq   #30,d0                            ; $0836
		bra.b   $84a                              ; $0838
		move.w  -$24(a6),d0                       ; $083a
		add.w   d0,d0                             ; $083e
		lea.l   DriveTrackTable(pc),a0            ; $0840
		clr.w   (a0,d0.w)                         ; $0844
		moveq   #0,d0                             ; $0848
		movem.l (a7)+,d2                          ; $084a
		rts                                       ; $084e
StepHead:
		move.l  d0,-(a7)                          ; $0850
		bsr.w   $886                              ; $0852
		tst.b   d1                                ; $0856
		bmi.b   $85e                              ; $0858
		bclr.l  #$1,d0                            ; $085a
		bclr.l  #$0,d0                            ; $085e
		move.b  d0,$bfd100.l                      ; $0862
		bset.l  #$0,d0                            ; $0868
		move.b  d0,$bfd100.l                      ; $086c
		move.l  (a7)+,d0                          ; $0872
		bsr.w   $8ba                              ; $0874
		rts                                       ; $0878
SelectDrive:
		bsr.w   $886                              ; $087a
		move.b  d0,$bfd100.l                      ; $087e
		rts                                       ; $0884
DriveSelectBits:
		movem.w d1-d2,-(a7)                       ; $0886
		move.w  -$24(a6),d0                       ; $088a
		move.b  $bfd100.l,d2                      ; $088e
		ori.b   #$7f,d2                           ; $0894
		addi.b  #$3,d0                            ; $0898
		bclr.l  d0,d2                             ; $089c
		subi.b  #$3,d0                            ; $089e
		add.w   d0,d0                             ; $08a2
		move.w  DriveTrackTable(pc,d0.w),d1       ; $08a4  odd track = upper head
		btst.l  #$0,d1                            ; $08a8
		beq.b   $8b2                              ; $08ac
		bclr.l  #$2,d2                            ; $08ae
		move.b  d2,d0                             ; $08b2
		movem.w (a7)+,d1-d2                       ; $08b4
		rts                                       ; $08b8

;-----------------------------------------------------------------------------
; DelayMs / StartTimer1ms - CIA-B timer A one-shot, $02cc ticks (~1ms PAL)
;-----------------------------------------------------------------------------
DelayMs:
		bsr.w   $8dc                              ; $08ba
		btst.b  #$0,$bfde00.l                     ; $08be
		bne.b   $8be                              ; $08c6
		subq.l  #$1,d0                            ; $08c8
		bne.b   $8ba                              ; $08ca
		rts                                       ; $08cc
TimerTick:
		btst.b  #$0,$bfde00.l                     ; $08ce
		bne.b   $8f4                              ; $08d6
		subq.l  #$1,d0                            ; $08d8
		beq.b   $8f4                              ; $08da
StartTimer1ms:
		move.b  #$8,$bfde00.l                     ; $08dc  CIA-B CRA: one-shot
		move.b  #$cc,$bfd400.l                    ; $08e4  TALO
		move.b  #$2,$bfd500.l                     ; $08ec  TAHI -> $02cc, starts timer
		rts                                       ; $08f4

; Current cylinder for drives 0-3 ($ffff = unknown, forces a recalibrate)
DriveTrackTable:
		dc.w	$ffff,$ffff,$ffff,$ffff	; $08f6

;-----------------------------------------------------------------------------
; End of relocated code. Bytes from here to $9ff were never copied; they are
; leftover mastering data and serve only as the start of the MFM work area.
;-----------------------------------------------------------------------------
MFMBuffer:
		dc.w	$0000,$0000,$0000,$0006,$8da8,$0000,$0000,$0000	; $08fe
		dc.w	$0000,$0000,$0003,$3000,$0000,$0000,$0000,$0000	; $090e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $091e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $092e
		dc.w	$0000,$0000,$0000,$0003,$9800,$0000,$0000,$0000	; $093e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $094e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $095e
		dc.w	$0000,$0000,$0000,$0000,$0003,$e180,$0000,$0000	; $096e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $097e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $098e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0003,$c0c0,$0000	; $099e
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $09ae
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $09be
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0003,$ffc0	; $09ce
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $09de
		dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; $09ee
		dc.w	$0000	; $09fe
