; ---------------------------------------------------------------------------
; Animation script - Knuckles
; ---------------------------------------------------------------------------
Ani_Knuckles:

	dc.w KnucklesAni_Walk-Ani_Knuckles
	dc.w KnucklesAni_Run-Ani_Knuckles
	dc.w KnucklesAni_Roll-Ani_Knuckles
	dc.w KnucklesAni_Roll2-Ani_Knuckles
	dc.w KnucklesAni_Push-Ani_Knuckles
	dc.w KnucklesAni_Wait-Ani_Knuckles
	dc.w KnucklesAni_Balance-Ani_Knuckles
	dc.w KnucklesAni_LookUp-Ani_Knuckles
	dc.w KnucklesAni_Duck-Ani_Knuckles
	dc.w KnucklesAni_Warp1-Ani_Knuckles
	dc.w KnucklesAni_Warp2-Ani_Knuckles
	dc.w KnucklesAni_Warp3-Ani_Knuckles
	dc.w KnucklesAni_Warp4-Ani_Knuckles
	dc.w KnucklesAni_Stop-Ani_Knuckles
	dc.w KnucklesAni_Float1-Ani_Knuckles
	dc.w KnucklesAni_Float2-Ani_Knuckles
	dc.w KnucklesAni_Spring-Ani_Knuckles
	dc.w KnucklesAni_Hang-Ani_Knuckles
	dc.w KnucklesAni_Leap1-Ani_Knuckles
	dc.w KnucklesAni_Leap2-Ani_Knuckles
	dc.w KnucklesAni_Surf-Ani_Knuckles
	dc.w KnucklesAni_GetAir-Ani_Knuckles
	dc.w KnucklesAni_Burnt-Ani_Knuckles
	dc.w KnucklesAni_Drown-Ani_Knuckles
	dc.w KnucklesAni_Death-Ani_Knuckles
	dc.w KnucklesAni_Shrink-Ani_Knuckles
	dc.w KnucklesAni_Hurt-Ani_Knuckles
	dc.w KnucklesAni_WaterSlide-Ani_Knuckles
	dc.w KnucklesAni_Null-Ani_Knuckles
	dc.w KnucklesAni_Float3-Ani_Knuckles
	dc.w KnucklesAni_Float4-Ani_Knuckles
	dc.w KnucklesAni_SpinDash-Ani_Knuckles
	dc.w KnucklesAni_RunFast-Ani_Knuckles
	dc.w KnucklesAni_Fly-Ani_Knuckles
	dc.w KnucklesAni_Transform-Ani_Knuckles
	dc.w KnucklesAni_Glide-Ani_Knuckles
	dc.w KnucklesAni_FallFromGlide-Ani_Knuckles
	dc.w KnucklesAni_HangFromTails-Ani_Knuckles
	dc.w KnucklesAni_LandFromGlide-Ani_Knuckles
	dc.w KnucklesAni_Carry-Ani_Knuckles
	dc.w KnucklesAni_CarryUp-Ani_Knuckles	
	dc.w KnucklesAni_FlyTired-Ani_Knuckles
	dc.w KnucklesAni_CarryTired-Ani_Knuckles
	dc.w KnucklesAni_Swim-Ani_Knuckles
	dc.w KnucklesAni_SwimUp-Ani_Knuckles
	dc.w KnucklesAni_SwimCarry-Ani_Knuckles
	dc.w KnucklesAni_SwimTired-Ani_Knuckles
	dc.w KnucklesAni_DropDash-Ani_Knuckles
	dc.w KnucklesAni_Victory-Ani_Knuckles

KnucklesAni_Walk:	dc.b $FF,  7,	8,  1,	2,  3,	4,  5,	6, afEnd
		even
KnucklesAni_Run:	dc.b $FF,  $21,  $22,  $23,  $24, afEnd, afEnd, afEnd, afEnd, afEnd
		even
KnucklesAni_Roll:	dc.b $FE,  $96,  $97,  $98,  $99,  $9A,     afEnd, afEnd
		even
KnucklesAni_Roll2:	dc.b $FE,  $96,  $97,  $9A,  $98,  $99,  $9A, afEnd
		even
KnucklesAni_Push:	dc.b  $FD,$CE,$CF,$D0,$D1, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_Wait:	dc.b    5, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56
		dc.b  $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56
		dc.b  $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $56, $D2, $D2, $D2, $D3, $D3, $D3, $D2, $D2, $D2
		dc.b  $D3, $D3, $D3, $D2, $D2, $D2, $D3, $D3, $D3, $D2, $D2, $D2, $D3, $D3, $D3, $D2, $D2, $D2, $D3, $D3
		dc.b  $D3, $D2, $D2, $D2, $D3, $D3, $D3, $D2, $D2, $D2, $D3, $D3, $D3, $D2, $D2, $D2, $D3, $D3, $D3, $D2
		dc.b  $D2, $D2, $D3, $D3, $D3, $D4, $D4, $D4, $D4, $D4, $D7, $D8, $D9, $DA, $DB, $D8, $D9, $DA, $DB, $D8
		dc.b  $D9, $DA, $DB, $D8, $D9, $DA, $DB, $D8, $D9, $DA, $DB, $D8, $D9, $DA, $DB, $D8, $D9, $DA, $DB, $D8
		dc.b  $D9, $DA, $DB, $DC, $DD, $DC, $DD, $DE, $DE, $D8, $D7, $FF
		even
KnucklesAni_Balance:	dc.b   3,$9F,$9F,$A0,$A0,$A1,$A1,$A2,$A2,$A3,$A3,$A4,$A4; 0	; ...
		dc.b $A5,$A5,$A5,$A5,$A5,$A5,$A5,$A5,$A5,$A5,$A5,$A5,$A5; 13
		dc.b $A5,$A5,$A6,$A6,$A6,$A7,$A7,$A7,$A8,$A8,$A9,$A9,$AA; 26
		dc.b $AA,$FE,  6		  ; 39
		even
KnucklesAni_LookUp:	dc.b    5, $D5, $D6, afBack,   1
		even
KnucklesAni_Duck:	dc.b    5, $9B, $9C, afBack,   1
		even
KnucklesAni_Warp1:	dc.b $3F, 0, afEnd
		even
KnucklesAni_Warp2:	dc.b $3F, 0, afEnd
		even
KnucklesAni_Warp3:	dc.b $3F, 0, afEnd
		even
KnucklesAni_Warp4:	dc.b $3F, 0, afEnd
		even
KnucklesAni_Stop:	dc.b 3,$9D,$9E,$9F,$A0, afChange, id_Walk
		even
KnucklesAni_Float1:dc.b	 7,$C0,$FF		    ; 0	; ...
		even
KnucklesAni_Float2:dc.b	  5,$C0,$C1,$C2,$C3,$C4,$C5,$C6,$C7,$C8,$C9,afEnd
		even
KnucklesAni_Spring:	dc.b $2F, $8E, afChange, id_Walk
		even
KnucklesAni_Hang:	dc.b 4,	$AE, $AF, afEnd
		even
KnucklesAni_Leap1:	dc.b $F, fr_Leap1, fr_Leap1, fr_Leap1,	afBack, 1
		even
KnucklesAni_Leap2:	dc.b 	5,$B1,$B2,$B2,$B2,$B3,$B4,$FE,	1,  7,$B1,$B3,$B3; 0 ; ...
		even
KnucklesAni_Surf:	dc.b $3F, fr_Surf, afEnd
		even
KnucklesAni_GetAir:	dc.b  $B,$B0,$B0,  3,  4, afChange, id_Walk
		even
KnucklesAni_Burnt:	dc.b $20, $AC, afEnd
		even
KnucklesAni_Drown:	dc.b $2F, $AD, afEnd
		even
KnucklesAni_Death:	dc.b 3,	$AB, afEnd
		even
KnucklesAni_Shrink:	dc.b 3,	0,0, 0, 0, 0, fr_Null, afBack, 1
		even
KnucklesAni_Hurt:	dc.b 3,	$8D, afEnd
		even
KnucklesAni_WaterSlide:
		dc.b   9,$8C,afEnd,afEnd
		even
KnucklesAni_Null:	dc.b $77, fr_Null, afChange, id_Walk
		even
KnucklesAni_Float3:	dc.b	5,$C0,$C1,$C2,$C3,$C4,$C5,$C6,$C7,$C8,$C9,afEnd
		even
KnucklesAni_Float4:dc.b  $F,$CD,afChange,  id_Walk
		even
KnucklesAni_SpinDash: dc.b 0, $86, $87, $86, $88, $86, $89
		 dc.b $86, $8A, $86, $8B, afEnd
		 even
KnucklesAni_RunFast	dc.b $FF,  $21,  $22,  $23,  $24, afEnd, afEnd, afEnd, afEnd, afEnd
KnucklesAni_Fly:
		dc.b 7, $C0, $C0, afEnd
		even
KnucklesAni_Transform:
		dc.b   2,$EB,$EB,$EC,$ED,$EC,$ED,$EC,$ED,$EC,$ED,$EC,$ED;	0 ; ...
		dc.b 	afChange,  id_Walk		  ; 13
		even
KnucklesAni_Glide:	dc.b $1F,$C0,$FF
	even
KnucklesAni_FallFromGlide:	dc.b   7,$CA,$CB,afBack,	 1
	even
KnucklesAni_HangFromTails:	
	dc.b  $13, $91, $90, $90, $90, $90, $90, $90, $92, $92, $92, $92, $92, $92, $91, $91, afEnd
	even
KnucklesAni_LandFromGlide:dc.b  $F,$9C,afChange,  id_Walk
	even
KnucklesAni_Carry:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_CarryUp:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_FlyTired:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_CarryTired:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_Swim:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_SwimUp:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_SwimCarry:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_SwimTired:	dc.b 7, $C0, $C0, afEnd,afEnd,afEnd,afEnd,afEnd
		even
KnucklesAni_DropDash:	dc.b 7,  $9A,  $9A,  $9A,  $9A,  $9A, afEnd, afEnd
		even
KnucklesAni_Victory:	dc.b   5,$B1,$B2,$B2,$B2,$B3,$B4,$FE,  1,  7,$B1,$B3,$B3
			dc.b $B3,$B3,$B3,$B3,$B2,$B3,$B4,$B3,$FE,  4
		even

