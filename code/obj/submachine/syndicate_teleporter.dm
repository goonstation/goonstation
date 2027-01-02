/obj/submachine/syndicate_teleporter
	name = "Syndicate Teleporter"
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "pad0"
	density = FALSE
	opacity = FALSE
	anchored = ANCHORED
	plane = PLANE_NOSHADOW_BELOW
	layer = FLOOR_EQUIP_LAYER1
	/// Teleporters with matching IDs will teleport to one another.
	var/id = "shuttle"
	/// The cooldown between successive teleports.
	var/recharge_time = 2 SECONDS

/obj/submachine/syndicate_teleporter/New()
	. = ..()
	START_TRACKING

/obj/submachine/syndicate_teleporter/disposing()
	STOP_TRACKING
	. = ..()

/obj/submachine/syndicate_teleporter/proc/teleport(mob/user)
	var/self_found = FALSE
	var/obj/submachine/syndicate_teleporter/receiver = null
	for_by_tcl(teleporter, /obj/submachine/syndicate_teleporter)
		// Do not consider teleporters with non-matching IDs.
		if (teleporter.id != src.id)
			continue

		// Do not link teleporters to themselves, but log that it has been found.
		if (teleporter == src)
			self_found = TRUE
			continue

		// If past this teleporter's position in the list, use the next valid teleporter.
		if (self_found)
			receiver = teleporter
			break

		// Otherwise use the first valid teleporter as the receiver.
		receiver ||= teleporter

	if (!receiver)
		boutput(user, "No receiver teleporter located.")
		return

	if (GET_COOLDOWN(src, "recharge"))
		boutput(user, "Sender teleporter is currently recharging.")
		return

	if (GET_COOLDOWN(receiver, "recharge"))
		boutput(user, "Receiver teleporter is currently recharging.")
		return

	ON_COOLDOWN(src, "recharge", src.recharge_time)
	ON_COOLDOWN(receiver, "recharge", receiver.recharge_time)

	for (var/atom/movable/O as obj|mob in src.loc)
		if (O.anchored || (O == src))
			continue

		O.set_loc(receiver.loc)

	global.showswirl(src)
	global.showswirl(receiver)


/obj/item/remote/syndicate_teleporter
	name = "Syndicate Teleporter Remote"
	icon = 'icons/obj/items/device.dmi'
	desc = "Allows one to use a syndicate teleporter when standing on it."
	icon_state = "locator"
	density = FALSE
	anchored = UNANCHORED
	w_class = W_CLASS_SMALL

/obj/item/remote/syndicate_teleporter/attack_self(mob/user)
	src.attempt_teleport(user, src)

/obj/item/remote/syndicate_teleporter/afterattack(atom/target, mob/user)
	src.attempt_teleport(user, target)

/obj/item/remote/syndicate_teleporter/attack()
	return

/obj/item/remote/syndicate_teleporter/proc/attempt_teleport(mob/user, atom/source)
	var/obj/submachine/syndicate_teleporter/sender = locate() in get_turf(source)
	sender?.teleport(user)
