;==============================================================================
; boot.s - IK+ enhanced: the bootblock of a raw disk (enhanced/tools/build_disk.py).
; An ordinary 880K disk (11 sectors a track, $4489 sync) with no file system:
;
;   $000-$3FF   this bootblock ('DOS',0 and its checksum, so Kickstart boots it;
;               the root block is never read, so Workbench would call the disk NDOS)
;   $400-$5FF   the file table (FT_OFFSET), below
;   $600-       the files, one after another, anywhere on the disk
;
; It replaces the original's boot block and Rob Northen's loader (sectors 2-6,
; original/src/loader.s), which read the game image, 708 whole sectors from
; sector 100, to $600. Here every load goes through the 4489_byteloader
; (byteloader.i, as in the Ghosts'n Goblins and New Zealand Story enhanced
; disks): any number of bytes from any offset on the disk to any even address.
;
; The file table (512 bytes, all longs big-endian):
;   +$00  'IKFT'
;   +$04  version.w (1), count.w (up to FT_MAX)
;   +$08  the entry address: jmp here, with a0 = it, when every file is loaded
;   +$0C  where to write the drive booted from (a long, 0-3), or 0 for nowhere:
;         the game reads its own saves from that drive
;   +$10  per file, 16 bytes: offset on the disk, length in bytes, flags, load
;         address (in the order movem.l reads them into d0-d2/a0). Flags:
;           bit 0: no data on the disk, clear `length` bytes instead
;           bit 1: may fail: one try (the byteloader's own 8 retries), and if
;                  that fails, clear `length` bytes instead. For the hall of
;                  fame's save, which a write cut short could have spoilt: the
;                  game must still boot.
;
; Steps:
;   1. while Kickstart is intact (a6 = ExecBase, a1 = the boot IORequest): find
;      the drive booted from by opening trackdisk.device's units 3..0 until one
;      is the boot IORequest's unit (DF0 if none is). Kickstart 1.3 boots only
;      from DF0, 2.0 and later from any drive. (As the NZS enhanced bootblock.)
;   2. SuperState(), then the machine is ours: interrupts and DMA off
;   3. copy the loader to LOADER (the bootblock's own buffer may be anywhere in
;      chip RAM, where the game will go) and go on there
;   4. read the file table, then load (or clear) each file
;   5. leave the machine as the original's loader did (Stage2_Start): colours
;      black, sprites cleared, INTENA $C020, CPU interrupt mask 7, supervisor
;      stack at $80000; jmp to the entry with a0 = it
; A load that fails is tried again; after 8 failures COLOR00 turns red while it
; goes on trying (a disk error: the drive or the disk).
;
; Memory while loading: the file table $7C000, the loader $7C200-, the MFM
; buffer $7C800-$7F6BF, the stack below $80000. Files may go anywhere else
; (build_disk.py checks): the game image is $600-$5780F.
;==============================================================================

FT_OFFSET       equ     $400                    ; the file table on the disk
FT_SIZE         equ     512
FT_MAX          equ     (FT_SIZE-16)/16         ; 31 files
FILE_TABLE      equ     $7c000
LOADER          equ     $7c200
MFM_BUF         equ     $7c800                  ; $1760 words, to $7F6C0
STACK           equ     $80000

CUSTOM          equ     $dff000
INTENA          equ     $09a
INTREQ          equ     $09c
DMACON          equ     $096
COLOR00         equ     $180
SPR0DATA        equ     $144

_LVOSuperState  equ     -$96
_LVOOpenDevice  equ     -$1bc

	org	0
	dc.b	'DOS',0
	dc.l	0                               ; checksum (build_disk.py)
	dc.l	880                             ; root block (there is none: NDOS)

;------------------------------------------------------------------------------
; Kickstart calls here with a6 = ExecBase and a1 = the boot IORequest
; (trackdisk.device, the unit booted from).
BootEntry:
        movem.l $14(a1),a4-a5                   ; IO_DEVICE, IO_UNIT: the boot drive's unit
; the drive booted from: trackdisk.device's units 3 .. 0 opened in turn (an
; IORequest on the stack) until one is the boot IORequest's unit (DF0 if none
; is). Never closed: the machine is taken over next.
        movea.l $a(a4),a4                       ; the device's name (ln_Name)
        lea     -$30(a7),a7
        movea.l a7,a3
        moveq   #3,d7
.unit:  movea.l a4,a0
        movea.l a3,a1
        move.l  d7,d0
        moveq   #0,d1
        jsr     _LVOOpenDevice(a6)
        tst.b   d0
        bne.b   .next
        cmpa.l  $18(a3),a5                      ; IO_UNIT: the one booted from?
        beq.b   .found
.next:  dbra    d7,.unit
        moveq   #0,d7
.found: lea     BootDrive(pc),a0                ; (copied with the loader below)
        move.l  d7,(a0)
        jsr     _LVOSuperState(a6)              ; supervisor mode (Kickstart's own way,
                                                ; whatever the vector base)
        ori.w   #$0700,sr                       ; no interrupts
        lea     CUSTOM,a0
        move.w  #$7fff,INTENA(a0)               ; all off
        move.w  #$7fff,DMACON(a0)
        move.w  #$7fff,INTREQ(a0)               ; none pending
        lea     STACK,a7
        lea     Loader(pc),a1                   ; the loader, up out of the way
        lea     LOADER,a2
        movea.l a2,a3
        move.w  #(LoaderEnd-Loader)/4-1,d0
.copy:  move.l  (a1)+,(a2)+
        dbra    d0,.copy
        jmp     (a3)

;------------------------------------------------------------------------------
; The loader, run at LOADER.
	cnop	0,4
Loader:
        move.l  #FT_OFFSET,d0                   ; the file table
        move.l  #FT_SIZE,d1
        lea     FILE_TABLE,a0
        bsr.w   LoadIt
        lea     FILE_TABLE,a4
        cmpi.l  #'IKFT',(a4)
        bne.b   .bad
        move.w  6(a4),d5                        ; count
        lea     16(a4),a4                       ; the first entry
        bra.b   .more
.file:  movem.l (a4)+,d0-d2/a0                  ; offset, length, flags, address
        btst    #0,d2
        bne.b   .clear
        btst    #1,d2
        bne.b   .once
        bsr.w   LoadIt
        bra.b   .more
.once:  bsr.w   LoadOnce                        ; one try (the save)
        tst.l   d7
        beq.b   .more
.clear: lsr.l   #1,d1                           ; (lengths are even)
        bra.b   .zend
.zero:  clr.w   (a0)+
.zend:  subq.l  #1,d1
        bcc.b   .zero
.more:  dbra    d5,.file
; as the original's loader (Stage2_Start) left the machine for the game
        lea     CUSTOM+COLOR00,a0               ; all 16 colours black
        moveq   #15,d0
.black: clr.w   (a0)+
        dbra    d0,.black
        lea     CUSTOM+SPR0DATA,a0              ; SPRxDATA/DATB of all 8 sprites cleared
        moveq   #7,d0
.spr:   clr.l   (a0)
        addq.w  #8,a0
        dbra    d0,.spr
        move.l  FILE_TABLE+12,d0                ; where the game wants the boot drive
        beq.b   .nodrv
        movea.l d0,a0
        move.l  BootDrive(pc),(a0)
.nodrv: move.w  #$c020,CUSTOM+INTENA            ; INTEN + VERTB (the CPU mask is still 7)
        lea     STACK,a7
        movea.l FILE_TABLE+8,a0                 ; the entry: jmp (a0), a0 = it
        jmp     (a0)
.bad:   move.w  #$f00,CUSTOM+COLOR00            ; no file table: red, and stop
        bra.b   .bad

; LoadIt - d0 = offset, d1 = length, a0 = destination: the byteloader, tried
; until it works. Keeps a0-a5 and d5.
LoadIt: moveq   #0,d6                           ; failures
.try:   bsr.b   LoadOnce
        tst.l   d7
        beq.b   .ok
        addq.w  #1,d6                           ; after 8 failures: red while trying
        cmp.w   #8,d6
        bcs.b   .try
        move.w  #$f00,CUSTOM+COLOR00
        bra.b   .try
.ok:    rts

; LoadOnce - the byteloader once: d7 = 0 if it worked. Keeps d0-d1, d5-d6, a0-a5.
LoadOnce:
        movem.l d0-d1/d5-d6/a0-a5,-(a7)
        move.l  BootDrive(pc),d2                ; the drive booted from
        lea     MFM_BUF,a1
        bsr.w   ByteLoader
        move.l  d0,d7
        movem.l (a7)+,d0-d1/d5-d6/a0-a5
        rts

BootDrive:      dc.l    0                       ; 0-3 (set before the loader is copied)

; the 4489_byteloader (byteloader.i): d0 = offset on the disk, d1 = length,
; d2 = drive, a0 = destination, a1 = MFM buffer -> d0 = 0 if it worked; uses
; every register
	cnop	0,4
ByteLoader:
	include "byteloader.i"
	cnop	0,4
LoaderEnd:                                      ; (the loader copied to LOADER ends here)

	ifgt	*-1024
	fail	"the bootblock is over 1024 bytes"
	endc
	ifgt	LOADER+LoaderEnd-Loader-MFM_BUF
	fail	"the loader runs into its MFM buffer"
	endc
	dcb.b	1024-*,0
