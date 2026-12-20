; ---------------------------------------------------------------------------
; Object 38 - shield and invincibility stars
; ---------------------------------------------------------------------------

ShieldItem:
		moveq	#0,d0
		move.b	obRoutine(a0),d0
		move.w	Shi_Index(pc,d0.w),d1
		jmp	Shi_Index(pc,d1.w)
; ===========================================================================
Shi_Index:	dc.w Shi_Main-Shi_Index
		dc.w Shi_Shield-Shi_Index
		dc.w Shi_Stars-Shi_Index
; ===========================================================================

Shi_Main:	; Routine 0
		addq.b	#2,obRoutine(a0)
		move.l	#Map_Shield,obMap(a0)
		move.b	#4,obRender(a0)
		move.b	#1,obPriority(a0)
		move.b	#$10,obActWid(a0)
		tst.b	obAnim(a0)	; is object a shield?
		bne.s	.stars		; if not, branch
		move.w	#make_art_tile(ArtTile_Shield,0,0),obGfx(a0)	; shield specific code
		rts
; ===========================================================================

.stars:
		addq.b	#2,obRoutine(a0) ; goto Shi_Stars next
		move.w	#make_art_tile(ArtTile_Invincibility,0,0),obGfx(a0)	; shield specific code
		rts
; ===========================================================================

Shi_Shield:	; Routine 2
		tst.b	(v_invinc).w	; does Sonic have invincibility?
		bne.s	.remove		; if yes, branch
		tst.b	(f_timecount).w	;is time stopped?
		beq.w	.remove	; if yes, don't have shield
		tst.b	(v_shield).w	; does Sonic have shield?
		beq.s	.delete		; if not, branch
		move.w	(v_player+obX).w,obX(a0)
		move.w	(v_player+obY).w,obY(a0)
		move.b	(v_player+obStatus).w,obStatus(a0)
		lea	(Ani_Shield).l,a1
		jsr	(AnimateSprite).l

		move.b	obFrame(a0),d0		; load current frame to d0
		lea	ShieldStarDynPLC(pc),a2	; load shield/stars DPLCs to a2
		move.l	#Art_Shield,d6		; load uncompressed graphics pointer to d6
		move.w	#ArtTile_Shield*tile_size,d4 ; load art tile x $20 to d4 to get VRAM offset
		jsr	(LoadDynPLC).l		; load DPLCs

		jmp	(DisplaySprite).l

.remove:
		rts

.delete:
		jmp	(DeleteObject).l
; ===========================================================================

Shi_Stars:	; Routine 4
		tst.b	(v_invinc).w	; does Sonic have invincibility?
		beq.w	Shi_Start_Delete		; if not, branch
		tst.b	(f_timecount).w	;is time stopped?
		beq.w	Shi_Start_Delete	; if yes, don't have invincibility
		move.w	(v_trackpos).w,d0 ; get index value for tracking data
		move.b	obAnim(a0),d1

		;add code to fake having 4 trails since there is only 2
		;btst	#0,(v_framecount+1).w	; Even frame? (Think of it as 'every other number' logic)
		;beq.s	.evenframe			; If so, branch
		;addq.b	#2,d1			;change position of trail to further back
		;end of that
.evenframe:
		subq.b	#1,d1
		bra.s	.trail
; ===========================================================================

.trail_unused:	;	unused older trailing code that makes a much shorter trail
		lsl.b	#4,d1		; multiply animation number by 16
		addq.b	#4,d1
		sub.b	d1,d0
		move.b	objoff_30(a0),d1
		sub.b	d1,d0		; use earlier tracking data to create trail
		addq.b	#4,d1
		andi.b	#$F,d1
		move.b	d1,objoff_30(a0)
		bra.s	.b
; ===========================================================================

.trail:
		lsl.b	#3,d1		; multiply animation number by 8
		move.b	d1,d2
		add.b	d1,d1
		add.b	d2,d1		; multiply by 3
		addq.b	#4,d1
		sub.b	d1,d0
		move.b	objoff_30(a0),d1
		sub.b	d1,d0		; use earlier tracking data to create trail
		addq.b	#4,d1
		cmpi.b	#$18,d1
		blo.s	.a
		moveq	#0,d1

.a:
		move.b	d1,objoff_30(a0)

.b:
		lea	(v_tracksonic).w,a1
		lea	(a1,d0.w),a1
		move.w	(a1)+,obX(a0)
		move.w	(a1)+,obY(a0)
		move.b	(v_player+obStatus).w,obStatus(a0)
		lea	(Ani_Shield).l,a1
		jsr	(AnimateSprite).l

		;	make the shield use a DPLC
		;	https://info.sonicretro.org/SCHG_How-to:Optimize_Shield_and_Invincibility_Art

		cmpi.b	#1,obAnim(a0)		; is this the first invincibility object?
		bne.s	.display		; if not, don't spam the VDP with extra DMA transfers
		move.b	obFrame(a0),d0		; load current frame to d0
		lea	ShieldStarDynPLC(pc),a2	; load shield/stars DPLCs to a2
		move.l	#Art_Stars,d6		; load uncompressed graphics pointer to d6
		move.w	#ArtTile_Invincibility*tile_size,d4 ; load art tile x $20 to d4 to get VRAM offset
		jsr	(LoadDynPLC).l		; load DPLCs
.display:
		jmp	(DisplaySprite).l
; ===========================================================================

Shi_Start_Delete:	
		jmp	(DeleteObject).l