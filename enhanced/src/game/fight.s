; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; State 1: the fight; code messages and the BUM COPY trap
; $01e4a-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; GS1_Fight - one frame of a bout
; BoutContinues = 0 (time up, or a fighter has 6 points) -> state 3.
; Otherwise FighterControl (input, computer opponents, animation),
; then the drawing: CodeMessageFrame while a code message is up
; (CodeMsgTimer), else EraseAndDrawFighters, SlantShadows and
; WaitFrame. Then CheckHits, sounds from the animation, and
; CheckPauseKey: space -> pause mode (state 6).
;-----------------------------------------------------------------------------
; Called from MainLoop
GS1_Fight:
		jsr     (BoutContinues).l                         ; $01e4a
		bne.w   GS1_Fight_Frame                           ; $01e50
		move.b  #$3,(GameState).w                         ; $01e54  bout over -> GS3_BoutOver
		bra.b   GS1_Fight_Exit                            ; $01e5a
GS1_Fight_Frame:
		jsr     (FighterControl).l                        ; $01e5c
		tst.w   (CodeMsgTimer).w                          ; $01e62
		beq.w   GS1_Fight_Draw                            ; $01e66
		jsr     (CodeMessageFrame).l                      ; $01e6a
		bra.w   GS1_Fight_Checks                          ; $01e70
GS1_Fight_Draw:
		jsr     (EraseAndDrawFighters).l                  ; $01e74
		jsr     (SlantShadows).l                          ; $01e7a
		jsr     (WaitFrame).l                             ; $01e80
GS1_Fight_Checks:
		jsr     (CheckHits).l                             ; $01e86
		jsr     (SfxFromAnimation).w                      ; $01e8c
		jsr     (CheckPauseKey).l                         ; $01e90
		bne.w   GS1_Fight_Exit                            ; $01e96
		move.b  #$6,(GameState).w                         ; $01e9a  space bar -> GS6_PauseMode
GS1_Fight_Exit:
		rts                                               ; $01ea0

;-----------------------------------------------------------------------------
; CodeMessageFrame - a frame while a code message is up: no erase list,
; the whole fight area is restored, fighters (and the judge in states
; 3/4) drawn. While CodeMsgTimer is over 20 the message shows; if
; its colour is not 15 it goes over the shadows (TextPlaneMask $FFFF).
;-----------------------------------------------------------------------------
; Called from GS1_Fight, WaitMessage
CodeMessageFrame:
		jsr     (ClearEraseList).l                        ; $01ea2
		jsr     (RestoreFightAreaBack).l                  ; $01ea8
		jsr     (DrawFighters).l                          ; $01eae
		cmpi.b  #$3,(GameState).w                         ; $01eb4
		beq.w   CodeMessageFrame_Judge                    ; $01eba
		cmpi.b  #$4,(GameState).w                         ; $01ebe
		bne.w   CodeMessageFrame_Text                     ; $01ec4
CodeMessageFrame_Judge:
		jsr     (UpdateJudge).l                           ; $01ec8
CodeMessageFrame_Text:
		move.w  #$0,(TextPlaneMask).w                     ; $01ece
		cmpi.w  #$14,(CodeMsgTimer).w                     ; $01ed4
		ble.w   CodeMessageFrame_Shadows                  ; $01eda
		move.w  (CodeMsgNumber).w,d0                      ; $01ede
		lea.l   (CodeMsgColours).l,a0                     ; $01ee2
		cmpi.b  #$f,(a0,d0.w)                             ; $01ee8
		beq.w   CodeMessageFrame_Show                     ; $01eee
		move.w  #$ffff,(TextPlaneMask).w                  ; $01ef2
		jsr     (SlantShadows).l                          ; $01ef8
		jsr     (ShowCodeMessage).l                       ; $01efe
		bra.w   CodeMessageFrame_Wait                     ; $01f04
CodeMessageFrame_Show:
		jsr     (ShowCodeMessage).l                       ; $01f08
CodeMessageFrame_Shadows:
		jsr     (SlantShadows).l                          ; $01f0e
CodeMessageFrame_Wait:
		jsr     (WaitFrame).l                             ; $01f14
		rts                                               ; $01f1a

;-----------------------------------------------------------------------------
; ShowCodeMessage - print CodeMessages[CodeMsgNumber] (German:
; CodeMessagesGerman) in CodeMsgColours[n] while CodeMsgTimer runs
;-----------------------------------------------------------------------------
; Called from BoutOverFrame, CodeMessageFrame, GS3_BoutOver
ShowCodeMessage:
		move.w  (CodeMsgNumber).w,d0                      ; $01f1c
		andi.w  #$1f,d0                                   ; $01f20
		lea.l   (CodeMsgColours).l,a0                     ; $01f24
		move.b  (a0,d0.w),(CharColour).w                  ; $01f2a
		lsl.w   #$2,d0                                    ; $01f30
		cmpi.w  #$60,d0                                   ; $01f32
		bne.w   ShowCodeMessage_Text                      ; $01f36
		move.w  (CodeMsgTimer).w,d6                       ; $01f3a
		cmpi.w  #$32,d6                                   ; $01f3e
		bgt.w   ShowCodeMessage_Text                      ; $01f42

;-----------------------------------------------------------------------------
; BumCopyTrap - code message 24 ("BUM COPY.....", set by the VBlank
; when DiskCheckResult is non-zero). Once the message has 50 frames
; left, it writes the longword $60 forward through memory from
; CodeMsgColours ($2484), over the game's code and data, using the
; longword at $1366 as its counter (MusicTick's rts and the next
; instruction: about 1.3 billion). The game is destroyed and crashes.
;-----------------------------------------------------------------------------
BumCopyTrap:
		move.l  d0,(a0)+                                  ; $01f46
		subq.l  #$1,(MusicTick_Exit).w                    ; $01f48
		bne.b   BumCopyTrap                               ; $01f4c
ShowCodeMessage_Text:
		lea.l   (CodeMessages).l,a0                       ; $01f4e
		tst.w   (Language).w                              ; $01f54
		beq.w   ShowCodeMessage_Pick                      ; $01f58
		lea.l   (CodeMessagesGerman).l,a0                 ; $01f5c
ShowCodeMessage_Pick:
		move.l  (a0,d0.w),d0                              ; $01f62
		bne.w   ShowCodeMessage_Start                     ; $01f66
		clr.w   (CodeMsgTimer).w                          ; $01f6a
		clr.w   (CodeMsgNumber).w                         ; $01f6e
		bra.w   BumCopyTrap_Exit                          ; $01f72
ShowCodeMessage_Start:
		movea.l d0,a0                                     ; $01f76
		move.w  #$258,(CharBase).w                        ; $01f78
		move.w  #$a0,(TextLineBytes).w                    ; $01f7e
BumCopyTrap_Loop:
		move.w  (CharBase).w,(CodeMsgLine).w              ; $01f84
		clr.w   d2                                        ; $01f8a
ShowCodeMessage_Char:
		clr.w   d0                                        ; $01f8c
		move.b  (a0)+,d0                                  ; $01f8e
		cmpi.b  #$9c,d0                                   ; $01f90
		bne.w   ShowCodeMessage_End                       ; $01f94
		move.w  (CodeMsgLine).w,d1                        ; $01f98
		addi.w  #$28,d1                                   ; $01f9c
		move.w  d1,(CharBase).w                           ; $01fa0
		bra.b   BumCopyTrap_Loop                          ; $01fa4
ShowCodeMessage_End:
		cmpi.w  #$9b,d0                                   ; $01fa6
		beq.w   BumCopyTrap_Exit                          ; $01faa
		cmpi.w  #$14,d0                                   ; $01fae
		bgt.w   ShowCodeMessage_Belt                      ; $01fb2
		add.w   d0,d2                                     ; $01fb6
		bra.b   ShowCodeMessage_Char                      ; $01fb8
ShowCodeMessage_Belt:
		cmpi.w  #$9f,d0                                   ; $01fba
		bne.w   ShowCodeMessage_RedBelt                   ; $01fbe
		move.b  (PlayerScores).w,d7                       ; $01fc2
		lsl.w   #$8,d7                                    ; $01fc6
		move.b  (PlayerScores+1).w,d7                     ; $01fc8
		jsr     (PrintBeltNameAt).l                       ; $01fcc
		addi.w  #$8,d2                                    ; $01fd2
		bra.b   ShowCodeMessage_Char                      ; $01fd6
ShowCodeMessage_RedBelt:
		cmpi.w  #$a0,d0                                   ; $01fd8
		bne.w   ShowCodeMessage_Letter                    ; $01fdc
		move.b  (PlayerScores+3).w,d7                     ; $01fe0
		lsl.w   #$8,d7                                    ; $01fe4
		move.b  (PlayerScores+4).w,d7                     ; $01fe6
		jsr     (PrintBeltNameAt).l                       ; $01fea
		addi.w  #$8,d2                                    ; $01ff0
		bra.b   ShowCodeMessage_Char                      ; $01ff4
ShowCodeMessage_Letter:
		cmpi.w  #$20,d0                                   ; $01ff6
		beq.w   ShowCodeMessage_Advance                   ; $01ffa
		subi.w  #$30,d0                                   ; $01ffe
		jsr     (DrawCharAt).l                            ; $02002
ShowCodeMessage_Advance:
		addq.w  #$1,d2                                    ; $02008
		bra.b   ShowCodeMessage_Char                      ; $0200a
BumCopyTrap_Exit:
		rts                                               ; $0200c

;-----------------------------------------------------------------------------
; CodeMessages - pointers to the 25 code messages (English).
;-----------------------------------------------------------------------------
CodeMessages:
		dc.l	CodeMsg00		; $0200e
		dc.l	CodeMsg01		; $02012
		dc.l	CodeMsg02		; $02016
		dc.l	CodeMsg03		; $0201a
		dc.l	CodeMsg04		; $0201e
		dc.l	CodeMsg05		; $02022
		dc.l	CodeMsg05		; $02026
		dc.l	CodeMsg07		; $0202a
		dc.l	CodeMsg08		; $0202e
		dc.l	CodeMsg09		; $02032
		dc.l	CodeMsg10		; $02036
		dc.l	CodeMsg11		; $0203a
		dc.l	CodeMsg12		; $0203e
		dc.l	CodeMsg13		; $02042
		dc.l	CodeMsg14		; $02046
		dc.l	CodeMsg15		; $0204a
		dc.l	CodeMsg16		; $0204e
		dc.l	CodeMsg17		; $02052
		dc.l	CodeMsg18		; $02056
		dc.l	CodeMsg19		; $0205a
		dc.l	CodeMsg20		; $0205e
		dc.l	CodeMsg21		; $02062
		dc.l	CodeMsg22		; $02066
		dc.l	CodeMsg23		; $0206a
		dc.l	CodeMsg24		; $0206e
		dcb.b	64,0			; $02072-$020b1
; code message 0: "ALL PLAYERS IN DEMO MODE.NO BELT COLOURS"
CodeMsg00:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $020b2
		dc.b	"ALL PLAYERS IN DEMO MODE<NO BELT COLOURS",$9b ; $020bb
; code message 1: "WHITE'S BELT IS CURRENTLY <white's belt>"
CodeMsg01:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $020e4
		dc.b	$03,"WHITE]S BELT IS CURRENTLY  ",$9f,$9b    ; $020ed
; code message 2: "RED'S BELT IS CURRENTLY <red's belt>"
CodeMsg02:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $0210b
		dc.b	$04,"RED]S BELT IS CURRENTLY  ",$a0,$9b      ; $02114
; code message 3: "WHITE MAN = <white's belt> RED MAN = <red's belt>"
CodeMsg03:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $02130
		dc.b	"WHITE MAN [ ",$9f,"  RED MAN [ ",$a0,$9b    ; $02139
; code message 4: "IK+ C. 1988 ARCHER MACLEAN"
CodeMsg04:
		dc.b	$9c,$9c                                      ; $02154
		dc.b	$08,"IK= C< 1988 ARCHER MACLEAN",$9b         ; $02156
; code message 5: "TUT TUT / ANY MORE OF THAT AND THE / GAME WILL BE TOTALLY RESET"
CodeMsg05:
		dc.b	$9c,$9c,$9c                                  ; $02172
		dc.b	$07,"          TUT TUT",$9c                  ; $02175
		dc.b	$07," ANY MORE OF THAT AND THE",$9c          ; $02188
		dc.b	$07,"GAME WILL BE TOTALLY RESET",$9b         ; $021a3
; code message 7: "WHY HAVE DAN AND MIKE BEEN LAZY RECENTLY"
CodeMsg07:
		dc.b	"WHY HAVE DAN AND MIKE BEEN LAZY RECENTLY",$9b ; $021bf
; code message 8: "NEVER MIND FOO, GOLFS ARNT SO BAD..."
CodeMsg08:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c                  ; $021e8
		dc.b	"NEVER MIND FOO: GOLFS ARNT SO BAD<<<",$9b   ; $021ef
; code message 9: "WHY DIDNT I BUY PDS EARLIER..."
CodeMsg09:
		dc.b	$05,"WHY DIDNT I BUY PDS EARLIER<<<",$9b     ; $02214
; code message 10: "GO ON SHAHID, BUY ANOTHER COPY..."
CodeMsg10:
		dc.b	$04,"GO ON SHAHID: BUY ANOTHER COPY<<<",$9b  ; $02234
; code message 11: "FANCY ANOTHER TRIP TOO BLACKPOOL..."
CodeMsg11:
		dc.b	$02,"FANCY ANOTHER TRIP TOO BLACKPOOL<<<",$9b ; $02257
; code message 12: "STRANGE PLACE TO KEEP THE PHONE, STEWART"
CodeMsg12:
		dc.b	"STRANGE PLACE TO KEEP THE PHONE: STEWART",$9b ; $0227c
; code message 13: "CHEERS TO ALL AT INTOTO"
CodeMsg13:
		dc.b	$09,"CHEERS TO ALL AT INTOTO",$9b            ; $022a5
; code message 14: "GARY, ME OLD MATE, WHEN YAH COMING UP"
CodeMsg14:
		dc.b	"GARY: ME OLD MATE: WHEN YAH COMING UP",$9b  ; $022be
; code message 15: "GARY, YOU WONT TELL ANYONE, WILL YOU.."
CodeMsg15:
		dc.b	"GARY: YOU WONT TELL ANYONE: WILL YOU<<",$9b ; $022e4
; code message 16: "SIMON, TYPE 'FREZ' TO TAKE PHOTOS"
CodeMsg16:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c                  ; $0230b
		dc.b	$04,"SIMON: TYPE ]FREZ] TO TAKE PHOTOS",$9b  ; $02312
; code message 17: "SPECIAL HELLO TO SUE AND NEIL FROM ARCH"
CodeMsg17:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $02335
		dc.b	"SPECIAL HELLO TO SUE AND NEIL FROM ARCH",$9b ; $0233e
; code message 18: "WELL JACQUI, / THATS ANOTHER ONE IN THE CAN..."
CodeMsg18:
		dc.b	$0e,"WELL JACQUI:",$9c                       ; $02366
		dc.b	$05,"THATS ANOTHER ONE IN THE CAN<<<",$9b    ; $02374
; code message 19: "THIS IS AN EXAMPLE OF THE SHADOW SLANT"
CodeMsg19:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $02395
		dc.b	" THIS IS AN EXAMPLE OF THE SHADOW SLANT",$9b ; $0239e
; code message 20: "A.S. PRODUCTION VERSION 20TH DEC 1988"
CodeMsg20:
		dc.b	" A<S< PRODUCTION VERSION 20TH DEC 1988",$9b ; $023c6
; code message 21: "SWEATY HANDS SLIP OFF JOYSTICKS"
CodeMsg21:
		dc.b	$9c,$9c,$9c                                  ; $023ed
		dc.b	"      SWEATY HANDS SLIP OFF JOYSTICKS",$9b  ; $023f0
; code message 22: "TITHEAD"
CodeMsg22:
		dc.b	"                 TITHEAD",$9b               ; $02416
; code message 23: "IK+ JUMPERS ARE AVAILABLE TO ORDER"
CodeMsg23:
		dc.b	"   IK= JUMPERS ARE AVAILABLE TO ORDER",$9b  ; $0242f
; code message 24: "BUM COPY....."
CodeMsg24:
		dc.b	"         BUM COPY<<<<<",$9b                 ; $02455
		dc.b	"MUST BE TYPED 4 TIMES ",$9b                 ; $0246c
		dc.b	$00                                          ; $02483
CodeMsgColours:
		dc.b	$04,$04,$04,$04,$09,$09,$09,$09,$09,$04,$04,$04,$04,$04,$04,$09	; $02484
		dc.b	$09,$09,$09,$0f,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09	; $02494
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00	; $024a4
