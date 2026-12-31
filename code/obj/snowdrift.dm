/*
 * Copyright (C) 2025 DisturbHerb
 * Copyright (C) 2010,2016,2020-2025 Goonstation Contributors
 *
 * Contributed to the 35 Below Project, derived at least 1.1%
 * from code in Goonstation available through the terms of the
 * CreativeCommons BY-NC-SA 3.0 United States License ONLY.
 * Full terms available in the "LICENSE" file or at:
 * http://creativecommons.org/licenses/by-nc-sa/3.0/us/
 */

TYPEINFO(/obj/snowdrift)
	var/list/connects_to = null
TYPEINFO_NEW(/obj/snowdrift)
	. = ..()
	connects_to = typecacheof(/obj/snowdrift)
/obj/snowdrift
	name = "snowdrift"
	desc = "A large pile of compacted snow."
	icon = 'icons/obj/snowdrift.dmi'
	icon_state = "snowdrift-0"
	density = 1
	opacity = TRUE
	anchored = ANCHORED
	layer = EFFECTS_LAYER_UNDER_1
	flags = FLUID_SUBMERGE
	var/datum/action/bar/snowdrift_health/health_bar
	var/base_state = "snowdrift"
	var/health = 80
	var/health_max = 80
	var/ideal_temp = T0C
	HELP_MESSAGE_OVERRIDE({"You can attack snowdrifts with a sufficiently forceful blow to try and dig at it, or use a digging tool to go through them significantly faster."})

/obj/snowdrift/New()
	..()
	src.health_bar = new
	src.health_bar.owner = src
	src.health_bar.onStart()
	src.health_bar.onUpdate()
	src.UpdateIcon()
	var/turf/src_loc = get_turf(src)
	for (var/obj/snowdrift/snowdrift in orange(1, src_loc))
		snowdrift.UpdateIcon()

/obj/snowdrift/disposing()
	src.health_bar?.onDelete()
	QDEL_NULL(src.health_bar)
	var/turf/src_loc = get_turf(src)
	..()
	for (var/obj/snowdrift/snowdrift in orange(1, src_loc))
		snowdrift.UpdateIcon()

/obj/snowdrift/attackby(obj/item/I, mob/user, silent = TRUE)
	user.lastattacked = get_weakref(src)
	if (ismobcritter(user))
		var/mob/living/critter/user_critter = user
		if (user_critter.ghost_spawned)
			src.visible_message(SPAN_COMBAT("<b>[user.name]</b> tries to dig through [src] but is less than helpful!"), group = "snowdrift_weakly-attacked")
			return
	if (isdiggingtool(I))
		var/obj/item/digging_tool = I
		actions.start(new/datum/action/bar/icon/dig_snowdrift(src, digging_tool), user)
		return
	attack_particle(user, src)
	src.visible_message(SPAN_COMBAT("<b>[user.name]</b> digs at [src] with [I]!"), group = "snowdrift_attacked")
	src.take_damage(I.force)

/obj/snowdrift/attack_hand(mob/user)
	user.lastattacked = get_weakref(src)
	if (ishuman(user))
		var/mob/living/carbon/human/human_user = user
		if (istype(human_user.gloves, /obj/item/clothing/gloves/concussive))
			if (actions.hasAction(human_user, "dig_snowdrift"))
				return
			var/obj/item/clothing/gloves/concussive/concussive_gloves = human_user.gloves
			actions.start(new/datum/action/bar/icon/dig_snowdrift(src, concussive_gloves), human_user)
			return
		else
			if (human_user.a_intent != INTENT_HARM)
				return
			src.visible_message(SPAN_COMBAT("<b>[user.name]</b> claws at [src] with their hands!"), group = "snowdrift_attacked")
			attack_particle(human_user, src)
			src.take_damage(rand(2, 9))
			return
	if (ismobcritter(user))
		var/mob/living/critter/user_critter = user
		if (user_critter.ghost_spawned)
			src.visible_message(SPAN_COMBAT("<b>[user.name]</b> tries to dig through [src] but is less than helpful!"), group = "snowdrift_weakly-attacked")
			return
	..()

/obj/snowdrift/Bumped(AM)
	if (isliving(AM))
		var/mob/living/L = AM
		var/mob/living/carbon/human/H
		if (ishuman(L))
			H = L
		if (actions.hasAction(H, "dig_snowdrift"))
			return
		var/obj/item/held = L.equipped()
		if(isdiggingtool(held) || (isnull(held) && H && (istype(H.gloves, /obj/item/clothing/gloves/concussive))))
			UNLINT(L.click(src, list(), null, null))

/obj/snowdrift/ex_act(severity)
	switch (severity)
		if (1)
			qdel(src)
			return
		if (2)
			src.take_damage(round(src.health_max/70, 1), TRUE)
			return
		if (3)
			src.take_damage(round(src.health_max/40, 1), TRUE)
			return

/obj/snowdrift/meteorhit(obj/meteor)
	qdel(src)

/obj/snowdrift/bullet_act(obj/projectile/P)
	src.material_trigger_on_bullet(src, P)
	var/damage = round((P.power*P.proj_data.ks_ratio), 1.0)
	var/damage_mult = 1
	var/create_snowballs = TRUE
	switch(P.proj_data.damage_type)
		if(D_KINETIC)
			damage_mult = 0.5
		if(D_PIERCING)
			damage_mult = 0.25
		if(D_ENERGY)
			damage_mult = 1
			create_snowballs = FALSE
		if(D_BURNING)
			damage_mult = 2
			create_snowballs = FALSE
		if(D_SLASHING)
			damage_mult = 1.5
		if(D_SPECIAL)
			return
	src.take_damage(damage * damage_mult, create_snowballs)

/obj/snowdrift/temperature_expose(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	var/temp_difference = abs(exposed_temperature - src.ideal_temp)
	src.material_trigger_on_temp(exposed_temperature)

	if (temp_difference > src.ideal_temp)
		temp_difference = abs(temp_difference - src.ideal_temp)
		var/damage = temp_difference / 30 * min(1, exposed_volume / (CELL_VOLUME/3))
		if (air)
			damage *= clamp(MIXTURE_PRESSURE(air) / ONE_ATMOSPHERE, 0, 1)
		src.take_damage(damage, TRUE)

/obj/snowdrift/update_icon(...)
	..()
	src.connect_neighbours()

/obj/snowdrift/proc/connect_neighbours()
	var/connections = get_connected_directions_bitflag(src.get_typeinfo().connects_to, cross_areas = TRUE, connect_diagonal = 1)
	src.set_icon_state("[src.base_state]-[num2text(connections)]")

// Blatantly stolen from `blob.dm`.
/obj/snowdrift/proc/take_damage(amount, create_snowballs = TRUE)
	if (!isnum(amount) || amount <= 0)
		return
	if (!amount)
		return
	src.health -= amount
	src.health = clamp(src.health, 0, src.health_max)
	if (src.health <= 0)
		if (create_snowballs)
			var/snowballs_to_spawn = max(rand(0, 3) - 1, 0)
			var/turf/current_turf = get_turf(src)
			while (snowballs_to_spawn > 0)
				new /obj/item/reagent_containers/food/snacks/snowball(current_turf)
				--snowballs_to_spawn
		qdel(src)
	else
		src.UpdateIcon()
		src.health_bar.onUpdate()

/datum/action/bar/icon/dig_snowdrift
	duration = 1 SECOND
	interrupt_flags = INTERRUPT_MOVE | INTERRUPT_STUNNED | INTERRUPT_ATTACKED | INTERRUPT_ACTION | INTERRUPT_ACT
	id = "dig_snowdrift"
	resumable = TRUE
	var/obj/snowdrift/snowdrift
	var/obj/item/tool
	var/dig_strength = 1

/datum/action/bar/icon/dig_snowdrift/New(obj/snowdrift/snowdrift, obj/item/tool)
	src.snowdrift = snowdrift
	src.tool = tool
	src.icon = src.tool.icon
	src.icon_state = src.tool.icon_state
	if (!istype(src.tool, /obj/item/mining_tool))
		return ..()
	var/obj/item/mining_tool/mining_tool = src.tool
	src.dig_strength = mining_tool.get_dig_strength() || src.dig_strength
	. = ..()

/datum/action/bar/icon/dig_snowdrift/onStart()
	..()
	if (BOUNDS_DIST(src.owner, src.snowdrift) > 0 || isnull(src.snowdrift))
		src.interrupt(INTERRUPT_ALWAYS)
		return
	src.owner.visible_message(SPAN_NOTICE("[src.owner] starts digging at [src.snowdrift]!"))
	src.loopStart()

/datum/action/bar/icon/dig_snowdrift/loopStart()
	..()
	if (BOUNDS_DIST(src.owner, src.snowdrift) > 0 || isnull(src.snowdrift))
		src.interrupt(INTERRUPT_ALWAYS)
		return
	src.play_digging_sound()
	src.snowdrift.take_damage(src.tool.force * src.dig_strength)

/datum/action/bar/icon/dig_snowdrift/onUpdate()
	..()
	if (BOUNDS_DIST(src.owner, src.snowdrift) > 0 || isnull(src.snowdrift))
		src.interrupt(INTERRUPT_ALWAYS)
		return

/datum/action/bar/icon/dig_snowdrift/onEnd()
	..()
	if (BOUNDS_DIST(src.owner, src.snowdrift) > 0 || isnull(src.snowdrift))
		src.interrupt(INTERRUPT_ALWAYS)
		return
	src.onRestart()

/datum/action/bar/icon/dig_snowdrift/onInterrupt(flag)
	. = ..()
	src.owner.visible_message(SPAN_NOTICE("[src.owner] stops digging!"))

/datum/action/bar/icon/dig_snowdrift/proc/play_digging_sound()
	if (src.state == ACTIONSTATE_RUNNING)
		var/sound = pick('sound/effects/shovel1.ogg', 'sound/effects/shovel2.ogg', 'sound/effects/shovel3.ogg')
		playsound(src.snowdrift, sound, 50, 1, 0.3)

/datum/action/bar/snowdrift_health // WOW HACK

/datum/action/bar/snowdrift_health/onUpdate()
	var/obj/snowdrift/snowdrift = owner
	if (!owner || !istype(owner) || !src.bar || !src.border)
		return
	if (snowdrift.health == snowdrift.health_max)
		src.border.invisibility = INVIS_ALWAYS
		src.bar.invisibility = INVIS_ALWAYS
	else
		src.border.invisibility = INVIS_NONE
		src.bar.invisibility = INVIS_NONE
	var/complete = snowdrift.health / snowdrift.health_max
	src.bar.transform = matrix(complete, 1, MATRIX_SCALE)
	src.bar.pixel_x = -nround( ((30 - (30 * complete)) / 2) )
