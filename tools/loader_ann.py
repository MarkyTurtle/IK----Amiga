HEADER = r''';=============================================================================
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
'''
NAMES = {
 0x000:'Stage2_Start', 0x00a:'Supervisor_Entry', 0x064:'LoadGame', 0x084:'RN_DiskIO',
 0x0f6:'DIO_TrackLoop', 0x146:'DIO_Finish', 0x174:'DIO_Exit',
 0x17e:'ReadTrack', 0x26c:'WriteTrack', 0x2fa:'BuildFormatTrack',
 0x340:'FindFirstSector', 0x398:'DecodeSectors',
 0x4c4:'SectorDestOffset', 0x4d4:'MarkSectorDone', 0x4e4:'ClearSectorSlots',
 0x4f6:'GetHeaderInfo', 0x518:'MFMDecodeLong', 0x52e:'CheckHeaderSum', 0x53e:'HeaderChecksum',
 0x544:'MFMChecksum', 0x55e:'FillMFMBuffer', 0x590:'BlitDecodeSector', 0x5c6:'BlitEncodeSector',
 0x67a:'WaitBlitter', 0x686:'BlitterSetup', 0x6b0:'MFMEncodeOddEven', 0x6be:'FixClockBit',
 0x6dc:'MFMEncodeLong', 0x708:'StartDiskRead', 0x746:'WaitDiskDMA', 0x76a:'StopDiskDMA',
 0x77e:'MotorOffIfAsked', 0x78e:'PulseDriveSelect', 0x7ac:'MotorOn', 0x7c6:'SeekCylinder',
 0x81a:'SeekTrack0', 0x850:'StepHead', 0x87a:'SelectDrive', 0x886:'DriveSelectBits',
 0x8ba:'DelayMs', 0x8ce:'TimerTick', 0x8dc:'StartTimer1ms', 0x8f6:'DriveTrackTable',
 0x8fe:'MFMBuffer',
}
BLOCK = {
 0x000:'''
;-----------------------------------------------------------------------------
; Stage2_Start - entered from the boot block (jmp (a3)).
; Points the TRAP #0 vector at Supervisor_Entry and executes TRAP #0 so the
; rest of the loader runs in supervisor mode with full hardware control.
;-----------------------------------------------------------------------------''',
 0x00a:'''
; Kill the OS: mask all interrupts, stop copper DMA, put the stack at the top
; of 512K chip RAM, black out the palette and the sprites.''',
 0x04e:'''
; Relocate $64..$8fd (the loader proper, $89a bytes) to just below
; $80000-$3700 = $7c900, copying backwards, then run it from there.
; This frees all of low memory for the game image which loads at $600.''',
 0x064:'''
;-----------------------------------------------------------------------------
; LoadGame - (runs from the relocated copy at $7c066)
; Reads the whole game: drive 0, sectors 100..807 (708 x 512 = 362,496 bytes,
; tracks 9-73) into $600. Retries forever on error, then jumps to $600.
; 362,496 is exactly the size of the decoy DOS file 'ik.bin' on this disk.
;-----------------------------------------------------------------------------''',
 0x084:'''
;-----------------------------------------------------------------------------
; RN_DiskIO - Rob Northen Computing disk routine (see header for interface)
; Stack frame (link a6,#-$24):
;   -$24 drive   -$22 start sector  -$20 sectors left  -$1e d3 (flags/cmd)
;   -$1c data ptr  -$18 MFM buffer  -$14 track step (1/2) -$12 current track
;   -$10 first sector in track  -$0e sectors wanted this track
;   -$0c/-$0a sector split around track gap  -$08 sector index
;   -$06 sectors done this track  -$04 done-bitmap (bit per sector)
;-----------------------------------------------------------------------------''',
 0x17e:'''
;-----------------------------------------------------------------------------
; ReadTrack - seek, then DMA a track's MFM into the buffer (two DMA reads,
; split at the inter-sector gap) and decode the wanted sectors. 5 attempts;
; re-seeks to track 0 between failed attempts.
;-----------------------------------------------------------------------------''',
 0x26c:'''
;-----------------------------------------------------------------------------
; WriteTrack - write the MFM buffer back to disk (write and format commands).
; Checks write-protect, uses MFM precompensation from cylinder 80 inward.
;-----------------------------------------------------------------------------''',
 0x2fa:'''
;-----------------------------------------------------------------------------
; BuildFormatTrack - lay out 11 empty AmigaDOS sectors ($4489 4489 sync,
; info long $ff/track/sector/sectors-to-gap, header checksum) in the buffer.
;-----------------------------------------------------------------------------''',
 0x340:'''
;-----------------------------------------------------------------------------
; FindFirstSector - short DMA read ($40 words) to see which sector is under
; the head, so the full read can be split exactly at the track gap.
;-----------------------------------------------------------------------------''',
 0x398:'''
;-----------------------------------------------------------------------------
; DecodeSectors - walk the 11 MFM sectors in the buffer, verify header and
; data checksums, and decode (read) or encode (write) the wanted ones.
;-----------------------------------------------------------------------------''',
 0x518:'''
; MFMDecodeLong - (a0)+ = odd bits long, (a0)+ = even bits long -> d0''',
 0x544:'''
; MFMChecksum - EOR of d1/4 raw MFM longs from a0, masked with $55555555''',
 0x590:'''
;-----------------------------------------------------------------------------
; BlitDecodeSector - decode 512 bytes of MFM (odd/even halves) with one
; blitter pass: D = ((A >> 15) & $5555) | (B & ~$5555), run descending.
;-----------------------------------------------------------------------------''',
 0x5c6:'''
;-----------------------------------------------------------------------------
; BlitEncodeSector - encode 512 data bytes to MFM using four blitter passes:
; odd bits, even bits, then two passes that generate the clock bits.
;-----------------------------------------------------------------------------''',
 0x708:'''
;-----------------------------------------------------------------------------
; StartDiskRead - d0 = bytes, a0 = buffer. DSKSYNC=$4489, ADKCON: MFM,
; word sync, fast (2us) cells; DSKLEN written twice as the HRM requires.
;-----------------------------------------------------------------------------''',
 0x746:'''
; WaitDiskDMA - wait for DSKBLK (INTREQR bit 1) with a 6000ms CIA timeout''',
 0x7c6:'''
;-----------------------------------------------------------------------------
; SeekCylinder - d2 = track (cylinder*2+side). Uses DriveTrackTable; if the
; position is unknown it first recalibrates with SeekTrack0.
;-----------------------------------------------------------------------------''',
 0x81a:'''
; SeekTrack0 - step outward (max $56 steps) until CIA-A /TRK0 goes low''',
 0x8ba:'''
;-----------------------------------------------------------------------------
; DelayMs / StartTimer1ms - CIA-B timer A one-shot, $02cc ticks (~1ms PAL)
;-----------------------------------------------------------------------------''',
 0x8f6:'''
; Current cylinder for drives 0-3 ($ffff = unknown, forces a recalibrate)''',
 0x8fe:'''
;-----------------------------------------------------------------------------
; End of relocated code. Bytes from here to $9ff were never copied; they are
; leftover mastering data and serve only as the start of the MFM work area.
;-----------------------------------------------------------------------------''',
}
LINE = {
 0x000:'a0 = Supervisor_Entry', 0x004:'TRAP #0 vector', 0x008:'-> supervisor mode',
 0x00a:'SR = $2700, all CPU interrupts masked', 0x00e:'INTENA: disable all', 0x016:'DMACON: copper DMA off',
 0x01e:'SSP = top of 512K chip', 0x024:'COLOR00..', 0x02e:'..COLOR15 = black',
 0x036:'INTENA: master + VERTB enable', 0x03e:'SPR0DATA', 0x046:'clear SPRxDATA/DATB',
 0x04e:'a0 = end of loader code', 0x052:'a1 = $7c900', 0x056:'$89a bytes', 0x05c:'copy down',
 0x062:'run relocated LoadGame ($7c066)',
 0x064:'drive 0', 0x066:'start sector 100 (track 9, sector 1)', 0x06a:'708 sectors',
 0x06e:'motor off afterwards, command 0 = read', 0x072:'load address', 0x078:'MFM work buffer',
 0x07c:'', 0x080:'error -> try again', 0x082:'start the game ($600: jmp $ac0)',
 0x0c2:'1760 sectors on a DD disk', 0x0d0:'d1 = track (lo), sector (hi)',
 0x19a:'CIA-A /DSKCHANGE', 0x296:'CIA-A /DSKPROT',
 0x2be:'cylinder 80+ (track>=$50)', 0x2c6:'ADKCON: add write precomp',
 0x2d8:'DSKLEN: write, $1961 words', 0x2de:'(written twice)',
 0x726:'DSKSYNC = $4489', 0x71a:'ADKCON clr', 0x720:'ADKCON set MFMPREC|WORDSYNC|FAST',
 0x820:'CIA-A /TRK0', 0x8a4:'odd track = upper head',
 0x8dc:'CIA-B CRA: one-shot', 0x8e4:'TALO', 0x8ec:'TAHI -> $02cc, starts timer',
}
