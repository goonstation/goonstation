// Deluxe clonepods that automatically clone certain candidates from ghosts

/obj/machinery/clonepod/deluxe
	name = "cloning pod deluxe"
	perfect_clone = TRUE
	modifiable = FALSE
	meat_level = MAXIMUM_MEAT_LEVEL
	meat_used_per_tick = 0 // Infinite meat.....
	speed_bonus = SPEEDY_MODULE_SPEED_MULT
	var/spawn_cooldown = 10 SECONDS
	var/equip_job = FALSE //! Equip the player with their job's default equipment?
	var/equip_antag = FALSE //! Equip the player with their antag's default equipment?

	New()
		..()
		animate_rainbow_glow(src) // rgb shit cause it looks cool
		SubscribeToProcess()

	disposing()
		..()
		UnsubscribeProcess()

	process()
		if(!src.attempting && !ON_COOLDOWN(src, "attempt_clone", src.spawn_cooldown))
			SPAWN(0)
				src.attempt_clone()
		return..()

	ex_act(severity)
		return
	blob_act(power)
		return
	emp_act()
		return
	emag_act()
		return
	set_broken()
		return
	bullet_act(obj/projectile/P)
		return

	powered()
		return TRUE

	//make cloning faster, by a lot. lol, I gues speed modules don't do anything when I override this...
	healing_multiplier()
		return 15

	proc/get_candidates()
		. = list()
		for(var/client/C)
			if(isnewplayer(C.mob))
				continue //ABSOLUTELY FUCKING NOT
			if(!isdead(C.mob) || !C.mob.mind)
				continue
			// Not all target observers are real dead ghosts. Hivemind, Mentor mouse, etc.
			var/mob/dead/target_observer/target_observer = C.mob
			if(istype(target_observer) && !target_observer.is_respawnable)
				continue
			var/datum/mind/mind = C.mob.mind
			if(mind.get_player()?.dnr || !src.is_valid_candidate(mind))
				continue
			. |= mind

	proc/is_valid_candidate(var/datum/mind/mind)
		return TRUE

	proc/attempt_clone()
		var/list/datum/mind/candidates = src.get_candidates()
		if(!length(candidates))
			return
		var/datum/mind/mind = pick(candidates)
		var/mob/dead/ghost = mind.current
		ENSURE_TYPE(ghost)
		var/datum/job/job = find_job_in_controller_by_string(mind.assigned_role)
		// Determine traits
		var/datum/traitHolder/traits = ghost?.corpse?.traitHolder?.copy() || mind.current.traitHolder?.copy()
		traits ||= new()
		if(!length(traits.traits)) //Ghosts don't remember their traits. If they got gibbed somehow we need to rebuild them
			var/traits_to_add = mind.current.client.preferences.traitPreferences.traits_selected
			if(istype(job) && length(job.trait_list))
				traits_to_add |= job.trait_list
			for (var/trait in traits_to_add)
				traits.addTrait(trait)

		// Grow the clone
		if (src.growclone(mind.current, mind.current.real_name, mind, mind.current?.bioHolder, traits = traits, defects = new/datum/cloner_defect_holder))
			SPAWN(1)
				src.handle_clone(src.occupant)

	proc/handle_clone(var/mob/living/carbon/human/clone/clone)
		SHOULD_CALL_PARENT(TRUE)
		if(src.equip_job)
			clone.JobEquipSpawned(clone.mind.assigned_role, TRUE)
			if(!(src.equip_antag && (iswizard(clone) || isnukeop(clone) || ispirate(clone)))) //Some antag role equipment gives these items aswell
				clone.equip_sensory_items()
				clone.equip_body_traits()
		if(src.equip_antag)
			for(var/datum/antagonist/antag_role in clone.mind.antagonists)
				antag_role.give_equipment()
		return

/obj/machinery/clonepod/deluxe/full_equipment
	equip_job = TRUE
	equip_antag = TRUE

// A clone pod that will clone any dead player with any of the given assigned roles.
/obj/machinery/clonepod/deluxe/assigned_role
	var/list/role_names = list() //! Lists of job names this pod will clone

	is_valid_candidate(var/datum/mind/mind)
		return mind?.assigned_role in src.role_names

// Pod wars cloners
/obj/machinery/clonepod/deluxe/assigned_role/pod_wars
	equip_job = TRUE
/obj/machinery/clonepod/deluxe/assigned_role/pod_wars/nanotrasen
	name = "nanotrasen clone pod"
	role_names = list(/datum/job/special/pod_wars/nanotrasen::name, /datum/job/special/pod_wars/nanotrasen/commander::name)
/obj/machinery/clonepod/deluxe/assigned_role/pod_wars/syndicate
	name = "syndicate clone pod"
	mailgroups = list(MGA_SYNDICATE)
	role_names = list(/datum/job/special/pod_wars/syndicate::name, /datum/job/special/pod_wars/syndicate/commander::name)

// A clone pod that will clone any dead antagonists matching any of the given IDs
/obj/machinery/clonepod/deluxe/antagonist_role
	send_pda_messages = FALSE
	var/list/role_IDs = list() //Lists of role IDs this pod will clone

	is_valid_candidate(var/datum/mind/mind)
		for(var/role_ID in src.role_IDs)
			if(mind.get_antagonist(role_ID))
				return TRUE
		return FALSE

/obj/machinery/clonepod/deluxe/antagonist_role/syndicate_operative
	send_pda_messages = TRUE
	mailgroups = list(MGA_SYNDICATE)
	role_IDs = list(ROLE_NUKEOP_COMMANDER, ROLE_NUKEOP, ROLE_SYNDICATE_COMMANDER, ROLE_SYNDICATE_AGENT)

/obj/machinery/clonepod/deluxe/antagonist_role/syndicate_operative/with_equipment
	equip_job = TRUE
	equip_antag = TRUE
