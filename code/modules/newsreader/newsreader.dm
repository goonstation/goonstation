/*
 * Copyright (C) 2025 DisturbHerb
 * Copyright (C) 2025 Firedhat
 * Copyright (C) 2025 Bartimeus
 * Copyright (C) 2010,2016,2020-2025 Goonstation Contributors
 *
 * Contributed to the 35 Below Project, derived at least 9.2%
 * from code in Goonstation available through the terms of the
 * CreativeCommons BY-NC-SA 3.0 United States License ONLY.
 * Full terms available in the "LICENSE" file or at:
 * http://creativecommons.org/licenses/by-nc-sa/3.0/us/
 */

TYPEINFO(/obj/machinery/newsreader)
	mats = list("metal" = 5,
				"crystal" = 5)
/obj/machinery/newsreader
	name = "newsreader"
	icon = 'icons/obj/newsreader.dmi'
	icon_state = "newsreader"
	density = 0
	opacity = 0
	pixel_y = 32
	anchored = ANCHORED
	plane = PLANE_NOSHADOW_ABOVE
	deconstruct_flags = DECON_MULTITOOL

	// Lighting and screen vars
	var/datum/light/light
	var/image/screen_image
	var/light_r = 0.6
	var/light_g = 1
	var/light_b = 0.1

	var/health = 50

	New()
		. = ..()
		START_TRACKING
		src.light = new/datum/light/point
		src.light.set_brightness(0.4)
		src.light.set_color(src.light_r, src.light_g, src.light_b)
		src.light.attach(src)

		src.screen_image = image(src.icon, "[src.icon_state]_screen", -1)
		screen_image.plane = PLANE_LIGHTING
		screen_image.blend_mode = BLEND_ADD
		screen_image.layer = LIGHTING_LAYER_BASE
		screen_image.color = list(0.33,0.33,0.33, 0.33,0.33,0.33, 0.33,0.33,0.33)
		src.UpdateOverlays(src.screen_image, "screen_image")

	disposing()
		STOP_TRACKING
		..()

	attack_hand(mob/user)
		if (src.status & BROKEN)
			boutput(user, SPAN_ALERT("With its circuitry destroyed, it's unlikely [src] will be able to do anything of use."))
			return
		if (..())
			return
		ui_interact(user)

	power_change()
		if (src.status & BROKEN)
			src.icon_state = "[initial(src.icon_state)]-broken"
			src.light.disable()
			src.ClearSpecificOverlays("screen_image")
			return
		if (src.powered())
			status &= ~NOPOWER
			src.icon_state = initial(src.icon_state)
			src.light.enable()
			src.screen_image.plane = PLANE_LIGHTING
			src.screen_image.blend_mode = BLEND_ADD
			src.screen_image.layer = LIGHTING_LAYER_BASE
			src.screen_image.color = list(0.33,0.33,0.33, 0.33,0.33,0.33, 0.33,0.33,0.33)
			src.UpdateOverlays(src.screen_image, "screen_image")
		else
			status |= NOPOWER
			src.icon_state = "[initial(src.icon_state)]0"
			src.light.disable()
			src.ClearSpecificOverlays("screen_image")

	ui_interact(mob/user, datum/tgui/ui)
		ui = tgui_process.try_update_ui(user, src, ui)
		if(!ui)
			ui = new(user, src, "Newsreader")
			ui.open()

	ui_static_data(mob/user)
		. = list(
			"name" = src.name,
		)
		.["articles"] = global.newsreader_article_controller.serialized_article_list || list()
		.["publishers"] = global.newsreader_article_controller.serialized_publisher_list || list()
		.["reports"] = global.past_command_announcements

	attackby(obj/item/I, mob/user)
		if (istype(I, /obj/item/deconstructor)) return
		if (I.force >= 5 && !(src.status & BROKEN))
			user.lastattacked = src
			attack_particle(user, src)
			playsound(src, 'sound/impact_sounds/Glass_Hit_1.ogg', 50, TRUE)
			src.take_damage(I.force)
			user.visible_message(SPAN_ALERT("<b>[user] bashes the [src] with [I]!</b>"))
			return
		. = ..()

	bullet_act(obj/projectile/P)
		if (P.power && P.proj_data.ks_ratio)
			src.take_damage(src.health)

	ex_act(severity)
		switch(severity)
			if(1)
				qdel(src)
			if(2)
				if (prob(50))
					qdel(src)
				else
					src.take_damage(src.health)
			if(3)
				if (prob(25))
					qdel(src)
				else
					src.take_damage(src.health)

	proc/take_damage(damage_amount)
		if (src.status & BROKEN) return
		src.health -= damage_amount
		if (src.health <= 0)
			src.status |= BROKEN
			src.icon_state = "[initial(src.icon_state)]-broken"
			src.light.disable()
			src.ClearSpecificOverlays("screen_image")
			src.visible_message(SPAN_ALERT("<b>The [src.name] breaks apart!</b>"))
			playsound(src.loc,'sound/impact_sounds/Machinery_Break_1.ogg', 50, 2)
