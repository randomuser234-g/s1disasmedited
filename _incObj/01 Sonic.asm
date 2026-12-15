; ---------------------------------------------------------------------------
; Object 01 - Sonic
; ---------------------------------------------------------------------------
son_maxspeed:		equ	$600				; Sonic's max speed
son_acceleration:	equ	$C				; Sonic's acceleration
son_deceleration:	equ	$80				; Sonic's deceleration
son_jumpspeed:		equ	$680				; Sonic's jump speed
; ---------------------------------------------------------------------------
; Obj01:
SonicPlayer:
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.s	Sonic_Normal	;if not, don't do debug mode	
		tst.w	(v_debuguse).w	; is debug mode being used?
		beq.s	Sonic_Normal	; if not, branch
		jmp	(DebugMode).l
; ===========================================================================

; Obj01_Normal:
Sonic_Normal:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Sonic_Index(pc,d0.w),d1
		jmp	Sonic_Index(pc,d1.w)
; ===========================================================================
; Obj01_Index:
Sonic_Index:	dc.w Sonic_Main-Sonic_Index
		dc.w Sonic_Control-Sonic_Index
		dc.w Sonic_Hurt-Sonic_Index
		dc.w Sonic_Death-Sonic_Index
		dc.w Sonic_ResetLevel-Sonic_Index
	if FixBugs
		; Fix drowning bugs
		; https://info.sonicretro.org/SCHG_How-to:Correct_Drowning_Bugs_in_Sonic_1
		dc.w Sonic_Drowned-Sonic_Index
	endif
; ===========================================================================

; Obj01_Main:
Sonic_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.b	#$13,obHeight(a0)
		move.b	#9,obWidth(a0)
		move.l	#Map_Sonic,obMap(a0)
		move.w	#make_art_tile(ArtTile_Sonic,0,0),obGfx(a0)
		cmpa.w	#v_player,a0			;is player 1?
		beq.s	.sonicgfxdecided			;if yes, branch
		move.w	#make_art_tile(ArtTile_Tails,0,0),obGfx(a0)	;move sonic into p2 spot
.sonicgfxdecided:
		move.b	#2,obPriority(a0)
		move.b	#$18,obActWid(a0)
		move.b	#4,obRender(a0)
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	Sonic_Control	;if not, don't set speed
		bsr.w	Sonic_SetSpeed	;check for all speed states, set speed accordingly
		;move.w	#son_speedmax,(v_sonspeedmax).w ; Sonic's top speed
		;move.w	#son_acceleration,(v_sonspeedacc).w ; Sonic's acceleration
		;move.w	#son_deceleration,(v_sonspeeddec).w ; Sonic's deceleration

; Obj01_Control:
Sonic_Control:	; Routine 2
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	.player2	;if not, player 2 controls

		bsr.w	Sonic_PanCamera		; Run extended camera panning calculations
		tst.w	(f_debugmode).w	; is debug cheat enabled?
		beq.s	.nodebug	; if not, branch
		btst	#bitB,(v_jpadpress1).w ; is button B pressed?
		beq.s	.nodebug	; if not, branch
		move.w	#1,(v_debuguse).w ; change Sonic into a ring/item
		clr.b	(f_lockctrl).w
		rts
; ===========================================================================
.player2:
		tst.b	(f_lockctrlp2).w	; are controls locked?
		bne.s	.noplayermove	; if yes, branch
		move.w	(v_jpadhold1p2).w,(v_jpadhold2).w ; enable joypad control
.noplayermove:
		;bug, when 2P sonic present, demos desync with player 1, gameplay mostly fine
		;end of act and ending can bug too, ending doesn't encounter it due to p2 stopping early,
		;end of act only bugs when going to Special stage
		bsr.w	TailsCPU_Control
		bra.s	.p2checkiflocked
.nodebug:
		tst.b	(f_lockctrl).w	; are controls locked?
		bne.s	.ignorecontrols	; if yes, branch
		move.w	(v_jpadhold1).w,(v_jpadhold2).w ; enable joypad control

.ignorecontrols:
		btst	#0,(f_playerctrl).w ; are controls locked?
		beq.s	.controlsnotlocked	;if not, branch
		move.b	#0,double_jump_flag(a0)	;remove doublejump
		bra.s	.ignoremodes		;then ignore modes
.p2checkiflocked:
		btst	#0,(f_playerctrl2).w ; are controls locked?
		beq.s	.controlsnotlocked	;if not, branch
		move.b	#0,double_jump_flag(a0)	;remove doublejump
		bra.s	.ignoremodes		;then ignore modes
.controlsnotlocked:
		moveq	#0,d0
		move.b	obStatus(a0),d0
		andi.w	#6,d0
		move.w	Sonic_Modes(pc,d0.w),d1
		jsr	Sonic_Modes(pc,d1.w)

.ignoremodes:
		bsr.s	Sonic_Display
		bsr.w	Sonic_Super
		bsr.w	Sonic_RecordPosition
		bsr.w	Sonic_Water
		move.b	(v_anglebuffer).w,angleright(a0)
		move.b	(v_anglebuffer2).w,angleleft(a0)
		cmpa.w	#v_player,a0	
		bne.s	.player2chkwtunnel
		btst	#0,(f_wtunnelmode).w			;was tst.b
		beq.s	.nowindtunnel
		bra.s	.windtunnelhit
.player2chkwtunnel:
		btst	#1,(f_wtunnelmode).w			;was tst.b
		beq.s	.nowindtunnel
.windtunnelhit:
		tst.b	obAnim(a0)
		bne.s	.nowindtunnel
		move.b	obPrevAni(a0),obAnim(a0)

.nowindtunnel:
		bsr.w	Sonic_Animate
		cmpa.w	#v_player,a0	
		bne.s	.player2chkctrl
		tst.b	(f_playerctrl).w
		bmi.s	.ignoreobjcoll
		bra.s	.reacttoitem
.player2chkctrl:
		tst.b	(f_playerctrl2).w
		bmi.s	.ignoreobjcoll
.reacttoitem
		jsr	(ReactToItem).l

.ignoreobjcoll:

		bsr.w	Sonic_Loops
		bsr.w	Sonic_LoadGfx
		rts
; ===========================================================================
; Obj01_Modes:
Sonic_Modes:	dc.w Sonic_MdNormal-Sonic_Modes
		dc.w Sonic_MdJump-Sonic_Modes
		dc.w Sonic_MdRoll-Sonic_Modes
		dc.w Sonic_MdJump2-Sonic_Modes
; ---------------------------------------------------------------------------
; Music to play after invincibility wears off
; ---------------------------------------------------------------------------
MusicList2:
		dc.b bgm_GHZ
		dc.b bgm_LZ
		dc.b bgm_MZ
		dc.b bgm_SLZ
		dc.b bgm_SYZ
		dc.b bgm_SBZ
		zonewarning MusicList2,1
		; The ending doesn't usually have an entry, FZ music is used
		dc.b bgm_FZ	; Ending
		even

; ---------------------------------------------------------------------------
; Subroutine to display Sonic and set music
; ---------------------------------------------------------------------------

Sonic_Display:
		move.w	flashtime(a0),d0
		beq.s	.display
		subq.w	#1,flashtime(a0)
		lsr.w	#3,d0
		bcc.s	.chkinvincible

.display:
		jsr	(DisplaySprite).l

.chkinvincible:
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	.exit	;if not, don't do this

		tst.b	(v_invinc).w	; does Sonic have invincibility?
		beq.s	.chkshoes	; if not, branch
		tst.w	invtime(a0)	; check time remaining for invinciblity
		beq.s	.chkshoes	; if no time remains, branch
		subq.w	#1,invtime(a0)	; subtract 1 from time
		bne.s	.chkshoes
		tst.b	(f_lockscreen).w
		bne.s	.removeinvincible
		cmpi.w	#$C,(v_air).w
		blo.s	.removeinvincible
		moveq	#0,d0
		move.b	(v_zone).w,d0
		cmpi.w	#(id_LZ<<8)+3,(v_zone).w ; check if level is SBZ3
		bne.s	.music
		moveq	#5,d0		; play SBZ music

.music:
		lea	(MusicList2).l,a1
		move.b	(a1,d0.w),d0
		jsr	(QueueSound1).l	; play normal music

.removeinvincible:
		move.b	#0,(v_invinc).w ; cancel invincibility

.chkshoes:
		tst.b	(v_shoes).w	; does Sonic have speed shoes?
		beq.s	.exit		; if not, branch
		tst.w	shoetime(a0)	; check time remaining
		beq.s	.exit
		tst.b	(v_super).w	; is Sonic already Super?
		bne.s	.chkshoescont		; if yes, branch
		subq.w	#1,shoetime(a0)	; subtract 1 from time
		bne.s	.exit
		btst	#6,obStatus(a0)	;is Sonic underwater?
		beq.s	.normalshoes	;if not, then normal shoes speed restored
	.normalshoeswater:
		move.w	#son_maxspeed/2,(v_sonspeedmax).w ; change Sonic's top speed
		move.w	#son_acceleration/2,(v_sonspeedacc).w ; change Sonic's acceleration
		move.w	#son_deceleration/2,(v_sonspeeddec).w ; change Sonic's deceleration
		bra.s	.chkshoescont
	.normalshoes:
		move.w	#son_maxspeed,(v_sonspeedmax).w ; restore Sonic's speed
		move.w	#son_acceleration,(v_sonspeedacc).w ; restore Sonic's acceleration
		move.w	#son_deceleration,(v_sonspeeddec).w ; restore Sonic's deceleration
	.chkshoescont:
		move.b	#0,(v_shoes).w	; cancel speed shoes
		move.w	#0,(v_player+shoetime).w	;remove time limit for the power-up
		move.w	#bgm_Slowdown,d0
		jmp	(QueueSound1).l	; run music at normal speed

.exit:
		rts

; ---------------------------------------------------------------------------
; Subroutine to record Sonic's previous positions for invincibility stars
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Sonic_RecordPos:
Sonic_RecordPosition:
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	.dontrecord	;if not, do not record player position
		move.w	(v_trackpos).w,d0
		lea	(v_tracksonic).w,a1
		lea	(a1,d0.w),a1
		move.w	obX(a0),(a1)+
		move.w	obY(a0),(a1)+
		addq.b	#4,(v_trackbyte).w	;downwards is from sonic 2/3
		lea	(v_trackstatsonic).w,a1
		lea	(a1,d0.w),a1
		move.w	(v_jpadhold2).w,(a1)+
		move.b	obStatus(a0),(a1)+ ; Copies `status` AND the byte after it...
		move.b	obGfx(a0),(a1)+
.dontrecord:
		rts
; End of function Sonic_RecordPosition

; ---------------------------------------------------------------------------
; Subroutine for Sonic when he's underwater
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_Water:
		cmpi.b	#1,(f_water).w	; is there water?
		beq.s	.islabyrinth	; if yes, branch

.exit:
		rts
; ===========================================================================

; Obj01_InWater:
.islabyrinth:
		move.w	(v_waterpos1).w,d0
		cmp.w	obY(a0),d0	; is Sonic above the water?
		bge.s	.abovewater	; if yes, branch
		bset	#6,obStatus(a0)
		bne.s	.exit

		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	.skipspeedslow	;if not, don't set speed

		bsr.w	ResumeMusic
		move.b	#id_DrownCount,(v_sonicbubbles).w ; load bubbles object from Sonic's mouth
		move.b	#$81,(v_sonicbubbles+obSubtype).w
		tst.b	(v_super).w	; is Sonic Super?
		bne.s	.skipspeedslow		; if yes, branch
		tst.b	(v_shoes).w	; does Sonic have speed shoes?
		bne.s	.skipspeedslow		; if yes, branch
		move.w	#son_maxspeed/2,(v_sonspeedmax).w ; change Sonic's top speed
		move.w	#son_acceleration/2,(v_sonspeedacc).w ; change Sonic's acceleration
		move.w	#son_deceleration/2,(v_sonspeeddec).w ; change Sonic's deceleration
	.skipspeedslow:
		asr	obVelX(a0)
		asr	obVelY(a0)
		asr	obVelY(a0)	; slow Sonic
		beq.s	.exit		; branch if Sonic stops moving
		move.b	#id_Splash,(v_splash).w ; load splash object
		move.w	#sfx_Splash,d0
		jmp	(QueueSound2).l	 ; play splash sound
; ===========================================================================

; Obj01_OutWater:
.abovewater:
		bclr	#6,obStatus(a0)
		beq.s	.exit

		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	.exitwatercont	;if not, don't set speed

		bsr.w	ResumeMusic
		tst.b	(v_super).w	; is Sonic Super?
		bne.s	.speedshoesexitwater		; if yes, branch
		tst.b	(v_shoes).w	; does Sonic have speed shoes?
		bne.s	.speedshoesexitwater		; if yes, branch
		move.w	#son_maxspeed,(v_sonspeedmax).w ; restore Sonic's speed
		move.w	#son_acceleration,(v_sonspeedacc).w ; restore Sonic's acceleration
		move.w	#son_deceleration,(v_sonspeeddec).w ; restore Sonic's deceleration
		bra.s	.exitwatercont
	.speedshoesexitwater:
		nop
	.exitwatercont:
		asl	obVelY(a0)
		beq.w	.exit
		move.b	#id_Splash,(v_splash).w ; load splash object
		cmpi.w	#-$1000,obVelY(a0)
		bgt.s	.belowmaxspeed
		move.w	#-$1000,obVelY(a0) ; set maximum speed on leaving water

.belowmaxspeed:
		move.w	#sfx_Splash,d0
		jmp	(QueueSound2).l	 ; play splash sound
; End of function Sonic_Water

; ===========================================================================
; ---------------------------------------------------------------------------
; Modes for controlling Sonic
; ---------------------------------------------------------------------------

; Obj01_MdNormal:
Sonic_MdNormal:
		;bsr.w	TailsHeight
		bsr.w	Sonic_SwitchToPartner
		bsr.w	Sonic_Peelout
		bsr.w	Sonic_SpinDash
		bsr.w	Sonic_Jump
		bsr.w	Sonic_SlopeResist
		bsr.w	Sonic_Move
		bsr.w	Sonic_Roll
		bsr.w	Sonic_LevelBound
		jsr	(SpeedToPos).l
		bsr.w	Sonic_AnglePos
		bsr.w	Sonic_SlopeRepel
		rts
; ===========================================================================

; Obj01_MdJump:
Sonic_MdJump:
		bsr.w	Sonic_JumpHeight
		bsr.w	Sonic_JumpDirection
		bsr.w	Sonic_LevelBound
		jsr	(ObjectFall).l
		btst	#6,obStatus(a0)
		beq.s	.notunderwater
		subi.w	#$28,obVelY(a0)

.notunderwater:
		bsr.w	Sonic_JumpAngle
		bsr.w	Sonic_Floor
		rts
; ===========================================================================

; Obj01_MdRoll:
Sonic_MdRoll:
		bsr.w	Sonic_Jump
		bsr.w	Sonic_RollRepel
		bsr.w	Sonic_RollSpeed
		bsr.w	Sonic_LevelBound
		jsr	(SpeedToPos).l
		bsr.w	Sonic_AnglePos
		bsr.w	Sonic_SlopeRepel
		rts
; ===========================================================================

; Obj01_MdJump2:
Sonic_MdJump2:
		bsr.w	Sonic_JumpHeight
		bsr.w	Sonic_JumpDirection
		bsr.w	Sonic_LevelBound
		jsr	(ObjectFall).l
		btst	#6,obStatus(a0)
		beq.s	.notunderwater
		subi.w	#$28,obVelY(a0)

.notunderwater:
		bsr.w	Sonic_JumpAngle
		bsr.w	Sonic_Floor
		rts

; ---------------------------------------------------------------------------
; Subroutine to make Sonic walk/run
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

Sonic_Move:
		move.w	(v_sonspeedmax).w,d6
		move.w	(v_sonspeedacc).w,d5
		move.w	(v_sonspeeddec).w,d4

		cmpa.w	#v_player,a0
		bne.s	.p2slidemode
		btst	#0,(f_slidemode).w		;changed from f_slidemode	;was tst.b
		bne.w	loc_12FEE
		bra.s	.noslidemode
.p2slidemode:
		btst	#1,(f_slidemode).w		;changed from f_slidemode	;was tst.b
		bne.w	loc_12FEE

.noslidemode:
		tst.w	locktime(a0)	; is Sonic's D-Pad input temporarily locked?
		bne.w	Sonic_ResetScr	; if yes, ignore D-Pad input
		btst	#bitL,(v_jpadhold2).w ; is left being pressed?
		beq.s	.notleft	; if not, branch
		bsr.w	Sonic_MoveLeft

.notleft:
		btst	#bitR,(v_jpadhold2).w ; is right being pressed?
		beq.s	.notright	; if not, branch
		bsr.w	Sonic_MoveRight

.notright:
		move.b	obAngle(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0		; is Sonic on a slope?
		bne.w	Sonic_ResetScr	; if yes, branch
		tst.w	obInertia(a0)	; is Sonic moving?
		bne.w	Sonic_ResetScr	; if yes, branch
		bclr	#5,obStatus(a0)
		move.b	#id_Wait,obAnim(a0) ; use "standing" animation
		btst	#3,obStatus(a0)
		beq.s	Sonic_Balance
		moveq	#0,d0
		move.b	standonobject(a0),d0
		lsl.w	#object_size_bits,d0
		lea	(v_objspace).w,a1
		lea	(a1,d0.w),a1
		tst.b	obStatus(a1)
		bmi.s	Sonic_LookUp
		moveq	#0,d1
		move.b	obActWid(a1),d1
		move.w	d1,d2
		add.w	d2,d2
		subq.w	#4,d2
		add.w	obX(a0),d1
		sub.w	obX(a1),d1
		cmpi.w	#4,d1
		blt.s	loc_12F6A
		cmp.w	d2,d1
		bge.s	loc_12F5A
		bra.s	Sonic_LookUp
; ===========================================================================

Sonic_Balance:
		jsr	(ObjFloorDist).l
		cmpi.w	#$C,d1
		blt.s	Sonic_LookUp
		cmpi.b	#3,angleright(a0)
		bne.s	loc_12F62

loc_12F5A:
		bclr	#0,obStatus(a0)
		bra.s	loc_12F70
; ===========================================================================

loc_12F62:
		cmpi.b	#3,angleleft(a0)
		bne.s	Sonic_LookUp

loc_12F6A:
		bset	#0,obStatus(a0)

loc_12F70:
		move.b	#id_Balance,obAnim(a0) ; use "balancing" animation
		bra.s	Sonic_ResetScr
; ===========================================================================

Sonic_LookUp:
		btst	#bitUp,(v_jpadhold2).w ; is up being pressed?
		beq.s	Sonic_Duck	; if not, branch
		move.b	#id_LookUp,obAnim(a0) ; use "looking up" animation

		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	loc_12FC2	;if not, do not look up

		cmpi.w	#$C8,(v_lookshift).w
		beq.s	loc_12FC2
		addq.w	#2,(v_lookshift).w
		bra.s	loc_12FC2
; ===========================================================================

Sonic_Duck:
		btst	#bitDn,(v_jpadhold2).w ; is down being pressed?
		beq.s	Sonic_ResetScr	; if not, branch
		move.b	#id_Duck,obAnim(a0) ; use "ducking" animation

		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.w	loc_12FC2	;if not, do not look up

		cmpi.w	#8,(v_lookshift).w
		beq.s	loc_12FC2
		subq.w	#2,(v_lookshift).w
		bra.s	loc_12FC2
; ===========================================================================

; Obj01_ResetScr
Sonic_ResetScr:
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.s	loc_12FC2	;if not, don't touch the camera

		cmpi.w	#$60,(v_lookshift).w ; is screen in its default position?
		beq.s	loc_12FC2	; if yes, branch
		bcc.s	loc_12FBE
		addq.w	#4,(v_lookshift).w ; move screen back to default

loc_12FBE:
		subq.w	#2,(v_lookshift).w ; move screen back to default

;Obj01_UpdateSpeedOnGround:
loc_12FC2:
		move.b	(v_jpadhold2).w,d0
		andi.b	#btnL+btnR,d0	; is left/right pressed?
		bne.s	loc_12FEE	; if yes, branch
		move.w	obInertia(a0),d0
		beq.s	loc_12FEE
		bmi.s	loc_12FE2

		sub.w	d5,d0
		bcc.s	loc_12FDC
		move.w	#0,d0

loc_12FDC:
		move.w	d0,obInertia(a0)
		bra.s	loc_12FEE
; ===========================================================================

loc_12FE2:
		add.w	d5,d0
		bcc.s	loc_12FEA
		move.w	#0,d0

loc_12FEA:
		move.w	d0,obInertia(a0)

loc_12FEE:
		move.b	obAngle(a0),d0
		jsr	(CalcSine).l
		muls.w	obInertia(a0),d1
		asr.l	#8,d1
		move.w	d1,obVelX(a0)
		muls.w	obInertia(a0),d0
		asr.l	#8,d0
		move.w	d0,obVelY(a0)

loc_1300C:
		move.b	obAngle(a0),d0
		addi.b	#$40,d0
		bmi.s	locret_1307C
		move.b	#$40,d1
		tst.w	obInertia(a0)
		beq.s	locret_1307C
		bmi.s	loc_13024
		neg.w	d1

loc_13024:
		move.b	obAngle(a0),d0
		add.b	d1,d0
		move.w	d0,-(sp)
		bsr.w	Sonic_WalkSpeed
		move.w	(sp)+,d0
		tst.w	d1
		bpl.s	locret_1307C
		asl.w	#8,d1
		addi.b	#$20,d0
		andi.b	#$C0,d0
		beq.s	loc_13078
		cmpi.b	#$40,d0
		beq.s	loc_13066
		cmpi.b	#$80,d0
		beq.s	loc_13060
		add.w	d1,obVelX(a0)
		bset	#5,obStatus(a0)
		move.w	#0,obInertia(a0)
		rts
; ===========================================================================

loc_13060:
		sub.w	d1,obVelY(a0)
		rts
; ===========================================================================

loc_13066:
		sub.w	d1,obVelX(a0)
		bset	#5,obStatus(a0)
		move.w	#0,obInertia(a0)
		rts
; ===========================================================================

loc_13078:
		add.w	d1,obVelY(a0)

locret_1307C:
		rts
; End of function Sonic_Move

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

Sonic_MoveLeft:
		btst	#2,obStatus(a0)	; is Sonic already rolling?
		bne.s	locret_130E8		; if yes, branch
		move.w	obInertia(a0),d0
		beq.s	loc_13086
		bpl.s	loc_130B2

loc_13086:
		bset	#0,obStatus(a0)
		bne.s	loc_1309A
		bclr	#5,obStatus(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation

loc_1309A:
		sub.w	d5,d0
		move.w	d6,d1
		neg.w	d1
		cmp.w	d1,d0
		bgt.s	loc_130A6
		add.w	d5,d0	; remove this frame's acceleration change
		cmp.w	d1,d0	; compare speed with top speed
		ble.s	loc_130A6; if speed was already greater than the maximum, branch
		move.w	d1,d0

loc_130A6:
		move.w	d0,obInertia(a0)
		move.b	#id_Walk,obAnim(a0) ; use walking animation
		rts
; ===========================================================================

loc_130B2:
		sub.w	d4,d0
		bcc.s	loc_130BA
		move.w	#-$80,d0

loc_130BA:
		move.w	d0,obInertia(a0)
		move.b	obAngle(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		bne.s	locret_130E8
		cmpi.w	#$400,d0
		blt.s	locret_130E8
		move.b	#id_Stop,obAnim(a0) ; use "stopping" animation
		bclr	#0,obStatus(a0)
		move.w	#sfx_Skid,d0
		jsr	(QueueSound2).l	; play stopping sound

locret_130E8:
		rts
; End of function Sonic_MoveLeft


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_MoveRight:
		btst	#2,obStatus(a0)	; is Sonic already rolling?
		bne.s	locret_1314E		; if yes, branch
		move.w	obInertia(a0),d0
		bmi.s	loc_13118
		bclr	#0,obStatus(a0)
		beq.s	loc_13104
		bclr	#5,obStatus(a0)
		move.b	#id_Run,obPrevAni(a0) ; restart Sonic's animation

loc_13104:
		add.w	d5,d0
		cmp.w	d6,d0
		blt.s	loc_1310C
		sub.w	d5,d0	; remove this frame's acceleration change
		cmp.w	d6,d0	; compare speed with top speed
		bge.s	loc_1310C; if speed was already greater than the maximum, branch
		move.w	d6,d0

loc_1310C:
		move.w	d0,obInertia(a0)
		move.b	#id_Walk,obAnim(a0) ; use walking animation
		rts
; ===========================================================================

loc_13118:
		add.w	d4,d0
		bcc.s	loc_13120
		move.w	#$80,d0

loc_13120:
		move.w	d0,obInertia(a0)
		move.b	obAngle(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		bne.s	locret_1314E
		cmpi.w	#-$400,d0
		bgt.s	locret_1314E
		move.b	#id_Stop,obAnim(a0) ; use "stopping" animation
		bset	#0,obStatus(a0)
		move.w	#sfx_Skid,d0
		jsr	(QueueSound2).l	; play stopping sound

locret_1314E:
		rts
; End of function Sonic_MoveRight

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's speed as he rolls
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_RollSpeed:
		move.w	(v_sonspeedmax).w,d6
		asl.w	#1,d6
		moveq	#6,d5	; natural roll deceleration = 1/2 normal acceleration
		move.w	(v_sonspeeddec).w,d4
		asr.w	#2,d4

		cmpa.w	#v_player,a0
		bne.s	.p2slidemode
		btst	#0,(f_slidemode).w		;changed from f_slidemode	;was tst.b
		bne.w	loc_131CC
		bra.s	.noslidemode
.p2slidemode:
		btst	#1,(f_slidemode).w		;changed from f_slidemode	;was tst.b
		bne.w	loc_131CC

.noslidemode:
		tst.w	locktime(a0)	; is Sonic's D-Pad input temporarily locked?
		bne.s	.notright	; if yes, ignore D-Pad input
		btst	#bitL,(v_jpadhold2).w ; is left being pressed?
		beq.s	.notleft	; if not, branch
		bsr.w	Sonic_RollLeft

.notleft:
		btst	#bitR,(v_jpadhold2).w ; is right being pressed?
		beq.s	.notright	; if not, branch
		bsr.w	Sonic_RollRight

.notright:
		move.w	obInertia(a0),d0
		beq.s	loc_131AA
		bmi.s	loc_1319E
		sub.w	d5,d0
		bcc.s	loc_13198
		move.w	#0,d0

loc_13198:
		move.w	d0,obInertia(a0)
		bra.s	loc_131AA
; ===========================================================================

loc_1319E:
		add.w	d5,d0
		bcc.s	loc_131A6
		move.w	#0,d0

loc_131A6:
		move.w	d0,obInertia(a0)

loc_131AA:
		tst.w	obInertia(a0)	; is Sonic moving?
		bne.s	loc_131CC	; if yes, branch
		bclr	#2,obStatus(a0)
		move.b	#$13,obHeight(a0)
		;jsr	TailsHeight
		move.b	#9,obWidth(a0)
		move.b	#id_Wait,obAnim(a0) ; use "standing" animation
		subq.w	#5,obY(a0)
		;jsr	Tails_HeightAfterLanding

loc_131CC:
		move.b	obAngle(a0),d0
		jsr	(CalcSine).l
		muls.w	obInertia(a0),d0
		asr.l	#8,d0
		move.w	d0,obVelY(a0)
		muls.w	obInertia(a0),d1
		asr.l	#8,d1
		cmpi.w	#$1000,d1
		ble.s	loc_131F0
		move.w	#$1000,d1

loc_131F0:
		cmpi.w	#-$1000,d1
		bge.s	loc_131FA
		move.w	#-$1000,d1

loc_131FA:
		move.w	d1,obVelX(a0)
		bra.w	loc_1300C
; End of function Sonic_RollSpeed


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_RollLeft:
		move.w	obInertia(a0),d0
		beq.s	loc_1320A
		bpl.s	loc_13218

loc_1320A:
		bset	#0,obStatus(a0)
		move.b	#id_Roll,obAnim(a0) ; use "rolling" animation
		rts
; ===========================================================================

loc_13218:
		sub.w	d4,d0
		bcc.s	loc_13220
		move.w	#-$80,d0

loc_13220:
		move.w	d0,obInertia(a0)
		rts
; End of function Sonic_RollLeft


; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_RollRight:
		move.w	obInertia(a0),d0
		bmi.s	loc_1323A
		bclr	#0,obStatus(a0)
		move.b	#id_Roll,obAnim(a0) ; use "rolling" animation
		rts
; ===========================================================================

loc_1323A:
		add.w	d4,d0
		bcc.s	loc_13242
		move.w	#$80,d0

loc_13242:
		move.w	d0,obInertia(a0)
		rts
; End of function Sonic_RollRight

; ---------------------------------------------------------------------------
; Subroutine to change Sonic's direction while jumping
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; Sonic_ChgJumpDir
Sonic_JumpDirection:
		move.w	(v_sonspeedmax).w,d6
		move.w	(v_sonspeedacc).w,d5
		asl.w	#1,d5
		btst	#4,obStatus(a0)
		bne.s	Obj01_ResetScr2
		move.w	obVelX(a0),d0
		btst	#bitL,(v_jpadhold2).w ; is left being pressed?
		beq.s	loc_13278	; if not, branch
		bset	#0,obStatus(a0)
		sub.w	d5,d0
		move.w	d6,d1
		neg.w	d1
		cmp.w	d1,d0
		bgt.s	loc_13278
		add.w	d5,d0	; remove this frame's acceleration change
		cmp.w	d1,d0	; compare speed with top speed
		ble.s	loc_13278; if speed was already greater than the maximum, branch
		move.w	d1,d0

loc_13278:
		btst	#bitR,(v_jpadhold2).w ; is right being pressed?
		beq.s	Obj01_JumpMove	; if not, branch
		bclr	#0,obStatus(a0)
		add.w	d5,d0
		cmp.w	d6,d0
		blt.s	Obj01_JumpMove
		sub.w	d5,d0			; +++ remove this frame's acceleration change
		cmp.w	d6,d0			; +++ compare speed with top speed
		bge.s	Obj01_JumpMove		; +++ if speed was already greater than the maximum, branch
		move.w	d6,d0

Obj01_JumpMove:
		move.w	d0,obVelX(a0)	; change Sonic's horizontal speed

Obj01_ResetScr2:
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.s	loc_132A4	;if not, don't touch the camera

		cmpi.w	#$60,(v_lookshift).w ; is the screen in its default position?
		beq.s	loc_132A4	; if yes, branch
		bcc.s	loc_132A0
		addq.w	#4,(v_lookshift).w

loc_132A0:
		subq.w	#2,(v_lookshift).w

loc_132A4:
		cmpi.w	#-$400,obVelY(a0) ; is Sonic moving faster than -$400 upwards?
		blo.s	locret_132D2	; if yes, branch
		move.w	obVelX(a0),d0
		move.w	d0,d1
		asr.w	#5,d1
		beq.s	locret_132D2
		bmi.s	loc_132C6
		sub.w	d1,d0
		bcc.s	loc_132C0
		move.w	#0,d0

loc_132C0:
		move.w	d0,obVelX(a0)
		rts
; ===========================================================================

loc_132C6:
		sub.w	d1,d0
		bcs.s	loc_132CE
		move.w	#0,d0

loc_132CE:
		move.w	d0,obVelX(a0)

locret_132D2:
		rts
; End of function Sonic_JumpDirection

; ===========================================================================
; ---------------------------------------------------------------------------
; Unused subroutine to squash Sonic
; ---------------------------------------------------------------------------

Sonic_SquashUnused:
		move.b	obAngle(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		bne.s	.return
		bsr.w	Sonic_DontRunOnWalls
		tst.w	d1
		bpl.s	.return
		move.w	#0,obInertia(a0) ; stop Sonic moving
		move.w	#0,obVelX(a0)
		move.w	#0,obVelY(a0)
		move.b	#id_Warp3,obAnim(a0) ; use "warping" animation

.return:
		rts

; ---------------------------------------------------------------------------
; Subroutine to prevent Sonic leaving the boundaries of a level
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_LevelBound:
		move.l	obX(a0),d1
		move.w	obVelX(a0),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d1
		swap	d1
		move.w	(v_limitleft2).w,d0
		addi.w	#$10,d0
		cmp.w	d1,d0		; has Sonic touched the side boundary?
		bhi.s	.sides		; if yes, branch
		move.w	(v_limitright2).w,d0
		addi.w	#$128,d0
		tst.b	(f_lockscreen).w
		bne.s	.screenlocked
		addi.w	#$40,d0

.screenlocked:
		cmp.w	d1,d0		; has Sonic touched the side boundary?
		bls.s	.sides		; if yes, branch

.chkbottom:
		move.w	(v_limitbtm2).w,d0
	if FixBugs
		; The original code does not consider that the camera boundary
		; may be in the middle of lowering itself, which is why going
		; down the S-tunnel in Green Hill Zone Act 1 fast enough can
		; kill Sonic.
		move.w	(v_limitbtm1).w,d1
		cmp.w	d0,d1
		blo.s	.skip
		move.w	d1,d0
.skip:
	endif
		addi.w	#224,d0
		cmp.w	obY(a0),d0	; has Sonic touched the bottom boundary?
		blt.s	.bottom		; if yes, branch
		rts
; ===========================================================================

; Boundary_Bottom
.bottom:
		cmpi.w	#(id_SBZ<<8)+1,(v_zone).w ; is level SBZ2 ?
		bne.w	.kill	; if not, kill Sonic
		cmpi.w	#$2000,(v_player+obX).w
		blo.w	.kill
		clr.b	(v_lastlamp).w	; clear lamppost counter
		move.w	#1,(f_restart).w ; restart the level
		move.w	#(id_LZ<<8)+3,(v_zone).w ; set level to SBZ3 (LZ4)
		rts
.dontkill:
		rts
.kill:
		jsr	KillSonic
		rts
; ===========================================================================

; Boundary_Sides
.sides:
		move.w	d0,obX(a0)
		move.w	#0,obX+2(a0)
		move.w	#0,obVelX(a0)	; stop Sonic moving
		move.w	#0,obInertia(a0)
		bra.s	.chkbottom
; End of function Sonic_LevelBound

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to roll when he's moving
; also enables ducking while slow (s3 port)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_Roll:

		cmpa.w	#v_player,a0
		bne.s	.p2slidemode
		btst	#0,(f_slidemode).w		;changed from f_slidemode	;was tst.b
		bne.w	.noroll
		bra.s	.noslidemode
.p2slidemode:
		btst	#1,(f_slidemode).w		;changed from f_slidemode	;was tst.b
		bne.w	.noroll

.noslidemode:
		move.b	(v_jpadhold2).w,d0
		andi.b	#btnL+btnR,d0	; is left/right being pressed?
		bne.s	.noroll		; if yes, branch
		btst	#bitDn,(v_jpadhold2).w ; is down being pressed?
		beq.s	.sonicchkwalk	; if yes, branch
		move.w	obInertia(a0),d0
		bpl.s	.ispositive
		neg.w	d0

.ispositive:
		cmpi.w	#$100,d0		; is Sonic moving at $100 speed or faster?
		bhs.s	Sonic_ChkRoll	; if yes, branch
		btst	#3,obStatus(a0)
		bne.s	.noroll
		move.b	#id_Duck,obAnim(a0)	; if so, enter walking animation
; obj01_NoRoll
.noroll:
		rts
; ===========================================================================

; obj01_ChkWalk
.sonicchkwalk:
		cmpi.b	#id_Duck,obAnim(a0)	; is Sonic ducking?
		bne.s	.noroll
		move.b	#id_Walk,obAnim(a0)	; if so, enter walking animation
		rts
; ===========================================================================

; Obj01_ChkRoll
Sonic_ChkRoll:
		btst	#2,obStatus(a0)	; is Sonic already rolling?
		beq.s	.roll		; if not, branch
		rts
; ===========================================================================

; Obj01_DoRoll
.roll:
		bset	#2,obStatus(a0)
		move.b	#$E,obHeight(a0)
		move.b	#7,obWidth(a0)
		move.b	#id_Roll,obAnim(a0) ; use "rolling" animation
		addq.w	#5,obY(a0)
		;jsr	TailsRollHeight
		move.w	#sfx_Roll,d0
		jsr	(QueueSound2).l	; play rolling sound
		tst.w	obInertia(a0)
		bne.s	.ismoving
		move.w	#$200,obInertia(a0) ; set inertia if 0

.ismoving:
		rts
; End of function Sonic_Roll

; ---------------------------------------------------------------------------
; Subroutine allowing Sonic to jump
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_Jump:
		move.b	(v_jpadpress2).w,d0
		andi.b	#btnABC,d0	; is A, B or C pressed?
		beq.w	.return	; if not, branch
		moveq	#0,d0
		move.b	obAngle(a0),d0
		addi.b	#$80,d0
		bsr.w	sub_14D48
		cmpi.w	#6,d1
		blt.w	.return
		move.w	#son_jumpspeed,d2	; set initial jump force.
		tst.b	(v_super).w
		beq.s	.chkunderwater
		move.w	#son_jumpspeed+$180,d2	; set higher jump speed if super
	.chkunderwater:
		btst	#6,obStatus(a0)	; is Sonic underwater?
		beq.s	.notunderwater	; if not, continue.
		move.w	#son_jumpspeed-$300,d2	; set underwater jump force.

.notunderwater:
		moveq	#0,d0
		move.b	obAngle(a0),d0
		subi.b	#$40,d0
		jsr	(CalcSine).l	; find the direction Sonic should jump.
		muls.w	d2,d1	; apply jump force to the cosine angle.
		asr.l	#8,d1
		add.w	d1,obVelX(a0)	; apply to X speed.
		muls.w	d2,d0	; apply jump force to the sine angle.
		asr.l	#8,d0
		add.w	d0,obVelY(a0)	; apply to Y speed.
		bset	#1,obStatus(a0)	; set in-air flag.
		bclr	#5,obStatus(a0)	; clear pushing flag.
		addq.l	#4,sp	; Run in-air subroutines when we return.
		move.b	#1,jumping(a0)	; set jump flag.
		clr.b	sticktoconvex(a0)
		move.w	#sfx_Jump,d0
		jsr	(QueueSound2).l	; play jumping sound
		move.b	#$13,obHeight(a0)	; set Sonic's hitbox to standing size. This is a leftover from the victory animation in prototypes.
		;jsr	TailsHeight
		move.b	#9,obWidth(a0)
		btst	#2,obStatus(a0)	; is Sonic already in a ball state?
		bne.s	.rolljump	; if so, branch.
		move.b	#$E,obHeight(a0)	; set Sonic's hitbox to ball size.
		move.b	#7,obWidth(a0)
		move.b	#id_Roll,obAnim(a0) ; use "jumping" animation
		bset	#2,obStatus(a0)
		move.b	obHeight(a0),d0		;jump routine part grabbed from Sonic 3 (prototype), just without Obj_Height_2 and 3
		sub.b	obHeight(a0),d0
		ext.w	d0
		sub.w	d0,obY(a0)

.return:
		rts

.rolljump:
		;bset	#4,obStatus(a0)	; set roll-jump flag.
		rts
; End of function Sonic_Jump

; ---------------------------------------------------------------------------
; Subroutine controlling Sonic's jump height/duration
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_JumpHeight:
		tst.b	jumping(a0)	; has Sonic jumped?
		beq.s	.capyvel		; if not, just cap Y speed normally.
		move.w	#-$400,d1		; set max jump height.
		btst	#6,obStatus(a0)	; is Sonic underwater?
		beq.s	.notunderwater	; if not, continue.
		move.w	#-$200,d1		; set underwater jump height.

.notunderwater:
		cmp.w	obVelY(a0),d1	; get current y speed.
		ble.s	.tails
		move.b	(v_jpadhold2).w,d0
		andi.b	#btnABC,d0	; is A, B or C pressed?
		bne.s	.return	; if yes, branch
		move.w	d1,obVelY(a0)

.return:
		rts
.tails:
		jsr	Sonic_CheckGoSuper
		jsr	Sonic_DropDash
		;jsr	Tails_Flight
		rts

.capyvel:
		cmpi.w	#-$FC0,obVelY(a0)
		bge.s	.return2
		move.w	#-$FC0,obVelY(a0)

.return2:
		rts
; End of function Sonic_JumpHeight

; ---------------------------------------------------------------------------
; Subroutine to slow Sonic walking up a slope
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_SlopeResist:
		move.b	obAngle(a0),d0
		addi.b	#$60,d0
		cmpi.b	#$C0,d0
		bhs.s	locret_13508
		move.b	obAngle(a0),d0
		jsr	(CalcSine).l
		muls.w	#$20,d0
		asr.l	#8,d0
		tst.w	obInertia(a0)
		beq.s	locret_13508
		bmi.s	loc_13504
		tst.w	d0
		beq.s	locret_13502
		add.w	d0,obInertia(a0) ; change Sonic's inertia

locret_13502:
		rts
; ===========================================================================

loc_13504:
		add.w	d0,obInertia(a0)

locret_13508:
		rts
; End of function Sonic_SlopeResist

; ---------------------------------------------------------------------------
; Subroutine to push Sonic down a slope while he's rolling
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_RollRepel:
		move.b	obAngle(a0),d0
		addi.b	#$60,d0
		cmpi.b	#-$40,d0
		bhs.s	locret_13544
		move.b	obAngle(a0),d0
		jsr	(CalcSine).l
		muls.w	#$50,d0
		asr.l	#8,d0
		tst.w	obInertia(a0)
		bmi.s	loc_1353A
		tst.w	d0
		bpl.s	loc_13534
		asr.l	#2,d0

loc_13534:
		add.w	d0,obInertia(a0)
		rts
; ===========================================================================

loc_1353A:
		tst.w	d0
		bmi.s	loc_13540
		asr.l	#2,d0

loc_13540:
		add.w	d0,obInertia(a0)

locret_13544:
		rts
; End of function Sonic_RollRepel

; ---------------------------------------------------------------------------
; Subroutine to push Sonic down a slope
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_SlopeRepel:
		nop	
		tst.b	sticktoconvex(a0)
		bne.s	locret_13580
		tst.w	locktime(a0)
		bne.s	loc_13582
		move.b	obAngle(a0),d0
		addi.b	#$20,d0
		andi.b	#$C0,d0
		beq.s	locret_13580
		move.w	obInertia(a0),d0
		bpl.s	loc_1356A
		neg.w	d0

loc_1356A:
		cmpi.w	#$280,d0
		bhs.s	locret_13580
		clr.w	obInertia(a0)
		bset	#1,obStatus(a0)
		move.w	#30,locktime(a0)

locret_13580:
		rts
; ===========================================================================

loc_13582:
		subq.w	#1,locktime(a0)
		rts
; End of function Sonic_SlopeRepel

; ---------------------------------------------------------------------------
; Subroutine to return Sonic's angle to 0 as he jumps
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_JumpAngle:
		move.b	obAngle(a0),d0	; get Sonic's angle
		beq.s	.return	; if already 0, branch
		bpl.s	.decrease	; if higher than 0, branch
		addq.b	#2,d0		; increase angle
		bcc.s	.dontclear	; if the angle's still below 0, dont clear the angle.
		moveq	#0,d0

.dontclear:
		bra.s	.applyangle

.decrease:
		subq.b	#2,d0		; decrease angle
		bcc.s	.applyangle	; if the angle's still above 0, don't clear the angle.
		moveq	#0,d0

.applyangle:
		move.b	d0,obAngle(a0)

.return:
		rts
; End of function Sonic_JumpAngle

; ---------------------------------------------------------------------------
; Subroutine for Sonic to interact with the floor after jumping/falling
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_Floor:
		move.w	obVelX(a0),d1
		move.w	obVelY(a0),d2
		jsr	(CalcAngle).l
		move.b	d0,(v_unused3).w
		subi.b	#$20,d0
		move.b	d0,(v_unused4).w
		andi.b	#$C0,d0
		move.b	d0,(v_unused5).w
		cmpi.b	#$40,d0
		beq.w	loc_13680
		cmpi.b	#$80,d0
		beq.w	loc_136E2
		cmpi.b	#$C0,d0
		beq.w	loc_1373E
		bsr.w	Sonic_HitWall
		tst.w	d1
		bpl.s	loc_135F0
		sub.w	d1,obX(a0)
		move.w	#0,obVelX(a0)

loc_135F0:
		bsr.w	sub_14EB4
		tst.w	d1
		bpl.s	loc_13602
		add.w	d1,obX(a0)
		move.w	#0,obVelX(a0)

loc_13602:
		bsr.w	Sonic_HitFloor
		move.b	d1,(v_unused6).w
		tst.w	d1
		bpl.s	locret_1367E
		move.b	obVelY(a0),d2
		addq.b	#8,d2
		neg.b	d2
		cmp.b	d2,d1
		bge.s	loc_1361E
		cmp.b	d2,d0
		blt.s	locret_1367E

loc_1361E:
		add.w	d1,obY(a0)
		move.b	d3,obAngle(a0)
		move.b	#id_Walk,obAnim(a0)		;invert condition, now walking plays first, then reset
		bsr.w	Sonic_ResetOnFloor		;old state was resetonfloor, then walking
		move.b	d3,d0
		addi.b	#$20,d0
		andi.b	#$40,d0
		bne.s	loc_1365C
		move.b	d3,d0
		addi.b	#$10,d0
		andi.b	#$20,d0
		beq.s	loc_1364E
		asr	obVelY(a0)
		bra.s	loc_13670
; ===========================================================================

loc_1364E:
		move.w	#0,obVelY(a0)
		move.w	obVelX(a0),obInertia(a0)
		rts
; ===========================================================================

loc_1365C:
		move.w	#0,obVelX(a0)
		cmpi.w	#$FC0,obVelY(a0)
		ble.s	loc_13670
		move.w	#$FC0,obVelY(a0)

loc_13670:
		move.w	obVelY(a0),obInertia(a0)
		tst.b	d3
		bpl.s	locret_1367E
		neg.w	obInertia(a0)

locret_1367E:
		rts
; ===========================================================================

loc_13680:
		bsr.w	Sonic_HitWall
		tst.w	d1
		bpl.s	loc_1369A
		sub.w	d1,obX(a0)
		move.w	#0,obVelX(a0)
		move.w	obVelY(a0),obInertia(a0)
		rts
; ===========================================================================

loc_1369A:
		bsr.w	Sonic_DontRunOnWalls
		tst.w	d1
		bpl.s	loc_136B4
		sub.w	d1,obY(a0)
		tst.w	obVelY(a0)
		bpl.s	locret_136B2
		move.w	#0,obVelY(a0)

locret_136B2:
		rts
; ===========================================================================

loc_136B4:
		tst.w	obVelY(a0)
		bmi.s	locret_136E0
		bsr.w	Sonic_HitFloor
		tst.w	d1
		bpl.s	locret_136E0
		add.w	d1,obY(a0)
		move.b	d3,obAngle(a0)
		move.b	#id_Walk,obAnim(a0)		;invert condition, now walking plays first, then reset
		bsr.w	Sonic_ResetOnFloor		;old state was resetonfloor, then walking
		move.w	#0,obVelY(a0)
		move.w	obVelX(a0),obInertia(a0)

locret_136E0:
		rts
; ===========================================================================

loc_136E2:
		bsr.w	Sonic_HitWall
		tst.w	d1
		bpl.s	loc_136F4
		sub.w	d1,obX(a0)
		move.w	#0,obVelX(a0)

loc_136F4:
		bsr.w	sub_14EB4
		tst.w	d1
		bpl.s	loc_13706
		add.w	d1,obX(a0)
		move.w	#0,obVelX(a0)

loc_13706:
		bsr.w	Sonic_DontRunOnWalls
		tst.w	d1
		bpl.s	locret_1373C
		sub.w	d1,obY(a0)
		move.b	d3,d0
		addi.b	#$20,d0
		andi.b	#$40,d0
		bne.s	loc_13726
		move.w	#0,obVelY(a0)
		rts
; ===========================================================================

loc_13726:
		move.b	d3,obAngle(a0)
		bsr.w	Sonic_ResetOnFloor
		move.w	obVelY(a0),obInertia(a0)
		tst.b	d3
		bpl.s	locret_1373C
		neg.w	obInertia(a0)

locret_1373C:
		rts
; ===========================================================================

loc_1373E:
		bsr.w	sub_14EB4
		tst.w	d1
		bpl.s	loc_13758
		add.w	d1,obX(a0)
		move.w	#0,obVelX(a0)
		move.w	obVelY(a0),obInertia(a0)
		rts
; ===========================================================================

loc_13758:
		bsr.w	Sonic_DontRunOnWalls
		tst.w	d1
		bpl.s	loc_13772
		sub.w	d1,obY(a0)
		tst.w	obVelY(a0)
		bpl.s	locret_13770
		move.w	#0,obVelY(a0)

locret_13770:
		rts
; ===========================================================================

loc_13772:
		tst.w	obVelY(a0)
		bmi.s	locret_1379E
		bsr.w	Sonic_HitFloor
		tst.w	d1
		bpl.s	locret_1379E
		add.w	d1,obY(a0)
		move.b	d3,obAngle(a0)
		move.b	#id_Walk,obAnim(a0)		;invert condition, now walking plays first, then reset
		bsr.w	Sonic_ResetOnFloor		;old state was resetonfloor, then walking
		move.w	#0,obVelY(a0)
		move.w	obVelX(a0),obInertia(a0)

locret_1379E:
		rts
; End of function Sonic_Floor

; ---------------------------------------------------------------------------
; Subroutine to reset Sonic's mode when he lands on the floor
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_ResetOnFloor:
		cmpi.b	#id_TailsPlayer,obID(a0) ; is Tails p1?
		beq.w	Tails_ResetOnFloor		;if yes, run tails version of this code
		cmpi.b	#id_KnucklesPlayer,obID(a0) ; is Knuckles p1?
		bne.s	.notknuckles		;if not, run sonic's code
		jmp	Knuckles_ResetOnFloor		;if yes, run knuckles version of this code
.notknuckles:
		clr.b	(f_tailscarrysonic).w                   ; clear tails carrying sonic
		btst	#4,obStatus(a0)	; is Sonic roll-jumping?
		beq.s	.notrolljump	; if not, skip.
		nop	; Unknown removed code.
		nop	
		nop	

.notrolljump:
		bclr	#5,obStatus(a0)	; clear push flag.
		bclr	#1,obStatus(a0)	; clear in-air flag.
		bclr	#4,obStatus(a0)	; clear roll-jump flag.
		btst	#2,obStatus(a0)	; check if Sonic is in a ball state.
		beq.w	.notball	; if not, skip.
		bclr	#2,obStatus(a0)	; clear ball flag.
		move.b	#$13,obHeight(a0)	; set Sonic's hitbox to standing.
		move.b	#9,obWidth(a0)
		cmpi.b	#1,double_jump_flag(a0) ;is doublejump flag set?
		beq.s	.dropdash	;if yes, do a dropdash
		move.b	#id_Walk,obAnim(a0) ; use running/walking animation
		subq.w	#5,obY(a0)	; raise Sonic up 5 pixels so he's not inside the ground.
		;jsr	Tails_HeightAfterLanding
		bra.w	.notball

.dropdash:
		move.b	#id_Roll,obAnim(a0)
		move.b	#3,spindash_flag(a0)
		clr.w	spindash_counter(a0)
.notball:
		move.b	#0,jumping(a0)	; clear jump flag.
		clr.b	double_jump_flag(a0)
		cmpa.w	#v_player,a0	;is Sonic player 1?
		bne.s	.notplayer1	;if not, do not reset the score chain
		move.w	#0,(v_itembonus).w	; clear enemy score chain.
.notplayer1:
		rts
; End of function Sonic_ResetOnFloor

; ---------------------------------------------------------------------------
; Sonic when he gets hurt
; ---------------------------------------------------------------------------

; Obj01_Hurt:
Sonic_Hurt:	; Routine 4
		jsr	(SpeedToPos).l
		addi.w	#$30,obVelY(a0)
		btst	#6,obStatus(a0)
		beq.s	.notunderwater
		subi.w	#$20,obVelY(a0)

.notunderwater:
		bsr.w	Sonic_HurtStop
		bsr.w	Sonic_LevelBound
		bsr.w	Sonic_RecordPosition
		bsr.w	Sonic_Animate
		bsr.w	Sonic_LoadGfx
		jmp	(DisplaySprite).l

; ---------------------------------------------------------------------------
; Subroutine to stop Sonic falling after he's been hurt
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_HurtStop:
		move.w	(v_limitbtm2).w,d0
	if FixBugs
		; The original code does not consider that the camera boundary
		; may be in the middle of lowering itself, which is why going
		; down the S-tunnel in Green Hill Zone Act 1 fast enough can
		; kill Sonic.
		move.w	(v_limitbtm1).w,d1
		cmp.w	d0,d1
		blo.s	.skip
		move.w	d1,d0
.skip:
	endif
		addi.w	#224,d0
		cmp.w	obY(a0),d0
		blo.w	.killsonic
		bsr.w	Sonic_Floor
		btst	#1,obStatus(a0)
		bne.s	locret_13860
		moveq	#0,d0
		move.w	d0,obVelY(a0)
		move.w	d0,obVelX(a0)
		move.w	d0,obInertia(a0)
		move.b	#$13,obHeight(a0)	; set Sonic's hitbox to standing.
		;jsr	TailsHeight		;check if tails, if yes then load his height
		move.b	#9,obWidth(a0)	;set sonic's width
		move.b	#id_Walk,obAnim(a0)
		subq.b	#2,obRoutine(a0)
		move.w	#120,flashtime(a0)	; set flash time to 2 seconds
		jmp	locret_13860
		rts
.killsonic:
		jmp	KillSonic

locret_13860:
		rts
; End of function Sonic_HurtStop

; ---------------------------------------------------------------------------
; Sonic when he dies
; ---------------------------------------------------------------------------

; Obj01_Death:
Sonic_Death:	; Routine 6
		bsr.w	GameOver
		jsr	(ObjectFall).l
		bsr.w	Sonic_RecordPosition
		bsr.w	Sonic_Animate
		bsr.w	Sonic_LoadGfx
		jmp	(DisplaySprite).l

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


GameOver:
	cmpa.w	#v_player,a0	;is Sonic player 1?
	beq.s	.gameover	;if not, don't end the game, just respawn player 2
	move.b	#0,spindash_flag(a0)
	move.w	(v_limitbtm2).w,d0
	addi.w	#$100,d0
	cmp.w	obY(a0),d0
	bge.w	locret_13900
	move.b	#2,obRoutine(a0)
	bra.w	TailsCPU_Despawn
.gameover:

	if FixBugs
		; Fix the death boundary bug
		; https://info.sonicretro.org/SCHG_How-to:Fix_the_death_boundary_bug
		move.w	(v_screenposy).w,d0
		addi.w	#$100,d0
		cmp.w	obY(a0),d0
		bge.w	locret_13900
	else
		move.w	(v_limitbtm2).w,d0
		addi.w	#$100,d0
		cmp.w	obY(a0),d0
		bhs.w	locret_13900
	endif
		move.w	#-$38,obVelY(a0)
		addq.b	#2,obRoutine(a0)
		clr.b	(f_timecount).w	; stop time counter
		addq.b	#1,(f_lifecount).w ; update lives counter
		subq.b	#1,(v_lives).w	; subtract 1 from number of lives
		bne.s	loc_138D4
		move.w	#0,restartime(a0)
		move.b	#id_GameOverCard,(v_gameovertext1).w ; load GAME object
		move.b	#id_GameOverCard,(v_gameovertext2).w ; load OVER object
		clr.b	(v_gameovertext1+obRoutine).w			;clear the game over in case act card still exists
		clr.b	(v_gameovertext2+obRoutine).w			;prevent a nasty crash 
		clr.b	(v_gameovertext1+obFrame).w ; set GAME object to correct frame
		move.b	#1,(v_gameovertext2+obFrame).w ; set OVER object to correct frame
		clr.b	(f_timeover).w

loc_138C2:
		move.w	#bgm_GameOver,d0
		jsr	(QueueSound1).l	; play game over music
		moveq	#plcid_GameOver,d0
		jsr	(AddPLC).l	; load game over patterns
		lea	(v_hud).w,a0	;move the hud to be deleted
		jsr	DeleteObject
		lea	(v_player2).w,a0	;move the 2nd player to be deleted
		jmp	DeleteObject
; ===========================================================================

loc_138D4:
		move.w	#60,restartime(a0)	; set time delay to 1 second
		tst.b	(f_timeover).w	; is TIME OVER tag set?
		beq.s	locret_13900	; if not, branch
		move.w	#0,restartime(a0)
		move.b	#id_GameOverCard,(v_gameovertext1).w ; load TIME object
		move.b	#id_GameOverCard,(v_gameovertext2).w ; load OVER object
		clr.b	(v_gameovertext1+obRoutine).w			;clear the game over in case act card still exists
		clr.b	(v_gameovertext2+obRoutine).w			;prevent a nasty crash 
		move.b	#2,(v_gameovertext1+obFrame).w
		move.b	#3,(v_gameovertext2+obFrame).w
		bra.s	loc_138C2
; ===========================================================================

locret_13900:
		rts
; End of function GameOver

; ---------------------------------------------------------------------------
; Sonic when the level is restarted
; ---------------------------------------------------------------------------

; Obj01_ResetLevel:
Sonic_ResetLevel:; Routine 8
		tst.w	restartime(a0)
		beq.s	.return
		subq.w	#1,restartime(a0)	; subtract 1 from time delay
		bne.s	.return
		move.w	#1,(f_restart).w ; restart the level

.return:
		rts
; End of function Sonic_ResetLevel

	if FixBugs
		; Fix drowning bugs
		; https://info.sonicretro.org/SCHG_How-to:Correct_Drowning_Bugs_in_Sonic_1
; ---------------------------------------------------------------------------
; Sonic when he's drowning
; ---------------------------------------------------------------------------
Sonic_Drowned:
		bsr.w	SpeedToPos		; Make Sonic able to move
		addi.w	#$10,obVelY(a0)		; Apply gravity
		bsr.w	Sonic_RecordPosition	; Record position
		bsr.w	Sonic_Animate		; Animate Sonic
		bsr.w	Sonic_LoadGfx		; Load Sonic's DPLCs
		bra.w	DisplaySprite		; And finally, display Sonic
; End of function Sonic_Drowned
	endif

; ---------------------------------------------------------------------------
; Subroutine to make Sonic run around loops (GHZ/SLZ)
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_Loops:
		cmpi.b	#id_SLZ,(v_zone).w ; is level SLZ ?
		beq.s	.isstarlight	; if yes, branch
		tst.b	(v_zone).w	; is level GHZ ?
		bne.w	.noloops	; if not, branch

.isstarlight:
		move.w	obY(a0),d0
		lsr.w	#1,d0
		andi.w	#$380,d0
		move.b	obX(a0),d1
		andi.w	#$7F,d1
		add.w	d1,d0
		lea	(v_lvllayout).w,a1
		move.b	(a1,d0.w),d1	; d1 is the 256x256 tile Sonic is currently on

		cmp.b	(v_256roll1).w,d1 ; is Sonic on a "roll tunnel" tile?
		beq.w	Sonic_ChkRoll	; if yes, branch
		cmp.b	(v_256roll2).w,d1
		beq.w	Sonic_ChkRoll

		cmp.b	(v_256loop1).w,d1 ; is Sonic on a loop tile?
		beq.s	.chkifleft	; if yes, branch
		cmp.b	(v_256loop2).w,d1
		beq.s	.chkifinair
		bclr	#6,obRender(a0) ; return Sonic to high plane
		rts
; ===========================================================================

.chkifinair:
		btst	#1,obStatus(a0)	; is Sonic in the air?
		beq.s	.chkifleft	; if not, branch

		bclr	#6,obRender(a0)	; return Sonic to high plane
		rts
; ===========================================================================

.chkifleft:
		move.w	obX(a0),d2
		cmpi.b	#$2C,d2
		bhs.s	.chkifright

		bclr	#6,obRender(a0)	; return Sonic to high plane
		rts
; ===========================================================================

.chkifright:
		cmpi.b	#$E0,d2
		blo.s	.chkangle1

		bset	#6,obRender(a0)	; send Sonic to low plane
		rts
; ===========================================================================

.chkangle1:
		btst	#6,obRender(a0) ; is Sonic on low plane?
		bne.s	.chkangle2	; if yes, branch

		move.b	obAngle(a0),d1
		beq.s	.done
		cmpi.b	#$80,d1		; is Sonic upside-down?
		bhi.s	.done		; if yes, branch
		bset	#6,obRender(a0)	; send Sonic to low plane
		rts
; ===========================================================================

.chkangle2:
		move.b	obAngle(a0),d1
		cmpi.b	#$80,d1		; is Sonic upright?
		bls.s	.done		; if yes, branch
		bclr	#6,obRender(a0)	; send Sonic to high plane

.noloops:
.done:
		rts
; End of function Sonic_Loops

; ---------------------------------------------------------------------------
; Subroutine to animate Sonic's sprites
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||


Sonic_Animate:
.sonicani:
		lea	(Ani_Sonic).l,a1
		tst.b	(v_super).w	; is Sonic Super?
		beq.s	Sonic_Animate2		; if not, branch
.supersonani:
		lea	(Ani_SuperSonic).l,a1
Sonic_Animate2:
		moveq	#0,d0
		move.b	obAnim(a0),d0
		cmp.b	obPrevAni(a0),d0 ; has animation changed?
		beq.s	.do		; if not, branch
		move.b	d0,obPrevAni(a0)
		move.b	#0,obAniFrame(a0) ; reset animation
		move.b	#0,obTimeFrame(a0) ; reset frame duration

; SAnim_Do:
.do:
		add.w	d0,d0
		adda.w	(a1,d0.w),a1	; jump to appropriate animation script
		move.b	(a1),d0
		bmi.s	.walkrunroll	; if animation is walk/run/roll/jump, branch
		move.b	obStatus(a0),d1
		andi.b	#1,d1
		andi.b	#$FC,obRender(a0)
		or.b	d1,obRender(a0)
		subq.b	#1,obTimeFrame(a0) ; subtract 1 from frame duration
		bpl.s	.delay		; if time remains, branch
		move.b	d0,obTimeFrame(a0) ; load frame duration

; SAnim_Do2:
.loadframe:
		moveq	#0,d1
		move.b	obAniFrame(a0),d1 ; load current frame number
		move.b	1(a1,d1.w),d0	; read sprite number from script
		cmpi.b	#afChange,d0		; MJ: is it a flag from FD to FF?
		bhs.s	.end_FF			; MJ: if so, branch to flag routines

; SAnim_Next:
.next:
		move.b	d0,obFrame(a0)	; load sprite number
		addq.b	#1,obAniFrame(a0) ; next frame number

; SAnim_Delay:
.delay:
		rts
; ===========================================================================

; SAnim_End_FF:
.end_FF:
		addq.b	#1,d0		; is the end flag = $FF ?
		bne.s	.end_FE		; if not, branch
		move.b	#0,obAniFrame(a0) ; restart the animation
		move.b	1(a1),d0	; read sprite number
		bra.s	.next
; ===========================================================================

; SAnim_End_FE
.end_FE:
		addq.b	#1,d0		; is the end flag = $FE ?
		bne.s	.end_FD		; if not, branch
		move.b	2(a1,d1.w),d0	; read the next byte in the script
		sub.b	d0,obAniFrame(a0) ; jump back d0 bytes in the script
		sub.b	d0,d1
		move.b	1(a1,d1.w),d0	; read sprite number
		bra.s	.next
; ===========================================================================

; SAnim_End_FD:
.end_FD:
		addq.b	#1,d0		; is the end flag = $FD ?
		bne.s	.end		; if not, branch
		move.b	2(a1,d1.w),obAnim(a0) ; read next byte, run that animation

; SAnim_End:
.end:
		rts
; ===========================================================================

; SAnim_WalkRun:
.walkrunroll:
		tst.b	(v_super).w	; is Sonic already Super?
		bne.w	.walkrunrollsuper		; if yes, branch
		subq.b	#1,obTimeFrame(a0) ; subtract 1 from frame duration
		bpl.s	.delay		; if time remains, branch
		addq.b	#1,d0		; is animation walking/running?
		bne.w	.rolljump	; if not, branch
		moveq	#0,d1
		move.b	obAngle(a0),d0	; get Sonic's angle
		move.b	obStatus(a0),d2
		andi.b	#1,d2		; is Sonic mirrored horizontally?
		bne.s	.flip		; if yes, branch
		not.b	d0		; reverse angle

.flip:
		addi.b	#$10,d0		; add $10 to angle
		bpl.s	.noinvert	; if angle is $0-$7F, branch
		moveq	#3,d1

.noinvert:
		andi.b	#$FC,obRender(a0)
		eor.b	d1,d2
		or.b	d2,obRender(a0)
		btst	#5,obStatus(a0)	; is Sonic pushing something?
		bne.w	.push		; if yes, branch

		lsr.b	#4,d0		; divide angle by $10
		andi.b	#6,d0		; angle must be 0, 2, 4 or 6
		move.w	obInertia(a0),d2 ; get Sonic's speed
		bpl.s	.nomodspeed
		neg.w	d2		; modulus speed

.nomodspeed:
		cmpi.b	#1,(v_s1peelout).w	; check if s1 peelout flag to 1
		beq.s	.skiptonormalrun	;intentionally skip so $1000 inertia doesn't do cd anim
		lea	(SonAni_RunFast).l,a1 		;use fastest running animation
		cmpi.w	#$A00,d2	; is Sonic at higher running speed?
		bcc.s	.running	; if yes, branch
	.skiptonormalrun:
		lea	(SonAni_Run).l,a1 ; use running animation
		cmpi.w	#$600,d2	; is Sonic at running speed?
		bhs.s	.running	; if yes, branch

		lea	(SonAni_Walk).l,a1 ; use walking animation
		move.b	d0,d1
		lsr.b	#1,d1
		add.b	d1,d0

.running:
		add.b	d0,d0
		move.b	d0,d3
		neg.w	d2
		addi.w	#$800,d2
		bpl.s	.belowmax
		moveq	#0,d2		; max animation speed

.belowmax:
		lsr.w	#8,d2
		move.b	d2,obTimeFrame(a0) ; modify frame duration
		bsr.w	.loadframe
		add.b	d3,obFrame(a0)	; modify frame number
		rts
;-----------------------------------------------------------------------------------------
.walkrunrollsuper:
		subq.b	#1,obTimeFrame(a0) ; subtract 1 from frame duration
		bpl.w	.delay		; if time remains, branch
		addq.b	#1,d0		; is animation walking/running?
		bne.w	.rolljump	; if not, branch
		moveq	#0,d1
		move.b	obAngle(a0),d0	; get Sonic's angle
		move.b	obStatus(a0),d2
		andi.b	#1,d2		; is Sonic mirrored horizontally?
		bne.s	.flipsuper		; if yes, branch
		not.b	d0		; reverse angle

.flipsuper:
		addi.b	#$10,d0		; add $10 to angle
		bpl.s	.noinvertsuper	; if angle is $0-$7F, branch
		moveq	#3,d1

.noinvertsuper:
		andi.b	#$FC,obRender(a0)
		eor.b	d1,d2
		or.b	d2,obRender(a0)
		btst	#5,obStatus(a0)	; is Sonic pushing something?
		bne.w	.push		; if yes, branch

		lsr.b	#4,d0		; divide angle by $10
		andi.b	#6,d0		; angle must be 0, 2, 4 or 6
		move.w	obInertia(a0),d2 ; get Sonic's speed
		bpl.s	.nomodspeedsuper
		neg.w	d2		; modulus speed

.nomodspeedsuper:
		lea	(SupSonAni_RunFast).l,a1 		;use fastest running animation
		cmpi.w	#$A00,d2	; is Sonic at higher running speed?
		bcc.s	.runningsuper	; if yes, branch
		lea	(SupSonAni_Run).l,a1 ; use	running	animation
		cmpi.w	#$600,d2	; is Sonic at running speed?
		bcc.s	.runningsuper	; if yes, branch
		lea	(SupSonAni_Walk).l,a1 ; use	walking	animation

.loadani2super:
		move.b	d0,d1
		lsr.b	#1,d1
		add.b	d1,d0

.runningsuper:
		add.b	d0,d0
		move.b	d0,d3
		neg.w	d2
		addi.w	#$800,d2
		bpl.s	.belowmaxsuper
	.fastanimsuper:
		moveq	#0,d2		; max animation speed

.belowmaxsuper:
		lsr.w	#8,d2
		move.b	d2,obTimeFrame(a0) ; modify frame duration
		bsr.w	.loadframe
		add.b	d3,obFrame(a0)	; modify frame number
		rts
; ===========================================================================

; SAnim_RollJump:
.rolljump:
		addq.b	#1,d0		; is animation rolling/jumping?
		bne.s	.jumptopush		; if not, branch
		move.w	obInertia(a0),d2 ; get Sonic's speed
		bpl.s	.nomodspeed2
		neg.w	d2
		jmp	.nomodspeed2
		rts
.jumptopush:
		jmp	.push
		rts

.nomodspeed2:

.sonicani3:
		lea	(SonAni_Roll2).l,a1 ; use fast animation
		cmpi.w	#$600,d2	; is Sonic moving fast?
		bcc.s	.rollfast	; if yes, branch
		lea	(SonAni_Roll).l,a1 ; use slower	animation
		jsr	.rollfast
		rts

.rollfast:
		neg.w	d2
		addi.w	#$400,d2
		bpl.s	.belowmax2
		moveq	#0,d2

.belowmax2:
		lsr.w	#8,d2
		move.b	d2,obTimeFrame(a0) ; modify frame duration
		move.b	obStatus(a0),d1
		andi.b	#1,d1
		andi.b	#$FC,obRender(a0)
		or.b	d1,obRender(a0)
		bra.w	.loadframe
; ===========================================================================

; SAnim_Push:
.push:
		move.w	obInertia(a0),d2 ; get Sonic's speed
		bmi.s	.negspeed
		neg.w	d2

.negspeed:
		addi.w	#$800,d2
		bpl.s	.belowmax3	
		moveq	#0,d2

.belowmax3:
		lsr.w	#6,d2
		move.b	d2,obTimeFrame(a0) ; modify frame duration
.sonicanipush:
		lea	(SonAni_Push).l,a1
		tst.b	(v_super).w	; is Sonic Super?
		beq.s	.loadanipush		; if not, branch
.supersonpush:
		lea	(SupSonAni_Push).l,a1
.loadanipush:

		move.b	obStatus(a0),d1
		andi.b	#1,d1
		andi.b	#$FC,obRender(a0)
		or.b	d1,obRender(a0)
		bra.w	.loadframe

; End of function Sonic_Animate

		include	"_anim/Sonic.asm"

; ---------------------------------------------------------------------------
; Sonic graphics loading subroutine
; ---------------------------------------------------------------------------

; ||||||||||||||| S U B R O U T I N E |||||||||||||||||||||||||||||||||||||||

; LoadSonicDynPLC:
Sonic_LoadGfx:
	.sonictestanimnull:
		cmpi.b	#$A7,obFrame(a0) ; higher than $A7?
		bhi.s	.nullanim		; if yes, branch to avoid invalid animations
		bra.s	.movefromanimtest		; branch to rest of code
.nullanim
		move.b	#0,obFrame(a0)	; load sprite number
		rts
	.movefromanimtest:
		move.b	obFrame(a0),d0			; get Sonic's current frame
		cmp.b	(v_sonframenum).w,d0		; has the frame changed?
		beq.s	.end				; if not, nothing to do
		move.b	d0,(v_sonframenum).w		; update cached frame number
	.sonicplc:
		lea	(SonicDynPLC).l,a2		; load Sonic DPLC table
	.loadplc:
		move.w	#ArtTile_Sonic*tile_size,d4	; starting VRAM tile
		cmpa.w	#v_player,a0			;is player 1?
		beq.s	.sonicart			;if yes, branch
		move.w	#ArtTile_Tails*tile_size,d4	;move sonic into p2 spot
	.sonicart:
		move.l	#Art_Sonic,d6			; base Sonic art pointer
	.loadart:
		jmp	(LoadDynPLC).l			; load DPLC
.end:
		rts					; return

		include		"_incObj/Sonic DropDash 2.asm"
; End of function Sonic_LoadGfx

Sonic_SwitchToPartner:	
		btst	#bitC,(v_jpadpress1).w		;did you press C?
		beq.w	.noswitch			;if not, branch

		tst.w	(f_demo).w			;is demo mode?
		bne.w	.noswitch			;if yes, don't switch
		cmpa.w	#v_player,a0			;is P1 initiating the switch
		bne.w	.noswitch			;if not, don't switch
		;tst.b	(v_havepartner).w		;is partner toggled?
		;beq.w	.noswitch			;if not, don't switch

		tst.w	(v_air).w	; check air remaining
		beq.w	.noswitch	; if out of air, branch

		tst.b	(v_partnerswap).w		;is partner swappable?
		beq.s	.noswitch			;if not, don't switch
		tst.w	(v_debuguse).w	; is debug mode being used?
		bne.s	.noswitch	; if yes, don't switch

		tst.b	(v_player2+obID).w			;does a p2 exist?
		beq.s	.noswitch				;if not, don't switch
		cmpi.b	#id_KnucklesPlayer,(v_player2+obID).w	;is a valid player? (Sonic,Tails,Knux)
		bgt.s	.noswitch				;if not, don't switch

		tst.b	(f_playerctrl).w		;is Sonic frozen?
		bne.s	.noswitch			;if yes, don't switch
		tst.b	(f_playerctrl2).w		;is Tails frozen?
		bne.s	.noswitch			;if yes, don't switch
		tst.b	(f_lockctrl).w		;is Sonic unable to control?
		bne.s	.noswitch			;if yes, don't switch
		tst.b	(f_lockctrlp2).w		;is Tails unable to control?
		bne.s	.noswitch			;if yes, don't switch
		cmpi.b	#id_Wait,obAnim(a0)	;standing still?
		bne.s	.noswitch			;if not, don't switch
		cmpi.b	#id_Wait,(v_player2+obAnim).w	;standing still?
		bne.s	.noswitch			;if not, don't switch

		cmpi.b	#9,(v_timemin).w ; have 9 minutes elapsed?
		bne.s	.switch	; if not, switch
		cmpi.b	#59,(v_timesec).w ; have 59 seconds elapsed?
		blt.w	.switch	; if not, branch
.noswitch:	;if 9:59, don't switch
		rts		


.switch:
		addq.l	#4,sp				;delay all other routines

		cmpi.b	#id_SuperAfterImg,(v_starsobj4+obID).w	;does afterimg exist
		bne.s	.noafterimg		
		move.l	(v_player2+obMap),(v_starsobj4+obMap).w	; load other player's mappings
		;move.l	(v_player2+obGfx),(v_starsobj4+obGfx).w	; load other player's art tile
.noafterimg
		move.b	(v_player+obID).w,(v_player+obRoutine).w	;back up id to obRoutine
		move.b	(v_player2+obID).w,(v_player2+obRoutine).w

		clr.b	(v_tailstails+obRoutine).w
		clr.b	(v_tailstails+obID).w		;"delete" tails tails

		move.b	(v_player2+obRoutine).w,(v_player+obID).w
		move.b	#id_Walk,(v_player+obAnim).w			;hide animation while players update
		move.b	#id_Run,(v_player+obPrevAni).w ; restart Sonic's animation
		bset	#1,(v_player+obStatus).w			;force set to air
		bclr	#3,(v_player+obStatus).w			;force get off object

		move.b	(v_player+obRoutine).w,(v_player2+obID).w	;switch characters	
		move.b	#id_Walk,(v_player2+obAnim).w			;hide animation while players update
		move.b	#id_Run,(v_player2+obPrevAni).w
		bset	#1,(v_player2+obStatus).w
		bclr	#3,(v_player2+obStatus).w

		move.w	#5,(v_player+flashtime).w
		move.w	#5,(v_player2+flashtime).w

		clr.b	(v_player+obRoutine).w				;clear obRoutine
		clr.b	(v_player2+obRoutine).w

		move.w	(v_player+obX).w,(v_player2+obX).w
		move.w	(v_player+obY).w,(v_player2+obY).w
		move.w	#sfx_Switch,d0
		jmp	(QueueSound2).l	; play "blip" sound
Sonic_SetSpeed:
		move.w	#son_maxspeed,(v_sonspeedmax).w ; Sonic's top speed
		move.w	#son_acceleration,(v_sonspeedacc).w ; Sonic's acceleration
		move.w	#son_deceleration,(v_sonspeeddec).w ; Sonic's deceleration
.chksuper:
		tst.b	(v_super).w
		beq.s	.chkshoes
		move.w	#son_maxspeed+$400,(v_sonspeedmax).w ; change Sonic's top speed
		move.w	#son_acceleration+$24,(v_sonspeedacc).w	; change Sonic's acceleration
		move.w	#son_deceleration*2,(v_sonspeeddec).w	; change Sonic's deceleration
		bra.s	.normal
.chkshoes:
		tst.b	(v_shoes).w	; have speedshoes?
		beq.s	.chkwater	; if not, check for water
		tst.w	shoetime(a0)	; check time remaining
		beq.s	.chkwater	; if no speedshoes time, check for water
		move.w	#son_maxspeed*2,(v_sonspeedmax).w	; double Sonic's top speed
		move.w	#son_acceleration*2,(v_sonspeedacc).w	; double Sonic's acceleration
		move.w	#son_deceleration,(v_sonspeeddec).w 	; set Sonic's deceleration (same as regular)
		bra.s	.normal
.chkwater:
		btst	#6,obStatus(a0)	
		beq.s	.normal
		move.w	#son_maxspeed/2,(v_sonspeedmax).w ; Sonic's top speed
		move.w	#son_acceleration/2,(v_sonspeedacc).w ; Sonic's acceleration
		move.w	#son_deceleration/2,(v_sonspeeddec).w ; Sonic's deceleration
.normal:
		rts
