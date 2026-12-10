; ENHANCED BUILD - edited by hand. Forked from original/src by
; enhanced/tools/fork_source.py; the original stays in original/src.
;=============================================================================
; German text
; $1b340-  (enhanced copy: edit this file)
;=============================================================================

; German message 0: "<1st>GEWINNT / <2nd>BLEIBT DRIN / <3rd>IST RAUS"
MsgDE00:
		dc.b	$0a,"GEWINNT",$9c                            ; $1b340
		dc.b	$0b,"BLEIBT@DRIN",$9c                        ; $1b349
		dc.b	$0c,"IST@RAUS",$9b                           ; $1b356
; German message 1: "<1st>GEWINNT / <2nd>BLEIBT DRIN / <3rd>GIB DIR MUEHE"
MsgDE01:
		dc.b	$0a,"GEWINNT",$9c                            ; $1b360
		dc.b	$0b,"BLEIBT@DRIN",$9c                        ; $1b369
		dc.b	$0c,"GIB@DIR@M_HE",$9b                       ; $1b376
; German message 2: "<1st>IST ERSTER / <2nd>BLEIBT DRIN / <3rd>IST RAUS"
MsgDE02:
		dc.b	$0a,"IST@ERSTER",$9c                         ; $1b384
		dc.b	$0b,"BLEIBT@DRIN",$9c                        ; $1b390
		dc.b	$0c,"IST@RAUS",$9b                           ; $1b39d
; German message 3: "<1st>GEWINNT / <2nd>UND <3rd> / KONNTEN BESSER"
MsgDE03:
		dc.b	$0a,"GEWINNT",$9c                            ; $1b3a7
		dc.b	$0b,"UND@",$0c,$9c                           ; $1b3b0
		dc.b	"KONNTEN@BESSER",$9b                         ; $1b3b7
; German message 4: "<1st>GEWINNT / <2nd>IST ZWEITER / <3rd>IST RAUS"
MsgDE04:
		dc.b	$0a,"GEWINNT",$9c                            ; $1b3c6
		dc.b	$0b,"IST@ZWEITER",$9c                        ; $1b3cf
		dc.b	$0c,"IST@RAUS",$9b                           ; $1b3dc
; German message 5: "<1st>GEWINNT / <2nd>BLEIBT DRIN / GIB DIR MUEHE <3rd>"
MsgDE05:
		dc.b	$0a,"GEWINNT",$9c                            ; $1b3e6
		dc.b	$0b,"BLEIBT@DRIN",$9c                        ; $1b3ef
		dc.b	"GIB@DIR@M_HE@",$0c,$9b                      ; $1b3fc
; German message 6: "<1st>GEWINNT / <2nd>UND <3rd>SIND / BEIDE ZWEITE"
MsgDE06:
		dc.b	$0a,"GEWINNT",$9c                            ; $1b40b
		dc.b	$0b,"UND@",$0c,"SIND",$9c                    ; $1b414
		dc.b	"BEIDE@ZWEITE",$9b                           ; $1b41f
; German message 7: "<1st>UND <2nd> / SIND GLEICH GUT. / <3rd>IST RAUS"
MsgDE07:
		dc.b	$0a,"UND@",$0b,$9c                           ; $1b42c
		dc.b	"SIND@GLEICH@GUT<",$9c                       ; $1b433
		dc.b	$0c,"IST@RAUS",$9b                           ; $1b444
; German message 8: "<1st>UND <2nd> / SIND BEIDE ERSTE. / GIB DIR MUEHE,<3rd>"
MsgDE08:
		dc.b	$0a,"UND@",$0b,$9c                           ; $1b44e
		dc.b	"SIND@BEIDE@ERSTE<",$9c                      ; $1b455
		dc.b	"GIB@DIR@M_HE:",$0c,$9b                      ; $1b467
; German message 9: "IHR SEID ALLE / GLEICH GUT, / WEITERSPIELEN !"
MsgDE09:
		dc.b	"IHR@SEID@ALLE",$9c                          ; $1b476
		dc.b	"GLEICH@GUT:",$9c                            ; $1b484
		dc.b	"WEITERSPIELEN@;",$9b                        ; $1b490
; German message 10: "<1st>IST BESTER / <2nd>IST ZWEITER / <3rd>IST LETZTER"
MsgDE10:
		dc.b	$0a,"IST@BESTER",$9c                         ; $1b4a0
		dc.b	$0b,"IST@ZWEITER",$9c                        ; $1b4ac
		dc.b	$0c,"IST@LETZTER",$9b                        ; $1b4b9
; German message 11: "DRUECKE F3 FUER / MUSIK AN ODER AUS, / F4 FUER EFFEKTE"
MsgDE11:
		dc.b	"DR_CKE@F3@F_R@",$9c                         ; $1b4c6
		dc.b	"MUSIK@AN@ODER@AUS:",$9c                     ; $1b4d5
		dc.b	"F4@F_R@EFFEKTE@",$9b                        ; $1b4e8
; German message 12: "ES WERDEN / SPIELER GESUCHT..!"
MsgDE12:
		dc.b	"ES@WERDEN",$9c                              ; $1b4f8
		dc.b	"SPIELER@GESUCHT<<!",$9b                     ; $1b502
; German message 13: "IK+ / COPYRIGHT 1987 / 8 / ARCHER MACLEAN"
MsgDE13:
		dc.b	$06,"@IK=",$9c                               ; $1b515
		dc.b	"@COPYRIGHT@1987^8",$9c                      ; $1b51b
		dc.b	"@@ARCHER@MACLEAN",$9b                       ; $1b52d
; German message 14: "WARUM SPIELT / NIEMAND....."
MsgDE14:
		dc.b	"WARUM@SPIELT",$9c                           ; $1b53e
		dc.b	"NIEMAND<<<<<",$9b                           ; $1b54b
; German message 15: "UM ANZUFANGEN / DRUECKE TASTE F1 / ODER F2"
MsgDE15:
		dc.b	"UM@ANZUFANGEN",$9c                          ; $1b558
		dc.b	"DR_CKE@TASTE@F1",$9c                        ; $1b566
		dc.b	"ODER@F2@",$9b                               ; $1b576
; German message 16: "<1st>KRIEGT <nn>00 / PUNKTE ALS / ZEITBONUS"
MsgDE16:
		dc.b	$0a,"KRIEGT@",$9d,"00",$9c                   ; $1b57f
		dc.b	"PUNKTE@ALS@",$9c                            ; $1b58b
		dc.b	"ZEITBONUS",$9b                              ; $1b597
; German message 17: "SPIELENDE"
MsgDE17:
		dc.b	$9a,"@@SPIELENDE@",$9b                       ; $1b5a1
; German message 18: "<3rd>KOMNT IN / DIE EHRENHALLE"
MsgDE18:
		dc.b	$0c,"KOMNT@IN",$9c                           ; $1b5af
		dc.b	"DIE@EHRENHALLE",$9c                         ; $1b5b9
		dc.b	$9b                                          ; $1b5c8
; German message 19: "<3rd>WAR NICHT / GUT GENUG FUER DIE / EHRENHALLE"
MsgDE19:
		dc.b	$0c,"WAR@NICHT",$9c                          ; $1b5c9
		dc.b	"GUT@GENUG@F_R@DIE",$9c                      ; $1b5d4
		dc.b	"EHRENHALLE",$9b                             ; $1b5e6
; German message 20: "SPIELER MUSS / UNBEDINGT UEBEN"
MsgDE20:
		dc.b	$01,"SPIELER@MUSS",$9c                       ; $1b5f1
		dc.b	$01,"UNBEDINGT@_BEN",$9c                     ; $1b5ff
		dc.b	$9b                                          ; $1b60f
; German message 21: "UEBERLEBENSBONUS / VON <nn>00 PUNKTEN"
MsgDE21:
		dc.b	"_BERLEBENSBONUS",$9c                        ; $1b610
		dc.b	"VON@",$9a,$9d,"00@@@PUNKTEN",$9b            ; $1b620
; German message 22: "100 PUNKTE FUER / ABGEWEHRTEN BALL"
MsgDE22:
		dc.b	"100@PUNKTE@@F_R",$9c                        ; $1b633
		dc.b	"ABGEWEHRTEN@BALL",$9c                       ; $1b643
		dc.b	$9b                                          ; $1b654
; German message 23: "DRUECKE MAL DIE / B TASTE IN DER / BALL BONUS RUNDE"
MsgDE23:
		dc.b	"DR_CKE@MAL@DIE",$9c                         ; $1b655
		dc.b	"B@TASTE@IN@DER",$9c                         ; $1b664
		dc.b	"BALL@BONUS@RUNDE",$9b                       ; $1b673
; German message 24: "DRUECKE MAL / DIE P TASTE IN / DER PAUSE"
MsgDE24:
		dc.b	"DR_CKE@MAL",$9c                             ; $1b684
		dc.b	"DIE@P@TASTE@IN",$9c                         ; $1b68f
		dc.b	"DER@PAUSE",$9b                              ; $1b69e
; German message 25: "F6 BIS F10 FUER / TEMPO. / F8 IST NORMAL"
MsgDE25:
		dc.b	"@F6@BIS@F10@F_R",$9c                        ; $1b6a8
		dc.b	"@@@@@TEMPO<",$9c                            ; $1b6b8
		dc.b	"@F8@IST@NORMAL",$9b                         ; $1b6c4
; German message 26: "DRUECKE LEERTSATE / UM SPIEL ZU / UNTERBRECHEN"
MsgDE26:
		dc.b	"DR_CKE@LEERTSATE",$9c                       ; $1b6d3
		dc.b	"UM@SPIEL@ZU",$9c                            ; $1b6e4
		dc.b	"UNTERBRECHEN",$9b                           ; $1b6f0
; German message 27: "BIST DU EIN / VERLORENER NINJA.. / SPIELE IK+"
MsgDE27:
		dc.b	"BIST@DU@EIN",$9c                            ; $1b6fd
		dc.b	"VERLORENER@NINJA<<",$9c                     ; $1b709
		dc.b	"SPIELE@IK=",$9b                             ; $1b71c
; German message 28: "DRUECKE S TASTE / FUER DIE SCHATTEN"
MsgDE28:
		dc.b	"DR_CKE@S@TASTE",$9c                         ; $1b727
		dc.b	"F_R@DIE@SCHATTEN",$9b                       ; $1b736
; German message 29: "DRUECKE STERN / TASTE FUER / SONNENUNTERGANG"
MsgDE29:
		dc.b	"DR_CKE@STERN@",$9c                          ; $1b747
		dc.b	"TASTE@F_R@",$9c                             ; $1b755
		dc.b	"SONNENUNTERGANG",$9b                        ; $1b760
; German message 30: "ZUM SPASS, DRUECKE / T TASTE WENN / SPIELER IN RUHE"
MsgDE30:
		dc.b	"ZUM@SPASS:@DR_CKE",$9c                      ; $1b770
		dc.b	"T@TASTE@WENN",$9c                           ; $1b782
		dc.b	"SPIELER@IN@RUHE",$9b                        ; $1b78f
; German message 31: "SITZ NICHT NUR / DA.. VERSUCHS MAL"
MsgDE31:
		dc.b	"SITZ@NICHT@NUR",$9c                         ; $1b79f
		dc.b	"DA<<@",$9a,"VERSUCHS@MAL",$9b               ; $1b7ae
; German message 32: "100 PUNKTE PRO / WEGGEKICKTE BOMBE"
MsgDE32:
		dc.b	"100@PUNKTE@PRO",$9c                         ; $1b7c1
		dc.b	"WEGGEKICKTE@BOMBE",$9b                      ; $1b7d0
; German message 33: ""
MsgDE33:
		dc.b	$9b                                          ; $1b7e2
; German message 34: ""
MsgDE34:
		dc.b	$9b                                          ; $1b7e3
; German message 35: "WOLLT IHR / NICHT SPIELEN...!"
MsgDE35:
		dc.b	"WOLLT@IHR",$9c                              ; $1b7e4
		dc.b	"NICHT@SPIELEN<<<;",$9b                      ; $1b7ee
; German message 36: "WEISS SCHEIDET / WEGEN FAULHEIT AUS"
MsgDE36:
		dc.b	"WEISS@SCHEIDET",$9c                         ; $1b800
		dc.b	"WEGEN@FAULHEIT@AUS",$9b                     ; $1b80f
; German message 37: "ROT SCHEIDET / WEGEN FAULHEIT AUS"
MsgDE37:
		dc.b	"@@ROT@SCHEIDET",$9c                         ; $1b822
		dc.b	"WEGEN@FAULHEIT@AUS",$9b                     ; $1b831
BubbleWidthsGerman:
		dc.b	$12,$12,$12,$0f,$12,$12,$13,$10,$12,$0e,$12,$12,$12,$12,$10,$10	; $1b844
		dc.b	$12,$0d,$0f,$12,$10,$12,$11,$12,$12,$12,$12,$12,$12,$12,$12,$12	; $1b854
		dc.b	$13,$13,$13,$12,$12,$12,$12,$12,$00,$00	; $1b864
MessageTableGerman:
		dc.l	MsgDE00		; $1b86e
		dc.l	MsgDE01		; $1b872
		dc.l	MsgDE02		; $1b876
		dc.l	MsgDE03		; $1b87a
		dc.l	MsgDE04		; $1b87e
		dc.l	MsgDE05		; $1b882
		dc.l	MsgDE06		; $1b886
		dc.l	MsgDE07		; $1b88a
		dc.l	MsgDE08		; $1b88e
		dc.l	MsgDE09		; $1b892
		dc.l	MsgDE10		; $1b896
		dc.l	MsgDE11		; $1b89a
		dc.l	MsgDE12		; $1b89e
		dc.l	MsgDE13		; $1b8a2
		dc.l	MsgDE14		; $1b8a6
		dc.l	MsgDE15		; $1b8aa
		dc.l	MsgDE16		; $1b8ae
		dc.l	MsgDE17		; $1b8b2
		dc.l	MsgDE18		; $1b8b6
		dc.l	MsgDE19		; $1b8ba
		dc.l	MsgDE20		; $1b8be
		dc.l	MsgDE21		; $1b8c2
		dc.l	MsgDE22		; $1b8c6
		dc.l	MsgDE23		; $1b8ca
		dc.l	MsgDE24		; $1b8ce
		dc.l	MsgDE25		; $1b8d2
		dc.l	MsgDE26		; $1b8d6
		dc.l	MsgDE27		; $1b8da
		dc.l	MsgDE28		; $1b8de
		dc.l	MsgDE29		; $1b8e2
		dc.l	MsgDE30		; $1b8e6
		dc.l	MsgDE31		; $1b8ea
		dc.l	MsgDE32		; $1b8ee
		dc.l	MsgDE33		; $1b8f2
		dc.l	MsgDE34		; $1b8f6
		dc.l	MsgDE35		; $1b8fa
		dc.l	MsgDE36		; $1b8fe
		dc.l	MsgDE37		; $1b902
		dc.l	MsgDE31		; $1b906
		dc.l	MsgDE31		; $1b90a
		dc.l	MsgDE31		; $1b90e
		dc.l	MsgDE31		; $1b912
; German code message 0: "ALLE SPIELER IN DEMO. KEINE FARBEN"
CodeMsgDE00:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $1b916
		dc.b	"  ALLE SPIELER IN DEMO<  KEINE FARBEN",$9b  ; $1b91f
; German code message 1: "GUERTEL VON WEISS = <white's belt>"
CodeMsgDE01:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $1b945
		dc.b	$07,"G_RTEL VON WEISS [ ",$9f,$9b            ; $1b94e
; German code message 2: "GUERTEL VON ROT = <red's belt>"
CodeMsgDE02:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $1b964
		dc.b	$08,"G_RTEL VON ROT [ ",$a0,$9b              ; $1b96d
; German code message 3: "WEISS = <white's belt> ROT = <red's belt>"
CodeMsgDE03:
		dc.b	$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c,$9c          ; $1b981
		dc.b	" WEISS [ ",$9f,"        ROT [ ",$a0,$9b     ; $1b98a
CodeMessagesGerman:
		dc.l	CodeMsgDE00		; $1b9a4
		dc.l	CodeMsgDE01		; $1b9a8
		dc.l	CodeMsgDE02		; $1b9ac
		dc.l	CodeMsgDE03		; $1b9b0
		dc.l	CodeMsg04		; $1b9b4
		dc.l	CodeMsg05		; $1b9b8
		dc.l	CodeMsg05		; $1b9bc
		dc.l	CodeMsg07		; $1b9c0
		dc.l	CodeMsg08		; $1b9c4
		dc.l	CodeMsg09		; $1b9c8
		dc.l	CodeMsg10		; $1b9cc
		dc.l	CodeMsg11		; $1b9d0
		dc.l	CodeMsg12		; $1b9d4
		dc.l	CodeMsg13		; $1b9d8
		dc.l	CodeMsg14		; $1b9dc
		dc.l	CodeMsg15		; $1b9e0
		dc.l	CodeMsg16		; $1b9e4
		dc.l	CodeMsg17		; $1b9e8
		dc.l	CodeMsg18		; $1b9ec
		dc.l	CodeMsg19		; $1b9f0
		dc.l	CodeMsg20		; $1b9f4
		dc.l	CodeMsg21		; $1b9f8
		dc.l	CodeMsg22		; $1b9fc
		dc.l	CodeMsg23		; $1ba00
		dc.b	$06,$04,$05,$00,$06,$0a	; $1ba04
PlayerNamesGerman:
		dc.b	"WEISS@ROT@BLAU@",$06,$05,$01                ; $1ba0a
TextTimeGerman:
		dc.b	"ZEIT=",$00                                  ; $1ba1c
HofHeaderGerman:
		dc.b	"POS@@NAME@@@G_RTEL@@@SCORE@@"               ; $1ba22
BeltNamesGerman:
		dc.b	"WEISS<<1WEISS<<2WEISS<<3GELB<<<1"           ; $1ba3e
		dc.b	"GELB<<<2GELB<<<3GR_N<<<1GR_N<<<2"           ; $1ba5e
		dc.b	"GR_N<<<3VIOLETT1VIOLETT2VIOLETT3"           ; $1ba7e
		dc.b	"BRAUN<<1BRAUN<<2BRAUN<<3SCHWARZ1"           ; $1ba9e
		dc.b	"SCHWARZ2SCHWARZ3SCHWARZ4SCHWARZ5"           ; $1babe
		dc.b	"SCHWARZ6SCHWARZ7SCHWARZ8MEGAHERO"           ; $1bade
