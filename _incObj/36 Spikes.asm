; ---------------------------------------------------------------------------
; Object 36 - spikes
; ---------------------------------------------------------------------------

Spikes:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Spik_Index(pc,d0.w),d1
		jmp	Spik_Index(pc,d1.w)
; ===========================================================================
Spik_Index:	dc.w Spik_Main-Spik_Index
		dc.w Spik_Solid-Spik_Index

spik_origX = objoff_30		; start X position
spik_origY = objoff_32		; start Y position

Spik_Var:	dc.b 0,	$14		; frame number, object width
		dc.b 1,	$10
		dc.b 2,	4
		dc.b 3,	$1C
		dc.b 4,	$40
		dc.b 5,	$10
; ===========================================================================

Spik_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.l	#Map_Spike,obMap(a0)
		move.w	#make_art_tile(ArtTile_Spikes,0,0),obGfx(a0)
		ori.b	#4,obRender(a0)
		move.b	#4,obPriority(a0)
		move.b	obSubtype(a0),d0
		andi.b	#$F,obSubtype(a0)
		andi.w	#$F0,d0
		lea	(Spik_Var).l,a1
		lsr.w	#3,d0
		adda.w	d0,a1
		move.b	(a1)+,obFrame(a0)
		move.b	(a1)+,obActWid(a0)
		move.w	obX(a0),spik_origX(a0)
		move.w	obY(a0),spik_origY(a0)

Spik_Solid:	; Routine 2
		bsr.w	Spik_Type0x	; make the object move
		move.w	#4,d2
		cmpi.b	#5,obFrame(a0)	; is object type $5x ?
		beq.s	Spik_SideWays	; if yes, branch
		cmpi.b	#1,obFrame(a0)	; is object type $1x ?
		bne.s	Spik_Upright	; if not, branch
		move.w	#$14,d2

; Spikes types $1x and $5x face sideways

Spik_SideWays:
		move.w	#$1B,d1
		move.w	d2,d3
		addq.w	#1,d3
		move.w	obX(a0),d4
		lea	(v_player).w,a1			;collision stuff for player 1
		moveq	#p1_standing_bit,d6
		movem.l	d1-d4,-(sp)
		bsr.w	SolidObject_Always_SingleCharacter
		btst	#3,obStatus(a0)			;sonic touching object flag?	
		bne.w	.tails				;if not, go to tails
		cmpi.w	#1,d4				;sonic touch the side?
		bne.s	.tails				;if not, go to tails
		bsr.s	Spik_Hurt			;otherwise sonic may hurt
.tails:
		movem.l	(sp)+,d1-d4
		lea	(v_player2).w,a1		;collision stuff for player 2
		moveq	#p2_standing_bit,d6
		bsr.w	SolidObject_Always_SingleCharacter
		btst	#4,obStatus(a0)			;tails touching object flag?
		bne.w	Spik_Display			;if not, go to display
		cmpi.w	#1,d4				;tails touch the side?
		bne.w	Spik_Display			;if not, display
		bra.s	Spik_Hurt			;otherwise tails may hurt
; ===========================================================================

; Spikes types $0x, $2x, $3x and $4x face up or down

Spik_Upright:
		moveq	#0,d1
		move.b	obActWid(a0),d1
		addi.w	#$B,d1
		move.w	#$10,d2
		move.w	#$11,d3
		move.w	obX(a0),d4
		lea	(v_player).w,a1			;collision stuff for player 1
		moveq	#p1_standing_bit,d6
		movem.l	d1-d4,-(sp)
		bsr.w	SolidObject_SingleCharacter
		btst	#3,obStatus(a0)			;sonic touching object flag?
		beq.s	.sonicnospikehurt		;if not, do d4 check
		bsr.s	Spik_Hurt			;otherwise hurt sonic, then go to tails
		bra.s	.tails
.sonicnospikehurt:
		tst.w	d4				;touch the top/bottom?
		bpl.s	.tails				;if not, go to tails
		bsr.s	Spik_Hurt			;otherwise hurt sonic
.tails:
		movem.l	(sp)+,d1-d4
		lea	(v_player2).w,a1		;collision stuff for player 2
		moveq	#p2_standing_bit,d6		
		bsr.w	SolidObject_SingleCharacter
		btst	#4,obStatus(a0)			;tails touching object flag?
		beq.s	.tailsnospikehurt		;if not, do d4 check
		bra.s	Spik_Hurt			;otherwise hurt tails, then display
.tailsnospikehurt:
		tst.w	d4				;touch the top/bottom?
		bpl.w	Spik_Display			;if not, display
							;otherwise hurt tails

		;continue to Spik_Hurt

Spik_Hurt:
		tst.b	(v_invinc).w	; is Sonic invincible?
		bne.s	Spik_Display	; if yes, branch
		;btst	#4,obStatus(a0)		;was added, commented out new code is likely gone intentionally
		;bne.s	.checktailsflashtime
	if FixBugs
		; (Proper) Spike Bug Fix
		; https://info.sonicretro.org/SCHG_How-to:Change_Spike_behavior_in_Sonic_1
		;tst.w	(v_player+flashtime).w	; is Sonic invulnerable?
		tst.w	flashtime(a1)	; is Sonic invulnerable? a1 could be tails
		bne.s	Spik_Display		; if yes, branch
;		bra.s	.afterflashtime		;added
;.checktailsflashtime:
;		tst.w	(v_player2+flashtime).w	; is Tails invulnerable?
;		bne.s	Spik_Display		; if yes, branch
	endif
.afterflashtime:
		move.l	a0,-(sp)
		movea.l	a0,a2
		;btst	#4,obStatus(a0)
		;bne.s	.tailshit
		;lea	(v_player).w,a0
		;bra.s	.after
;.tailshit:
;		lea	(v_player2).w,a0
;.after:
		lea	(a1),a0			;move current player to a0

		cmpi.b	#4,obRoutine(a0)	;sonic in normal routines?
		bhs.s	loc_CF20		;if not, likely already hurt, branch

	;if Revision<>2|FixBugs
		move.l	obY(a0),d3
		move.w	obVelY(a0),d0
		ext.l	d0
		asl.l	#8,d0
		;remove revision 2 spike bug fix

	;else
		; --- REVXB ("Revision 2") Spike Bug Fix ---
		; REVXB is a mod of REV01 created for Sonic Mega Collection (2002), and
		; the only change made is this dirty spike bug fix. The above code was
		; relocated to unused vector entries at the start of the ROM (see "loc_E0"). 
		; Consider enabling "FixBugs" for a clean solution (see above).
		;tst.w	flashtime(a0)	; Is Sonic flashing after being hurt?
		;bne.s	loc_CF20	; If so, skip getting hurt
		;jmp	(loc_E0).l	; This is a copy of the above code that was pushed aside for this
loc_D5A2:
	;endif

		sub.l	d0,d3
		move.l	d3,obY(a0)
		jsr	(HurtSonic).l

loc_CF20:
		movea.l	(sp)+,a0

Spik_Display:
		out_of_range.w	DeleteObject,spik_origX(a0)			;flip order of code
		bra.w	DisplaySprite						;change from bsr.w
		;rts								;prevent display-after-free
; ===========================================================================

Spik_Type0x:
		moveq	#0,d0
		move.b	obSubtype(a0),d0
		add.w	d0,d0
		move.w	Spik_TypeIndex(pc,d0.w),d1
		jmp	Spik_TypeIndex(pc,d1.w)
; ===========================================================================
Spik_TypeIndex:	dc.w Spik_Type00-Spik_TypeIndex
		dc.w Spik_Type01-Spik_TypeIndex
		dc.w Spik_Type02-Spik_TypeIndex
; ===========================================================================

Spik_Type00:
		rts		; don't move the object
; ===========================================================================

Spik_Type01:
		bsr.w	Spik_Wait
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		add.w	spik_origY(a0),d0
		move.w	d0,obY(a0)	; move the object vertically
		rts
; ===========================================================================

Spik_Type02:
		bsr.w	Spik_Wait
		moveq	#0,d0
		move.b	objoff_34(a0),d0
		add.w	spik_origX(a0),d0
		move.w	d0,obX(a0)	; move the object horizontally
		rts
; ===========================================================================

Spik_Wait:
		tst.w	objoff_38(a0)		; is time delay = zero?
		beq.s	loc_CFA4	; if yes, branch
		subq.w	#1,objoff_38(a0)	; subtract 1 from time delay
		bne.s	locret_CFE6
		tst.b	obRender(a0)
		bpl.s	locret_CFE6
		move.w	#sfx_SpikesMove,d0
		jsr	(QueueSound2).l	; play "spikes moving" sound
		bra.s	locret_CFE6
; ===========================================================================

loc_CFA4:
		tst.w	objoff_36(a0)
		beq.s	loc_CFC6
		subi.w	#$800,objoff_34(a0)
		bcc.s	locret_CFE6
		move.w	#0,objoff_34(a0)
		move.w	#0,objoff_36(a0)
		move.w	#60,objoff_38(a0)	; set time delay to 1 second
		bra.s	locret_CFE6
; ===========================================================================

loc_CFC6:
		addi.w	#$800,objoff_34(a0)
		cmpi.w	#$2000,objoff_34(a0)
		blo.s	locret_CFE6
		move.w	#$2000,objoff_34(a0)
		move.w	#1,objoff_36(a0)
		move.w	#60,objoff_38(a0)	; set time delay to 1 second

locret_CFE6:
		rts
