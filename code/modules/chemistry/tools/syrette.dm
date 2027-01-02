/*
 * Copyright (C) 2025 DisturbHerb
 * Copyright (C) 2025 TealSeer
 * Copyright (C) 2010,2016,2020-2025 Goonstation Contributors
 *
 * Contributed to the 35 Below Project, derived at least 12.0%
 * from code in Goonstation available through the terms of the
 * CreativeCommons BY-NC-SA 3.0 United States License ONLY.
 * Full terms available in the "LICENSE" file or at:
 * http://creativecommons.org/licenses/by-nc-sa/3.0/us/
 */

// single use, crude auto-injectors with a fancy squeezing animation

/obj/item/reagent_containers/syrette
	name = "syrette"
	desc = "A chemical-containing syrette."
	icon = 'icons/obj/syrette.dmi'
	icon_state = "syrette-empty"
	initial_volume = 30
	flags = TABLEPASS
	rc_flags = RC_SCALE | RC_VISIBLE | RC_SPECTRO
	var/image/fluid_image
	var/datum/color/previous_fluid_color

/obj/item/reagent_containers/syrette/get_desc()
	if(reagents.total_volume > 0)
		. += "<br>It contains [reagents.total_volume] units."
	else
		. += "<br>It's empty."

/obj/item/reagent_containers/syrette/New()
	..()
	src.fluid_image = image(src.icon)
	src.fluid_image.icon_state = "syrette_fluid-full"
	src.UpdateIcon()

/obj/item/reagent_containers/syrette/attack(mob/target, mob/user, def_zone, is_special = FALSE, params = null)
	if (reagents.total_volume <= 0)
		boutput(user, SPAN_ALERT("[src] is empty!"))
		return
	if (target == user)
		boutput(user, SPAN_NOTICE("You inject yourself with [src]."))
		src.inject_syrette(user, user)
	else
		user.visible_message(SPAN_ALERT("[user] attempts to inject [target] with [src]!"))
		SETUP_GENERIC_ACTIONBAR(user, src, 3 SECONDS, PROC_REF(inject_syrette), list(user, target), src.icon, src.icon_state, null, \
			list(INTERRUPT_MOVE, INTERRUPT_ATTACKED, INTERRUPT_STUNNED, INTERRUPT_ACTION))

/obj/item/reagent_containers/syrette/proc/inject_syrette(mob/user, mob/target)
	if (user != target)
		user.visible_message(SPAN_ALERT("[user] injects [target] with [src]!"), SPAN_ALERT("You inject [target] with [src]!"))
	logTheThing(LOG_COMBAT, user, "[target == user ? "injects" : "injects [constructTarget(user,"combat")] with"] a syrette [log_reagents(src)] at [log_loc(target)].")
	src.reagents.reaction(target, INJECT, src.reagents.total_volume)
	src.reagents.trans_to(target, src.reagents.total_volume)
	flick(icon(src.icon, "syrette-used"), src)
	flick(icon(src.icon, "syrette_fluid-used"), src.fluid_image)
	src.UpdateIcon()

/obj/item/reagent_containers/syrette/on_reagent_change()
	..()
	src.UpdateIcon()

/obj/item/reagent_containers/syrette/update_icon()
	src.underlays = null
	if (reagents.total_volume && src.fluid_image)
		src.previous_fluid_color = reagents.get_average_color()
		src.fluid_image.color = src.previous_fluid_color.to_rgba()
		src.underlays += src.fluid_image
		src.icon_state = "syrette-full"
	else
		src.icon_state = "syrette-empty"
	signal_event("icon_updated")

/obj/item/reagent_containers/syrette/bloodloss
	name = "bleed stopping syrette"
	desc = "A solution of clotting and colony stimulating factor designed to stop bleeding and replenish blood cells rapidly."
	initial_volume = 20
	initial_reagents = list("filgrastim" = 10, "proconvertin" = 10)

/obj/item/reagent_containers/syrette/critical
	name = "critical condition syrette"
	desc = "Formulated to stabilise critical patients and keep them alive for more advanced treatment."
	initial_reagents = list("saline" = 15, "epinephrine" = 15)

/obj/item/reagent_containers/syrette/painkiller
	name = "numbing syrette"
	desc = "A powerful mixture of amphetamines and painkillers to keep someone in the fight."
	initial_reagents = list("salicylic_acid" = 15, "methamphetamine" = 15)
