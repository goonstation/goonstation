/obj/item/gun/matter
	icon = 'icons/obj/items/guns/matter.dmi'
	var/matter = 50
	var/max_matter = 50
	/// How much matter per shot?
	var/matter_coeff = 5
	inventory_counter_enabled = TRUE

/obj/item/gun/matter/New()
	. = ..()
	src.UpdateIcon()
	src.inventory_counter.update_number(src.matter)

/obj/item/gun/matter/attackby(obj/item/W, mob/user, params)
	if (istype(W, /obj/item/rcd_ammo))
		src.reload(W, user)
		return
	. = ..()

/obj/item/gun/matter/afterattack(atom/target, mob/user, flag)
	if (istype(target, /obj/item/rcd_ammo))
		src.reload(target)
		return
	. = ..()

/obj/item/gun/matter/canshoot(mob/user)
	if (!src.current_projectile || src.current_projectile.cost * src.matter_coeff > src.matter)
		return FALSE
	return TRUE

/obj/item/gun/matter/shoot(turf/target, turf/start, mob/user, POX, POY, is_dual_wield, atom/called_target)
	. = ..()
	if (.)
		FLICK(src.icon_state, src)

/obj/item/gun/matter/update_icon(...)
	if (src.matter <= 0)
		src.ClearSpecificOverlays("matter")
	else
		src.UpdateOverlays(image(src.icon, "[src.icon_state]-matter"), "matter")


/obj/item/gun/matter/process_ammo(mob/user)
	src.matter -= src.current_projectile.cost * src.matter_coeff
	src.inventory_counter.update_number(src.matter)
	src.UpdateIcon()
	return TRUE

/obj/item/gun/matter/proc/reload(obj/item/rcd_ammo/ammo, mob/user)
	if (!istype(ammo))
		return
	var/old_matter = src.matter
	if (matter == max_matter)
		boutput(user, "\The [src] can't hold any more matter.")
		return
	if (src.matter + ammo.matter > src.max_matter)
		ammo.matter -= (src.max_matter - src.matter)
		boutput(user, "The cartridge now contains [ammo.matter] units of matter.")
		src.matter = src.max_matter
	else
		src.matter += ammo.matter
		ammo.matter = 0
		qdel(ammo)
	if (old_matter == 0 && src.matter != 0)
		src.UpdateIcon()
	playsound(src, 'sound/machines/click.ogg', 50, TRUE)
	boutput(user, "\The [src] now holds [src.matter]/[src.max_matter] matter-units.")
	src.inventory_counter.update_number(src.matter)

/obj/item/gun/matter/h8
	name = "\improper H.8 matter pistol"
	desc = "A heavy looking Hemera branded handgun with an RCD cartidge slot instead of a magazine. This questionable prototype works by explosively decompressing matter into the chamber for each shot."
	shoot_delay = 8
	icon_state = "h8"
	current_projectile = new /datum/projectile/bullet/h8
	recoil_strength = 25
