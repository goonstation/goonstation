// customized version of the slippery element that supports leaving a trail behind and shrinking the atom
/datum/element/slippery_trail/Attach(atom/movable/target)
	if (!istype(target))
		return DCS::ERR::ELEMENT_INCOMPATIBLE

	src.RegisterSignal(target, COMSIG_ATOM_CROSSED, PROC_REF(slip))
	src.RegisterSignal(target, COMSIG_MOVABLE_SET_LOC, PROC_REF(make_trail))
	src.RegisterSignal(target, COMSIG_ATOM_SLIP_END, PROC_REF(on_slip_end))
	. = ..()

/datum/element/slippery_trail/Detach(atom/movable/target)
	src.UnregisterSignal(target, COMSIG_ATOM_CROSSED)
	src.UnregisterSignal(target, COMSIG_MOVABLE_SET_LOC)
	src.UnregisterSignal(target, COMSIG_ATOM_SLIP_END)
	. = ..()

/datum/element/slippery_trail/proc/slip(atom/movable/target, mob/living/carbon/victim)
	if (!istype(victim) || istype(target.loc, /turf/space))
		return

	if (isitem(target))
		var/obj/item/I = target
		LAZYLISTADDUNIQUE(victim.attached_objs, I)
		I.glide_size = victim.glide_size

	if (target.transform.a > 0.2 && victim.slip(walking_matters = TRUE, ignore_actual_delay = TRUE, throw_type = THROW_PEEL_SLIP, params = list("slip_obj" = target)))
		boutput(victim, SPAN_NOTICE("You slip on [target]!"))
		if (victim.bioHolder.HasEffect("clumsy"))
			victim.changeStatus("knockdown", 5 SECONDS)
			JOB_XP(victim, "Clown", 2)

		else if (prob(20))
			var/mob/M = global.ckey_to_mob(target.get_last_ckey())
			JOB_XP(M, "Clown", 1)

	else
		src.on_slip_end(target, victim)

/datum/element/slippery_trail/proc/make_trail(atom/movable/target, atom/oldloc)
	if (isturf(oldloc) && isturf(target.loc))
		if (istype(target.loc, /turf/simulated))
			var/turf/simulated/T = target.loc
			T.wetify(2, 20 SECONDS)
		//shrink slightly
		var/matrix/M = target.transform.Scale(0.90)

		// units_to_remove = src.reagents.total_volume * 0.90
		animate(target, transform=M, time=0.2 SECONDS)

		src.check_should_exist(target)

/datum/element/slippery_trail/proc/on_slip_end(atom/movable/target, mob/living/carbon/victim)
	if (!istype(victim))
		return

	if (isitem(target))
		var/obj/item/I = target
		LAZYLISTREMOVE(victim.attached_objs, I)
		I.glide_size = I::glide_size

	src.check_should_exist(target)

/datum/element/slippery_trail/proc/check_should_exist(atom/movable/target)
	// we're too small.
	SPAWN(0.2 SECONDS)
		if (target.transform.a <= 0.2)
			target.visible_message(SPAN_NOTICE("\The [target] slides away into nothing!"),group="[target]_vanish")
			qdel(target)
