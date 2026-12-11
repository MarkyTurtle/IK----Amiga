; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Music player (see docs/MUSIC.md)
; $0d284-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; MusicPlayer - called once per frame (50 Hz) from MusicTick
; Runs MusicChannel for each voice with:
;   a0 = channel block, a2 = Paula registers for the voice ($dff0a0 + n*$10)
;   d1 = DMACON value to start the voice ($8200 | bit), d5 = bit to stop it
; While a sound effect owns channel 3 (SfxBusy), the fourth voice writes
; to MusicDummyRegs and d1/d5 touch no DMA bits, so the music keeps time
; silently and picks up again when the effect ends.
;-----------------------------------------------------------------------------
; Called from MusicTick
MusicPlayer:
		lea.l   (MusicChannel0).l,a0                      ; $0d284  voice 0: block, AUD0, start/stop bits
		lea.l   (CUSTOM+AUD0LCH).l,a2                     ; $0d28a
		move.w  #$8201,d1                                 ; $0d290
		move.w  #$1,d5                                    ; $0d294
		jsr     (MusicChannel).l                          ; $0d298
		lea.l   (MusicChannel1).l,a0                      ; $0d29e  voice 1
		lea.l   (CUSTOM+AUD1LCH).l,a2                     ; $0d2a4
		move.w  #$8202,d1                                 ; $0d2aa
		move.w  #$2,d5                                    ; $0d2ae
		jsr     (MusicChannel).l                          ; $0d2b2
		lea.l   (MusicChannel2).l,a0                      ; $0d2b8  voice 2
		lea.l   (CUSTOM+AUD2LCH).l,a2                     ; $0d2be
		move.w  #$8204,d1                                 ; $0d2c4
		move.w  #$4,d5                                    ; $0d2c8
		jsr     (MusicChannel).l                          ; $0d2cc
		lea.l   (MusicChannel3).l,a0                      ; $0d2d2  voice 3
		lea.l   (CUSTOM+AUD3LCH).l,a2                     ; $0d2d8
		tst.w   (SfxBusy).w                               ; $0d2de  sound effect playing on channel 3?
		beq.w   MP_Ch3Music                               ; $0d2e2
		lea.l   (MusicDummyRegs).l,a2                     ; $0d2e6  yes: write to the dummy registers,
		move.w  #$8200,d1                                 ; $0d2ec  start no DMA,
		move.w  #$0,d5                                    ; $0d2f0  stop no DMA
		bra.w   MP_Ch3Play                                ; $0d2f4
MP_Ch3Music:
		move.w  #$8208,d1                                 ; $0d2f8  no: start/stop AUD3 as normal
		move.w  #$8,d5                                    ; $0d2fc
MP_Ch3Play:
		jsr     (MusicChannel).l                          ; $0d300
		rts                                               ; $0d306

;-----------------------------------------------------------------------------
; MusicChannel - one voice, one frame
; duration 0        -> read the stream: commands, then the next note
; duration 1        -> last frame of the note: stop DMA (sampled
;                      instruments only), then effects
; type 3            -> first frame after the attack started: queue the
;                      loop part, then effects
; otherwise         -> count down, then effects
; Effects = pitch slide, vibrato, then one step of the volume envelope.
;-----------------------------------------------------------------------------
; Called from MusicPlayer
MusicChannel:
		cmpi.w  #$0,(a0)                                  ; $0d308  +$00 = 0: voice active
		beq.w   MC_Playing                                ; $0d30c
		rts                                               ; $0d310
MC_Playing:
		cmpi.w  #$0,CH_FRAMES(a0)                         ; $0d312  +$02 duration 0: next note
		beq.w   Music_ReadStream                          ; $0d318
		cmpi.w  #$1,CH_FRAMES(a0)                         ; $0d31c  duration 1: last frame
		beq.w   MC_NoteLastFrame                          ; $0d322
		cmpi.w  #$3,CH_TYPE(a0)                           ; $0d326  attack just started?
		beq.w   Music_NoteLoop                            ; $0d32c
		subq.w  #$1,CH_FRAMES(a0)                         ; $0d330  count the note down

;-----------------------------------------------------------------------------
; MC_Effects - slide and vibrato work on d2 = period; PeriodChanged
; counts whether either moved it, and only then is AUDxPER written.
; Slide: +$08 dir (1 = add step to the period = pitch DOWN, else subtract
; = pitch UP), +$0a step, +$0c target period, +$0e start delay (frames).
; The slide stops (dir cleared) when it reaches the target.
;-----------------------------------------------------------------------------
MC_Effects:
		clr.w   (PeriodChanged).l                         ; $0d334  nothing changed yet
		move.w  CH_PERIOD(a0),d2                          ; $0d33a  d2 = current period
		tst.w   CH_SLIDEDIR(a0)                           ; $0d33e  slide active?
		beq.w   MC_Vibrato                                ; $0d342
		tst.w   CH_SLIDEDELAY(a0)                         ; $0d346  start delay still running?
		beq.w   MC_SlideStep                              ; $0d34a
		subq.w  #$1,CH_SLIDEDELAY(a0)                     ; $0d34e
		bra.w   MC_Vibrato                                ; $0d352
MC_SlideStep:
		addq.w  #$1,(PeriodChanged).l                     ; $0d356  period will change
		move.w  CH_SLIDESTEP(a0),d3                       ; $0d35c  d3 = step
		move.w  CH_SLIDETARGET(a0),d4                     ; $0d360  d4 = target
		cmpi.w  #$1,CH_SLIDEDIR(a0)                       ; $0d364  direction 1?
		beq.w   MC_SlideUp                                ; $0d36a
		sub.w   d3,d2                                     ; $0d36e  pitch up: period - step
		cmp.w   d2,d4                                     ; $0d370  past the target?
		bcs.w   MC_Vibrato                                ; $0d372
		bra.w   MC_SlideReached                           ; $0d376
MC_SlideUp:
		add.w   d3,d2                                     ; $0d37a  pitch down: period + step
		cmp.w   d2,d4                                     ; $0d37c  past the target?
		bcc.w   MC_Vibrato                                ; $0d37e
MC_SlideReached:
		move.w  d4,d2                                     ; $0d382  clamp to the target
		clr.w   CH_SLIDEDIR(a0)                           ; $0d384  and end the slide

;-----------------------------------------------------------------------------
; Vibrato: +$10 state 1..4, +$32 frames per step, +$34 reload,
; +$36 up amount, +$38 down amount. States 1,2 subtract +$38, states
; 3,4 add +$36, then back to 1. Each note restarts it at state 1.
;-----------------------------------------------------------------------------
MC_Vibrato:
		tst.w   CH_VIBRATO(a0)                            ; $0d388  vibrato active?
		beq.w   MC_SetPeriod                              ; $0d38c
		tst.w   CH_VIBDELAY(a0)                           ; $0d390  wait between steps
		beq.w   MC_VibratoStep                            ; $0d394
		subq.w  #$1,CH_VIBDELAY(a0)                       ; $0d398
		bra.w   MC_SetPeriod                              ; $0d39c
MC_VibratoStep:
		move.w  CH_VIBRELOAD(a0),CH_VIBDELAY(a0)          ; $0d3a0  reload the step delay
		addq.w  #$1,(PeriodChanged).l                     ; $0d3a6  period will change
		cmpi.w  #$3,CH_VIBRATO(a0)                        ; $0d3ac  states 1-2: down
		bcc.w   MC_VibratoAdd                             ; $0d3b2
		move.w  CH_VIBDOWN(a0),d3                         ; $0d3b6  period - down amount
		sub.w   d3,d2                                     ; $0d3ba
		addq.w  #$1,CH_VIBRATO(a0)                        ; $0d3bc
		bra.w   MC_SetPeriod                              ; $0d3c0
MC_VibratoAdd:
		move.w  CH_VIBUP(a0),d3                           ; $0d3c4  states 3-4: period + up amount
		add.w   d3,d2                                     ; $0d3c8
		addq.w  #$1,CH_VIBRATO(a0)                        ; $0d3ca
		cmpi.w  #$5,CH_VIBRATO(a0)                        ; $0d3ce  after state 4,
		bne.w   MC_SetPeriod                              ; $0d3d4
		move.w  #$1,CH_VIBRATO(a0)                        ; $0d3d8  back to state 1
MC_SetPeriod:
		tst.w   (PeriodChanged).l                         ; $0d3de  period changed?
		beq.w   MC_Envelope                               ; $0d3e4
		move.w  d2,CH_PERIOD(a0)                          ; $0d3e8  keep it
		move.w  d2,AC_PER(a2)                             ; $0d3ec

;-----------------------------------------------------------------------------
; MC_Envelope - one step of the volume envelope (+$12 = pointer)
; Envelopes are word lists of volumes 0-64 ending in $ff, which holds the
; last value. AUDxVOL = value * MusicVolume / 16 (MusicVolume is 15).
;-----------------------------------------------------------------------------
MC_Envelope:
		movea.l CH_ENVPOS(a0),a1                          ; $0d3f0  a1 = envelope position
		move.w  -$2(a1),d0                                ; $0d3f4  previous value (for hold)
		move.w  (MusicVolume).w,d7                        ; $0d3f8  master volume
		cmpi.w  #$ff,(a1)                                 ; $0d3fc  $ff = hold the last value
		beq.w   MC_SetVolume                              ; $0d400
		move.w  (a1)+,d0                                  ; $0d404  next value
MC_SetVolume:
		mulu.w  d7,d0                                     ; $0d406  scale by master volume / 16
		lsr.w   #$4,d0                                    ; $0d408
		andi.w  #$7f,d0                                   ; $0d40a
		move.w  d0,AC_VOL(a2)                             ; $0d40e
		move.l  a1,CH_ENVPOS(a0)                          ; $0d412  save the envelope position
		rts                                               ; $0d416

;-----------------------------------------------------------------------------
; Music_NoteAttack - sampled instrument (type <> 0): play the attack
; part (+$26 pointer, +$2a length) and mark type 3 so the next frame
; queues the loop part. Paula latches AUDxLC/LEN when DMA starts, so the
; loop pointer written next frame takes effect when the attack ends.
;-----------------------------------------------------------------------------
Music_NoteAttack:
		move.w  #$3,CH_TYPE(a0)                           ; $0d418  state 3: attack playing
		move.l  CH_ATTACK(a0),(a2)                        ; $0d41e  attack part of the sample
		move.w  CH_ATTACKLEN(a0),AC_LEN(a2)               ; $0d422
		move.w  d1,(CUSTOM+DMACON).l                      ; $0d428  start the voice
		bra.b   MC_Envelope                               ; $0d42e

;-----------------------------------------------------------------------------
; Music_NoteLoop - second frame of a sampled note: queue the loop part
; (+$2c pointer, +$30 length), type back to 1.
;-----------------------------------------------------------------------------
Music_NoteLoop:
		move.l  CH_LOOP(a0),(a2)                          ; $0d430  loop part (latched when the attack ends)
		move.w  CH_LOOPLEN(a0),AC_LEN(a2)                 ; $0d434
		subq.w  #$1,CH_FRAMES(a0)                         ; $0d43a
		move.w  #$1,CH_TYPE(a0)                           ; $0d43e  state 1: playing
		bra.w   MC_Effects                                ; $0d444

;-----------------------------------------------------------------------------
; Music_ReadStream - read words from the stream (+$16) until a note
; Word > $64: a Paula period; the next word is the duration in frames.
; Word <= $64: a command, used as a byte offset into MusicCommandTable;
; commands carry on reading (MC_NextWord) except stop and rest.
;-----------------------------------------------------------------------------
Music_ReadStream:
		movea.l CH_STREAM(a0),a1                          ; $0d448  a1 = stream position
MC_NextWord:
		move.w  (a1)+,d0                                  ; $0d44c  next word
		cmpi.w  #$64,d0                                   ; $0d44e  <= $64: command
		bls.w   MC_Command                                ; $0d452
		move.w  d0,CH_PERIOD(a0)                          ; $0d456  note: period
		move.w  d0,AC_PER(a2)                             ; $0d45a
		move.w  (a1)+,CH_FRAMES(a0)                       ; $0d45e  duration in frames
		subq.w  #$1,CH_FRAMES(a0)                         ; $0d462  (this frame counts)
		move.l  a1,CH_STREAM(a0)                          ; $0d466  save the stream position
		move.l  CH_ENVELOPE(a0),CH_ENVPOS(a0)             ; $0d46a  restart the envelope
	; ENHANCED: removed a copy of +$3E (the next channel block's first word,
	; or past the last block for channel 3) into the unused CH_SPARE
		tst.w   CH_VIBRATO(a0)                            ; $0d476  vibrato on?
		beq.w   MC_NoteStart                              ; $0d47a
		move.w  #$1,CH_VIBRATO(a0)                        ; $0d47e  restart it at state 1
MC_NoteStart:
		cmpi.w  #$0,CH_TYPE(a0)                           ; $0d484  sampled instrument?
		beq.w   MC_NoteDMAOn                              ; $0d48a
		bra.b   Music_NoteAttack                          ; $0d48e
MC_NoteDMAOn:
		move.w  d1,(CUSTOM+DMACON).l                      ; $0d490  type 0: just make sure DMA is on
		bra.w   MC_Envelope                               ; $0d496

;-----------------------------------------------------------------------------
; MCmd_Rest - $20,frames: silence (volume 0, SilentEnvelope) for
; that many frames. DMA keeps running at volume 0.
;-----------------------------------------------------------------------------
MCmd_Rest:
		move.w  (a1)+,CH_FRAMES(a0)                       ; $0d49a  duration
		subq.w  #$1,CH_FRAMES(a0)                         ; $0d49e
		move.l  a1,CH_STREAM(a0)                          ; $0d4a2  save the stream position
		move.l  CH_ENVELOPE(a0),CH_ENVPOS(a0)             ; $0d4a6
	; ENHANCED: the copy into CH_SPARE removed, as in MC_Note
		move.w  #$0,AC_VOL(a2)                            ; $0d4b2  silent
		move.l  #SilentEnvelope,CH_ENVPOS(a0)             ; $0d4b8  envelope = silence
		rts                                               ; $0d4c0

;-----------------------------------------------------------------------------
; SilentEnvelope - used during rests: 0, 0, then $ff (hold), so the
; volume stays 0 however long the rest is
;-----------------------------------------------------------------------------
SilentEnvelope:
		dc.b	$00,$00,$00,$00,$00,$ff,$00,$ff	; $0d4c2

;-----------------------------------------------------------------------------
; MC_NoteLastFrame - duration 1: sampled instruments stop their DMA
; here, so the next note restarts the sample from its beginning.
; Type 0 (single looping sample) keeps running: its next note only
; changes the period.
;-----------------------------------------------------------------------------
MC_NoteLastFrame:
		cmpi.w  #$0,CH_TYPE(a0)                           ; $0d4ca  sampled instrument?
		beq.w   MC_CountDown                              ; $0d4d0
		move.w  d5,(CUSTOM+DMACON).l                      ; $0d4d4  stop its DMA
MC_CountDown:
		subq.w  #$1,CH_FRAMES(a0)                         ; $0d4da
		bra.w   MC_Effects                                ; $0d4de
MC_Command:
		movea.l #MusicCommandTable,a3                     ; $0d4e2  command: jump through the table
		movea.l (a3,d0.w),a4                              ; $0d4e8  (d0 = 0,4,8...$28)
		jmp     (a4)                                      ; $0d4ec

;-----------------------------------------------------------------------------
; MusicCommandTable - stop, instrument, next pattern, envelope, slide,
; vibrato, slide off, vibrato off, rest, filter on, filter off
;-----------------------------------------------------------------------------
MusicCommandTable:
		dc.l	MCmd_Stop		; $0d4ee
		dc.l	MCmd_Instrument		; $0d4f2
		dc.l	MCmd_NextPattern		; $0d4f6
		dc.l	MCmd_Envelope		; $0d4fa
		dc.l	MCmd_Slide		; $0d4fe
		dc.l	MCmd_Vibrato		; $0d502
		dc.l	MCmd_SlideOff		; $0d506
		dc.l	MCmd_VibratoOff		; $0d50a
		dc.l	MCmd_Rest		; $0d50e
		dc.l	MCmd_FilterOn		; $0d512
		dc.l	MCmd_FilterOff		; $0d516

;-----------------------------------------------------------------------------
; MCmd_Stop - $00: stop. The stream pointer is not moved on, so the
; voice reads this command again every frame and stays here.
;-----------------------------------------------------------------------------
MCmd_Stop:
		nop                                               ; $0d51a  stop: the stream is not advanced, so the voice stays here
		rts                                               ; $0d51c

;-----------------------------------------------------------------------------
; MCmd_FilterOn - $24: audio low-pass filter on (power LED bit of
; CIA-A PRA cleared). Not used by the song.
;-----------------------------------------------------------------------------
MCmd_FilterOn:
		bclr.b  #$1,(CIAA+CIAPRA).l                       ; $0d51e  power LED on = audio filter on
		bra.w   MC_NextWord                               ; $0d526

;-----------------------------------------------------------------------------
; MCmd_FilterOff - $28: audio filter off (LED bit set). Not used by
; the song.
;-----------------------------------------------------------------------------
MCmd_FilterOff:
		bset.b  #$1,(CIAA+CIAPRA).l                       ; $0d52a  power LED off = audio filter off
		bra.w   MC_NextWord                               ; $0d532

;-----------------------------------------------------------------------------
; MCmd_Instrument - $04,ptr.l
; type 0 record (8 bytes): 0.w, sample ptr.l, length.w (words) - written
;   straight to AUDxLC/AUDxLEN; the sample loops as a whole.
; other records (14 bytes): type.w, attack ptr.l, attack length.w, loop
;   ptr.l, loop length.w - copied to +$04/+$26/+$2a/+$2c/+$30.
;-----------------------------------------------------------------------------
MCmd_Instrument:
		movea.l (a1)+,a3                                  ; $0d536  a3 = instrument record
		cmpi.w  #$0,(a3)                                  ; $0d538  type 0?
		bne.w   MCmd_LongInstrument                       ; $0d53c
		move.w  (a3)+,CH_TYPE(a0)                         ; $0d540  type
		move.l  (a3)+,(a2)                                ; $0d544  the whole sample, looped
		move.w  (a3),AC_LEN(a2)                           ; $0d546
		jmp     (MC_NextWord).l                           ; $0d54a
MCmd_LongInstrument:
		move.w  (a3)+,CH_TYPE(a0)                         ; $0d550  type
		move.l  (a3)+,CH_ATTACK(a0)                       ; $0d554  attack pointer
		move.l  (a3)+,CH_ATTACKLEN(a0)                    ; $0d558  attack length + loop pointer (high)
		move.l  (a3),CH_LOOP+2(a0)                        ; $0d55c  loop pointer (low) + loop length
		jmp     (MC_NextWord).l                           ; $0d560

;-----------------------------------------------------------------------------
; MCmd_NextPattern - $08: continue with the next pattern in the order
; list (+$1a); a 0 entry wraps to the start of the list (+$1e).
;-----------------------------------------------------------------------------
MCmd_NextPattern:
		movea.l CH_ORDERPOS(a0),a1                        ; $0d566  order list position
		cmpi.l  #$0,(a1)                                  ; $0d56a  end of the list?
		beq.w   MC_OrderListWrap                          ; $0d570
		addq.l  #$4,CH_ORDERPOS(a0)                       ; $0d574  advance it
		movea.l (a1),a1                                   ; $0d578  a1 = next pattern
		jmp     (MC_NextWord).l                           ; $0d57a

;-----------------------------------------------------------------------------
; MCmd_Envelope - $0c,ptr.l: envelope for the following notes (+$22)
;-----------------------------------------------------------------------------
MCmd_Envelope:
		move.l  (a1)+,CH_ENVELOPE(a0)                     ; $0d580  +$22 = envelope
		bra.w   MC_NextWord                               ; $0d584

;-----------------------------------------------------------------------------
; MCmd_Slide - $10,dir.w,step.w,target.w,delay.w (to +$08..+$0f)
;-----------------------------------------------------------------------------
MCmd_Slide:
		move.l  (a1)+,CH_SLIDEDIR(a0)                     ; $0d588  +$08 dir, +$0a step
		move.l  (a1)+,CH_SLIDETARGET(a0)                  ; $0d58c  +$0c target, +$0e delay
		bra.w   MC_NextWord                               ; $0d590

;-----------------------------------------------------------------------------
; MCmd_Vibrato - $14,delay.w,reload.w,up.w,down.w,extra.l
; (to +$32..+$3d; the extra long lands in +$3a/+$3c, which nothing
; reads - see Music_ReadStream, which copies +$3e to +$3c)
;-----------------------------------------------------------------------------
MCmd_Vibrato:
		move.w  #$1,CH_VIBRATO(a0)                        ; $0d594  vibrato state 1
		move.l  (a1)+,CH_VIBDELAY(a0)                     ; $0d59a  +$32 delay, +$34 reload
		move.l  (a1)+,CH_VIBUP(a0)                        ; $0d59e  +$36 up, +$38 down
		move.l  (a1)+,CH_VIBEXTRA(a0)                     ; $0d5a2  +$3a extra (unused)
		bra.w   MC_NextWord                               ; $0d5a6

;-----------------------------------------------------------------------------
; MCmd_SlideOff - $18: stop the pitch slide (+$08 = 0).
;-----------------------------------------------------------------------------
MCmd_SlideOff:
		clr.w   CH_SLIDEDIR(a0)                           ; $0d5aa  slide off
		bra.w   MC_NextWord                               ; $0d5ae

;-----------------------------------------------------------------------------
; MCmd_VibratoOff - $1C: stop the vibrato (state +$10 = 0).
;-----------------------------------------------------------------------------
MCmd_VibratoOff:
		clr.w   CH_VIBRATO(a0)                            ; $0d5b2  vibrato off
		bra.w   MC_NextWord                               ; $0d5b6

;-----------------------------------------------------------------------------
; MC_OrderListWrap - MCmd_NextPattern at the end of the order list:
; start it again from +$1E and play its first pattern.
;-----------------------------------------------------------------------------
MC_OrderListWrap:
		addq.l  #$4,a1                                    ; $0d5ba  (no effect)
		move.l  CH_ORDERSTART(a0),CH_ORDERPOS(a0)         ; $0d5bc  back to the start of the order list
		movea.l CH_ORDERPOS(a0),a1                        ; $0d5c2
		addq.l  #$4,CH_ORDERPOS(a0)                       ; $0d5c6  advance past the first entry
		movea.l (a1),a1                                   ; $0d5ca  a1 = first pattern
		jmp     (MC_NextWord).l                           ; $0d5cc

;-----------------------------------------------------------------------------
; PeriodChanged - work flag for MC_Effects
;-----------------------------------------------------------------------------
PeriodChanged:
		dc.w	$0000                                        ; $0d5d2
