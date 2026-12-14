; ---------------------------------------------------------------------------
; Object 0B - pole that breaks (LZ)
; ---------------------------------------------------------------------------

Pole:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Pole_Index(pc,d0.w),d1
		jmp	Pole_Index(pc,d1.w)
; ===========================================================================
Pole_Index:	dc.w Pole_Main-Pole_Index
		dc.w Pole_Action-Pole_Index
		dc.w Pole_Display-Pole_Index

pole_time = objoff_30		; time between grabbing the pole & breaking
pole_grabbed = objoff_32		; flag set when Sonic grabs the pole
; ===========================================================================

Pole_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.l	#Map_Pole,obMap(a0)
		move.w	#make_art_tile(ArtTile_LZ_Pole,2,0),obGfx(a0)
		move.b	#4,obRender(a0)
		move.b	#8,obActWid(a0)
		move.b	#4,obPriority(a0)
		move.b	#$E1,obColType(a0)
		moveq	#0,d0
		move.b	obSubtype(a0),d0 ; get object type
		mulu.w	#60,d0		; multiply by 60 (1 second)
		move.w	d0,pole_time(a0) ; set breakage time

Pole_Action:	; Routine 2
		lea	(v_player).w,a1		;first check player 1
		move.w	(v_jpadhold1).w,d1	;here are normal p1 inputs
		moveq	#0,d5			;p1 bit
		bsr.s	.grabbed
.tailsgrab:
		lea	(v_player2).w,a1		;then check player 2
		move.w	(v_jpadhold1p2).w,d1	;here are normal p2 inputs
		bsr.s	.decideinputs		;then decide what inputs to use
		moveq	#1,d5				;p2 bit
		bra.s	.grabbed
.decideinputs:
		tst.w	(v_tailscontrol).w		;is human controlled?
		bne.s	.inputsdecided			;if yes, branch
		move.w	(v_jpadhold2).w,d1	;use p1 logical controls
		cmpi.b	#id_TailsPlayer,obID(a1)	;is tails player?
		bne.s	.inputsdecided				;if not, p1 inputs
		move.w	(v_jpadhold2p2).w,d1	;use p2 logical controls
.inputsdecided:
		rts

.grabbed:
		btst	d5,pole_grabbed(a0) ; has pole already been grabbed?		;was tst.b
		beq.w	.grab		; if not, branch
		tst.w	pole_time(a0)
		beq.s	.moveup
		subq.w	#1,pole_time(a0) ; decrement time until break
		bne.s	.moveup
		move.b	#1,obFrame(a0)	; break the pole
		bra.s	.release
; ===========================================================================

.moveup:
		;lea	(v_player).w,a1
		move.w	obY(a0),d0
		subi.w	#$18,d0
		btst	#bitUp+8,d1			;(v_jpadhold1).w ; is "up" pressed?
		;add +8 to make hold input?
		beq.s	.movedown	; if not, branch
		subq.w	#1,obY(a1)	; move Sonic up
		cmp.w	obY(a1),d0
		blo.s	.movedown
		move.w	d0,obY(a1)

.movedown:
		addi.w	#$24,d0
		btst	#bitDn+8,d1				;(v_jpadhold1).w ; is "down" pressed?
		beq.s	.letgo		; if not, branch
		addq.w	#1,obY(a1)	; move Sonic down
		cmp.w	obY(a1),d0
		bhs.s	.letgo
		move.w	d0,obY(a1)

.letgo:
		;move.b	(v_jpadpress2).w,d0
		andi.w	#btnABC,d1			;d0	; is A/B/C pressed?
		beq.w	Pole_Display	; if not, branch

.release:
		clr.b	obColType(a0)
		;addq.b	#2,obRoutine(a0) ; goto Pole_Display next
		move.b	#4,obRoutine(a0) ; goto Pole_Display next
		;clr.b	(f_playerctrl).w
		;clr.b	(f_wtunnelallow).w
		btst	#0,pole_grabbed(a0) ; has pole already been grabbed by Sonic?
		beq.w	.tailschkgrab		; if not, check for tails
		bsr.s	.sonicfell		;drop sonic off the pole
.tailschkgrab:
		btst	#1,pole_grabbed(a0) ; has pole already been grabbed by Tails?
		beq.w	.afterfell		; if not, branch
.tailsfell:						;drop tails
		clr.b	(f_playerctrl2).w
		bclr	#1,(f_wtunnelallow).w ; enable wind tunnel for tails
		bclr	#1,pole_grabbed(a0) ; begin countdown to breakage
		bra.s	.afterfell
.sonicfell:
		clr.b	(f_playerctrl).w
		bclr	#0,(f_wtunnelallow).w ; enable wind tunnel for Sonic
		bclr	#0,pole_grabbed(a0) ; begin countdown to breakage
		rts
.afterfell:
		;clr.b	pole_grabbed(a0)
		bra.w	Pole_Display
; ===========================================================================

.grab:
		tst.b	obColType(a0)	;is the pole already intangible?
		beq.w	Pole_Display	; if yes, don't grab it

		tst.b	obColProp(a0)	; has anyone touched the pole?
		beq.w	Pole_Display	; if not, branch
	lea	(v_player).w,a1 ; a1=character
	bclr	#0,obColProp(a0)	;has Sonic touched the pole?
	beq.s	.player2hit		;if not, check for Tails
	clr.b	(f_tailscarrysonic).w	;stop carrying sonic right now
	bsr.s	.chkgrabpole		;otherwise, Sonic gets the pole, then check for Tails
.player2hit:
	lea	(v_player2).w,a1 ; a1=character
	bclr	#1,obColProp(a0)	;has Tails touched the pole?
	beq.w	.noonehit		;if not, assume noone valid hit it, clear collision then display
	bsr.s	.chkgrabpole		;otherwise, Tails hit it
.noonehit:
		clr.b	obColProp(a0)
		bra.s	Pole_Display
.chkgrabpole:
		;move.w	obX(a0),d0			;remove this collision check
		;addi.w	#$14,d0				;originally used to make sure sonic is further to the right
		;cmp.w	obX(a1),d0			;of the pole, but causes issue with tails, no one grabs
		;bhs.s	Pole_Display			;remove

		clr.b	obColProp(a0)
		cmpi.b	#4,obRoutine(a1)
		bhs.s	Pole_Display
		clr.w	obVelX(a1)	; stop Sonic moving
		clr.w	obVelY(a1)	; stop Sonic moving
		move.w	obX(a0),d0
		addi.w	#$14,d0
		move.w	d0,obX(a1)

		bclr	#0,obStatus(a1)
		move.b	#id_Hang,obAnim(a1) ; set Sonic's animation to "hanging" ($11)

		cmpa.w	#v_player,a1	; is the character player 1?		;added
		beq.s	.soniclockctrl			;if yes, branch
.tailslockctrl:
		move.b	#1,(f_playerctrl2).w ; lock controls
		bset	#1,(f_wtunnelallow).w ; disable wind tunnel for tails
		bset	#1,pole_grabbed(a0) ; begin countdown to breakage
		clr.b	(v_tailscpujump).w		;clear jumping flag so he doesn't break the pole
		bra.s	Pole_Display
.soniclockctrl:
		move.b	#1,(f_playerctrl).w ; lock controls

		;move.b	#1,(f_wtunnelallow).w ; disable wind tunnel		;old

		bset	#0,(f_wtunnelallow).w ; disable wind tunnel
		bset	#0,pole_grabbed(a0) ; begin countdown to breakage

Pole_Display:	; Routine 4
		bra.w	RememberState
