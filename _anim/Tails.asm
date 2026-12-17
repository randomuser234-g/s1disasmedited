; ---------------------------------------------------------------------------
; Animation script - Tails
; ---------------------------------------------------------------------------
Ani_Tails:

	dc.w TlsAni_Walk-Ani_Tails
	dc.w TlsAni_Run-Ani_Tails
	dc.w TlsAni_Roll-Ani_Tails
	dc.w TlsAni_Roll2-Ani_Tails
	dc.w TlsAni_Push-Ani_Tails
	dc.w TlsAni_Wait-Ani_Tails
	dc.w TlsAni_Balance-Ani_Tails
	dc.w TlsAni_LookUp-Ani_Tails
	dc.w TlsAni_Duck-Ani_Tails
	dc.w TlsAni_Warp1-Ani_Tails
	dc.w TlsAni_Warp2-Ani_Tails
	dc.w TlsAni_Warp3-Ani_Tails
	dc.w TlsAni_Warp4-Ani_Tails
	dc.w TlsAni_Stop-Ani_Tails
	dc.w TlsAni_Float1-Ani_Tails
	dc.w TlsAni_Float2-Ani_Tails
	dc.w TlsAni_Spring-Ani_Tails
	dc.w TlsAni_Hang-Ani_Tails
	dc.w TlsAni_Leap1-Ani_Tails
	dc.w TlsAni_Leap2-Ani_Tails
	dc.w TlsAni_Surf-Ani_Tails
	dc.w TlsAni_GetAir-Ani_Tails
	dc.w TlsAni_Burnt-Ani_Tails
	dc.w TlsAni_Drown-Ani_Tails
	dc.w TlsAni_Death-Ani_Tails
	dc.w TlsAni_Shrink-Ani_Tails
	dc.w TlsAni_Hurt-Ani_Tails
	dc.w TlsAni_WaterSlide-Ani_Tails
	dc.w TlsAni_Null-Ani_Tails
	dc.w TlsAni_Float3-Ani_Tails
	dc.w TlsAni_Float4-Ani_Tails
	dc.w TlsAni_SpinDash-Ani_Tails
	dc.w TlsAni_RunFast-Ani_Tails
	dc.w TlsAni_Fly-Ani_Tails
	dc.w TlsAni_Transform-Ani_Tails
	dc.w TlsAni_Glide-Ani_Tails
	dc.w TlsAni_FallFromGlide-Ani_Tails
	dc.w TlsAni_HangFromTails-Ani_Tails
	dc.w TlsAni_LandFromGlide-Ani_Tails
	dc.w TlsAni_Carry-Ani_Tails
	dc.w TlsAni_CarryUp-Ani_Tails	
	dc.w TlsAni_FlyTired-Ani_Tails
	dc.w TlsAni_CarryTired-Ani_Tails
	dc.w TlsAni_Swim-Ani_Tails
	dc.w TlsAni_SwimUp-Ani_Tails
	dc.w TlsAni_SwimCarry-Ani_Tails
	dc.w TlsAni_SwimTired-Ani_Tails
	dc.w TlsAni_DropDash-Ani_Tails
	dc.w TlsAni_Victory-Ani_Tails

TlsAni_Walk:	dc.b $FF, $10, $11,$12, $13, $14, $15, $E, $F, afEnd
		even
TlsAni_Run:	dc.b $FF,  $2E,  $2F,  $30,  $31, afEnd,  afEnd, afEnd,     afEnd, afEnd
		even
TlsAni_Roll:	dc.b $FE,  $48,  $47,  $46,     afEnd, afEnd
		even
TlsAni_Roll2:	dc.b $FE,  $48,  $47,  $46, afEnd
		even
TlsAni_Push:	dc.b $FD,  $63,  $64,  $65,  $66,     afEnd,     afEnd, afEnd
		even
TlsAni_Wait:	dc.b   7,  1,  1,  1,  1,  1,  1,  1,  1,  1,  1,  3,  2,  1,  1,  1
		dc.b   1,  1,  1,  1,  1,  3,  2,  1,  1,  1,  1,  1,  1,  1,  1,  1
		dc.b   5,  5,  5,  5,  5,  5,  5,  5,  5,  5,  5,  5,  5,  5,  5,  5
		dc.b   6,  7,  8,  7,  8,  7,  8,  7,  8,  7,  8,  6,afBack,$1C
		even
TlsAni_Balance:	dc.b   9,$69,$69,$6A,$6A,$69,$69,$6A,$6A,$69,$69,$6A,$6A,$69,$69,$6A
		dc.b $6A,$69,$69,$6A,$6A,$69,$6A,afEnd
		even
TlsAni_LookUp:	dc.b $3F, $4, afEnd
		even
TlsAni_Duck:	dc.b $3F, $5B, afEnd
		even
TlsAni_Warp1:	dc.b $3F, $00, afEnd
		even
TlsAni_Warp2:	dc.b $3F, $00, afEnd
		even
TlsAni_Warp3:	dc.b $3F, $00, afEnd
		even
TlsAni_Warp4:	dc.b $3F, $00, afEnd
		even
TlsAni_Stop:	dc.b 7,	$67, $68, afEnd
		even
TlsAni_Float1:	dc.b 7,	$6E, $73, afEnd
		even
TlsAni_Float2:	dc.b 7,	$6E, $6F, $70, $71, $72, afEnd
		even
TlsAni_Spring:	dc.b 3,$59,$5A,$59,$5A,$59,$5A,$59,$5A,$59,$5A,$59,$5A, afChange, id_Walk
		even
TlsAni_Hang:	dc.b 4,	$6C, $6D, afEnd
		even
TlsAni_Leap1:	dc.b $F, $00, $00,	afBack, 1
		even
TlsAni_Leap2:	dc.b $F, $00, $00, afBack, 1
		even
TlsAni_Surf:	dc.b $3F, $00, afEnd
		even
TlsAni_GetAir:	dc.b $B, $74, $74, $12, $13, afChange, id_Walk
		even
TlsAni_Burnt:	dc.b $20, $5D, afEnd
		even
TlsAni_Drown:	dc.b $2F, $5D, afEnd
		even
TlsAni_Death:	dc.b 3,	$5D, afEnd
		even
TlsAni_Shrink:	dc.b 3,	$00, fr_Null, afBack, 1
		even
TlsAni_Hurt:	dc.b 3,	$5C, afEnd
		even
TlsAni_WaterSlide:
		dc.b 7, $5C, $6B, afEnd
		even
TlsAni_Null:	dc.b $77, fr_Null, afChange, id_Walk
		even
TlsAni_Float3:	dc.b 3,	$6E, $6F, $70, $71, $72, $73, afEnd
		even
TlsAni_Float4:	dc.b 3,	$6E, afChange, id_Walk
		even
TlsAni_SpinDash: dc.b 0, $60, $61, $62, afEnd
		 even
TlsAni_RunFast	dc.b $FF,$3E,$3F,afEnd
		dc.b afEnd,afEnd,afEnd,afEnd,afEnd,afEnd
TlsAni_Fly: dc.b 1, $5E, $5F, afEnd,afEnd,afEnd, afEnd
		 even
TlsAni_Transform:	dc.b    2, $8B, $8B, $8C, $8D, $8C, $8D, $8C, $8D, $8C, $8D, $8C, $8D, afChange,   id_Walk
		even
TlsAni_Glide: dc.b 0, $5E, $5F, afEnd
		 even
TlsAni_FallFromGlide: dc.b 0, $59, $59, afBack,1
		 even
TlsAni_HangFromTails:
		dc.b $13,$85,$86,$FF
		even
TlsAni_LandFromGlide:dc.b  $F,$5B,afChange,  id_Walk
	even
TlsAni_Carry: dc.b 1, $90, afEnd, afEnd, afEnd,afEnd, afEnd
		 even
TlsAni_CarryUp: dc.b 1, $91, afEnd, afEnd,afEnd,afEnd,afEnd, afEnd
		 even
TlsAni_FlyTired: dc.b $B, $92, $93, afEnd, afEnd, afEnd, afEnd
		 even
TlsAni_CarryTired: dc.b $B, $94, $95, afEnd, afEnd, afEnd, afEnd
		 even
TlsAni_Swim: dc.b 7, $96, $97, $98, $99, $9A, afEnd
		 even
TlsAni_SwimUp: dc.b 3, $96, $97, $98, $99, $9A, afEnd
		 even
TlsAni_SwimCarry: dc.b 4, $9B, $9C, afEnd, afEnd, afEnd, afEnd
		 even
TlsAni_SwimTired: dc.b $B, $9D, $9E, $9F, afEnd, afEnd, afEnd
		 even
TlsAni_DropDash:	dc.b 7,  $46,  $46,  $46,     afEnd, afEnd
		even
TlsAni_Victory:	dc.b   $D, 5, 5, $A0,  $A1,  afBack, 1
		even