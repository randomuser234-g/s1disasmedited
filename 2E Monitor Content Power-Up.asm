; ---------------------------------------------------------------------------
; Object 2E - contents of monitors
; ---------------------------------------------------------------------------

PowerUp:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Pow_Index(pc,d0.w),d1
		jsr	Pow_Index(pc,d1.w)
		bra.w	DisplaySprite
; ===========================================================================
Pow_Index:	dc.w Pow_Main-Pow_Index
		dc.w Pow_Move-Pow_Index
		dc.w Pow_Delete-Pow_Index
; ===========================================================================

Pow_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.w	#make_art_tile(ArtTile_Monitor,0,0),obGfx(a0)
		move.b	#$24,obRender(a0)
		move.b	#3,obPriority(a0)
		move.b	#8,obActWid(a0)
		move.w	#-$300,obVelY(a0)
		moveq	#0,d0
		move.b	obAnim(a0),d0	; get subtype
		addq.b	#2,d0
		move.b	d0,obFrame(a0)	; use correct frame
		movea.l	#Map_Monitor,a1
		add.b	d0,d0
		adda.w	(a1,d0.w),a1
		addq.w	#1,a1
		move.l	a1,obMap(a0)

Pow_Move:	; Routine 2
		tst.w	obVelY(a0)	; is object moving?
		bpl.w	Pow_Checks	; if not, branch
		bsr.w	SpeedToPos
		addi.w	#$18,obVelY(a0)	; reduce object speed
		rts
; ===========================================================================

Pow_Checks:
		addq.b	#2,obRoutine(a0)
		move.w	#29,obTimeFrame(a0) ; display icon for half a second

Pow_ChkEggman:
		move.b	obAnim(a0),d0
		cmpi.b	#1,d0		; does monitor contain Eggman?
		bne.s	Pow_ChkSonic	;if not, move on

		lea	(v_player).w,a0	;this line moves sonic to be hurt instead of eggman monitor
		jsr	React_ChkHurt	; Eggman monitor hurts Sonic
		btst	#6,obStatus(a0)	;is Sonic underwater?
		beq.s	Eggman_rts	;if not, then do nothing
		cmpi.w	#12,(v_air).w	;12 air remaining?
		blt.s	Eggman_rts	; if air is already less than 12, do nothing
		move.w	#12,(v_air).w	;lower sonic's air to 12, close to drowning
Eggman_rts:
		rts	
; ===========================================================================

Pow_ChkSonic:
		cmpi.b	#2,d0		; does monitor contain Sonic?
		bne.s	Pow_ChkShoes

ExtraLife:
		addq.b	#1,(v_lives).w	; add 1 to the number of lives you have
		addq.b	#1,(f_lifecount).w ; update the lives counter
		move.w	#bgm_ExtraLife,d0
		jmp	(QueueSound1).l	; play extra life music
; ===========================================================================

Pow_ChkShoes:
		cmpi.b	#3,d0		; does monitor contain speed shoes?
		bne.s	Pow_ChkShield

		tst.b	(v_super).w	; is Sonic already Super?
		bne.w	Pow_ChkEnd		; if yes, don't change his speed

		move.b	#1,(v_shoes).w	; speed up the BG music
		move.w	#$4B0,(v_player+shoetime).w	; time limit for the power-up

		;later git disassembly change

		move.w	#son_maxspeed*2,(v_sonspeedmax).w	; double Sonic's top speed
		move.w	#son_acceleration*2,(v_sonspeedacc).w	; double Sonic's acceleration

		; In the prototype, Sonic's deceleration was $40 for his regular state and
		; $80 when having speed shoes. While the former was doubled in the final
		; game, the latter was not. It's hard to tell whether or not this was simply
		; an oversight, or an intentional design choice.
		move.w	#son_deceleration,(v_sonspeeddec).w 	; set Sonic's deceleration (same as regular)
		move.w	#bgm_Speedup,d0
		jmp	(QueueSound1).l		; Speed up the music
; ===========================================================================

Pow_ChkShield:
		cmpi.b	#4,d0		; does monitor contain a shield?
		bne.s	Pow_ChkInvinc

		move.b	#1,(v_shield).w	; give Sonic a shield
		move.b	#id_ShieldItem,(v_shieldobj).w ; load shield object ($38)
		move.w	#sfx_Shield,d0
		jmp	(QueueSound1).l	; play shield sound
; ===========================================================================

Pow_ChkInvinc:
		cmpi.b	#5,d0		; does monitor contain invincibility?
		bne.s	Pow_ChkRings

		tst.b	(v_super).w	; is Sonic already Super?
		bne.w	Pow_ChkEnd		; if yes, don't give him invincibility

		move.b	#1,(v_invinc).w	; make Sonic invincible
		move.w	#$4B0,(v_player+invtime).w ; time limit for the power-up
		move.b	#id_ShieldItem,(v_starsobj1).w ; load stars object ($3801)
		move.b	#1,(v_starsobj1+obAnim).w
		move.b	#id_ShieldItem,(v_starsobj2).w ; load stars object ($3802)
		move.b	#2,(v_starsobj2+obAnim).w
		;move.b	#id_ShieldItem,(v_starsobj3).w ; load stars object ($3803)
		;move.b	#3,(v_starsobj3+obAnim).w
		;move.b	#id_ShieldItem,(v_starsobj4).w ; load stars object ($3804)
		;move.b	#4,(v_starsobj4+obAnim).w
		tst.b	(f_lockscreen).w ; is boss mode on?
		bne.s	Pow_NoMusic	; if yes, branch
	if Revision<>0
		cmpi.w	#$C,(v_air).w
		bls.s	Pow_NoMusic
	endif
		move.w	#bgm_Invincible,d0
		jmp	(QueueSound1).l ; play invincibility music
; ===========================================================================

Pow_NoMusic:
		rts
; ===========================================================================

Pow_ChkRings:
		cmpi.b	#6,d0		; does monitor contain 10 rings?
		bne.s	Pow_ChkS

		addi.w	#10,(v_rings).w	; add 10 rings to the number of rings you have
		ori.b	#1,(f_ringcount).w ; update the ring counter
		cmpi.w	#100,(v_rings).w ; check if you have 100 rings
		blo.s	Pow_RingSound
		bset	#1,(v_lifecount).w
		beq.w	ExtraLife
		cmpi.w	#200,(v_rings).w ; check if you have 200 rings
		blo.s	Pow_RingSound
		bset	#2,(v_lifecount).w
		beq.w	ExtraLife

Pow_RingSound:
		move.w	#sfx_Ring,d0
		jmp	(QueueSound1).l	; play ring sound
; ===========================================================================

Pow_ChkS:
		cmpi.b	#7,d0		; does monitor contain 'S'?
		bne.s	Pow_ChkGogles
		addi.w	#50,(v_rings).w	; add 50 rings to the number of rings you have
		ori.b	#1,(f_ringcount).w ; update the ring counter
		tst.b	(v_super).w	; is Sonic already Super?
		bne.w	Pow_ChkEnd		; if yes, don't turn super again
		lea	(v_player).w,a0	;move sonic as target so transform animation works
		jmp	Sonic_GoSuper	;'S' monitor turns Sonic super
		rts
Pow_ChkGogles:
		cmpi.b	#8,d0		; does monitor contain 'Goggles'?
		bne.s	Pow_ChkTails
		jmp	Pow_ChkEnd	

Pow_ChkTails:
		cmpi.b	#$A,d0		; does monitor contain Tails?
		bne.s	Pow_ChkKnuckles
		jmp	ExtraLife

Pow_ChkKnuckles:
		cmpi.b	#$B,d0		; does monitor contain Knuckles?
		bne.s	Pow_ChkEnd
		jmp	ExtraLife


Pow_ChkEnd:
		rts		;  goggles monitors do nothing
; ===========================================================================

Pow_Delete:	; Routine 4
		subq.w	#1,obTimeFrame(a0)
		bmi.w	DeleteObject	; delete after half a second
		rts
