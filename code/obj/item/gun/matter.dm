/obj/item/gun/matter
	icon = 'icons/obj/items/guns/matter.dmi'
	var/ammo_icon_state
	var/matter = 50
	var/max_matter = 50
	/// How much matter per shot?
	var/matter_coeff = 5
	var/image/ammo_image = null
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

/obj/item/gun/matter/update_icon(...)
	if(src.ammo_icon_state)
		src.update_ammo_overlay()

/obj/item/gun/matter/process_ammo(mob/user)
	src.matter -= src.current_projectile.cost * src.matter_coeff
	src.inventory_counter.update_number(src.matter)
	src.UpdateIcon()
	return TRUE

/obj/item/gun/matter/proc/reload(obj/item/rcd_ammo/ammo, mob/user)
	if (!istype(ammo))
		return
	var/old_state = src.canshoot()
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
	if (!old_state && src.canshoot())
		src.reload_anim()
	playsound(src, 'sound/machines/click.ogg', 50, TRUE)
	boutput(user, "\The [src] now holds [src.matter]/[src.max_matter] matter-units.")
	src.inventory_counter.update_number(src.matter)

/obj/item/gun/matter/proc/reload_anim()
	src.UpdateIcon()

/obj/item/gun/matter/proc/update_ammo_overlay() //Lovingly copied from energy guns
	if (!src.ammo_image)
		src.ammo_image = image(src.icon)
		src.ammo_image.appearance_flags = PIXEL_SCALE | RESET_COLOR | RESET_ALPHA
	var/percentage = floor((src.matter / src.max_matter) * 100)
	var/ammo_state = "0"
	switch(percentage)
		if(-INFINITY to 19)
			ammo_state = "0"
		if(20 to 39)
			ammo_state = "20"
		if(40 to 59)
			ammo_state = "40"
		if(60 to 79)
			ammo_state = "60"
		else
			ammo_state = "80"

	src.ammo_image.icon_state = "[src.ammo_icon_state]_[ammo_state]"
	src.UpdateOverlays(src.ammo_image, "charge")

/obj/item/gun/matter/was_built_from_frame(mob/user, newly_built)
	. = ..()
	src.matter = 0

TYPEINFO(/obj/item/gun/matter/h8)
	mats = list("metal" = 10,
				"conductive_high" = 10,
				"dense_super" = 5,
				"energy_high" = 10)
	analyser_flags = parent_type::analyser_flags | ANALYSER_SYNDIE_ONLY

/obj/item/gun/matter/h8
	name = "\improper H.8 matter pistol"
	desc = "A heavy looking Hemera branded handgun with an RCD cartidge slot instead of a magazine. This questionable prototype works by explosively decompressing matter into the chamber for each shot."
	shoot_delay = 8
	icon_state = "h8"
	ammo_icon_state = "h8-matter"
	current_projectile = new /datum/projectile/bullet/h8
	recoil_strength = 25

/obj/item/gun/matter/h8/shoot(turf/target, turf/start, mob/user, POX, POY, is_dual_wield, atom/called_target)
	. = ..()
	if (!.)
		return .
	if (src.canshoot())
		src.reload_anim()

/obj/item/gun/matter/h8/reload_anim(obj/item/rcd_ammo/ammo, mob/user)
	..()
	FLICK("h8-reload", src)

/obj/item/gun/matter/h8/update_icon(...)
	..()
	if (src.canshoot())
		src.icon_state = "h8-reloaded"
	else
		src.icon_state = "h8"
