; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; Text: messages, text renderer, colours, font
; $08324-  (enhanced copy: edit this file)
;=============================================================================


;-----------------------------------------------------------------------------
; NameLengths - lengths, starts and colours of the fighters' names in
; PlayerNames (this and the next two tables).
;-----------------------------------------------------------------------------
NameLengths:
		dc.b	$06,$04,$05	; $08324
NameStart:
		dc.b	$00,$06,$0a	; $08327

;-----------------------------------------------------------------------------
; PlayerNames - WHITE, RED, BLUE (@ = space).
;-----------------------------------------------------------------------------
PlayerNames:
		dc.b	"WHITE@RED@BLUE@"                            ; $0832a
NameColours:
		dc.b	$06,$05,$01	; $08339

;-----------------------------------------------------------------------------
; TextRowTable - screen offsets of the text rows.
;-----------------------------------------------------------------------------
TextRowTable:
		dc.l	$00004a60,TStep03_Sparkles,$000051e0,$00004ce0 ; $0833c
; message 0: "<1st>WINS / <2nd>STAYS IN / <3rd>IS OUT"
Msg00:
		dc.b	$0a,"WINS",$9c                               ; $0834c
		dc.b	$0b,"STAYS@IN",$9c                           ; $08352
		dc.b	$0c,"IS@OUT",$9b                             ; $0835c
; message 1: "<1st>WINS / <2nd>STAYS IN / COME ON <3rd>"
Msg01:
		dc.b	$0a,"WINS",$9c                               ; $08364
		dc.b	$0b,"STAYS@IN",$9c                           ; $0836a
		dc.b	"COME@ON@",$0c,$9b                           ; $08374
; message 2: "<1st>IS FIRST / <2nd>STAYS IN / <3rd>IS OUT"
Msg02:
		dc.b	$0a,"IS@FIRST",$9c                           ; $0837e
		dc.b	$0b,"STAYS@IN",$9c                           ; $08388
		dc.b	$0c,"IS@OUT",$9b                             ; $08392
; message 3: "<1st>WINS / <2nd>AND <3rd> / COULD DO BETTER"
Msg03:
		dc.b	$0a,"WINS",$9c                               ; $0839a
		dc.b	$0b,"AND@",$0c,$9c                           ; $083a0
		dc.b	"COULD@DO@BETTER",$9b                        ; $083a7
; message 4: "<1st>WINS / <2nd>IS SECOND / <3rd>IS OUT"
Msg04:
		dc.b	$0a,"WINS",$9c                               ; $083b7
		dc.b	$0b,"IS@SECOND",$9c                          ; $083bd
		dc.b	$0c,"IS@OUT",$9b                             ; $083c8
; message 5: "<1st>WINS / <2nd>STAYS IN / <3rd>MUST IMPROVE"
Msg05:
		dc.b	$0a,"WINS",$9c                               ; $083d0
		dc.b	$0b,"STAYS@IN",$9c                           ; $083d6
		dc.b	$0c,"MUST@IMPROVE",$9b                       ; $083e0
; message 6: "<1st>WINS / <2nd>AND <3rd>ARE / EQUAL SECOND PLACE"
Msg06:
		dc.b	$0a,"WINS",$9c                               ; $083ee
		dc.b	$0b,"AND@",$0c,"ARE",$9c                     ; $083f4
		dc.b	"EQUAL@SECOND@PLACE",$9b                     ; $083fe
; message 7: "<1st>AND <2nd> / ARE BEST. / <3rd>IS OUT"
Msg07:
		dc.b	$0a,"AND@",$0b,$9c                           ; $08411
		dc.b	"ARE@BEST<",$9c                              ; $08418
		dc.b	$0c,"IS@OUT",$9b                             ; $08422
; message 8: "<1st>AND <2nd> / ARE EQUAL FIRST. / <3rd>MUST IMPROVE"
Msg08:
		dc.b	$0a,"AND@",$0b,$9c                           ; $0842a
		dc.b	"ARE@EQUAL@FIRST<",$9c                       ; $08431
		dc.b	$0c,"MUST@IMPROVE",$9b                       ; $08442
; message 9: "YOU ARE ALL OF / EQUAL ABILITY, / SO PLAY ON"
Msg09:
		dc.b	"YOU@ARE@ALL@OF",$9c                         ; $08450
		dc.b	"EQUAL@ABILITY:",$9c                         ; $0845f
		dc.b	"@@SO@PLAY@ON",$9b                           ; $0846e
; message 10: "<1st>IS BEST / <2nd>IS SECOND / <3rd>IS WORST"
Msg10:
		dc.b	$0a,"IS@BEST",$9c                            ; $0847b
		dc.b	$0b,"IS@SECOND",$9c                          ; $08484
		dc.b	$0c,"IS@WORST",$9b                           ; $0848f
; message 11: "PRESS F3 FOR / MUSIC ON OR OFF / F4 FOR SOUND FX"
Msg11:
		dc.b	"@PRESS@F3@FOR@",$9c                         ; $08499
		dc.b	"MUSIC@ON@OR@OFF",$9c                        ; $084a8
		dc.b	"F4@FOR@SOUND@FX",$9b                        ; $084b8
; message 12: "PLAYERS ARE / NEEDED...."
Msg12:
		dc.b	"PLAYERS@ARE",$9c                            ; $084c8
		dc.b	"NEEDED<<<<",$9b                             ; $084d4
; message 13: "IK+ / COPYRIGHT 1987 / 8 / ARCHER MACLEAN"
Msg13:
		dc.b	$06,"@IK=",$9c                               ; $084df
		dc.b	"@COPYRIGHT@1987^8",$9c                      ; $084e5
		dc.b	"@@ARCHER@MACLEAN",$9b                       ; $084f7
; message 14: "WHERES EVERYBODY / GONE....."
Msg14:
		dc.b	"WHERES@EVERYBODY",$9c                       ; $08508
		dc.b	"GONE<<<<<",$9b                              ; $08519
; message 15: "USE FIRE BUTTONS / OR F1 AND F2 KEYS / TO START A GAME"
Msg15:
		dc.b	"@USE@FIRE@BUTTONS",$9c                      ; $08523
		dc.b	"OR@@F1@AND@F2@KEYS",$9c                     ; $08535
		dc.b	"@TO@START@A@GAME",$9b                       ; $08548
; message 16: "<1st>IS AWARDED / <nn>00 POINTS / AS A TIME BONUS"
Msg16:
		dc.b	$0a,"IS@AWARDED",$9c                         ; $08559
		dc.b	$9d,"00@@POINTS",$9c                         ; $08565
		dc.b	"AS@A@TIME@BONUS",$9b                        ; $08571
; message 17: "MATCH OVER"
Msg17:
		dc.b	$9a,"@@MATCH@OVER@@",$9b                     ; $08581
; message 18: "<3rd>HAS ACHIEVED / HALL OF FAME / ENTRY STATUS"
Msg18:
		dc.b	$0c,"HAS@ACHIEVED",$9c                       ; $08591
		dc.b	$03,"HALL@OF@FAME",$9c                       ; $0859f
		dc.b	$03,"ENTRY@STATUS",$9b                       ; $085ad
; message 19: "<3rd>DID WELL BUT / HAS NOT QUALIFIED / FOR HALL OF FAME"
Msg19:
		dc.b	$0c,"DID@WELL@BUT",$9c                       ; $085bb
		dc.b	"HAS@NOT@QUALIFIED",$9c                      ; $085c9
		dc.b	"FOR@HALL@OF@FAME",$9b                       ; $085db
; message 20: "PRACTICE IS / DEFINITELY / RECOMMENDED"
Msg20:
		dc.b	$01,"PRACTICE@IS",$9c                        ; $085ec
		dc.b	$01,"DEFINITELY",$9c                         ; $085f9
		dc.b	$01,"RECOMMENDED",$9b                        ; $08605
; message 21: "SURVIVAL BONUS OF / <nn>00 POINTS"
Msg21:
		dc.b	"SURVIVAL@BONUS@OF",$9c                      ; $08612
		dc.b	"@@",$9a,$9d,"00@@@POINTS",$9b               ; $08624
; message 22: "DEFLECT BALLS FOR / 100 POINTS EACH / OR AVOID THEM."
Msg22:
		dc.b	"DEFLECT@BALLS@FOR",$9c                      ; $08634
		dc.b	"@100@POINTS@EACH",$9c                       ; $08646
		dc.b	"@@OR@AVOID@THEM<",$9b                       ; $08657
; message 23: "HAVE YOU TRIED THE / B KEY DURING / BALL BONUS SCREEN."
Msg23:
		dc.b	"HAVE@YOU@TRIED@THE",$9c                     ; $08668
		dc.b	"@@@B@KEY@DURING",$9c                        ; $0867b
		dc.b	"BALL@BONUS@SCREEN<",$9b                     ; $0868b
; message 24: "HAVE YOU TRIED THE / P KEY DURING / PAUSE MODE."
Msg24:
		dc.b	"HAVE@YOU@TRIED@THE",$9c                     ; $0869e
		dc.b	"@@@P@KEY@DURING",$9c                        ; $086b1
		dc.b	"@@@@PAUSE@MODE<",$9b                        ; $086c1
; message 25: "F6 TO F10 CHANGE / THE GAMES SPEED. / F8 IS NORMAL"
Msg25:
		dc.b	"@F6@TO@F10@CHANGE",$9c                      ; $086d1
		dc.b	"@THE@GAMES@SPEED<",$9c                      ; $086e3
		dc.b	"@@F8@IS@NORMAL",$9b                         ; $086f5
; message 26: "PRESS SPACE BAR / WHILST FIGHTING / TO PAUSE GAME"
Msg26:
		dc.b	"PRESS@SPACE@BAR",$9c                        ; $08704
		dc.b	"WHILST@FIGHTING",$9c                        ; $08714
		dc.b	"TO@PAUSE@GAME",$9b                          ; $08724
; message 27: "DO YOU FEEL LIKE / A LOST NINJA.... / TRY IK+ FOR ACTION"
Msg27:
		dc.b	"DO@YOU@FEEL@LIKE",$9c                       ; $08732
		dc.b	"A@LOST@NINJA<<<<",$9c                       ; $08743
		dc.b	"TRY@IK=@FOR@ACTION",$9b                     ; $08754
; message 28: "HAVE YOU TRIED THE / S KEY TO ALTER / SHADOW COLOR."
Msg28:
		dc.b	"HAVE@YOU@TRIED@THE",$9c                     ; $08767
		dc.b	"@@S@KEY@TO@ALTER",$9c                       ; $0877a
		dc.b	"@@@SHADOW@COLOR<",$9b                       ; $0878b
; message 29: "HAVE YOU TRIED THE / ASTERISK KEY FOR / DIFFERENT RIPPLES"
Msg29:
		dc.b	"HAVE@YOU@TRIED@THE",$9c                     ; $0879c
		dc.b	"@ASTERISK@KEY@FOR",$9c                      ; $087af
		dc.b	"DIFFERENT@RIPPLES",$9b                      ; $087c1
; message 30: "FOR A LAUGH, PRESS / THE T KEY WHEN THE / MEN ARE INACTIVE!"
Msg30:
		dc.b	"FOR@A@LAUGH:@PRESS",$9c                     ; $087d3
		dc.b	"THE@T@KEY@WHEN@THE",$9c                     ; $087e6
		dc.b	"MEN@ARE@INACTIVE;",$9b                      ; $087f9
; message 31: "WELL,DONT JUST SIT / THERE HAVE A GO !"
Msg31:
		dc.b	"WELL:DONT@JUST@SIT",$9c                     ; $0880b
		dc.b	"THERE@@",$9a,"HAVE@A@GO@;",$9b              ; $0881e
; message 32: "KICK BOMBS OFF FOR / 100 POINTS EACH / BEFORE THEY BLOWUP"
Msg32:
		dc.b	"KICK@BOMBS@OFF@FOR",$9c                     ; $08832
		dc.b	"@100@POINTS@EACH@@",$9c                     ; $08845
		dc.b	"BEFORE@THEY@BLOWUP",$9b                     ; $08858
; message 33: ""
Msg33:
		dc.b	$9b                                          ; $0886b
; message 34: ""
Msg34:
		dc.b	$9b                                          ; $0886c
; message 35: "IT SEEMS THAT WE / HAVE A LIFELESS / CROWD IN TODAY..."
Msg35:
		dc.b	"IT@SEEMS@THAT@WE",$9c                       ; $0886d
		dc.b	"HAVE@A@LIFELESS",$9c                        ; $0887e
		dc.b	"CROWD@IN@TODAY<<<",$9b                      ; $0888e
; message 36: "WHITE HAS BEEN / TERMINATED FOR / BEING LAZY..."
Msg36:
		dc.b	"@WHITE@HAS@BEEN",$9c                        ; $088a0
		dc.b	"@TERMINATED@FOR",$9c                        ; $088b0
		dc.b	"@BEING@LAZY<<<",$9b                         ; $088c0
; message 37: "RED HAS BEEN / TERMINATED FOR / BEING LAZY..."
Msg37:
		dc.b	"@@RED@HAS@BEEN",$9c                         ; $088cf
		dc.b	"@TERMINATED@FOR",$9c                        ; $088de
		dc.b	"@BEING@LAZY<<<",$9b                         ; $088ee
BubbleWidths:
		dc.b	$0e,$0e,$12,$0f,$0f,$12,$12,$0e,$12,$0e,$0f,$10,$10,$12,$10,$12	; $088fd
		dc.b	$12,$0e,$12,$12,$0d,$12,$11,$12,$12,$12,$10,$12,$12,$12,$12,$12	; $0890d
		dc.b	$13,$13,$13,$12,$10,$10,$12,$12,$00	; $0891d
MessageTableEnglish:
		dc.l	Msg00		; $08926
		dc.l	Msg01		; $0892a
		dc.l	Msg02		; $0892e
		dc.l	Msg03		; $08932
		dc.l	Msg04		; $08936
		dc.l	Msg05		; $0893a
		dc.l	Msg06		; $0893e
		dc.l	Msg07		; $08942
		dc.l	Msg08		; $08946
		dc.l	Msg09		; $0894a
		dc.l	Msg10		; $0894e
		dc.l	Msg11		; $08952
		dc.l	Msg12		; $08956
		dc.l	Msg13		; $0895a
		dc.l	Msg14		; $0895e
		dc.l	Msg15		; $08962
		dc.l	Msg16		; $08966
		dc.l	Msg17		; $0896a
		dc.l	Msg18		; $0896e
		dc.l	Msg19		; $08972
		dc.l	Msg20		; $08976
		dc.l	Msg21		; $0897a
		dc.l	Msg22		; $0897e
		dc.l	Msg23		; $08982
		dc.l	Msg24		; $08986
		dc.l	Msg25		; $0898a
		dc.l	Msg26		; $0898e
		dc.l	Msg27		; $08992
		dc.l	Msg28		; $08996
		dc.l	Msg29		; $0899a
		dc.l	Msg30		; $0899e
		dc.l	Msg31		; $089a2
		dc.l	Msg32		; $089a6
		dc.l	Msg33		; $089aa
		dc.l	Msg34		; $089ae
		dc.l	Msg35		; $089b2
		dc.l	Msg36		; $089b6
		dc.l	Msg37		; $089ba
		dc.l	Msg31		; $089be
		dc.l	Msg31		; $089c2
		dc.l	Msg31		; $089c6
		dc.l	Msg31		; $089ca
MessageColours:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0a,$0b,$05,$01,$06	; $089ce
		dc.b	$00,$03,$00,$00,$01,$00,$00,$00,$05,$05,$05,$00,$0b,$03,$01,$03	; $089de
		dc.b	$01,$08,$05,$05,$06,$05,$00,$00,$05,$05,$05,$05,$05,$05,$05,$05	; $089ee
MessageTalks:
		dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01	; $089fe
		dc.b	$00,$00,$00,$00,$01,$00,$00,$01,$01,$01,$01,$01,$01,$01,$01,$01	; $08a0e
		dc.b	$00,$00,$00,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00	; $08a1e

;-----------------------------------------------------------------------------
; ShowMessage - print message MessageNumber (0-39) in its colour
; (MessageColours). Language = 0 uses MessageTableEnglish, otherwise
; MessageTableGerman (the German text lives in the second code block).
; Characters go through DrawChar.
;-----------------------------------------------------------------------------
; Called from UpdateJudge
ShowMessage:
		clr.w   d0                                        ; $08a2e
		clr.w   d1                                        ; $08a30
		clr.w   d2                                        ; $08a32
		clr.w   d3                                        ; $08a34
		move.b  (MessageNumber).w,d0                      ; $08a36
		cmpi.w  #$28,d0                                   ; $08a3a
		blt.w   ShowMessage_Start                         ; $08a3e
		move.b  #$3,(BubbleWidth).w                       ; $08a42
		jsr     (ClearMessage).l                          ; $08a48
		jmp     (ShowMessage_Exit).l                      ; $08a4e
ShowMessage_Start:
		clr.b   (TextDoubleHeight).w                      ; $08a54
		clr.b   (SavedTextRow).w                          ; $08a58
		clr.b   (TextRow).w                               ; $08a5c
		clr.b   (MsgCharCount).w                          ; $08a60
		move.b  (BubbleColumn).w,(TextColumn).w           ; $08a64
		addq.b  #$1,(TextColumn).w                        ; $08a6a
		clr.w   d0                                        ; $08a6e
		lea.l   (MessageColours).l,a0                     ; $08a70
		move.b  (MessageNumber).w,d0                      ; $08a76
		move.b  (a0,d0.w),(TextColour).w                  ; $08a7a
		asl.b   #$2,d0                                    ; $08a80
		move.b  d0,d2                                     ; $08a82
		lea.l   (MessageTableEnglish).l,a0                ; $08a84
		tst.w   (Language).w                              ; $08a8a
		beq.w   ShowMessage_Table                         ; $08a8e
		lea.l   (MessageTableGerman).l,a0                 ; $08a92
ShowMessage_Table:
		movea.l (a0,d2.w),a4                              ; $08a98
ShowMessage_Char:
		clr.w   d2                                        ; $08a9c
		move.b  (MsgCharCount).w,d2                       ; $08a9e
		clr.w   d0                                        ; $08aa2
		move.b  (a4,d2.w),d0                              ; $08aa4
		cmpi.w  #$a,d0                                    ; $08aa8
		bge.w   ShowMessage_Name                          ; $08aac
		move.b  d0,d1                                     ; $08ab0
ShowMessage_Loop:
		move.b  #$40,d0                                   ; $08ab2
		jsr     (DrawChar).l                              ; $08ab6
		subq.b  #$1,d1                                    ; $08abc
		bne.b   ShowMessage_Loop                          ; $08abe
		jmp     (ShowMessage_Advance).l                   ; $08ac0
ShowMessage_Name:
		cmpi.w  #$a,d0                                    ; $08ac6
		blt.w   ShowMessage_Letter                        ; $08aca
		cmpi.w  #$d,d0                                    ; $08ace
		bge.w   ShowMessage_Letter                        ; $08ad2
		subi.w  #$a,d0                                    ; $08ad6
		move.b  d0,d1                                     ; $08ada
		lea.l   (FirstPlace).w,a0                         ; $08adc
		move.b  (a0,d1.w),d2                              ; $08ae0
		lea.l   (NameLengths).l,a0                        ; $08ae4
		move.b  (a0,d2.w),d1                              ; $08aea
		lea.l   (NameStart).l,a0                          ; $08aee
		move.b  (a0,d2.w),d0                              ; $08af4
		move.b  d0,(NameCharIndex).w                      ; $08af8
		move.b  (TextColour).w,d0                         ; $08afc
		move.w  d0,-(a7)                                  ; $08b00
		lea.l   (NameColours).l,a0                        ; $08b02
		move.b  (a0,d2.w),(TextColour).w                  ; $08b08
ShowMessage_Loop2:
		move.b  (NameCharIndex).w,d2                      ; $08b0e
		lea.l   (PlayerNames).l,a0                        ; $08b12
		tst.w   (Language).w                              ; $08b18
		beq.w   ShowMessage_NameText                      ; $08b1c
		lea.l   (PlayerNamesGerman).l,a0                  ; $08b20
ShowMessage_NameText:
		move.b  (a0,d2.w),d0                              ; $08b26
		jsr     (DrawChar).l                              ; $08b2a
		addq.b  #$1,(NameCharIndex).w                     ; $08b30
		subq.b  #$1,d1                                    ; $08b34
		bne.b   ShowMessage_Loop2                         ; $08b36
		move.w  (a7)+,d0                                  ; $08b38
		move.b  d0,(TextColour).w                         ; $08b3a
		jmp     (ShowMessage_Advance).l                   ; $08b3e
ShowMessage_Letter:
		cmpi.w  #$30,d0                                   ; $08b44
		blt.w   ShowMessage_DoubleOn                      ; $08b48
		cmpi.w  #$5f,d0                                   ; $08b4c
		bge.w   ShowMessage_DoubleOn                      ; $08b50
		jsr     (DrawChar).l                              ; $08b54
		jmp     (ShowMessage_Advance).l                   ; $08b5a
ShowMessage_DoubleOn:
		cmpi.w  #$9a,d0                                   ; $08b60
		bne.w   ShowMessage_End                           ; $08b64
		move.b  #$1,(TextDoubleHeight).w                  ; $08b68
		move.b  (MsgCharCount).w,d0                       ; $08b6e
		bne.w   ShowMessage_Advance                       ; $08b72
		move.b  (TextRow).w,(SavedTextRow).w              ; $08b76
		move.w  #$3,d0                                    ; $08b7c
		jmp     (ShowMessage_SetRow).l                    ; $08b80
ShowMessage_End:
		cmpi.w  #$9b,d0                                   ; $08b86
		bne.w   ShowMessage_NewLine                       ; $08b8a
		jmp     (ShowMessage_Exit).l                      ; $08b8e
ShowMessage_NewLine:
		cmpi.w  #$9c,d0                                   ; $08b94
		bne.w   ShowMessage_Number                        ; $08b98
		move.b  (TextRow).w,d0                            ; $08b9c
		cmpi.b  #$3,d0                                    ; $08ba0
		bge.w   ShowMessage_RowDone                       ; $08ba4
		move.b  (BubbleColumn).w,(TextColumn).w           ; $08ba8
		addq.b  #$1,(TextColumn).w                        ; $08bae
		addq.b  #$1,d0                                    ; $08bb2
ShowMessage_SetRow:
		move.b  d0,(TextRow).w                            ; $08bb4
ShowMessage_RowDone:
		jmp     (ShowMessage_Advance).l                   ; $08bb8
ShowMessage_Number:
		cmpi.w  #$9d,d0                                   ; $08bbe
		bne.w   ShowMessage_DoubleOff                     ; $08bc2
		move.b  (MessageValue).w,d0                       ; $08bc6
		lsr.b   #$4,d0                                    ; $08bca
		bne.w   ShowMessage_Digit                         ; $08bcc
		move.b  #$40,d0                                   ; $08bd0
		jmp     (ShowMessage_Digits).l                    ; $08bd4
ShowMessage_Digit:
		addi.b  #$30,d0                                   ; $08bda
ShowMessage_Digits:
		jsr     (DrawChar).l                              ; $08bde
		move.b  (MessageValue).w,d0                       ; $08be4
		andi.w  #$f,d0                                    ; $08be8
		addi.b  #$30,d0                                   ; $08bec
		jsr     (DrawChar).l                              ; $08bf0
		jmp     (ShowMessage_Advance).l                   ; $08bf6
ShowMessage_DoubleOff:
		cmpi.w  #$9e,d0                                   ; $08bfc
		bne.w   ShowMessage_Advance                       ; $08c00
		clr.b   (TextDoubleHeight).w                      ; $08c04
		move.b  (MsgCharCount).w,d0                       ; $08c08
		bne.w   ShowMessage_Advance                       ; $08c0c
		move.b  (SavedTextRow).w,d0                       ; $08c10
		jmp     (ShowMessage_SetRow).l                    ; $08c14
ShowMessage_Advance:
		addq.b  #$1,(MsgCharCount).w                      ; $08c1a
		bmi.w   ShowMessage_Exit                          ; $08c1e
		jmp     (ShowMessage_Char).l                      ; $08c22
ShowMessage_Exit:
		rts                                               ; $08c28

;-----------------------------------------------------------------------------
; DrawChar - d0 = character code ($30-$5f, see Font): draw it at
; TextRow (screen offset from TextRowTable) / TextColumn (bytes; moves
; on by one) in TextColour (plane masks from TextColourTable), twice as
; tall when TextDoubleHeight is set.
;-----------------------------------------------------------------------------
; Called from ShowMessage
DrawChar:
		subi.b  #$30,d0                                   ; $08c2a
		move.b  d0,(LastChar).w                           ; $08c2e
		movem.l d0-d2,-(a7)                               ; $08c32
		mulu.w  #$5,d0                                    ; $08c36
		clr.l   d2                                        ; $08c3a
		lea.l   (TextRowTable).l,a0                       ; $08c3c
		move.b  (TextRow).w,d1                            ; $08c42
		asl.b   #$2,d1                                    ; $08c46
		movea.l (a0,d1.w),a0                              ; $08c48
		adda.l  (ScreenBack).w,a0                         ; $08c4c
		move.b  (TextColumn).w,d2                         ; $08c50
		andi.w  #$3f,d2                                   ; $08c54
		adda.l  d2,a0                                     ; $08c58
		lea.l   (Font).l,a1                               ; $08c5a
		lea.l   (a1,d0.w),a1                              ; $08c60
		move.b  (TextColour).w,d0                         ; $08c64
		andi.w  #$f,d0                                    ; $08c68
		lsl.w   #$3,d0                                    ; $08c6c
		lea.l   (TextColourTable).l,a2                    ; $08c6e
		movem.w (a2,d0.w),d4-d7                           ; $08c74
		clr.w   d1                                        ; $08c7a
DrawChar_Loop:
		move.b  (a1,d1.w),d0                              ; $08c7c
		moveq   #0,d3                                     ; $08c80
		jsr     (PlotBubbleByte).l                        ; $08c82
		tst.b   (TextDoubleHeight).w                      ; $08c88
		beq.w   DrawChar_NextByte                         ; $08c8c
		jsr     (PlotBubbleByte).l                        ; $08c90
DrawChar_NextByte:
		addq.b  #$1,d1                                    ; $08c96
		cmp.w   #$5,d1                                    ; $08c98
		blt.b   DrawChar_Loop                             ; $08c9c
		addq.b  #$1,(TextColumn).w                        ; $08c9e
		movem.l (a7)+,d0-d2                               ; $08ca2
		rts                                               ; $08ca6

;-----------------------------------------------------------------------------
; DrawBubble - the speech bubble in the message band (line 117):
; rounded ends, BubbleWidth columns from BubbleColumn, in TextColour,
; then its tail towards the judge (DrawBubbleTail)
;-----------------------------------------------------------------------------
; Called from UpdateJudge
DrawBubble:
		move.b  (BubbleWidth).w,d0                        ; $08ca8
		subq.b  #$2,d0                                    ; $08cac
		beq.w   DrawBubble_Exit                           ; $08cae
		bmi.w   DrawBubble_Exit                           ; $08cb2
		move.b  d0,(ScratchA).w                           ; $08cb6
		move.b  (BubbleColumn).w,(ScratchB).w             ; $08cba
		move.b  (TextColour).w,d0                         ; $08cc0
		andi.w  #$f,d0                                    ; $08cc4
		lsl.w   #$3,d0                                    ; $08cc8
		lea.l   (TextColourTable).l,a0                    ; $08cca
		movem.w (a0,d0.w),d4-d7                           ; $08cd0
		jsr     (BubbleAddress).l                         ; $08cd6
		move.w  #$0,d3                                    ; $08cdc
		move.w  #$1,d0                                    ; $08ce0
		jsr     (PlotBubbleByte).l                        ; $08ce4
		move.w  #$12,d3                                   ; $08cea
		move.w  #$3,d0                                    ; $08cee
		jsr     (PlotBubbleByte).l                        ; $08cf2
		move.w  #$0,d3                                    ; $08cf8
		move.w  #$1,d0                                    ; $08cfc
		jsr     (PlotBubbleByte).l                        ; $08d00
DrawBubble_Loop:
		addq.b  #$1,(ScratchB).w                          ; $08d06
		jsr     (BubbleAddress).l                         ; $08d0a
		move.w  #$14,d3                                   ; $08d10
		move.w  #$ff,d0                                   ; $08d14
		jsr     (PlotBubbleByte).l                        ; $08d18
		subq.b  #$1,(ScratchA).w                          ; $08d1e
		bne.b   DrawBubble_Loop                           ; $08d22
		addq.b  #$1,(ScratchB).w                          ; $08d24
		jsr     (BubbleAddress).l                         ; $08d28
		move.w  #$0,d3                                    ; $08d2e
		move.w  #$80,d0                                   ; $08d32
		jsr     (PlotBubbleByte).l                        ; $08d36
		move.w  #$12,d3                                   ; $08d3c
		move.w  #$c0,d0                                   ; $08d40
		jsr     (PlotBubbleByte).l                        ; $08d44
		move.w  #$0,d3                                    ; $08d4a
		move.w  #$80,d0                                   ; $08d4e
		jsr     (PlotBubbleByte).l                        ; $08d52
		jsr     (DrawBubbleTail).w                        ; $08d58
DrawBubble_Exit:
		rts                                               ; $08d5c

;-----------------------------------------------------------------------------
; BubbleAddress - a0 = back screen + $4920 (line 117) + ScratchB: the
; top of the speech bubble at that byte column.
;-----------------------------------------------------------------------------
; Called from DrawBubble
BubbleAddress:
		clr.l   d0                                        ; $08d5e
		movea.l #$4920,a0                                 ; $08d60
		adda.l  (ScreenBack).w,a0                         ; $08d66
		move.b  (ScratchB).w,d0                           ; $08d6a
		adda.l  d0,a0                                     ; $08d6e
		rts                                               ; $08d70

;-----------------------------------------------------------------------------
; PlotBubbleByte - plot the byte d0 into all four planes at a0 for d3+1
; lines: its set pixels take the colour in d4-d7 (one word per plane),
; the others are left alone.
;-----------------------------------------------------------------------------
; Called from DrawBubble, DrawChar
PlotBubbleByte:
		movem.w d0-d3,-(a7)                               ; $08d72
PlotBubbleByte_Loop:
		move.w  d0,d1                                     ; $08d76
		not.w   d1                                        ; $08d78
		and.b   (a0),d1                                   ; $08d7a
		move.w  d0,d2                                     ; $08d7c
		and.w   d4,d2                                     ; $08d7e
		or.w    d2,d1                                     ; $08d80
		move.b  d1,(a0)                                   ; $08d82
		move.w  d0,d1                                     ; $08d84
		not.w   d1                                        ; $08d86
		and.b   $28(a0),d1                                ; $08d88
		move.w  d0,d2                                     ; $08d8c
		and.w   d5,d2                                     ; $08d8e
		or.w    d2,d1                                     ; $08d90
		move.b  d1,$28(a0)                                ; $08d92
		move.w  d0,d1                                     ; $08d96
		not.w   d1                                        ; $08d98
		and.b   $50(a0),d1                                ; $08d9a
		move.w  d0,d2                                     ; $08d9e
		and.w   d6,d2                                     ; $08da0
		or.w    d2,d1                                     ; $08da2
		move.b  d1,$50(a0)                                ; $08da4
		move.w  d0,d1                                     ; $08da8
		not.w   d1                                        ; $08daa
		and.b   $78(a0),d1                                ; $08dac
		move.w  d0,d2                                     ; $08db0
		and.w   d7,d2                                     ; $08db2
		or.w    d2,d1                                     ; $08db4
		move.b  d1,$78(a0)                                ; $08db6
		lea.l   $a0(a0),a0                                ; $08dba
		dbra    d3,PlotBubbleByte_Loop                    ; $08dbe
		movem.w (a7)+,d0-d3                               ; $08dc2
		rts                                               ; $08dc6

;-----------------------------------------------------------------------------
; RestoreMessageBand - RestoreMessageBandBack.
;-----------------------------------------------------------------------------
; Called from GS4_HallOfFame, HofDemo
RestoreMessageBand:
		jsr     (RestoreMessageBandBack).l                ; $08dc8
		rts                                               ; $08dce

;-----------------------------------------------------------------------------
; RestoreMessageBandBack - copy 21 lines of the arena picture from
; line 117 back over the message band
;-----------------------------------------------------------------------------
; Called from ClearMessage, RestoreMessageBand
RestoreMessageBandBack:
		movem.l d0-d7/a0-a6,-(a7)                         ; $08dd0
		movea.l #$4920,a5                                 ; $08dd4
		movea.l a5,a6                                     ; $08dda
		adda.l  (ScreenBack).w,a6                         ; $08ddc
		adda.l  #ArenaPicture,a5                          ; $08de0
		move.w  #$14,d7                                   ; $08de6
RestoreMessageBandBack_Loop:
		movem.l (a5)+,d0-d6/a0-a2                         ; $08dea
		movem.l d0-d6/a0-a2,(a6)                          ; $08dee
		movem.l (a5)+,d0-d6/a0-a2                         ; $08df2
		movem.l d0-d6/a0-a2,$28(a6)                       ; $08df6
		movem.l (a5)+,d0-d6/a0-a2                         ; $08dfc
		movem.l d0-d6/a0-a2,$50(a6)                       ; $08e00
		movem.l (a5)+,d0-d6/a0-a2                         ; $08e06
		movem.l d0-d6/a0-a2,$78(a6)                       ; $08e0a
		lea.l   $a0(a6),a6                                ; $08e10
		dbra    d7,RestoreMessageBandBack_Loop            ; $08e14
		movem.l (a7)+,d0-d7/a0-a6                         ; $08e18
		rts                                               ; $08e1c

;-----------------------------------------------------------------------------
; TextColourTable - plane masks for each of the 16 text colours: a
; character is ANDed with each mask and ORed into that plane.
;-----------------------------------------------------------------------------
TextColourTable:
		dc.w	$0000,$0000,$0000,$0000                      ; $08e1e  colour 0: plane 0-3 masks
		dc.w	$ffff,$0000,$0000,$0000                      ; $08e26  colour 1: plane 0-3 masks
		dc.w	$0000,$ffff,$0000,$0000                      ; $08e2e  colour 2: plane 0-3 masks
		dc.w	$ffff,$ffff,$0000,$0000                      ; $08e36  colour 3: plane 0-3 masks
		dc.w	$0000,$0000,$ffff,$0000                      ; $08e3e  colour 4: plane 0-3 masks
		dc.w	$ffff,$0000,$ffff,$0000                      ; $08e46  colour 5: plane 0-3 masks
		dc.w	$0000,$ffff,$ffff,$0000                      ; $08e4e  colour 6: plane 0-3 masks
		dc.w	$ffff,$ffff,$ffff,$0000                      ; $08e56  colour 7: plane 0-3 masks
		dc.w	$0000,$0000,$0000,$ffff                      ; $08e5e  colour 8: plane 0-3 masks
		dc.w	$ffff,$0000,$0000,$ffff                      ; $08e66  colour 9: plane 0-3 masks
		dc.w	$0000,$ffff,$0000,$ffff                      ; $08e6e  colour 10: plane 0-3 masks
		dc.w	$ffff,$ffff,$0000,$ffff                      ; $08e76  colour 11: plane 0-3 masks
		dc.w	$0000,$0000,$ffff,$ffff                      ; $08e7e  colour 12: plane 0-3 masks
		dc.w	$ffff,$0000,$ffff,$ffff                      ; $08e86  colour 13: plane 0-3 masks
		dc.w	$0000,$ffff,$ffff,$ffff                      ; $08e8e  colour 14: plane 0-3 masks
		dc.w	$ffff,$ffff,$ffff,$ffff                      ; $08e96  colour 15: plane 0-3 masks

;-----------------------------------------------------------------------------
; PanelFont - the status-line font: 64 characters, 8x8, 1 plane.
;-----------------------------------------------------------------------------
PanelFont:
		dc.b	%00000000                                    ; $08e9e  char $00
		dc.b	%00111100                                    ; $08e9f
		dc.b	%01100110                                    ; $08ea0
		dc.b	%01101110                                    ; $08ea1
		dc.b	%01110110                                    ; $08ea2
		dc.b	%01100110                                    ; $08ea3
		dc.b	%00111100                                    ; $08ea4
		dc.b	%00000000                                    ; $08ea5
		dc.b	%00000000                                    ; $08ea6  char $01
		dc.b	%00011000                                    ; $08ea7
		dc.b	%00111000                                    ; $08ea8
		dc.b	%00011000                                    ; $08ea9
		dc.b	%00011000                                    ; $08eaa
		dc.b	%00011000                                    ; $08eab
		dc.b	%01111110                                    ; $08eac
		dc.b	%00000000                                    ; $08ead
		dc.b	%00000000                                    ; $08eae  char $02
		dc.b	%00111100                                    ; $08eaf
		dc.b	%01100110                                    ; $08eb0
		dc.b	%00001100                                    ; $08eb1
		dc.b	%00011000                                    ; $08eb2
		dc.b	%00110000                                    ; $08eb3
		dc.b	%01111110                                    ; $08eb4
		dc.b	%00000000                                    ; $08eb5
		dc.b	%00000000                                    ; $08eb6  char $03
		dc.b	%01111110                                    ; $08eb7
		dc.b	%00001100                                    ; $08eb8
		dc.b	%00011000                                    ; $08eb9
		dc.b	%00001100                                    ; $08eba
		dc.b	%01100110                                    ; $08ebb
		dc.b	%00111100                                    ; $08ebc
		dc.b	%00000000                                    ; $08ebd
		dc.b	%00000000                                    ; $08ebe  char $04
		dc.b	%00001100                                    ; $08ebf
		dc.b	%00011100                                    ; $08ec0
		dc.b	%00111100                                    ; $08ec1
		dc.b	%01101100                                    ; $08ec2
		dc.b	%01111110                                    ; $08ec3
		dc.b	%00001100                                    ; $08ec4
		dc.b	%00000000                                    ; $08ec5
		dc.b	%00000000                                    ; $08ec6  char $05
		dc.b	%01111110                                    ; $08ec7
		dc.b	%01100000                                    ; $08ec8
		dc.b	%01111100                                    ; $08ec9
		dc.b	%00000110                                    ; $08eca
		dc.b	%01100110                                    ; $08ecb
		dc.b	%00111100                                    ; $08ecc
		dc.b	%00000000                                    ; $08ecd
		dc.b	%00000000                                    ; $08ece  char $06
		dc.b	%00111100                                    ; $08ecf
		dc.b	%01100000                                    ; $08ed0
		dc.b	%01111100                                    ; $08ed1
		dc.b	%01100110                                    ; $08ed2
		dc.b	%01100110                                    ; $08ed3
		dc.b	%00111100                                    ; $08ed4
		dc.b	%00000000                                    ; $08ed5
		dc.b	%00000000                                    ; $08ed6  char $07
		dc.b	%01111110                                    ; $08ed7
		dc.b	%00000110                                    ; $08ed8
		dc.b	%00001100                                    ; $08ed9
		dc.b	%00011000                                    ; $08eda
		dc.b	%00110000                                    ; $08edb
		dc.b	%00110000                                    ; $08edc
		dc.b	%00000000                                    ; $08edd
		dc.b	%00000000                                    ; $08ede  char $08
		dc.b	%00111100                                    ; $08edf
		dc.b	%01100110                                    ; $08ee0
		dc.b	%00111100                                    ; $08ee1
		dc.b	%01100110                                    ; $08ee2
		dc.b	%01100110                                    ; $08ee3
		dc.b	%00111100                                    ; $08ee4
		dc.b	%00000000                                    ; $08ee5
		dc.b	%00000000                                    ; $08ee6  char $09
		dc.b	%00111100                                    ; $08ee7
		dc.b	%01100110                                    ; $08ee8
		dc.b	%00111110                                    ; $08ee9
		dc.b	%00000110                                    ; $08eea
		dc.b	%00001100                                    ; $08eeb
		dc.b	%00111000                                    ; $08eec
		dc.b	%00000000                                    ; $08eed
		dc.b	%00000000                                    ; $08eee  char $0a
		dc.b	%00000000                                    ; $08eef
		dc.b	%00000000                                    ; $08ef0
		dc.b	%00000000                                    ; $08ef1
		dc.b	%00000000                                    ; $08ef2
		dc.b	%00000000                                    ; $08ef3
		dc.b	%00000000                                    ; $08ef4
		dc.b	%00000000                                    ; $08ef5
		dc.b	%00000000                                    ; $08ef6  char $0b
		dc.b	%00000000                                    ; $08ef7
		dc.b	%00011000                                    ; $08ef8
		dc.b	%00011000                                    ; $08ef9
		dc.b	%01111110                                    ; $08efa
		dc.b	%00011000                                    ; $08efb
		dc.b	%00011000                                    ; $08efc
		dc.b	%00000000                                    ; $08efd
		dc.b	%00000000                                    ; $08efe  char $0c
		dc.b	%01111100                                    ; $08eff
		dc.b	%11111110                                    ; $08f00
		dc.b	%11111110                                    ; $08f01
		dc.b	%11111110                                    ; $08f02
		dc.b	%11111110                                    ; $08f03
		dc.b	%01111100                                    ; $08f04
		dc.b	%00000000                                    ; $08f05
		dc.b	%00000000                                    ; $08f06  char $0d
		dc.b	%00000000                                    ; $08f07
		dc.b	%00000000                                    ; $08f08
		dc.b	%00011000                                    ; $08f09
		dc.b	%00000000                                    ; $08f0a
		dc.b	%00011000                                    ; $08f0b
		dc.b	%00000000                                    ; $08f0c
		dc.b	%00000000                                    ; $08f0d
		dc.b	%00000000                                    ; $08f0e  char $0e
		dc.b	%00000000                                    ; $08f0f
		dc.b	%00000000                                    ; $08f10
		dc.b	%00000000                                    ; $08f11
		dc.b	%00000000                                    ; $08f12
		dc.b	%00000000                                    ; $08f13
		dc.b	%00000000                                    ; $08f14
		dc.b	%00000000                                    ; $08f15
		dc.b	%00000000                                    ; $08f16  char $0f
		dc.b	%00111100                                    ; $08f17
		dc.b	%01100110                                    ; $08f18
		dc.b	%00001100                                    ; $08f19
		dc.b	%00011000                                    ; $08f1a
		dc.b	%00000000                                    ; $08f1b
		dc.b	%00011000                                    ; $08f1c
		dc.b	%00000000                                    ; $08f1d
		dc.b	%00000000                                    ; $08f1e  char $10
		dc.b	%00000000                                    ; $08f1f
		dc.b	%00000000                                    ; $08f20
		dc.b	%00000000                                    ; $08f21
		dc.b	%00000000                                    ; $08f22
		dc.b	%00000000                                    ; $08f23
		dc.b	%00000000                                    ; $08f24
		dc.b	%00000000                                    ; $08f25
		dc.b	%00000000                                    ; $08f26  char $11
		dc.b	%00111100                                    ; $08f27
		dc.b	%01100110                                    ; $08f28
		dc.b	%01111110                                    ; $08f29
		dc.b	%01100110                                    ; $08f2a
		dc.b	%01100110                                    ; $08f2b
		dc.b	%01100110                                    ; $08f2c
		dc.b	%00000000                                    ; $08f2d
		dc.b	%00000000                                    ; $08f2e  char $12
		dc.b	%01111100                                    ; $08f2f
		dc.b	%01100110                                    ; $08f30
		dc.b	%01111100                                    ; $08f31
		dc.b	%01100110                                    ; $08f32
		dc.b	%01100110                                    ; $08f33
		dc.b	%01111100                                    ; $08f34
		dc.b	%00000000                                    ; $08f35
		dc.b	%00000000                                    ; $08f36  char $13
		dc.b	%00111100                                    ; $08f37
		dc.b	%01100110                                    ; $08f38
		dc.b	%01100000                                    ; $08f39
		dc.b	%01100000                                    ; $08f3a
		dc.b	%01100110                                    ; $08f3b
		dc.b	%00111100                                    ; $08f3c
		dc.b	%00000000                                    ; $08f3d
		dc.b	%00000000                                    ; $08f3e  char $14
		dc.b	%01111000                                    ; $08f3f
		dc.b	%01101100                                    ; $08f40
		dc.b	%01100110                                    ; $08f41
		dc.b	%01100110                                    ; $08f42
		dc.b	%01101100                                    ; $08f43
		dc.b	%01111000                                    ; $08f44
		dc.b	%00000000                                    ; $08f45
		dc.b	%00000000                                    ; $08f46  char $15
		dc.b	%01111110                                    ; $08f47
		dc.b	%01100000                                    ; $08f48
		dc.b	%01111000                                    ; $08f49
		dc.b	%01100000                                    ; $08f4a
		dc.b	%01100000                                    ; $08f4b
		dc.b	%01111110                                    ; $08f4c
		dc.b	%00000000                                    ; $08f4d
		dc.b	%00000000                                    ; $08f4e  char $16
		dc.b	%01111110                                    ; $08f4f
		dc.b	%01100000                                    ; $08f50
		dc.b	%01111000                                    ; $08f51
		dc.b	%01100000                                    ; $08f52
		dc.b	%01100000                                    ; $08f53
		dc.b	%01100000                                    ; $08f54
		dc.b	%00000000                                    ; $08f55
		dc.b	%00000000                                    ; $08f56  char $17
		dc.b	%00111100                                    ; $08f57
		dc.b	%01100110                                    ; $08f58
		dc.b	%01100000                                    ; $08f59
		dc.b	%01101110                                    ; $08f5a
		dc.b	%01100110                                    ; $08f5b
		dc.b	%00111100                                    ; $08f5c
		dc.b	%00000000                                    ; $08f5d
		dc.b	%00000000                                    ; $08f5e  char $18
		dc.b	%01100110                                    ; $08f5f
		dc.b	%01100110                                    ; $08f60
		dc.b	%01111110                                    ; $08f61
		dc.b	%01100110                                    ; $08f62
		dc.b	%01100110                                    ; $08f63
		dc.b	%01100110                                    ; $08f64
		dc.b	%00000000                                    ; $08f65
		dc.b	%00000000                                    ; $08f66  char $19
		dc.b	%01111110                                    ; $08f67
		dc.b	%00011000                                    ; $08f68
		dc.b	%00011000                                    ; $08f69
		dc.b	%00011000                                    ; $08f6a
		dc.b	%00011000                                    ; $08f6b
		dc.b	%01111110                                    ; $08f6c
		dc.b	%00000000                                    ; $08f6d
		dc.b	%00000000                                    ; $08f6e  char $1a
		dc.b	%00111110                                    ; $08f6f
		dc.b	%00001100                                    ; $08f70
		dc.b	%00001100                                    ; $08f71
		dc.b	%00001100                                    ; $08f72
		dc.b	%01101100                                    ; $08f73
		dc.b	%00111000                                    ; $08f74
		dc.b	%00000000                                    ; $08f75
		dc.b	%00000000                                    ; $08f76  char $1b
		dc.b	%01100110                                    ; $08f77
		dc.b	%01101100                                    ; $08f78
		dc.b	%01111000                                    ; $08f79
		dc.b	%01111000                                    ; $08f7a
		dc.b	%01101100                                    ; $08f7b
		dc.b	%01100110                                    ; $08f7c
		dc.b	%00000000                                    ; $08f7d
		dc.b	%00000000                                    ; $08f7e  char $1c
		dc.b	%01100000                                    ; $08f7f
		dc.b	%01100000                                    ; $08f80
		dc.b	%01100000                                    ; $08f81
		dc.b	%01100000                                    ; $08f82
		dc.b	%01100000                                    ; $08f83
		dc.b	%01111110                                    ; $08f84
		dc.b	%00000000                                    ; $08f85
		dc.b	%00000000                                    ; $08f86  char $1d
		dc.b	%01100011                                    ; $08f87
		dc.b	%01110111                                    ; $08f88
		dc.b	%01111111                                    ; $08f89
		dc.b	%01101011                                    ; $08f8a
		dc.b	%01100011                                    ; $08f8b
		dc.b	%01100011                                    ; $08f8c
		dc.b	%00000000                                    ; $08f8d
		dc.b	%00000000                                    ; $08f8e  char $1e
		dc.b	%01100110                                    ; $08f8f
		dc.b	%01110110                                    ; $08f90
		dc.b	%01111110                                    ; $08f91
		dc.b	%01111110                                    ; $08f92
		dc.b	%01101110                                    ; $08f93
		dc.b	%01100110                                    ; $08f94
		dc.b	%00000000                                    ; $08f95
		dc.b	%00000000                                    ; $08f96  char $1f
		dc.b	%00111100                                    ; $08f97
		dc.b	%01100110                                    ; $08f98
		dc.b	%01100110                                    ; $08f99
		dc.b	%01100110                                    ; $08f9a
		dc.b	%01100110                                    ; $08f9b
		dc.b	%00111100                                    ; $08f9c
		dc.b	%00000000                                    ; $08f9d
		dc.b	%00000000                                    ; $08f9e  char $20
		dc.b	%01111100                                    ; $08f9f
		dc.b	%01100110                                    ; $08fa0
		dc.b	%01100110                                    ; $08fa1
		dc.b	%01111100                                    ; $08fa2
		dc.b	%01100000                                    ; $08fa3
		dc.b	%01100000                                    ; $08fa4
		dc.b	%00000000                                    ; $08fa5
		dc.b	%00000000                                    ; $08fa6  char $21 '!'
		dc.b	%00111100                                    ; $08fa7
		dc.b	%01100110                                    ; $08fa8
		dc.b	%01100110                                    ; $08fa9
		dc.b	%01110110                                    ; $08faa
		dc.b	%01101100                                    ; $08fab
		dc.b	%00110110                                    ; $08fac
		dc.b	%00000000                                    ; $08fad
		dc.b	%00000000                                    ; $08fae  char $22 '"'
		dc.b	%01111100                                    ; $08faf
		dc.b	%01100110                                    ; $08fb0
		dc.b	%01100110                                    ; $08fb1
		dc.b	%01111100                                    ; $08fb2
		dc.b	%01101100                                    ; $08fb3
		dc.b	%01100110                                    ; $08fb4
		dc.b	%00000000                                    ; $08fb5
		dc.b	%00000000                                    ; $08fb6  char $23 '#'
		dc.b	%00111100                                    ; $08fb7
		dc.b	%01100000                                    ; $08fb8
		dc.b	%00111100                                    ; $08fb9
		dc.b	%00000110                                    ; $08fba
		dc.b	%00000110                                    ; $08fbb
		dc.b	%00111100                                    ; $08fbc
		dc.b	%00000000                                    ; $08fbd
		dc.b	%00000000                                    ; $08fbe  char $24 '$'
		dc.b	%01111110                                    ; $08fbf
		dc.b	%00011000                                    ; $08fc0
		dc.b	%00011000                                    ; $08fc1
		dc.b	%00011000                                    ; $08fc2
		dc.b	%00011000                                    ; $08fc3
		dc.b	%00011000                                    ; $08fc4
		dc.b	%00000000                                    ; $08fc5
		dc.b	%00000000                                    ; $08fc6  char $25 '%'
		dc.b	%01100110                                    ; $08fc7
		dc.b	%01100110                                    ; $08fc8
		dc.b	%01100110                                    ; $08fc9
		dc.b	%01100110                                    ; $08fca
		dc.b	%01100110                                    ; $08fcb
		dc.b	%00111100                                    ; $08fcc
		dc.b	%00000000                                    ; $08fcd
		dc.b	%00000000                                    ; $08fce  char $26 '&'
		dc.b	%01100110                                    ; $08fcf
		dc.b	%01100110                                    ; $08fd0
		dc.b	%01100110                                    ; $08fd1
		dc.b	%01111110                                    ; $08fd2
		dc.b	%00111100                                    ; $08fd3
		dc.b	%00011000                                    ; $08fd4
		dc.b	%00000000                                    ; $08fd5
		dc.b	%00000000                                    ; $08fd6  char $27 '''
		dc.b	%01100011                                    ; $08fd7
		dc.b	%01100011                                    ; $08fd8
		dc.b	%01101011                                    ; $08fd9
		dc.b	%01111111                                    ; $08fda
		dc.b	%01110111                                    ; $08fdb
		dc.b	%01100011                                    ; $08fdc
		dc.b	%00000000                                    ; $08fdd
		dc.b	%00000000                                    ; $08fde  char $28 '('
		dc.b	%01100110                                    ; $08fdf
		dc.b	%01100110                                    ; $08fe0
		dc.b	%00111100                                    ; $08fe1
		dc.b	%00111100                                    ; $08fe2
		dc.b	%01100110                                    ; $08fe3
		dc.b	%01100110                                    ; $08fe4
		dc.b	%00000000                                    ; $08fe5
		dc.b	%00000000                                    ; $08fe6  char $29 ')'
		dc.b	%01100110                                    ; $08fe7
		dc.b	%01100110                                    ; $08fe8
		dc.b	%00111100                                    ; $08fe9
		dc.b	%00011000                                    ; $08fea
		dc.b	%00011000                                    ; $08feb
		dc.b	%00011000                                    ; $08fec
		dc.b	%00000000                                    ; $08fed
		dc.b	%00000000                                    ; $08fee  char $2a '*'
		dc.b	%01111110                                    ; $08fef
		dc.b	%00001100                                    ; $08ff0
		dc.b	%00011000                                    ; $08ff1
		dc.b	%00110000                                    ; $08ff2
		dc.b	%01100000                                    ; $08ff3
		dc.b	%01111110                                    ; $08ff4
		dc.b	%00000000                                    ; $08ff5
		dc.b	%00000000                                    ; $08ff6  char $2b '+'
		dc.b	%00000000                                    ; $08ff7
		dc.b	%00000000                                    ; $08ff8
		dc.b	%00000000                                    ; $08ff9
		dc.b	%00000000                                    ; $08ffa
		dc.b	%00000000                                    ; $08ffb
		dc.b	%00000000                                    ; $08ffc
		dc.b	%00000000                                    ; $08ffd
		dc.b	%00000000                                    ; $08ffe  char $2c ','
		dc.b	%00000000                                    ; $08fff
		dc.b	%00000000                                    ; $09000
		dc.b	%00000000                                    ; $09001
		dc.b	%01111110                                    ; $09002
		dc.b	%00000000                                    ; $09003
		dc.b	%00000000                                    ; $09004
		dc.b	%00000000                                    ; $09005
		dc.b	%00000000                                    ; $09006  char $2d '-'
		dc.b	%00000011                                    ; $09007
		dc.b	%00000110                                    ; $09008
		dc.b	%00001100                                    ; $09009
		dc.b	%00011000                                    ; $0900a
		dc.b	%00110000                                    ; $0900b
		dc.b	%11000000                                    ; $0900c
		dc.b	%00000000                                    ; $0900d
		dc.b	%01111110                                    ; $0900e  char $2e '.'
		dc.b	%10000001                                    ; $0900f
		dc.b	%10111101                                    ; $09010
		dc.b	%10100001                                    ; $09011
		dc.b	%10100001                                    ; $09012
		dc.b	%10111101                                    ; $09013
		dc.b	%10000001                                    ; $09014
		dc.b	%01111110                                    ; $09015
		dc.b	%00000000                                    ; $09016  char $2f '/'
		dc.b	%00000000                                    ; $09017
		dc.b	%00000000                                    ; $09018
		dc.b	%00000000                                    ; $09019
		dc.b	%00000000                                    ; $0901a
		dc.b	%00000000                                    ; $0901b
		dc.b	%00000000                                    ; $0901c
		dc.b	%00000000                                    ; $0901d
		dc.b	%00000000                                    ; $0901e  char $30 '0'
		dc.b	%00000000                                    ; $0901f
		dc.b	%00000000                                    ; $09020
		dc.b	%00000000                                    ; $09021
		dc.b	%00000000                                    ; $09022
		dc.b	%00000000                                    ; $09023
		dc.b	%00000000                                    ; $09024
		dc.b	%00000000                                    ; $09025
		dc.b	%00000000                                    ; $09026  char $31 '1'
		dc.b	%00000000                                    ; $09027
		dc.b	%00000000                                    ; $09028
		dc.b	%00000000                                    ; $09029
		dc.b	%00000000                                    ; $0902a
		dc.b	%00000000                                    ; $0902b
		dc.b	%00000000                                    ; $0902c
		dc.b	%00000000                                    ; $0902d
		dc.b	%00000000                                    ; $0902e  char $32 '2'
		dc.b	%00000001                                    ; $0902f
		dc.b	%00000110                                    ; $09030
		dc.b	%00010110                                    ; $09031
		dc.b	%00111011                                    ; $09032
		dc.b	%01011011                                    ; $09033
		dc.b	%01011011                                    ; $09034
		dc.b	%01011100                                    ; $09035
		dc.b	%00000000                                    ; $09036  char $33 '3'
		dc.b	%11011000                                    ; $09037
		dc.b	%11011100                                    ; $09038
		dc.b	%10000010                                    ; $09039
		dc.b	%00111100                                    ; $0903a
		dc.b	%00111111                                    ; $0903b
		dc.b	%10000111                                    ; $0903c
		dc.b	%01110111                                    ; $0903d
		dc.b	%01100011                                    ; $0903e  char $34 '4'
		dc.b	%00111111                                    ; $0903f
		dc.b	%00111111                                    ; $09040
		dc.b	%00011111                                    ; $09041
		dc.b	%00011111                                    ; $09042
		dc.b	%00001111                                    ; $09043
		dc.b	%00001111                                    ; $09044
		dc.b	%00000000                                    ; $09045
		dc.b	%11001111                                    ; $09046  char $35 '5'
		dc.b	%10111110                                    ; $09047
		dc.b	%01111100                                    ; $09048
		dc.b	%11111000                                    ; $09049
		dc.b	%11110000                                    ; $0904a
		dc.b	%11110000                                    ; $0904b
		dc.b	%11110000                                    ; $0904c
		dc.b	%00000000                                    ; $0904d
		dc.b	%00000000                                    ; $0904e  char $36 '6'
		dc.b	%00000000                                    ; $0904f
		dc.b	%00000000                                    ; $09050
		dc.b	%00000000                                    ; $09051
		dc.b	%00000000                                    ; $09052
		dc.b	%00000000                                    ; $09053
		dc.b	%00000000                                    ; $09054
		dc.b	%00000000                                    ; $09055
		dc.b	%00000000                                    ; $09056  char $37 '7'
		dc.b	%00000000                                    ; $09057
		dc.b	%00000000                                    ; $09058
		dc.b	%00000000                                    ; $09059
		dc.b	%00000000                                    ; $0905a
		dc.b	%00000000                                    ; $0905b
		dc.b	%00000000                                    ; $0905c
		dc.b	%00000000                                    ; $0905d
		dc.b	%00000000                                    ; $0905e  char $38 '8'
		dc.b	%00000000                                    ; $0905f
		dc.b	%00000000                                    ; $09060
		dc.b	%00000000                                    ; $09061
		dc.b	%00000000                                    ; $09062
		dc.b	%00000000                                    ; $09063
		dc.b	%00000000                                    ; $09064
		dc.b	%00000000                                    ; $09065
		dc.b	%00000000                                    ; $09066  char $39 '9'
		dc.b	%00000000                                    ; $09067
		dc.b	%11000000                                    ; $09068
		dc.b	%11000000                                    ; $09069
		dc.b	%11000000                                    ; $0906a
		dc.b	%11000000                                    ; $0906b
		dc.b	%11000000                                    ; $0906c
		dc.b	%11000000                                    ; $0906d
		dc.b	%00001110                                    ; $0906e  char $3a ':'
		dc.b	%00010000                                    ; $0906f
		dc.b	%00100110                                    ; $09070
		dc.b	%00111111                                    ; $09071
		dc.b	%00100000                                    ; $09072
		dc.b	%00100000                                    ; $09073
		dc.b	%00011111                                    ; $09074
		dc.b	%00000000                                    ; $09075
		dc.b	%11011100                                    ; $09076  char $3b ';'
		dc.b	%11000010                                    ; $09077
		dc.b	%00000001                                    ; $09078
		dc.b	%11111111                                    ; $09079
		dc.b	%00000001                                    ; $0907a
		dc.b	%00000001                                    ; $0907b
		dc.b	%11111110                                    ; $0907c
		dc.b	%00000000                                    ; $0907d
		dc.b	%00000000                                    ; $0907e  char $3c '<'
		dc.b	%00000000                                    ; $0907f
		dc.b	%00000000                                    ; $09080
		dc.b	%00000000                                    ; $09081
		dc.b	%00000000                                    ; $09082
		dc.b	%00000000                                    ; $09083
		dc.b	%00000000                                    ; $09084
		dc.b	%00000000                                    ; $09085
		dc.b	%00000000                                    ; $09086  char $3d '='
		dc.b	%11000101                                    ; $09087
		dc.b	%11001000                                    ; $09088
		dc.b	%00001000                                    ; $09089
		dc.b	%00001001                                    ; $0908a
		dc.b	%10000111                                    ; $0908b
		dc.b	%00000000                                    ; $0908c
		dc.b	%00000000                                    ; $0908d
		dc.b	%00000000                                    ; $0908e  char $3e '>'
		dc.b	%00000000                                    ; $0908f
		dc.b	%00000000                                    ; $09090
		dc.b	%00000000                                    ; $09091
		dc.b	%00000000                                    ; $09092
		dc.b	%00000000                                    ; $09093
		dc.b	%00000000                                    ; $09094
		dc.b	%00000000                                    ; $09095
		dc.b	%00000000                                    ; $09096  char $3f '?'
		dc.b	%00000000                                    ; $09097
		dc.b	%00000000                                    ; $09098
		dc.b	%00000000                                    ; $09099
		dc.b	%00000000                                    ; $0909a
		dc.b	%00000000                                    ; $0909b
		dc.b	%00000000                                    ; $0909c
		dc.b	%00000000                                    ; $0909d

;-----------------------------------------------------------------------------
; Font - 48 characters, 8x5 pixels, 1 bitplane, character codes $30-$5f
; Text uses this mapping: 0-9 A-Z as normal, @ = space, < = full stop,
; : = comma, ; = !, = = +, [ = equals, \ = -, ] = apostrophe, ^ = /,
; _ = umlaut.
;-----------------------------------------------------------------------------
Font:
		dc.b	%00111100                                    ; $0909e  char $30 '0'
		dc.b	%01100110                                    ; $0909f
		dc.b	%01100110                                    ; $090a0
		dc.b	%01100110                                    ; $090a1
		dc.b	%00111100                                    ; $090a2
		dc.b	%00011000                                    ; $090a3  char $31 '1'
		dc.b	%00111000                                    ; $090a4
		dc.b	%00011000                                    ; $090a5
		dc.b	%00011000                                    ; $090a6
		dc.b	%00111100                                    ; $090a7
		dc.b	%00111100                                    ; $090a8  char $32 '2'
		dc.b	%01100110                                    ; $090a9
		dc.b	%00001110                                    ; $090aa
		dc.b	%00111000                                    ; $090ab
		dc.b	%01111110                                    ; $090ac
		dc.b	%00111100                                    ; $090ad  char $33 '3'
		dc.b	%00000110                                    ; $090ae
		dc.b	%00011100                                    ; $090af
		dc.b	%00000110                                    ; $090b0
		dc.b	%00111100                                    ; $090b1
		dc.b	%01100000                                    ; $090b2  char $34 '4'
		dc.b	%01101100                                    ; $090b3
		dc.b	%01101100                                    ; $090b4
		dc.b	%01111110                                    ; $090b5
		dc.b	%00001100                                    ; $090b6
		dc.b	%00111110                                    ; $090b7  char $35 '5'
		dc.b	%00110000                                    ; $090b8
		dc.b	%01111100                                    ; $090b9
		dc.b	%00000110                                    ; $090ba
		dc.b	%01111100                                    ; $090bb
		dc.b	%00111100                                    ; $090bc  char $36 '6'
		dc.b	%01100000                                    ; $090bd
		dc.b	%01111100                                    ; $090be
		dc.b	%01100110                                    ; $090bf
		dc.b	%00111100                                    ; $090c0
		dc.b	%01111110                                    ; $090c1  char $37 '7'
		dc.b	%00000110                                    ; $090c2
		dc.b	%00001100                                    ; $090c3
		dc.b	%00011000                                    ; $090c4
		dc.b	%00110000                                    ; $090c5
		dc.b	%00111100                                    ; $090c6  char $38 '8'
		dc.b	%01100110                                    ; $090c7
		dc.b	%00111100                                    ; $090c8
		dc.b	%01100110                                    ; $090c9
		dc.b	%00111100                                    ; $090ca
		dc.b	%00111100                                    ; $090cb  char $39 '9'
		dc.b	%01100110                                    ; $090cc
		dc.b	%00111110                                    ; $090cd
		dc.b	%00000110                                    ; $090ce
		dc.b	%00111100                                    ; $090cf
		dc.b	%00000000                                    ; $090d0  char $3a ':'
		dc.b	%00000000                                    ; $090d1
		dc.b	%00011000                                    ; $090d2
		dc.b	%00011000                                    ; $090d3
		dc.b	%00110000                                    ; $090d4
		dc.b	%00011000                                    ; $090d5  char $3b ';'
		dc.b	%00011000                                    ; $090d6
		dc.b	%00011000                                    ; $090d7
		dc.b	%00000000                                    ; $090d8
		dc.b	%00011000                                    ; $090d9
		dc.b	%00000000                                    ; $090da  char $3c '<'
		dc.b	%00000000                                    ; $090db
		dc.b	%00000000                                    ; $090dc
		dc.b	%00011000                                    ; $090dd
		dc.b	%00011000                                    ; $090de
		dc.b	%00011000                                    ; $090df  char $3d '='
		dc.b	%00011000                                    ; $090e0
		dc.b	%01111110                                    ; $090e1
		dc.b	%00011000                                    ; $090e2
		dc.b	%00011000                                    ; $090e3
		dc.b	%01011010                                    ; $090e4  char $3e '>'
		dc.b	%10111101                                    ; $090e5
		dc.b	%10110001                                    ; $090e6
		dc.b	%10111101                                    ; $090e7
		dc.b	%01011010                                    ; $090e8
		dc.b	%11111111                                    ; $090e9  char $3f '?'
		dc.b	%11111111                                    ; $090ea
		dc.b	%11111111                                    ; $090eb
		dc.b	%11111111                                    ; $090ec
		dc.b	%11111111                                    ; $090ed
		dc.b	%00000000                                    ; $090ee  char $40 '@'
		dc.b	%00000000                                    ; $090ef
		dc.b	%00000000                                    ; $090f0
		dc.b	%00000000                                    ; $090f1
		dc.b	%00000000                                    ; $090f2
		dc.b	%00111100                                    ; $090f3  char $41 'A'
		dc.b	%01100110                                    ; $090f4
		dc.b	%01111110                                    ; $090f5
		dc.b	%01100110                                    ; $090f6
		dc.b	%01100110                                    ; $090f7
		dc.b	%01111100                                    ; $090f8  char $42 'B'
		dc.b	%01100110                                    ; $090f9
		dc.b	%01111100                                    ; $090fa
		dc.b	%01100110                                    ; $090fb
		dc.b	%01111100                                    ; $090fc
		dc.b	%00111100                                    ; $090fd  char $43 'C'
		dc.b	%01100110                                    ; $090fe
		dc.b	%01100000                                    ; $090ff
		dc.b	%01100110                                    ; $09100
		dc.b	%00111100                                    ; $09101
		dc.b	%01111100                                    ; $09102  char $44 'D'
		dc.b	%00110110                                    ; $09103
		dc.b	%00110110                                    ; $09104
		dc.b	%00110110                                    ; $09105
		dc.b	%01111100                                    ; $09106
		dc.b	%01111110                                    ; $09107  char $45 'E'
		dc.b	%00110000                                    ; $09108
		dc.b	%00111100                                    ; $09109
		dc.b	%00110000                                    ; $0910a
		dc.b	%01111110                                    ; $0910b
		dc.b	%01111110                                    ; $0910c  char $46 'F'
		dc.b	%00110000                                    ; $0910d
		dc.b	%00111100                                    ; $0910e
		dc.b	%00110000                                    ; $0910f
		dc.b	%00110000                                    ; $09110
		dc.b	%00111110                                    ; $09111  char $47 'G'
		dc.b	%01100000                                    ; $09112
		dc.b	%01100110                                    ; $09113
		dc.b	%01100110                                    ; $09114
		dc.b	%00111110                                    ; $09115
		dc.b	%01100110                                    ; $09116  char $48 'H'
		dc.b	%01100110                                    ; $09117
		dc.b	%01111110                                    ; $09118
		dc.b	%01100110                                    ; $09119
		dc.b	%01100110                                    ; $0911a
		dc.b	%00111100                                    ; $0911b  char $49 'I'
		dc.b	%00011000                                    ; $0911c
		dc.b	%00011000                                    ; $0911d
		dc.b	%00011000                                    ; $0911e
		dc.b	%00111100                                    ; $0911f
		dc.b	%00111110                                    ; $09120  char $4a 'J'
		dc.b	%00001100                                    ; $09121
		dc.b	%00001100                                    ; $09122
		dc.b	%01101100                                    ; $09123
		dc.b	%00111000                                    ; $09124
		dc.b	%01100110                                    ; $09125  char $4b 'K'
		dc.b	%01101100                                    ; $09126
		dc.b	%01111000                                    ; $09127
		dc.b	%01111000                                    ; $09128
		dc.b	%01100110                                    ; $09129
		dc.b	%01110000                                    ; $0912a  char $4c 'L'
		dc.b	%00110000                                    ; $0912b
		dc.b	%00110000                                    ; $0912c
		dc.b	%00110010                                    ; $0912d
		dc.b	%01111110                                    ; $0912e
		dc.b	%01100110                                    ; $0912f  char $4d 'M'
		dc.b	%01111110                                    ; $09130
		dc.b	%01011010                                    ; $09131
		dc.b	%01100110                                    ; $09132
		dc.b	%01100110                                    ; $09133
		dc.b	%01100110                                    ; $09134  char $4e 'N'
		dc.b	%01110110                                    ; $09135
		dc.b	%01111110                                    ; $09136
		dc.b	%01101110                                    ; $09137
		dc.b	%01100110                                    ; $09138
		dc.b	%00111100                                    ; $09139  char $4f 'O'
		dc.b	%01100110                                    ; $0913a
		dc.b	%01100110                                    ; $0913b
		dc.b	%01100110                                    ; $0913c
		dc.b	%00111100                                    ; $0913d
		dc.b	%11111100                                    ; $0913e  char $50 'P'
		dc.b	%01100110                                    ; $0913f
		dc.b	%01111100                                    ; $09140
		dc.b	%01100000                                    ; $09141
		dc.b	%01100000                                    ; $09142
		dc.b	%00111100                                    ; $09143  char $51 'Q'
		dc.b	%01100110                                    ; $09144
		dc.b	%01100110                                    ; $09145
		dc.b	%01101100                                    ; $09146
		dc.b	%00110110                                    ; $09147
		dc.b	%11111100                                    ; $09148  char $52 'R'
		dc.b	%01100110                                    ; $09149
		dc.b	%01111100                                    ; $0914a
		dc.b	%01101100                                    ; $0914b
		dc.b	%01100110                                    ; $0914c
		dc.b	%00111100                                    ; $0914d  char $53 'S'
		dc.b	%01100010                                    ; $0914e
		dc.b	%00111100                                    ; $0914f
		dc.b	%01000110                                    ; $09150
		dc.b	%00111100                                    ; $09151
		dc.b	%01111110                                    ; $09152  char $54 'T'
		dc.b	%00011000                                    ; $09153
		dc.b	%00011000                                    ; $09154
		dc.b	%00011000                                    ; $09155
		dc.b	%00011000                                    ; $09156
		dc.b	%01100110                                    ; $09157  char $55 'U'
		dc.b	%01100110                                    ; $09158
		dc.b	%01100110                                    ; $09159
		dc.b	%01100110                                    ; $0915a
		dc.b	%00111100                                    ; $0915b
		dc.b	%01100110                                    ; $0915c  char $56 'V'
		dc.b	%01100110                                    ; $0915d
		dc.b	%01100110                                    ; $0915e
		dc.b	%00111100                                    ; $0915f
		dc.b	%00011000                                    ; $09160
		dc.b	%01100110                                    ; $09161  char $57 'W'
		dc.b	%01100110                                    ; $09162
		dc.b	%01111110                                    ; $09163
		dc.b	%01111110                                    ; $09164
		dc.b	%01100110                                    ; $09165
		dc.b	%01100110                                    ; $09166  char $58 'X'
		dc.b	%01111110                                    ; $09167
		dc.b	%00111100                                    ; $09168
		dc.b	%01111110                                    ; $09169
		dc.b	%01100110                                    ; $0916a
		dc.b	%01100110                                    ; $0916b  char $59 'Y'
		dc.b	%01100110                                    ; $0916c
		dc.b	%00111100                                    ; $0916d
		dc.b	%00011000                                    ; $0916e
		dc.b	%00011000                                    ; $0916f
		dc.b	%01111110                                    ; $09170  char $5a 'Z'
		dc.b	%01001110                                    ; $09171
		dc.b	%00011000                                    ; $09172
		dc.b	%01110010                                    ; $09173
		dc.b	%01111110                                    ; $09174
		dc.b	%00000000                                    ; $09175  char $5b '['
		dc.b	%00111100                                    ; $09176
		dc.b	%00000000                                    ; $09177
		dc.b	%00111100                                    ; $09178
		dc.b	%00000000                                    ; $09179
		dc.b	%00000000                                    ; $0917a  char $5c '\'
		dc.b	%00000000                                    ; $0917b
		dc.b	%00111100                                    ; $0917c
		dc.b	%00000000                                    ; $0917d
		dc.b	%00000000                                    ; $0917e
		dc.b	%00011000                                    ; $0917f  char $5d ']'
		dc.b	%00011000                                    ; $09180
		dc.b	%00110000                                    ; $09181
		dc.b	%00000000                                    ; $09182
		dc.b	%00000000                                    ; $09183
		dc.b	%00000110                                    ; $09184  char $5e '^'
		dc.b	%00001100                                    ; $09185
		dc.b	%00011000                                    ; $09186
		dc.b	%00110000                                    ; $09187
		dc.b	%01100000                                    ; $09188
		dc.b	%00100100                                    ; $09189  char $5f '_'
		dc.b	%00000000                                    ; $0918a
		dc.b	%01100110                                    ; $0918b
		dc.b	%01100110                                    ; $0918c
		dc.b	%01111110                                    ; $0918d
StarDX:
		dc.b	$00,$06,$ff,$f9,$00,$14,$00,$11,$00,$1f,$00,$02	; $0918e
StarDY:
		dc.b	$00,$95,$00,$ad,$00,$ae,$00,$95,$00,$ae,$00,$af	; $0919a
StarSprites:
		dc.l	SpriteSheetPicture+$5780		; $091a6
		dc.l	SpriteSheetPicture+$5002		; $091aa
		dc.l	SpriteSheetPicture+$5780		; $091ae
		dc.l	SpriteSheetPicture+$5002		; $091b2
		dc.l	SpriteSheetPicture+$5780		; $091b6
		dc.l	SpriteSheetPicture+$5002		; $091ba
		dc.l	SpriteSheetPicture+$5782		; $091be
		dc.l	SpriteSheetPicture+$5000		; $091c2
		dc.l	SpriteSheetPicture+$5782		; $091c6
		dc.l	SpriteSheetPicture+$5000		; $091ca
		dc.l	SpriteSheetPicture+$5782		; $091ce
		dc.l	SpriteSheetPicture+$5000		; $091d2

;-----------------------------------------------------------------------------
; DrawDazedStars - circling stars over a fighter lying on frame 39,
; 43 or 47 while DownTimer runs (StarPhase 0-4).
;-----------------------------------------------------------------------------
; Called from DrawCurrentFighter
DrawDazedStars:
		move.w  (DrawingFighter).w,d0                     ; $091d6
		lea.l   (DownTimer).w,a0                          ; $091da
		tst.b   (a0,d0.w)                                 ; $091de
		beq.w   DrawDazedStars_Exit                       ; $091e2
		lea.l   (StarPhase).w,a0                          ; $091e6
		addq.b  #$1,(a0,d0.w)                             ; $091ea
		cmpi.b  #$5,(a0,d0.w)                             ; $091ee
		blt.w   DrawDazedStars_Draw                       ; $091f4
		clr.b   (a0,d0.w)                                 ; $091f8
DrawDazedStars_Draw:
		clr.l   d4                                        ; $091fc
		move.b  (a0,d0.w),d4                              ; $091fe
		clr.w   d3                                        ; $09202
		cmpi.w  #$27,(DrawingFrame).w                     ; $09204
		beq.w   DrawDazedStars_Place                      ; $0920a
		addq.w  #$2,d3                                    ; $0920e
		cmpi.w  #$2b,(DrawingFrame).w                     ; $09210
		beq.w   DrawDazedStars_Place                      ; $09216
		addq.w  #$2,d3                                    ; $0921a
		cmpi.w  #$2f,(DrawingFrame).w                     ; $0921c
		bne.w   DrawDazedStars_Exit                       ; $09222
DrawDazedStars_Place:
		lea.l   (FighterFacing).w,a0                      ; $09226
		tst.b   (a0,d0.w)                                 ; $0922a
		beq.w   DrawDazedStars_Pos                        ; $0922e
		addq.w  #$6,d3                                    ; $09232
DrawDazedStars_Pos:
		lea.l   (FighterX).w,a0                           ; $09234
		clr.w   d1                                        ; $09238
		clr.w   d2                                        ; $0923a
		move.b  (a0,d0.w),d1                              ; $0923c
		lea.l   (StarDX).l,a0                             ; $09240
		add.w   (a0,d3.w),d1                              ; $09246
		lea.l   (StarDY).l,a0                             ; $0924a
		move.w  (a0,d3.w),d2                              ; $09250
		add.w   d3,d3                                     ; $09254
		lea.l   (StarSprites).l,a6                        ; $09256
		movea.l (a6,d3.w),a0                              ; $0925c
		movea.l $18(a6,d3.w),a6                           ; $09260
		mulu.w  #$4,d4                                    ; $09264
		adda.l  d4,a0                                     ; $09268
		adda.l  d4,a6                                     ; $0926a
		move.w  #$1,d0                                    ; $0926c
		move.w  #$c,d6                                    ; $09270
		movea.l (ScreenBack).w,a1                         ; $09274
		movea.l #$0,a5                                    ; $09278
		jsr     (DrawSpriteW).l                           ; $0927e
		addq.w  #$8,d1                                    ; $09284
		movea.l a6,a0                                     ; $09286
		jsr     (DrawSpriteW).l                           ; $09288
DrawDazedStars_Exit:
		rts                                               ; $0928e

;-----------------------------------------------------------------------------
; DrawScorePopup - the "100".."1000" tag (PopupValue) in the
; attacker's colour (PopupColour) over the victim while PopupTimer
; runs (DownTimer - 25 frames).
;-----------------------------------------------------------------------------
; Called from DrawCurrentFighter
DrawScorePopup:
		clr.w   d0                                        ; $09290
		clr.w   d1                                        ; $09292
		clr.w   d2                                        ; $09294
		clr.w   d3                                        ; $09296
		lea.l   (PopupTimer).w,a0                         ; $09298
		move.w  (DrawingFighter).w,d0                     ; $0929c
		tst.b   (a0,d0.w)                                 ; $092a0
		beq.w   DrawScorePopup_Exit                       ; $092a4
		lea.l   (PopupValue).w,a0                         ; $092a8
		clr.l   d3                                        ; $092ac
		move.b  (a0,d0.w),d3                              ; $092ae
		mulu.w  #$4,d3                                    ; $092b2
		lea.l   (PopupColour).w,a0                        ; $092b6
		move.b  (a0,d0.w),d1                              ; $092ba
		mulu.w  #$640,d1                                  ; $092be
		add.w   d1,d3                                     ; $092c2
		addi.l  #$234ac,d3                                ; $092c4
		movea.l d3,a0                                     ; $092ca
		lea.l   (PopupX).w,a1                             ; $092cc
		clr.w   d1                                        ; $092d0
		clr.w   d2                                        ; $092d2
		move.b  (a1,d0.w),d1                              ; $092d4
		move.b  $3(a1,d0.w),d2                            ; $092d8
		move.w  #$1,d0                                    ; $092dc
		move.w  #$9,d6                                    ; $092e0
		movea.l (ScreenBack).w,a1                         ; $092e4
		suba.l  a5,a5                                     ; $092e8
		jsr     (DrawSpriteW).l                           ; $092ea
		addq.w  #$8,d1                                    ; $092f0
		lea.l   $2(a0),a0                                 ; $092f2
		jsr     (DrawSpriteW).l                           ; $092f6
DrawScorePopup_Exit:
		rts                                               ; $092fc

;-----------------------------------------------------------------------------
; DrawImpactFlash - the burst drawn while a knocked-back fighter is
; on frames 40-42 (ImpactFlash set by HitReaction bit 7).
;-----------------------------------------------------------------------------
; Called from DrawCurrentFighter
DrawImpactFlash:
		lea.l   (ImpactFlash).w,a0                        ; $092fe
		move.w  (DrawingFighter).w,d0                     ; $09302
		tst.b   (a0,d0.w)                                 ; $09306
		beq.w   DrawImpactFlash_Exit                      ; $0930a
		clr.l   d3                                        ; $0930e
		move.w  (DrawingFrame).w,d3                       ; $09310
		cmpi.w  #$28,d3                                   ; $09314
		blt.w   DrawImpactFlash_Exit                      ; $09318
		cmpi.w  #$2b,d3                                   ; $0931c
		bge.w   DrawImpactFlash_Exit                      ; $09320
		subi.w  #$28,d3                                   ; $09324
		mulu.w  #$4,d3                                    ; $09328
		addi.l  #$23860,d3                                ; $0932c
		movea.l d3,a0                                     ; $09332
		lea.l   $2(a0),a6                                 ; $09334
		move.w  #$83,d2                                   ; $09338
		lea.l   (ImpactX).w,a1                            ; $0933c
		clr.w   d1                                        ; $09340
		move.b  (a1,d0.w),d1                              ; $09342
		movea.l (ScreenBack).w,a1                         ; $09346
		suba.l  a5,a5                                     ; $0934a
		move.w  #$1,d0                                    ; $0934c
		move.w  #$18,d6                                   ; $09350
		jsr     (DrawSpriteW).l                           ; $09354
		addq.w  #$8,d1                                    ; $0935a
		movea.l a6,a0                                     ; $0935c
		jsr     (DrawSpriteW).l                           ; $0935e
DrawImpactFlash_Exit:
		rts                                               ; $09364
