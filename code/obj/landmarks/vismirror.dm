/* ===== Visual Contents ===== */

/obj/landmark/viscontents_spawn
	name = "visual mirror spawn"
	desc = "Links a pair of corresponding turfs in holy Viscontent Matrimony. You shouldnt be seeing this."
	icon = 'icons/effects/mapeditor.dmi'
	icon_state = "landmark"
	color = "#FF0000"
	/// target z-level to push it's contents to
	var/targetZ = 1
	/// always target the z level this landmark is on
	var/targetCurrentZ = FALSE
	/// x offset relative to the landmark, will cause visual jump effect due to set_loc not gliding
	var/xOffset = 0
	/// /y offset relative to the landmark, will cause visual jump effect due to set_loc not gliding
	var/yOffset = 0
	add_to_landmarks = FALSE
	deleted_on_start = FALSE
	/// modifier for restricting criteria of what gets warped by mirror
	var/warptarget_modifier = LANDMARK_VM_WARP_ALL
	var/novis = FALSE
	New(var/loc, var/man_xOffset, var/man_yOffset, var/man_targetZ, var/man_warptarget_modifier)
		if(global.current_state < GAME_STATE_PREGAME)
			src.setup(loc, man_xOffset, man_yOffset, man_targetZ, man_warptarget_modifier)
		else
			SPAWN(1)
				UNTIL(!global.loading_map, 1 MINUTE) // Mapload may take a while, but we still want to time out
				src.setup(loc, man_xOffset, man_yOffset, man_targetZ, man_warptarget_modifier)
		..()

	proc/setup(var/loc, var/man_xOffset, var/man_yOffset, var/man_targetZ, var/man_warptarget_modifier)
		if (man_xOffset) src.xOffset = man_xOffset
		if (man_yOffset) src.yOffset = man_yOffset
		if (src.targetCurrentZ) src.targetZ = get_z(src)
		else if (man_targetZ) src.targetZ = man_targetZ
		if (!isnull(man_warptarget_modifier)) src.warptarget_modifier = man_warptarget_modifier
		var/turf/T = get_turf(src)
		if (!T) return
		if(novis)
			var/turf/W = locate(src.x + xOffset, src.y + yOffset, src.targetZ)
			W.warptarget = T
			W.warptarget_modifier = warptarget_modifier
		else
			T.appearance_flags |= KEEP_TOGETHER
			T.vistarget = locate(src.x + xOffset, src.y + yOffset, src.targetZ)
			if (T.vistarget)
				if(warptarget_modifier)
					T.vistarget.warptarget = T
					T.vistarget.warptarget_modifier = warptarget_modifier
				T.updateVis()
				T.vistarget.fullbright = TRUE
				T.vistarget.RL_Init()
		qdel(src)

/obj/landmark/viscontents_spawn/same_z
	targetCurrentZ = TRUE
	color = "#aa00ff"

/obj/landmark/viscontents_spawn/no_vis
	name = "instant hole spawn"
	desc = "Point it at a turf. Stuff that goes there? goes here instead. Got it?"
	novis = TRUE

/obj/landmark/viscontents_spawn/no_warp
	warptarget_modifier = LANDMARK_VM_WARP_NONE
/// target turf for projecting its contents elsewhere
/turf/var/turf/vistarget = null
/// turfs to project speech to (overlaps with vistarget speech)
/turf/var/list/listening_turfs = null
/// turfs to project reachability of objects to  (overlaps somewhat with vistarget)
/turf/var/list/reachable_turfs = null
/// target turf for teleporting its contents elsewhere
/turf/var/turf/warptarget = null
/// control who gets warped to warptarget
/turf/var/turf/warptarget_modifier = null

/turf/proc/updateVis()
	if(vistarget)
		vistarget.overlays.Cut()
		vistarget.vis_contents += src
		var/obj/overlay/tile_effect/lighting/L = locate() in vistarget.vis_contents
		if(L)
			vistarget.vis_contents -= L
