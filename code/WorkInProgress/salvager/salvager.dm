// Salvager Gear

/obj/item/salvager
	name = "salvage reclaimer"
	desc = "A strange hodgepodge of industrial equipment used to break apart equipment and structures and reclaim the material.  A retractable crank acts as a great belt hook and recharging aid."
	icon = 'icons/obj/items/device.dmi'
	inhand_image_icon = 'icons/mob/inhand/hand_tools.dmi'
	icon_state = "salvager"
	item_state = "salvager"
	flags = TABLEPASS | CONDUCT
	c_flags = ONBELT
	force = 10.0
	throwforce = 10.0
	throw_speed = 1
	throw_range = 5
	two_handed = 1
	w_class = W_CLASS_NORMAL
	m_amt = 50000
	stamina_damage = 15
	stamina_cost = 15
	stamina_crit_chance = 5
	inventory_counter_enabled = 1
	/// do we really actually for real want this to work in adventure zones?? just do this with varedit dont make children with this on
	var/really_actually_bypass_z_restriction = FALSE
	var/decon_time_mult = 1

	New()
		..()
		var/cell = new/obj/item/ammo/power_cell
		AddComponent(/datum/component/cell_holder, new_cell=cell, chargable=TRUE, max_cell=100, swappable=FALSE)
		RegisterSignal(src, COMSIG_UPDATE_ICON, /atom/proc/UpdateIcon)
		UpdateIcon()

	proc/get_welding_positions()
		var/start = list(-15,15)
		var/stop = list(15,-15)
		. = list(start,stop)

	update_icon()
		var/list/ret = list()
		if (SEND_SIGNAL(src, COMSIG_CELL_CHECK_CHARGE, ret) & CELL_RETURNED_LIST)
			inventory_counter.update_percent(ret["charge"], ret["max_charge"])
		else
			inventory_counter.update_text("-")

	attack_self(mob/user as mob)
		actions.start(new /datum/action/bar/icon/crankit(user, src), user)

	afterattack(atom/A, mob/user as mob)
		if ((isrestrictedz(user.z) || isrestrictedz(A.z)) && !src.really_actually_bypass_z_restriction)
			boutput(user, "\The [src] won't work here for some reason. Oh well!")
			return

		if (BOUNDS_DIST(get_turf(src), get_turf(A)) > 0)
			return
		else if (istype(A, /turf/simulated/wall))
			. = 20 SECONDS
			if (istype(A, /turf/simulated/wall/r_wall) || istype(A, /turf/simulated/wall/auto/reinforced))
				. += 5 SECONDS
			else if (istype(A, /turf/simulated/wall/auto/shuttle))
				return

			var/turf/simulated/wall/W = A
			. *= max(W.health/initial(W.health),0.1)

		else if (istype(A, /turf/simulated/floor))
			var/turf/simulated/floor/floor_turf = A
#ifdef UNDERWATER_MAP
			. = 45 SECONDS
#else
			. = 30 SECONDS
#endif
			if(floor_turf.broken)
				. -= 5 SECONDS
			if(!floor_turf.intact)
				. -= 5 SECONDS
		else if (istype(A, /obj/machinery/door/airlock)||istype(A, /obj/machinery/door/unpowered/wood))
			var/obj/machinery/door/airlock/AL = A
			if (AL.hardened == 1)
				boutput(user, SPAN_ALERT("\The [AL] is reinforced against deconstruction!"))
				return
			. = 30 SECONDS
		else if (istype(A, /obj/structure/girder))
			. = 10 SECONDS
		else if (istype(A, /obj/mesh/grille))
			. = 6 SECONDS
			var/obj/mesh/grille/the_grille = A
			. *= max(the_grille.health/the_grille.health_max,0.1)
		else if (istype(A, /obj/window))
			. = 10 SECONDS
		else if (istype(A, /obj/lattice))
			. = 5 SECONDS
		else if( isobj(A) )
			var/obj/O = A

			// Based on /obj/item/deconstructor/proc/afterattack()
			var/decon_complexity = O.build_deconstruction_buttons()
			if (!decon_complexity)
				boutput(user, SPAN_ALERT("[O] cannot be deconstructed."))
				return

			if (istext(decon_complexity))
				boutput(user, SPAN_ALERT("[decon_complexity]"))
				return

			if(locate(/mob/living) in O)
				boutput(user, SPAN_ALERT("You cannot deconstruct [O] while someone is inside it!"))
				return

			if (isrestrictedz(O.z) && !isitem(A))
				boutput(user, SPAN_ALERT("You cannot bring yourself to deconstruct [O] in this area."))
				return

			. += 5 SECONDS
			. += decon_complexity * 3 SECONDS
			boutput(user, "You start to destructively deconstruct [A].")

		if(user && HAS_ATOM_PROPERTY(user, PROP_MOB_FAST_BUILD))
			. = round(. * 0.75)

		. *= src.decon_time_mult

		if(.)
			. = max(., 2 SECONDS)
			icon_state = "salvager-on"
			item_state = "salvager-on"
			user.update_inhands()
			var/positions = src.get_welding_positions()
			actions.start(new /datum/action/bar/private/welding/salvage(user, A, ., /obj/item/salvager/proc/weld_action, \
				list(A, user), null, positions[1], positions[2], src),user)

	proc/weld_action(atom/A, mob/user as mob)
		icon_state = "salvager"
		item_state = "salvager"
		user.update_inhands()

		if (istype(A, /turf/simulated/wall/r_wall) || istype(A, /turf/simulated/wall/auto/reinforced))
			var/turf/simulated/wall/W = A
			W.dismantle_wall(prob(10))
			log_construction(user, "deconstructs a reinforced wall into a normal wall ([A])")
			return

		else if (istype(A, /turf/simulated/wall))
			var/turf/simulated/wall/W = A
			W.dismantle_wall(prob(33))
			log_construction(user, "deconstructs a wall ([A])")

		else if (istype(A, /turf/simulated/floor))
			var/turf/simulated/floor/F = A
			if (prob(50))
				var/atom/movable/B = new /obj/item/raw_material/scrap_metal
				B.set_loc(get_turf(A))
				if (F.material)
					B.setMaterial(F.material)
				else
					var/datum/material/M = getMaterial("steel")
					B.setMaterial(M)
			F.ReplaceWithSpace()
			log_construction(user, "removes flooring ([A])")

		else if (istype(A, /obj/machinery/door/airlock)||istype(A, /obj/machinery/door/unpowered/wood))
			for(var/i in 1 to 3)
				if (prob(50))
					var/atom/movable/B = new /obj/item/raw_material/scrap_metal
					B.set_loc(get_turf(A))
					if (A.material)
						B.setMaterial(A.material)
					else
						var/datum/material/M = getMaterial("steel")
						B.setMaterial(M)

			log_construction(user, "deconstructs an airlock ([A])")
			qdel(A)

		else if (istype(A, /obj/structure/girder))
			var/atom/movable/B = new /obj/item/raw_material/scrap_metal(get_turf(A))

			if (A.material)
				B.setMaterial(A.material)
			else
				var/datum/material/M = getMaterial("steel")
				B.setMaterial(M)

			log_construction(user, "deconstructs a girder ([A])")
			qdel(A)

		else if (istype(A, /obj/window))
			for(var/i in 1 to 3)
				var/atom/movable/B = new /obj/item/raw_material/shard(get_turf(A))
				if (A.material)
					B.setMaterial(A.material)
				else
					var/datum/material/M = getMaterial("glass")
					B.setMaterial(M)
			log_construction(user, "deconstructs a ([A])")
			qdel(A)

		else if (istype(A, /obj/mesh/grille))
			var/atom/movable/B
			if(prob(20))
				B = new /obj/item/raw_material/scrap_metal(get_turf(A))

				if (A.material)
					B.setMaterial(A.material)
				else
					var/datum/material/M = getMaterial("steel")
					B.setMaterial(M)

			log_construction(user, "deconstructs a grille ([A])")
			qdel(A)

		else if (istype(A, /obj/lattice))
			var/atom/movable/B = new /obj/item/raw_material/scrap_metal
			B.set_loc(get_turf(A))
			if (A.material)
				B.setMaterial(A.material)
			else
				var/datum/material/M = getMaterial("steel")
				B.setMaterial(M)
			log_construction(user, "deconstructs a lattice ([A])")
			qdel(A)
		else if(isobj(A))
			var/obj/O = A
			if(O.deconstruct_flags)
				var/atom/movable/B
				var/scrap = 1
				scrap += HAS_ALL_FLAGS( O.deconstruct_flags, DECON_SCREWDRIVER)
				scrap += HAS_ALL_FLAGS( O.deconstruct_flags, DECON_WRENCH)
				scrap += HAS_ALL_FLAGS( O.deconstruct_flags, DECON_CROWBAR)
				scrap += HAS_ALL_FLAGS( O.deconstruct_flags, DECON_WELDER) * 2
				if(O.deconstruct_flags & DECON_WIRECUTTERS)
					new /obj/item/cable_coil/cut/small(get_turf(A))
				for(var/i in 1 to scrap)
					B = new /obj/item/raw_material/scrap_metal(get_turf(A))
					if (A.material)
						B.setMaterial(A.material)
					else
						var/datum/material/M = getMaterial("steel")
						B.setMaterial(M)
				log_construction(user, "deconstructs a ([A])")
				qdel(A)

	proc/log_construction(mob/user as mob, var/what)
		logTheThing(LOG_STATION, user, "[what] using \the [src] at [user.loc.loc] ([log_loc(user)])")

	proc/use_power(watts)
		if(watts == 0 || !(SEND_SIGNAL(src, COMSIG_CELL_USE, watts) & CELL_INSUFFICIENT_CHARGE))
			. = TRUE

	proc/check_power(watts)
		if(watts == 0 || !(SEND_SIGNAL(src, COMSIG_CELL_CHECK_CHARGE, watts) & CELL_INSUFFICIENT_CHARGE))
			return TRUE

/datum/action/bar/private/welding/salvage
	onUpdate()
		if(QDELETED(target))
			interrupt(INTERRUPT_ALWAYS)
			return
		..()
		if(istype(target, /turf/simulated/wall))
			var/turf/simulated/wall/W = target
			W.health -= 5
			if (istype(W, /turf/simulated/wall/r_wall) || istype(W, /turf/simulated/wall/auto/reinforced))
				W.health -= 5
		else if(istype(target, /obj/mesh/grille))
			var/obj/mesh/grille/the_grille = target
			the_grille.health -= 5

		var/obj/item/salvager/S = src.call_proc_on
		if(istype(S))
			if(!S.use_power(1))
				resumable = FALSE
				interrupt(INTERRUPT_ALWAYS)
				boutput(owner,"\The [S] is out of power!")

		if(!ON_COOLDOWN(S,"welding_sound", rand(5 SECONDS, 10 SECONDS)))
			playsound(owner, list('sound/items/Welder.ogg', 'sound/items/Welder2.ogg')[1], 20, 1)

	onDelete()
		var/obj/item/salvager/S = src.call_proc_on
		if(istype(S))
			S.icon_state = "salvager"
			S.item_state = "salvager"
			var/mob/M = owner
			if(istype(M))
				M.update_inhands()
		..()


/obj/item/door_hacker
	name = "door hacker"
	desc = "A device that can be used automate the processing of finding out what wires do what in doors."
	icon = 'icons/obj/items/device.dmi'
	icon_state = "door_hacker-off"

	flags = TABLEPASS| CONDUCT
	tool_flags = TOOL_PULSING
	w_class = W_CLASS_SMALL

	afterattack(atom/target, mob/user, reach, params)
		..()

		var/obj/machinery/door/airlock/target_door = target
		if(istype(target_door))
			if(!target_door.panel_open)
				boutput(user, "You need open the access to the panel first!")
				return
			actions.start(new /datum/action/bar/icon/door_hack(user, src, target_door), user)

/datum/action/bar/icon/door_hack
	duration = 5 SECONDS
	icon = 'icons/obj/items/device.dmi'
	icon_state = "door_hacker-on"

	var/obj/item/tool
	var/obj/machinery/door/airlock/target
	var/index

	New(owner, tool, door)
		..()
		if (owner)
			src.owner = owner
		if (tool)
			src.tool = tool
		if (door)
			src.target = door
		if(!index)
			index = 1

	onStart()
		..()
		tool.icon_state = "door_hacker-on"

	onUpdate()
		..()
		var/mob/living/M = owner
		if(!M.find_in_hand(src.tool) || !target.panel_open || !IN_RANGE(owner, target, 1))
			..()
			interrupt(INTERRUPT_ALWAYS)
			return

		var/color = target.wire_colors[index]
		var/wire_color_index = target.wire_colors[color]
		if(prob(5))
			target.pulse(wire_color_index)

	onInterrupt(flag)
		. = ..()
		if(!(flag & INTERRUPT_ACTION))
			src.resumable = FALSE
		tool.icon_state = "door_hacker-off"

	onEnd()
		var/color = target.wire_colors[index]
		var/wire_color_index = target.wire_colors[color]
		if(prob(10))
			target.pulse(wire_color_index)

		var/function = ""
		switch(airlockWireColorToIndex[wire_color_index])
			if(AIRLOCK_WIRE_MAIN_POWER1, AIRLOCK_WIRE_MAIN_POWER2)
				function = "for power"
			if (AIRLOCK_WIRE_DOOR_BOLTS)
				function = "controls the bolts"
			if (AIRLOCK_WIRE_BACKUP_POWER1, AIRLOCK_WIRE_BACKUP_POWER2)
				function = "for power"
			if (AIRLOCK_WIRE_AI_CONTROL)
				function = "for AI control"
			if (AIRLOCK_WIRE_ELECTRIFY)
				function = "electrifies the door"
			if(AIRLOCK_WIRE_SAFETY)
				function = "for safety"
			if(AIRLOCK_WIRE_IDSCAN)
				function = "for the ID scanner"
			if(AIRLOCK_WIRE_OPEN_DOOR)
				function = "for door activation"
		boutput(owner,"[tool] display indicates the [color] wire is [function].")

		if(index++ < length(target.wire_colors))
			src.onRestart()
		else
			..()
			boutput(owner,"[src.tool] is complete.")
			tool.icon_state = "door_hacker-off"


/obj/item/storage/box/salvager_frame_compartment
	name = "electronics frame compartment"
	desc = "A special compartment designed to neatly and safely store deconstructed electronics and machinery frames."
	max_wclass = W_CLASS_HUGE
	can_hold = list(/obj/item/electronics/frame)
	slots = 8

	attack_hand(mob/user)
		if (src.stored)
			src.stored.hide_hud(user)
			// in case its somehow attacked without opening where its stored
			if (user.s_active)
				user.detach_hud(user.s_active)
				user.s_active = null
			src.storage.show_hud(user)
		else
			. = ..()

	set_loc(newloc, storage_check)
		. = ..()
		if(istype(newloc,/obj/item/storage/backpack/salvager))
			src.anchored = TRUE


/obj/item/storage/grenade_pouch/salvager_distract
	spawn_contents = list(/obj/item/old_grenade/smoke=3,/obj/item/chem_grenade/flashbang = 2)


