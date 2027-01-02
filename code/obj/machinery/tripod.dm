/obj/machinery/tripod
	name = "tripod"
	icon = 'icons/obj/tripod.dmi'
	icon_state = "tripod"
	density = 1
	anchored = ANCHORED
	status = REQ_PHYSICAL_ACCESS

	machine_registry_idx = MACHINES_MISC
	var/obj/item/tripod_bulb/bulb = null

	attack_hand(mob/user)
		if (in_interact_range(src, user))
			if (bulb)
				bulb.removed(src)
				user.put_in_hand_or_drop(bulb)
				bulb = null
				src.UpdateIcon()
			else
				boutput(user, SPAN_NOTICE("You fold up the tripod."))
				var/obj/item/tripod/I = new()
				if (src.material)
					I.setMaterial(src.material)
				user.put_in_hand_or_drop(I)
				qdel(src)

	attackby(obj/item/W, mob/user)
		if (istype(W, /obj/item/tripod_bulb) && !bulb)
			if (!user.transfer_item(W, src))
				return
			bulb = W
			bulb.inserted(src)
			src.UpdateIcon()

	process()
		if (bulb)
			bulb.process(src)


	update_icon()
		src.UpdateOverlays(bulb ? image(src.icon, bulb.tripod_overlay_state) : null, "bulb")

/obj/item/tripod
	name = "folded tripod"
	icon = 'icons/obj/tripod.dmi'
	icon_state = "folded"

	attack_self(mob/user)
		SETUP_GENERIC_ACTIONBAR(user, src, 0.5 SECONDS, PROC_REF(setup_tripod), list(user), src.icon, src.icon_state, null, null)

	proc/setup_tripod(mob/user)
		if(!(src in user.equipped_list()))
			return
		var/obj/machinery/tripod/tripod = new(user.loc)
		if (src.material)
			tripod.setMaterial(src.material)
		user.u_equip(src)
		qdel(src)

/obj/item/tripod_bulb // TODO: draw power from the tripod battery or w/e
	name = "bulb"
	icon = 'icons/obj/tripod.dmi'
	/// The tripod's overlay while this bulb is in it
	var/tripod_overlay_state = null

	proc
		removed()
		inserted()

	light
		name = "big bulb"
		icon_state = "light_bulb"
		tripod_overlay_state = "tripod_light"
		var
			datum/light/light

		New()
			..()
			light = new /datum/light/point
			light.set_brightness(1.2)
			light.set_height(1.5)

		inserted(obj/machinery/tripod/tripod)
			light.attach(tripod)
			light.enable()

		removed(obj/machinery/tripod/tripod)
			light.disable()
			light.detach()

	beacon
		name = "beacon bulb"
		icon_state = "beacon_bulb"
		tripod_overlay_state = "tripod_beacon"
		var
			beacon_name = "beacon"
			datum/light/light

		New()
			..()
			light = new /datum/light/point
			light.set_brightness(0.6)
			light.set_color(0.2, 0.2, 0.7)
			light.set_height(1.5)

		inserted(obj/machinery/tripod/tripod)
			tripod.name = src.beacon_name
			light.attach(tripod)
			light.enable()

		removed(obj/machinery/tripod/tripod)
			tripod.name = initial(tripod.name)
			light.disable()
			light.detach()

		attack_self(mob/user)
			var/name = copytext(input(user, "What would you like to name this beacon?", "Beacon name", src.beacon_name), 1, 26)
			if (length(name) > 0)
				src.beacon_name = name
				src.name = "beacon bulb ([src.beacon_name])"
