// CHUMP HELMETS: COOKING THEM DESTROYS THE CHUMP HELMET SPAWN.

/obj/item/clothing/head/helmet
	name = "helmet"
	icon_state = "helmet"
	c_flags = COVERSEYES
	item_state = "helmet"
	desc = "Somewhat protects your head from being bashed in."
	protective_temperature = 500
	duration_remove = 5 SECONDS
	compatible_species = list("human", "cow", "werewolf", "flubber") // No helmets for martians / blobs

	setupProperties()
		..()
		setProperty("coldprot", 10)
		setProperty("heatprot", 10)
		setProperty("meleeprot_head", 4)

/obj/item/clothing/head/helmet/space
	name = "space helmet"
	icon_state = "space"
	c_flags = SPACEWEAR | COVERSEYES | COVERSMOUTH | BLOCKCHOKE | COVERSHAIR
	see_face = FALSE
	item_state = "s_helmet"
	desc = "Helps protect against vacuum."
	hides_from_examine = C_EARS|C_MASK|C_GLASSES

	setupProperties()
		..()
		setProperty("coldprot", 20)
		setProperty("heatprot", 5)
		setProperty("viralprot", 50)
		setProperty("chemprot", 20)
		setProperty("disorient_resist_eye", 8)
		setProperty("disorient_resist_ear", 8)
		setProperty("space_movespeed", 0.2)
		setProperty("radprot", 5)

	oldish
		icon_state = "space-OLD"
		desc = "A relic of the past."
		item_state = null
	fishbowl
		name = "fishbowl helmet"
		icon_state = "space-fish"
		desc = "You're about 90% sure this isn't just a regular fishbowl."
		item_state = "s_helmet"
		c_flags = parent_type::c_flags & ~COVERSHAIR

/obj/item/clothing/head/helmet/space/engineer
	name = "engineering space helmet"
	desc = "Comes equipped with a built-in flashlight."
	icon_state = "espace0"
	see_face = FALSE
	item_state = "s_helmet"
	var/on = 0
	var/base_icon_state = "espace"

	var/datum/component/loctargeting/medium_directional_light/light_dir

	New()
		..()
		light_dir = src.AddComponent(/datum/component/loctargeting/medium_directional_light, 0.9 * 255, 0.9 * 255, 1 * 255, 210)
		if(ismob(src.loc))
			light_dir.light_target = src.loc
		light_dir.update(0)

	setupProperties()
		..()
		setProperty("mining_alerts")

	attack_self(mob/user)
		src.flashlight_toggle(user, activated_inhand = TRUE)
		return

	proc/flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
		on = !on
		src.icon_state = "[base_icon_state][on]"
		if (on)
			light_dir.update(1)
		else
			light_dir.update(0)
		user.update_clothing()
		if (activated_inhand)
			var/obj/ability_button/flashlight_engiehelm/flashlight_button = locate(/obj/ability_button/flashlight_engiehelm) in src.ability_buttons
			flashlight_button.icon_state = src.on ? "lighton" : "lightoff"
		return

/obj/item/clothing/head/helmet/space/engineer/april_fools
	base_icon_state = "espace-alt"
	icon_state = "espace-alt0"

/obj/item/clothing/head/helmet/space/engineer/salvager
	name = "salvager space helmet"
	item_function_flags = IMMUNE_TO_ACID
	icon_state = "emerg"
	item_state = "emerg"
	blocked_from_petasusaphilic = TRUE
	color = list(0.874014,0.480638,-0.0388782,0.50005,0.321315,-0.149791,-1.21285,-0.182241,1.60228)

	flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
		on = !on
		if (on)
			light_dir.update(1)
		else
			light_dir.update(0)
		user.update_clothing()
		if (activated_inhand)
			var/obj/ability_button/flashlight_engiehelm/flashlight_button = locate(/obj/ability_button/flashlight_engiehelm) in src.ability_buttons
			flashlight_button.icon_state = src.on ? "lighton" : "lightoff"


/obj/item/clothing/head/helmet/space/engineer/abilities = list(/obj/ability_button/flashlight_engiehelm)

/obj/item/clothing/head/helmet/space/captain
	name = "captain's space helmet"
	icon_state = "space-captain"
	item_state = "space-captain"
	desc = "Helps protect against vacuum. Comes in an interesting green befitting the captain."

	setupProperties()
		..()
		setProperty("space_movespeed", 0.1)

	blue
		name = "commander's space helmet"
		icon_state = "space-captain-blue"
		item_state = "space-captain-blue"
		desc = "Helps protect against vacuum. Comes in a fashionable blue befitting a commander."

	red
		name = "commander's space helmet"
		icon_state = "space-captain-red"
		item_state = "space-captain-red"
		desc = "Helps protect against vacuum. Comes in a fashionable red befitting a commander."

/obj/item/clothing/head/helmet/space/neon
	name = "neon space helmet"
	icon_state = "space-cute"
	item_state = "space-cute"
	desc = "Helps protect against vacuum. Comes in a unique, flashy style."

/obj/item/clothing/head/helmet/space/custom
	name = "bespoke space helmet"
	desc = "A custom built helmet with a fancy visor!"
	icon_state = "spacemat"
	blocked_from_petasusaphilic = TRUE
	inhand_image_icon = null
	var/datum/material/material_fabric
	var/datum/material/material_renf
	var/datum/material/material_visor
	var/wear_mutantrace_type = null // Used to know when to update wear images for different mutant races

	update_wear_image(mob/living/carbon/human/H, override)
		if(istype_exact(H.mutantrace, src.wear_mutantrace_type))
			return
		src.wear_mutantrace_type = H.mutantrace?.type
		var/typeinfo/datum/mutantrace/typeinfo = H.mutantrace?.get_typeinfo()
		if("spacemat" in typeinfo?.clothing_icon_states["head"])
			src.wear_image_icon = typeinfo.clothing_icons["head"]
		else
			src.wear_image_icon = initial(src.wear_image_icon)

		src.wear_image.overlays = null
		add_part_overlay(src.wear_image, image(src.wear_image_icon, "spacemat"), src.material_fabric)
		add_part_overlay(src.wear_image, image(src.wear_image_icon, "spacemat-highlight"), src.material_renf)
		add_part_overlay(src.wear_image, image(src.wear_image_icon, "spacemat-vis"), src.material_visor)

	update_inhand(hand, hand_offset)
		. = ..()
		src.inhand_image.overlays = null
		var/icon/inhand_file = 'icons/mob/inhand/hand_headgear.dmi'
		var/image/inhand_fabric = image(inhand_file, "spacemat-[hand]", pixel_y = hand_offset)
		var/image/inhand_renf = image(inhand_file, "spacemat-highlight-[hand]", pixel_y = hand_offset)
		var/image/inhand_visor = image(inhand_file, "spacemat-visor-[hand]", pixel_y = hand_offset)
		add_part_overlay(src.inhand_image, inhand_fabric, src.material_fabric)
		add_part_overlay(src.inhand_image, inhand_renf, src.material_renf)
		add_part_overlay(src.inhand_image, inhand_visor, src.material_visor)

	proc/set_custom_mats(datum/material/helmMat, datum/material/visrMat, datum/material/renfMat)
		src.material_fabric = helmMat
		src.material_renf = renfMat
		src.material_visor = visrMat
		src.setMaterial(helmMat, FALSE) // We want to purely rely on the overlay colours
		name = "[visrMat]-visored [helmMat] helmet"

		// Setup the clothing stats based on material properties
		var/prot = max(0, (5 - visrMat.getProperty(MATERIAL::PROPERTY::THERMAL_COND)) * 5)
		setProperty("coldprot", 10+prot)
		setProperty("heatprot", 2+round(prot/2))
		// All crystals (assuming default chem value) will give 20 chemprot, same as normal helm
		prot =  clamp(((visrMat.getProperty(MATERIAL::PROPERTY::CHEM_RESIST) - 4) * 10), 0, 35)
		setProperty("chemprot", prot)
		 // Even if soft visor, still gives some value
		prot = max(0, visrMat.getProperty(MATERIAL::PROPERTY::DENSITY) - 3) / 2
		setProperty("meleeprot_head", 3 + prot)

		var/image/image_item_fabric = image(src.icon, "spacemat")
		var/image/image_item_renf = image(src.icon, "spacemat-highlight")
		var/image/image_item_visor = image(src.icon, "spacemat-vis")
		image_item_fabric.apply_material_appearance(helmMat)
		image_item_renf.apply_material_appearance(renfMat)
		image_item_visor.apply_material_appearance(visrMat)
		UpdateOverlays(image_item_fabric, "item-helmet")
		UpdateOverlays(image_item_renf, "item-helmet-highlight")
		UpdateOverlays(image_item_visor, "item-visor")

	proc/add_part_overlay(var/image/main_image, var/image/part_image, var/datum/material/part_mat)
		part_image.apply_material_appearance(part_mat)
		main_image.overlays += part_image

/obj/item/clothing/head/helmet/space/custom/prototype
	New()
		..()
		var/weave = getMaterial("exoweave")
		var/augment = getMaterial("plasmaglass")
		src.set_custom_mats(weave,augment)

// Sealab helmets

/obj/item/clothing/head/helmet/space/engineer/diving //hijacking engiehelms for the flashlight
	name = "diving helmet"
	desc = "Comes equipped with a built-in flashlight."
	icon_state = "diving0"
	acid_survival_time = 8 MINUTES

	flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
		on = !on
		src.icon_state = "diving[on]"
		if (on)
			light_dir.update(1)
		else
			light_dir.update(0)
		user.update_clothing()
		if (activated_inhand)
			var/obj/ability_button/flashlight_engiehelm/flashlight_button = locate(/obj/ability_button/flashlight_engiehelm) in src.ability_buttons
			flashlight_button.icon_state = src.on ? "lighton" : "lightoff"
		return

	security
		name = "security diving helmet"
		icon_state = "diving-sec0"

		flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
			on = !on
			src.icon_state = "diving-sec[on]"
			if (on)
				light_dir.update(1)
			else
				light_dir.update(0)
			user.update_clothing()
			if (activated_inhand)
				var/obj/ability_button/flashlight_engiehelm/flashlight_button = locate(/obj/ability_button/flashlight_engiehelm) in src.ability_buttons
				flashlight_button.icon_state = src.on ? "lighton" : "lightoff"
			return

	civilian
		name = "civilian diving helmet"
		icon_state = "diving-civ0"

		flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
			on = !on
			src.icon_state = "diving-civ[on]"
			if (on)
				light_dir.update(1)
			else
				light_dir.update(0)
			user.update_clothing()
			if (activated_inhand)
				var/obj/ability_button/flashlight_engiehelm/flashlight_button = locate(/obj/ability_button/flashlight_engiehelm) in src.ability_buttons
				flashlight_button.icon_state = src.on ? "lighton" : "lightoff"
			return

	command
		name = "command diving helmet"
		icon_state = "diving-com0"

		flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
			on = !on
			src.icon_state = "diving-com[on]"
			if (on)
				light_dir.update(1)
			else
				light_dir.update(0)
			user.update_clothing()
			if (activated_inhand)
				var/obj/ability_button/flashlight_engiehelm/flashlight_button = locate(/obj/ability_button/flashlight_engiehelm) in src.ability_buttons
				flashlight_button.icon_state = src.on ? "lighton" : "lightoff"
			return

	engineering
		name = "engineering diving helmet"
		icon_state = "diving-eng0"

		flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
			on = !on
			src.icon_state = "diving-eng[on]"
			if (on)
				light_dir.update(1)
			else
				light_dir.update(0)
			user.update_clothing()
			if (activated_inhand)
				var/obj/ability_button/flashlight_engiehelm/flashlight_button = locate(/obj/ability_button/flashlight_engiehelm) in src.ability_buttons
				flashlight_button.icon_state = src.on ? "lighton" : "lightoff"
			return

/obj/item/clothing/head/helmet/space/engineer/diving/abilities = list(/obj/ability_button/flashlight_engiehelm)

/obj/item/clothing/head/helmet/space/light // Similar stats to normal space helmets, but way less armor or slowdown
	name = "light space helmet"
	desc = "A lightweight space helmet."
	icon_state = "spacelight-civ"
	see_face = FALSE
	item_state = "s_helmet"
	hides_from_examine = C_EARS|C_MASK // Light space suit helms have transparent fronts
	acid_survival_time = 5 MINUTES

	setupProperties()
		..()
		setProperty("coldprot", 20)
		setProperty("heatprot", 5)
		setProperty("viralprot", 50)
		setProperty("chemprot", 20)
		setProperty("disorient_resist_eye", 4) // Less effective than normal spacesuit helm
		setProperty("disorient_resist_ear", 4)
		setProperty("radprot", 5)
		setProperty("meleeprot_head", 1)
		setProperty("space_movespeed", 0)

	engineer
		name = "engineering light space helmet"
		desc = "A lightweight engineering space helmet. It's lacking any major padding or reinforcement."
		icon_state = "spacelight-e"
		see_face = TRUE

	chiefengineer
		name = "chief engineer's light space helmet"
		desc = "A lightweight engineering space helmet that has been modified to protect the wearer from environmental hazards."
		icon_state = "spacelight-ce"
		see_face = TRUE

		setupProperties()
			..()
			setProperty("heatprot", 15)
			setProperty("radprot", 15)
			setProperty("meleeprot_head", 3)

/obj/item/clothing/head/helmet/space/syndicate
	name = "red space helmet"
	icon_state = "syndicate"
	item_state = "space_helmet_syndicate"
	desc = "The standard space helmet of the dreaded Syndicate."
	item_function_flags = IMMUNE_TO_ACID
	team_num = TEAM_SYNDICATE
	blocked_from_petasusaphilic = TRUE

	New()
		START_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

	disposing()
		STOP_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

	setupProperties()
		..()
		setProperty("space_movespeed", 0)
		setProperty("chemprot",30)
		setProperty("heatprot", 15)
	old
		icon_state = "syndicate-OLD"
		desc = "A relic of the past."
		item_state = null

	specialist
		name = "specialist combat helmet"
		desc = "A modified combat helmet for syndicate operative specialists."
		icon_state = "syndie_specialist"
		item_state = "syndie_specialist"

		setupProperties()
			..()
			setProperty("exploprot", 10)
			setProperty("radprot", 50)

		commissar_cap
			name = "commander's cap"
			icon_state = "syndie_commander"
			desc = "A terrifyingly tall, black & red cap, typically worn by a Syndicate Nuclear Operative Commander. Maybe they're trying to prove something to the Head of Security?"
			c_flags = parent_type::c_flags & ~COVERSHAIR

		infiltrator
			icon_state = "syndie_specialist-infiltrator"
			item_state = "syndie_specialist-infiltrator"

		firebrand
			icon_state = "syndie_specialist-firebrand"
			item_state = "syndie_specialist-firebrand"

		unremovable
			cant_self_remove = 1
			cant_other_remove = 1

		engineer
			name = "specialist welding helmet"
			desc = "A modified combat helmet for syndicate operative specialists. Comes with advanced visor showing meson vision and protecting eyes."
			c_flags = SPACEWEAR | COVERSEYES
			protective_temperature = 1300
			abilities = list(/obj/ability_button/nukie_meson_toggle)
			var/on = 0

			attack_self(mob/user)
				src.toggle(user)

			proc/toggle(var/mob/toggler)
				src.on = !src.on
				playsound(src, 'sound/items/mesonactivate.ogg', 30, TRUE)
				if (ishuman(toggler))
					var/mob/living/carbon/human/H = toggler
					if (istype(H.head, /obj/item/clothing/head/helmet/space/syndicate/specialist/engineer)) //handling of the rest is done in life.dm
						if (src.on)
							H.meson(src)
						else
							H.unmeson(src)

			equipped(var/mob/living/user, var/slot)
				..()
				if(!isliving(user))
					return
				if (slot == SLOT_HEAD && on)
					user.meson(src)

			unequipped(var/mob/living/user)
				..()
				if(!isliving(user))
					return
				user.unmeson(src)

		medic
			name = "specialist health monitor"
			desc = "A modified combat helmet for syndicate operative specialists. Comes with advanced visor showing health of friends and foes."
			c_flags = SPACEWEAR | COVERSEYES | COVERSMOUTH | BLOCKCHOKE

			setupProperties()
				..()
				setProperty("viralprot", 50)

			equipped(var/mob/user, var/slot)
				..()
				if (slot == SLOT_HEAD)
					APPLY_ATOM_PROPERTY(user,PROP_MOB_EXAMINE_HEALTH_SYNDICATE,src)
					APPLY_ATOM_PROPERTY(user,PROP_MOB_EXAMINE_HEALTH,src)
					get_image_group(CLIENT_IMAGE_GROUP_HEALTH_MON_ICONS).add_mob(user)

			unequipped(var/mob/user)
				if(src.equipped_in_slot == SLOT_HEAD)
					REMOVE_ATOM_PROPERTY(user,PROP_MOB_EXAMINE_HEALTH_SYNDICATE,src)
					REMOVE_ATOM_PROPERTY(user,PROP_MOB_EXAMINE_HEALTH,src)
					get_image_group(CLIENT_IMAGE_GROUP_HEALTH_MON_ICONS).remove_mob(user)
				..()

		sniper
			name = "specialist combat cover"
			icon_state = "syndie_specialist-sniper"
			item_state = "syndie_specialist-sniper"

		knight
			name = "heavy specialist great helm"
			desc = "A menacing full-face helmet for syndicate super-heavies."
			icon_state = "syndie_specialist-knight"
			item_state = "syndie_specialist-knight"

			setupProperties()
				..()
				setProperty("meleeprot_head", 6)
				setProperty("rangedprot", 1)
				setProperty("disorient_resist_eye", 50)
				setProperty("disorient_resist_ear", 50)
				setProperty("space_movespeed", 0.3)

		bard
			name = "anarchist performance helmet"
			desc = "The tall decorative mohawk inspires both fear and envy."
			icon_state = "syndie_specialist-bard"
			item_state = "syndie_specialist-bard"


/obj/item/clothing/head/helmet/space/ntso
	name = "NT combat helmet"
	desc = "A modified combat helmet for Nanotrasen security forces."
	icon_state = "ntso_specialist"
	item_state = "ntso_specialist"
	acid_survival_time = 6 MINUTES

	setupProperties()
		..()
		setProperty("space_movespeed", 0)


	unremovable
		cant_self_remove = 1
		cant_other_remove = 1

	medic // Sprite by tekoTheTeapot
		icon_state = "ntso_medic"
		item_state = "ntso_medic"
		name = "NT paramedic helmet"
		desc = "A modified combat helmet for Nanotrasen emergency paramedics. Equipped with an integrated ProDoc HUD."

		equipped(var/mob/user, var/slot)
			..()
			if (slot == SLOT_HEAD)
				APPLY_ATOM_PROPERTY(user,PROP_MOB_EXAMINE_HEALTH,src)
				get_image_group(CLIENT_IMAGE_GROUP_HEALTH_MON_ICONS).add_mob(user)

		unequipped(var/mob/user)
			if(src.equipped_in_slot == SLOT_HEAD)
				REMOVE_ATOM_PROPERTY(user,PROP_MOB_EXAMINE_HEALTH,src)
				get_image_group(CLIENT_IMAGE_GROUP_HEALTH_MON_ICONS).remove_mob(user)
			..()

		setupProperties()
			..()
			setProperty("viralprot", 50)
			setProperty("chemprot", 30)

#define NTSO_ENGIE_OFF "off"
#define NTSO_ENGIE_MESON "meson"
#define NTSO_ENGIE_PRESSURE "pressure"

/// a fancy space helmet that cycles between an off state, mesons vision and pressure vision
/obj/item/clothing/head/helmet/space/ntso/engineer // Sprite by tekoTheTeapot
	name = "NT engineering helmet"
	desc = "A modified combat helmet for Nanotrasen emergency repair technicians. The visor size had to be reduced to fit both meson and atmospheric scanning overlays."
	icon_state = "ntso_engineer-off"
	item_state = "ntso_engineer-off"
	protective_temperature = 1300
	abilities = list(/obj/ability_button/ntso_engineer_toggle)
	var/mode = NTSO_ENGIE_OFF
	var/base_icon_state = "ntso_engineer"

/obj/item/clothing/head/helmet/space/ntso/engineer/setupProperties()
	..()
	src.setProperty("heatprot", 15)
	src.setProperty("radprot", 50)

/obj/item/clothing/head/helmet/space/ntso/engineer/equipped(mob/user, slot)
	..()
	if(slot == SLOT_HEAD)
		user.AddComponent(/datum/component/pressure_vision, src.mode == NTSO_ENGIE_PRESSURE)
		src.handle_meson(user)

/obj/item/clothing/head/helmet/space/ntso/engineer/unequipped(mob/user)
	if(src.equipped_in_slot == SLOT_HEAD)
		user.RemoveComponentsOfType(/datum/component/pressure_vision)
	. = ..()

/obj/item/clothing/head/helmet/space/ntso/engineer/update_icon()
	. = ..()
	icon_state = "[src.base_icon_state]-[src.mode]"
	item_state = "[src.base_icon_state]-[src.mode]"

/obj/item/clothing/head/helmet/space/ntso/engineer/attack_self(mob/user)
	. = ..()
	src.cycle_state(user)

/obj/item/clothing/head/helmet/space/ntso/engineer/get_desc(dist, mob/user)
	. = ..()
	. += " The visor is currently set to [src.mode]"

/obj/item/clothing/head/helmet/space/ntso/engineer/proc/cycle_state(mob/user)
	switch(src.mode)
		if(NTSO_ENGIE_PRESSURE)
			src.mode = NTSO_ENGIE_OFF
			SEND_SIGNAL(user, COMSIG_PRESSURE_VISION, FALSE)
			playsound(src, 'sound/machines/tone_beep.ogg', 40, TRUE)
		if(NTSO_ENGIE_OFF)
			src.mode = NTSO_ENGIE_MESON
			src.handle_meson(user)
			playsound(src, 'sound/items/mesonactivate.ogg', 30, TRUE)
		if(NTSO_ENGIE_MESON)
			src.mode = NTSO_ENGIE_PRESSURE
			SEND_SIGNAL(user, COMSIG_PRESSURE_VISION, TRUE)
			src.handle_meson(user)
			playsound(src, 'sound/machines/tone_beep.ogg', 40, TRUE)

	src.update_icon()
	user.update_clothing()

/obj/item/clothing/head/helmet/space/ntso/engineer/proc/handle_meson(mob/user)
	var/mob/living/equipped_on = user

	if(!istype(equipped_on))
		return

	if(src.mode == NTSO_ENGIE_MESON && src.equipped_in_slot == SLOT_HEAD)
		equipped_on.meson(src)
	else
		equipped_on.unmeson(src)

/obj/item/clothing/head/helmet/space/ntso/engineer/proc/should_icon_use_disabled_sprite() // used by the ability button
	return src.mode == NTSO_ENGIE_OFF

#undef NTSO_ENGIE_OFF
#undef NTSO_ENGIE_MESON
#undef NTSO_ENGIE_PRESSURE

/obj/item/clothing/head/helmet/space/ntso/janitor
	icon_state = "ntso_janitor"
	item_state = "ntso_janitor"
	name = "NT sanitizer helmet"
	desc = "A modified combat helmet for Nanotrasen emergency sanitizers. Equipped with an integrated spectroscopic scanner."
	item_function_flags = IMMUNE_TO_ACID

	equipped(mob/user, slot)
		..()
		if (slot == SLOT_HEAD)
			APPLY_ATOM_PROPERTY(user, PROP_MOB_SPECTRO, src)

	unequipped(mob/user)
		if(src.equipped_in_slot == SLOT_HEAD)
			REMOVE_ATOM_PROPERTY(user, PROP_MOB_SPECTRO, src)
		..()

	setupProperties()
		..()
		setProperty("viralprot", 50)
		setProperty("chemprot", 30)

/obj/item/clothing/head/helmet/space/nanotrasen
	name = "Nanotrasen Heavy Helmet"
	icon_state = "nthelm2"
	item_state = "nthelm2"
	desc = "Well protected helmet used by certain Nanotrasen bodyguards."

/obj/item/clothing/head/helmet/space/nanotrasen/pilot
	name = "Nanotrasen Pilot Helmet"
	icon_state = "nanotrasen_pilot"
	item_state = "nanotrasen_pilot"
	desc = "A space helmet used by certain Nanotrasen pilots."

	setupProperties()
		..()
		setProperty("chemprot",30)
		setProperty("space_movespeed", 0)

/obj/item/clothing/head/helmet/swat
	name = "swat helmet"
	icon_state = "swat"
	c_flags = COVERSEYES | BLOCKCHOKE
	item_state = "swat_hel"
	setupProperties()
		..()
		setProperty("meleeprot_head", 7)

/obj/item/clothing/head/helmet/turd
	name = "T.U.R.D.S. helmet"
	icon_state = "turdhelm"
	c_flags = COVERSEYES | BLOCKCHOKE
	hides_from_examine = C_EARS
	item_state = "turdhelm"
	setupProperties()
		..()
		setProperty("meleeprot_head", 7)

/obj/item/clothing/head/helmet/thunderdome
	name = "Thunderdome helmet"
	icon_state = "thunderdome"
	c_flags = COVERSEYES | BLOCKCHOKE
	item_state = "tdhelm"
	setupProperties()
		..()
		setProperty("meleeprot_head", 7)

/obj/item/clothing/head/helmet/hardhat
	name = "hard hat"
	icon_state = "hardhat0"
	item_state = "hardhat0"
	desc = "Protects your head from falling objects, and comes with a flashlight. Safety first!"
	c_flags = null
	var/lit_state = "hardhat"
	var/on = 0
	var/datum/component/loctargeting/simple_light/light_dir

	setupProperties()
		..()
		setProperty("meleeprot_head", 5)

	New()
		..()
		light_dir = src.AddComponent(/datum/component/loctargeting/medium_directional_light, 0.9 * 255, 0.9 * 255, 1 * 255, 210)
		if(ismob(src.loc))
			light_dir.light_target = src.loc
		light_dir.update(0)

	attack_self(mob/user)
		if (src.icon_state == "hardhat0")
			src.icon_state = "alt_hardhat0"
			src.item_state = "alt_hardhat0"
			src.lit_state = "alt_hardhat"
		else
			src.icon_state = "hardhat0"
			src.item_state = "hardhat0"
			src.lit_state = "hardhat"

	proc/flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
		on = !on
		src.icon_state = "[lit_state][on]"
		src.item_state = "[lit_state][on]"
		user.update_clothing()
		if (on)
			light_dir.update(1)
		else
			light_dir.update(0)
		if (activated_inhand)
			var/obj/ability_button/flashlight_hardhat/flashlight_button = locate(/obj/ability_button/flashlight_hardhat) in src.ability_buttons
			if(istype(flashlight_button))
				flashlight_button.icon_state = src.on ? "lighton" : "lightoff"
		return

	attackby(var/obj/item/T, mob/user as mob)
		if(istype(T, /obj/item/device/prox_sensor) && src.type == /obj/item/clothing/head/helmet/hardhat) //No derivatives
			boutput(user,  "You attach the proximity sensor to the hard hat. Now you need to add a robot arm.")
			var/obj/item/digbotassembly/digbot = new(get_turf(src))
			digbot.setMaterial(src.material)
			digbot.forensic_holder = src.forensic_holder
			T.forensic_holder.copy_to(digbot.forensic_holder)
			qdel(T)
			qdel(src)
			return
		else
			..()

	chief_engineer
		name = "chief engineer's hard hat"
		icon_state = "hardhat_chief_engineer0"
		item_state = "hardhat_chief_engineer0"
		desc = "A dented old helmet with a bright green stripe. An engraving on the inside reads 'CE'."
		lit_state = "hardhat_chief_engineer"

		attack_self(mob/user as mob)
			if (src.icon_state == "hardhat_chief_engineer0")
				src.icon_state = "alt_hardhat_chief_engineer0"
				src.item_state = "alt_hardhat_chief_engineer0"
				src.lit_state = "alt_hardhat_chief_engineer"
			else
				src.icon_state = "hardhat_chief_engineer0"
				src.item_state = "hardhat_chief_engineer0"
				src.lit_state = "hardhat_chief_engineer"

	mining
		name = "miner's hard hat"
		icon_state = "hardhat_mining0"
		item_state = "hardhat_mining0"
		desc = "A cheap looking orange hard hat that has a pickaxe emblem engraved inside it."
		lit_state = "hardhat_mining"

		attack_self(mob/user as mob)
			return

	technical
		name = "technical hard hat"
		icon_state = "hardhat_blue0"
		item_state = "hardhat_blue0"
		desc = "A hard hat provided by Nanotrasen to technicians and mechanics"
		lit_state = "hardhat_blue"

		attack_self(mob/user as mob)
			return

	trainee
		name = "trainee's hard hat"
		icon_state = "hardhat_green0"
		item_state = "hardhat_green0"
		desc = "A shiny new green hard hat issued by Nanotrasen to trainees. Safety First!"
		lit_state = "hardhat_green"

		attack_self(mob/user as mob)
			return

/obj/item/clothing/head/helmet/hardhat/security // Okay it's not actually a HARDHAT but why write extra code?
	name = "helmet"
	icon_state = "helmet-sec"
	c_flags = COVERSEYES | BLOCKCHOKE
	item_state = "helmet"
	desc = "Somewhat protects your head from being bashed in."
	protective_temperature = 500

	setupProperties()
		..()
		setProperty("coldprot", 10)
		setProperty("heatprot", 10)
		setProperty("meleeprot_head", 5)

	flashlight_toggle(var/mob/user, var/force_on = 0, activated_inhand = FALSE)
		on = !on
		user.update_clothing()
		if (on)
			light_dir.update(1)
		else
			light_dir.update(0)
		return

	attack_self(mob/user as mob) //Azungar was here and added some of his own styles to this thing.
		user.show_text("You change the helmet's style.")
		if (src.icon_state == "helmet-sec")
			src.icon_state = "helmet"
			src.item_state = "helmet"
		else if (src.icon_state == "helmet")
			src.icon_state = "helmet-sec-alt"
			src.item_state = "helmet-sec-alt"
		else if (src.icon_state == "helmet-sec-alt")
			src.icon_state = "helmet-sec-alt2"
			src.item_state = "helmet-sec-alt2"
		else
			src.icon_state = "helmet-sec"
			src.item_state = "helmet-sec"

#define HOS_HELMET_TOGGLED_FLAGS (SPACEWEAR | COVERSEYES | COVERSMOUTH | BLOCKCHOKE | COVERSHAIR)
/obj/item/clothing/head/helmet/hardhat/security/hos
	name = "head of security helmet"
	icon_state = "helmet-hos"
	item_state = "helmet-hos"
	desc = "Somewhat protects your head from being bashed in a little more than an ordinary helmet. It has a cool stripe too to distinguish it from less cool helmets."
	abilities = list(/obj/ability_button/flashlight_hardhat, /obj/ability_button/toggle_visor)
	var/visor_up = TRUE // The visor's current position
	HELP_MESSAGE_OVERRIDE("Use the <b>Toggle Visor</b> ability to toggle space resistance.")

	setupProperties()
		..()
		setProperty("meleeprot_head", 7)

	attack_self(mob/user)
		for(var/obj/ability_button/toggle_visor/toggle in ability_buttons)
			toggle.execute_ability()

	proc/flip_down(var/mob/living/carbon/human/user, var/silent = FALSE)
		src.visor_up = FALSE
		src.see_face = FALSE
		src.icon_state = "helmet-hos-visor-down"
		src.item_state = "helmet-hos-visor-down"
		src.c_flags |= HOS_HELMET_TOGGLED_FLAGS
		src.hides_from_examine |= (C_EARS|C_MASK|C_GLASSES)
		setProperty("space_movespeed", 0.2)
		if (ishuman(user) && user.head == src)
			user.update_clothing()
		if (!silent)
			boutput(user, SPAN_HINT("You flip the visor down. The mask now provides protection from space, but slows your movement."))


	proc/flip_up(var/mob/living/carbon/human/user, var/silent = FALSE)
		src.visor_up = TRUE
		src.see_face = TRUE
		src.icon_state = "helmet-hos"
		src.item_state = "helmet-hos"
		src.c_flags &= ~HOS_HELMET_TOGGLED_FLAGS
		src.hides_from_examine &= ~(C_EARS|C_MASK|C_GLASSES)
		setProperty("space_movespeed", 0)
		if (ishuman(user) && user.head == src)
			user.update_clothing()
		if (!silent)
			boutput(user, SPAN_HINT("You flip the visor up. The helmet no longer provides space resistance."))
#undef HOS_HELMET_TOGGLED_FLAGS


/obj/item/clothing/head/helmet/hardhat/security/improved // Azungar's more out of style helmet that can only be bought through QM.
	name = "elite helmet"
	icon_state = "helmet-sec-elite"
	desc = "Better protection from getting your head bashed in."
	c_flags = COVERSEYES | COVERSMOUTH | BLOCKCHOKE | COVERSHAIR
	item_state = "helmet-sec-elite"

	setupProperties()
		..()
		setProperty("coldprot", 10)
		setProperty("heatprot", 10)
		setProperty("meleeprot_head", 8)

	attack_self(mob/user as mob)
		return


/obj/item/clothing/head/helmet/hardhat/abilities = list(/obj/ability_button/flashlight_hardhat)

TYPEINFO(/obj/item/clothing/head/helmet/camera)
	analyser_flags = parent_type::analyser_flags | ANALYSER_ELECTRONIC
	mats = list("metal" = 4,
				"crystal" = 2,
				"conductive" = 2)
/obj/item/clothing/head/helmet/camera
	name = "camera helmet"
	desc = "A helmet with a built in camera."
	icon_state = "camhat"
	item_state = "camhat"
	c_flags = null
	var/obj/machinery/camera/camera = null
	var/camera_tag = "Helmet Cam"
	var/camera_network = CAMERA_NETWORK_PUBLIC
	var/static/camera_counter = 0

	New()
		..()
		if(src.camera_tag == initial(src.camera_tag))
			src.camera_tag = "[src.camera_tag] [src.camera_counter]"
			camera_counter++
		src.camera = new /obj/machinery/camera (src)
		src.camera.c_tag = src.camera_tag
		src.camera.network = src.camera_network

	disposing()
		src.camera_counter--
		qdel(src.camera)
		src.camera = null
		..()

/obj/item/clothing/head/helmet/camera/telesci
	name = "telescience camera helmet"
	desc = "A helmet with a built in camera. It has \"Telescience\" written on it in marker."
	camera_tag = "Telescience Helmet Cam"
	camera_network = CAMERA_NETWORK_TELESCI

/obj/item/clothing/head/helmet/camera/security
	name = "security camera helmet"
	desc = "A red helmet with a built in camera. It has a little note taped to it that says \"Security\"."
	icon_state = "redcamhat"
	item_state = "redcamhat"
	camera_tag = "Security Helmet Cam"

/obj/item/clothing/head/helmet/jetson
	name = "Fifties America Reclamation Team Helmet"
	desc = "Combat helmet used by a minor terrorist group."
	icon_state = "jetson1"
	icon_state = "jetson"
	item_state = "jetson"
	setupProperties()
		..()
		setProperty("meleeprot_head", 3)

/obj/item/clothing/head/helmet/welding
	name = "welding helmet"
	desc = "A head-mounted face cover designed to protect the wearer completely from space-arc eye. Can be flipped up for clearer vision."
	icon_state = "welding"
	c_flags = COVERSEYES | BLOCKCHOKE
	hides_from_examine = C_EARS|C_MASK|C_GLASSES
	see_face = FALSE
	item_state = "welding"
	protective_temperature = 1300
	m_amt = 3000
	g_amt = 1000
	var/up = FALSE // The helmet's current position
	var/decal = null

	New()
		..()
		src.icon_state = "welding[src.decal ? "-[decal]" : null]"
		src.item_state = "welding[src.decal ? "-[decal]" : null]"

	setupProperties()
		..()
		setProperty("meleeprot_head", 1)
		setProperty("disorient_resist_eye", 100)

	show_buttons()	//Hide the button from non-human mobs
		if (ishuman(the_mob))
			..()

	/// Ran when the wearer emotes
	proc/emote_handler(mob/source, var/emote)
		switch(emote)
			if ("nod")
				if (src.up)
					src.flip_down(source, silent=TRUE)
					boutput(source, SPAN_HINT("You nod, dropping the welding mask over your face."))

	proc/obscure(mob/user)
		user.addOverlayComposition(/datum/overlayComposition/weldingmask)
		user.updateOverlaysClient(user.client)

	proc/reveal(mob/user)
		user.removeOverlayComposition(/datum/overlayComposition/weldingmask)
		user.updateOverlaysClient(user.client)

	proc/flip_down(var/mob/living/carbon/human/user, var/silent = FALSE)
		up = FALSE
		see_face = FALSE
		icon_state = "welding[decal ? "-[decal]" : null]"
		item_state = "welding[decal ? "-[decal]" : null]"
		src.c_flags |= (COVERSEYES | BLOCKCHOKE)
		src.hides_from_examine |= (C_EARS|C_MASK|C_GLASSES)
		setProperty("meleeprot_head", 1)
		setProperty("disorient_resist_eye", 100)
		if (ishuman(user))
			if (user.head == src)
				src.obscure(user)
				user.update_clothing()
		if (!silent)
			boutput(user, SPAN_HINT("You flip the mask down. The mask now provides protection from eye damage."))


	proc/flip_up(var/mob/living/carbon/human/user, var/silent = FALSE)
		up = TRUE
		see_face = TRUE
		icon_state = "welding-up[decal ? "-[decal]" : null]"
		item_state = "welding-up[decal ? "-[decal]" : null]"
		src.c_flags &= ~(COVERSEYES | BLOCKCHOKE)
		src.hides_from_examine &= ~(C_EARS|C_MASK|C_GLASSES)
		setProperty("meleeprot_head", 4)
		setProperty("disorient_resist_eye", 0)
		if (ishuman(user))
			if (user.head == src)
				src.reveal(user)
				user.update_clothing()
		if (!silent)
			boutput(user, SPAN_HINT("You flip the mask up. The mask now provides higher armor to the head."))

	equipped(mob/user, slot)
		. = ..()
		if (!src.up)
			src.obscure(user)
		RegisterSignal(user, COMSIG_MOB_EMOTE, PROC_REF(emote_handler))

	unequipped(mob/user)
		. = ..()
		src.reveal(user)
		UnregisterSignal(user, COMSIG_MOB_EMOTE)

	disposing()
		. = ..()
		if (ishuman(src.loc))
			var/mob/living/carbon/human/owner = src.loc
			if (owner.head == src) //human is actually wearing it
				src.reveal(owner)

	attack_self(mob/user) //let people toggle these inhand too
		for(var/obj/ability_button/mask_toggle/toggle in ability_buttons)
			toggle.execute_ability() //This is a weird way of doing it but we'd have to get the ability button to update the icon anyhow
		..()

	fire
		name = "hotrod welding helmet"
		desc = "A head-mounted face cover designed to make you look slick while avoiding searing eye pain. Can be flipped up for if you don't want to avoid aforementioned searing eye pain."
		icon_state = "welding-fire"
		item_state = "welding-fire"
		decal = "fire"

/obj/item/clothing/head/helmet/welding/abilities = list(/obj/ability_button/mask_toggle)

/obj/item/clothing/head/helmet/EOD
	name = "blast helmet"
	desc = "A thick head cover made of layers upon layers of space kevlar."
	icon_state = "EOD"
	item_state = "eod_helmet"
	c_flags = COVERSEYES | BLOCKCHOKE
	hides_from_examine = C_EARS
	setupProperties()
		..()
		setProperty("meleeprot_head", 9)
		setProperty("disorient_resist_eye", 25)
		setProperty("exploprot", 20)
		setProperty("movespeed", 0.15)

TYPEINFO(/obj/item/clothing/head/helmet/siren)
	analyser_flags = parent_type::analyser_flags | ANALYSER_ELECTRONIC
	mats = 8

/obj/item/clothing/head/helmet/siren
	name = "siren helmet"
	desc = "A big flashing light that you put on your head. It also plays a siren for when you need to arrest someone!"
	icon_state = "siren0"
	item_state = "siren"
	abilities = list(/obj/ability_button/weeoo) // is near segway code in vehicle.dm
	c_flags = null
	var/weeoo_in_progress = 0
	var/datum/light/light

	setupProperties()
		..()
		setProperty("meleeprot_head", 5)

	New()
		..()
		var/obj/ability_button/weeoo/NB = new
		//NB.screen_loc = "NORTH-2,1"
		abilities += NB
		light = new /datum/light/point
		light.set_brightness(0.7)
		light.set_height(1.8)
		light.attach(src)

	proc/weeoo()
		if (weeoo_in_progress)
			return
		weeoo_in_progress = 10
		SPAWN(0)
			playsound(src.loc, 'sound/machines/siren_police.ogg', 50, 1)
			light.enable()
			src.icon_state = "siren1"
			for (weeoo_in_progress, weeoo_in_progress > 0, weeoo_in_progress--)
				light.set_color(0.9, 0.1, 0.1)
				if (!weeoo_in_progress)
					break
				sleep(0.3 SECONDS)
				if (!weeoo_in_progress)
					break
				light.set_color(0.1, 0.1, 0.9)
				sleep(0.3 SECONDS)
			light.disable()
			src.icon_state = "siren0"
			weeoo_in_progress = 0

	unequipped(var/mob/user)
		..()
		if (src.weeoo_in_progress)
			src.weeoo_in_progress = 0

	pickup(mob/user)
		..()
		light.attach(user)

	dropped(mob/user)
		..()
		SPAWN(0)
			if (src.loc != user)
				light.attach(src)

/obj/item/clothing/head/helmet/riot
	name = "riot helmet"
	desc = "Good Lord, this thing is heavy. How the hell is anyone supposed to see out of this?"
	icon_state = "riot"//Awww yeah, sprites
	item_state = "riot"//go buttes, go
	color_r = 0.7
	color_g = 0.7
	color_b = 0.8
	c_flags = BLOCKCHOKE
	setupProperties()
		..()
		setProperty("meleeprot_head", 10)
		setProperty("disorient_resist_eye", 50)
		setProperty("disorient_resist_ear", 30)
		setProperty("movespeed", 0.5)

/obj/item/clothing/head/helmet/NT
	name = "\improper Nanotrasen helmet"
	desc = "Security has the constitutionality of a vending machine."
	icon_state = "nthelm"
	item_state = "nthelm"
	c_flags = SPACEWEAR | COVERSEYES | COVERSMOUTH | BLOCKCHOKE
	hides_from_examine = C_EARS|C_MASK|C_GLASSES
	see_face = FALSE
	setupProperties()
		..()
		setProperty("meleeprot_head", 8)
		setProperty("disorient_resist_eye", 15)

TYPEINFO(/obj/item/clothing/head/helmet/space/industrial)
	analyser_flags = parent_type::analyser_flags | ANALYSER_OTHER
	mats = 7

/obj/item/clothing/head/helmet/space/industrial
#ifdef UNDERWATER_MAP
	icon_state = "diving_suit-industrial"
	item_state = "diving_suit-industrial"
	name = "industrial diving helmet"
	desc = "Goes with Industrial Diving Suit. Now with a fresh mint-scented visor!"

#else
	icon_state = "indus"
	item_state = "indus"
	name = "industrial space helmet"
	desc = "Goes with Industrial Space Armor. Now with zesty citrus-scented visor!"
#endif
	acid_survival_time = 8 MINUTES
	var/has_visor = FALSE
	var/visor_color_lst = list(
		"color_r" = 1,
		"color_g" = 1,
		"color_b" = 1,
	)
	var/visor_enabled = FALSE

	New()
		if (src.has_visor)
			src.abilities = list(/obj/ability_button/helmet_thermal_toggle)
		..()

	setupProperties()
		..()
		setProperty("meleeprot_head", 4)
		setProperty("radprot", 50)
		setProperty("exploprot", 10)
		setProperty("space_movespeed", 0.2)
		setProperty("mining_alerts")

	attack_self(var/mob/user)
		if(src.has_visor)
			src.toggle_visor(user)
		..()

	proc/toggle_visor(var/mob/user)
		src.visor_enabled = !src.visor_enabled
		boutput(user, SPAN_NOTICE("You [src.visor_enabled ? "lower" : "raise"] the helmet's thermal vision visor."))

		// Update the item & icon states
		src.item_state = "[initial(src.item_state)][src.visor_enabled ? "-on" : null]"
		set_icon_state("[initial(src.icon_state)][src.visor_enabled ? "-on" : null]")
		user.update_clothing()
		playsound(src, 'sound/items/mesonactivate.ogg', 30, TRUE)

		// Check that the user is human & the helmet is worn
		if (!ishuman(user))
			return
		var/mob/living/carbon/human/human_user = user
		if (!istype(human_user.head, src.type))
			return

		// User is human & helmet is worn, apply the properties
		if (src.visor_enabled)
			src.apply_visor(human_user)
		else
			src.remove_visor(human_user)

	proc/apply_visor(var/mob/living/user)
		src.color_r = src.visor_color_lst["color_r"]
		src.color_g = src.visor_color_lst["color_g"]
		src.color_b = src.visor_color_lst["color_b"]
		src.apply_visor_effect(user)

	proc/remove_visor(var/mob/living/user)
		src.color_r = 1
		src.color_g = 1
		src.color_b = 1
		src.remove_visor_effect(user)

	proc/apply_visor_effect(var/mob/living/user)
		user.vision.set_scan(TRUE)
		APPLY_ATOM_PROPERTY(user, PROP_MOB_THERMALVISION_MK2, src)

	proc/remove_visor_effect(var/mob/living/user)
		user.vision.set_scan(FALSE)
		REMOVE_ATOM_PROPERTY(user, PROP_MOB_THERMALVISION_MK2, src)

	equipped(var/mob/living/user, var/slot)
		..()
		if(!isliving(user) || !src.has_visor)
			return
		if (slot == SLOT_HEAD && src.visor_enabled)
			src.apply_visor(user)

	unequipped(var/mob/living/user)
		..()
		if(!isliving(user) || !src.has_visor)
			return
		src.remove_visor(user)

TYPEINFO(/obj/item/clothing/head/helmet/space/industrial/syndicate)
	analyser_flags = parent_type::analyser_flags | ANALYSER_SYNDIE_ONLY
	mats = list("metal_superdense" = 5,
				"conductive_high" = 5,
				"crystal_dense" = 5)
/obj/item/clothing/head/helmet/space/industrial/syndicate
	name = "\improper Syndicate command helmet"
	desc = "Ooh, fancy."
	icon_state = "indusred"
	item_state = "indusred"
	blocked_from_petasusaphilic = TRUE

	setupProperties()
		..()
		setProperty("meleeprot_head", 7)
		setProperty("space_movespeed", 0)

	New()
		START_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

	disposing()
		STOP_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

TYPEINFO(/obj/item/clothing/head/helmet/space/industrial/salvager)
	analyser_flags = parent_type::analyser_flags | ANALYSER_OTHER
	mats = list("metal_superdense" = 20,
				"uqill" = 10,
				"conductive_high" = 10,
				"energy_high" = 10)
/obj/item/clothing/head/helmet/space/industrial/salvager
	name = "\improper Salvager juggernaut combat helmet"
	desc = "A heavily modified industrial mining helmet, it's been retrofitted for combat use."
	icon_state = "salvager-heavy"
	item_state = "salvager-heavy"
	blocked_from_petasusaphilic = TRUE
	has_visor = TRUE
	item_function_flags = IMMUNE_TO_ACID
	visor_color_lst = list(
		"color_r" = 1.0,
		"color_g" = 0.9,
		"color_b" = 0.8,
	)

	setupProperties()
		..()
		setProperty("meleeprot_head", 7)
		setProperty("space_movespeed", 0)

TYPEINFO(/obj/item/clothing/head/helmet/space/mining_combat)
	analyser_flags = parent_type::analyser_flags | ANALYSER_OTHER
	mats = 10

/obj/item/clothing/head/helmet/space/mining_combat
	name = "mining combat helmet"
	desc = "Goes with Mining Combat Armor. Now with sweet strawberry-scented visor!"
	icon_state = "mining_combat"
	item_state = "mining_combat"

	setupProperties()
		..()
		setProperty("radprot", 25)
		setProperty("meleeprot_head", 2)
		setProperty("disorient_resist_eye", 25)
		setProperty("disorient_resist_ear", 10)
		setProperty("space_movespeed", 0)

/obj/item/clothing/head/helmet/bucket
	name = "bucket helmet"
	desc = "Someone's cut out a bit of this bucket so you can put it on your head."
	icon_state = "buckethelm"
	item_state = "buckethelm"
	inhand_image_icon = 'icons/mob/inhand/hand_headgear.dmi'
	c_flags = COVERSEYES | BLOCKCHOKE
	hides_from_examine = C_EARS

	setupProperties()
		..()
		setProperty("meleeprot_head", 2)

	red
		name = "red bucket helmet"
		desc = "Someone's cut out a bit of this bucket so you can put it on your head. It's red, and it kinda remind you of something."
		icon_state = "buckethelm-r"
		item_state = "buckethelm-r"

	custom_suicide = 1
	suicide(var/mob/user as mob)
		user.u_equip(src)
		src.set_loc(get_turf(user))
		step_rand(src)
		user.visible_message(SPAN_ALERT("<b>[user] kicks the bucket!</b>"))
		user.death(FALSE)


/obj/item/clothing/head/helmet/bucket/hat
	name = "bucket hat"
	desc = "Looks like this bucket has been turned upside down so it can be used as a hat."
	icon_state = "buckethat"
	item_state = "buckethat"
	inhand_image_icon = 'icons/mob/inhand/hand_headgear.dmi'
	block_vision = 1
	c_flags = parent_type::c_flags | COVERSHAIR
	var/bucket_type = /obj/item/reagent_containers/glass/bucket
	/// custom name of the bucket this was flipped from
	var/bucket_name = null
	hides_from_examine = C_EARS|C_MASK|C_GLASSES

	attack_self(mob/user as mob)
		boutput(user, SPAN_NOTICE("You turn the bucket right side up."))
		var/obj/item/reagent_containers/glass/bucket/B = src.make_bucket()
		user.u_equip(src)
		user.put_in_hand_or_drop(B)
		SEND_SIGNAL(src, COMSIG_ITEM_CONVERTED, B, user)
		qdel(src)
		return

	/// Turns this into a bucket
	proc/make_bucket()
		RETURN_TYPE(/obj/item/reagent_containers/glass/bucket)
		var/obj/item/reagent_containers/glass/bucket/bucket = new bucket_type(src.loc)
		bucket.setMaterial(src.material)
		bucket.forensic_holder = src.forensic_holder
		bucket.color = src.color
		src.copy_filters_to(bucket)
		if (src.bucket_name)
			bucket.name = src.bucket_name
			bucket.real_name = src.bucket_name
		return bucket

	custom_suicide = 1
	suicide(var/mob/user as mob)
		user.u_equip(src)
		src.set_loc(get_turf(user))
		user.visible_message(SPAN_ALERT("<b>[user] kicks the bucket!</b>"))
		user.death(FALSE)

	red
		name = "red bucket hat"
		desc = "Looks like this bucket has been turned upside down so it can be used as a hat. It's red."
		icon_state = "buckethat-r"
		item_state = "buckethat-r"
		bucket_type = /obj/item/reagent_containers/glass/bucket/red

/obj/item/clothing/head/helmet/greek
	name = "vaguely greek helmet"
	desc = "Is this what the gladiators wore?"
	c_flags = COVERSEYES
	icon_state = "gr_helmet"
	setupProperties()
		..()
		setProperty("meleeprot_head", 2)

/*/obj/item/clothing/head/helmet/escape
	name = "escape helmet"
	desc = "Eek!"
	icon_state = "escape"
	armor_value_melee = 4*/

/obj/item/clothing/head/helmet/firefighter
	name = "firefighter helm"
	desc = "For fighting fires."
	c_flags = COVERSEYES | BLOCKCHOKE | COVERSHAIR
	icon_state = "firefighter"
	item_state = "firefighter"

	setupProperties()
		..()
		setProperty("meleeprot_head", 3)
		setProperty("coldprot", 5)
		setProperty("heatprot", 15)
		setProperty("disorient_resist_eye", 8)
		setProperty("disorient_resist_ear", 8)

/obj/item/clothing/head/helmet/captain
	name = "captain's helmet"
	desc = "Somewhat protects an important person's head from being bashed in. Comes in an intriguing shade of green befitting of a captain"
	c_flags = COVERSEYES | BLOCKCHOKE
	icon_state = "helmet-captain"
	item_state = "helmet-captain"

	setupProperties()
		..()
		setProperty("meleeprot_head", 7)

	blue
		name = "commander's helmet"
		desc = "Somewhat protects an important person's head from being bashed in. Comes in a stylish shade of blue befitting of a commander"
		icon_state = "helmet-captain-blue"
		item_state = "helmet-captain-blue"

	red
		name = "\improper CentCom helmet"
		desc = "Somewhat protects an important person's head from being bashed in. Comes in a stylish shade of red befitting of an executive"
		icon_state = "helmet-captain-red"
		item_state = "helmet-captain-red"

/obj/item/clothing/head/helmet/soviet
	name = "\improper Soviet SSh-68 combat helmet"
	desc = "A rolled steel combat helmet with leather lining and a chinstrap that's just a bit too tight."
	icon_state = "soviet_helmet"
	item_state = "soviet_helmet"
	c_flags = null
	blocked_from_petasusaphilic = TRUE

	setupProperties()
		..()
		setProperty("meleeprot_head", 5)
