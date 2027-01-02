/obj/item/roboupgrade/windup
	name = "cyborg kinetic priming upgrade"
	desc = "An old looking upgrade that attaches a kinetic primer to the cyborg, allowing for manual charging."
	icon_state = "up-windup"
	passive = TRUE
	var/actual_name = "kinetic primer"
	var/charge_rate = 200
	var/windup_duration = 1 SECONDS

	upgrade_activate(mob/living/silicon/robot/user)
		if (!user)
			return ROBOT_UPGRADE_FAIL_DISABLED
		boutput(user, "You can be manually charged.")

	proc/start_charging(mob/user, mob/living/silicon/robot/target)
		if(!user || !target || QDELETED(user) || QDELETED(target) || src.loc != target || !(src in target.upgrades) || BOUNDS_DIST(user, target) > 0)
			return FALSE
		var/obj/item/cell/C = target.cell
		if(!C || QDELETED(C))
			return FALSE
		if(C.charge >= C.maxcharge)
			boutput(user, "[target] is fully charged, there's no need to crank its [src.actual_name]!")
			return TRUE
		logTheThing(LOG_STATION, user, "[user] starts manually charging [target].")
		user.visible_message(SPAN_NOTICE("[user] starts cranking [target]'s [src.actual_name]."))
		actions.start(new /datum/action/bar/icon/windup_action(src, user, target, C, src.windup_duration), user)
		return TRUE

/datum/action/bar/icon/windup_action
	id = "windup_action"
	duration = 1 SECOND
	interrupt_flags = INTERRUPT_ACT | INTERRUPT_STUNNED | INTERRUPT_ACTION | INTERRUPT_MOVE
	icon = 'icons/obj/robot_parts.dmi'
	icon_state = "up-windup"
	var/obj/item/roboupgrade/windup/crank
	var/mob/user
	var/mob/living/silicon/robot/target
	var/obj/item/cell/cell

	New(crank, user, target, cell, duration)
		. = ..()
		src.crank = crank
		src.user = user
		src.target = target
		src.cell = cell
		src.duration = duration

	proc/checkContinue()
		if(!src.crank || QDELETED(src.crank) || !src.user || QDELETED(src.user) || !src.target || QDELETED(src.target) || !src.cell || QDELETED(src.cell))
			return FALSE
		if(src.crank.loc != src.target || !(src.crank in src.target.upgrades) || src.cell != src.target.cell || src.cell.charge >= src.cell.maxcharge || !get_turf(src.user) || !get_turf(src.target) || BOUNDS_DIST(src.user, src.target) > 0)
			return FALSE
		return TRUE

	onUpdate()
		..()
		if(!src.checkContinue())
			src.interrupt(INTERRUPT_ALWAYS)

	onStart()
		..()
		if(!src.checkContinue())
			src.interrupt(INTERRUPT_ALWAYS)

	onEnd()
		. = ..()
		if(!src.checkContinue())
			return
		src.cell.give(src.crank.charge_rate)
		src.target.changeStatus("kinetic_charging", src.duration)
		playsound(src.target, 'sound/machines/windup.ogg', 50, TRUE)
		if(src.checkContinue())
			src.onRestart()
