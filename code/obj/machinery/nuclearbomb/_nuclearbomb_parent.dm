ADMIN_INTERACT_PROCS(/obj/machinery/nuclearbomb, proc/arm, proc/set_time_left)

ABSTRACT_TYPE(/obj/machinery/nuclearbomb)
/obj/machinery/nuclearbomb
	name = "nuclear bomb"
	desc = "An extremely powerful bomb capable of levelling the whole station."
	icon = 'icons/obj/nuclearbomb.dmi'
	icon_state = "nuclearbomb"
	density = 1
	anchored = UNANCHORED
	event_handler_flags = IMMUNE_OCEAN_PUSH
	_health = 150
	_max_health = 150
	processing_tier = PROCESSING_FULL
	p_class = 1.5

	/// Whether this nuclear bomb is armed and counting down.
	var/armed = FALSE
	/// The projected detonation time for this nuclear bomb.
	var/det_time = 0
	/// The default time until detonation.
	var/timer_default = 10 MINUTES
	/// The amount of time which the authentication disc should add or remove from the countdown.
	var/timer_modifier_disk = 3 MINUTES
	/// Whether this nuclear bomb has detonated.
	var/done = FALSE
	/// Whether this nuclear bomb has been emagged.
	var/emagged = FALSE
	/// Whether this nuclear bomb has had the authentication disk inserted at any point.
	var/authed = FALSE

	/// The authentication disc, if one has been used on this nuclear bomb.
	var/obj/item/disk/data/floppy/read_only/authentication/disk = null
	/// The music record to play when this nuclear bomb is armed.
	var/obj/item/record/record = null
	/// Whether the inserted music record can be removed. Intended to be varedited by admins for gimmicks.
	var/record_locked = FALSE

	/// The list of area typepaths that this nuclear bomb may be deployed in.
	var/list/area/target_areas = null
	/// How the target areas get displayed if a user tries to deploy the nuclear bomb in a wrong area.
	var/target_areas_label = ""
	/// Whether non-Syndicate personnel can deploy the bomb.
	var/anyone_can_activate = FALSE
	/// If set to a number, the size of the explosion to create instead of ending the round.
	var/boom_size = null

	/// Whether the 2 minutes remaining warning lights have begun.
	var/started_light_animation = FALSE
	/// Whether this nuclear bomb should be tallied by the Nuclear Emergency gamemode. If no bombs are tallied, then the round may end.
	var/counts_towards_end_condition = FALSE
	/// Whether using the auth disc on this nuclear bomb awards the "Brown Pants" medal if the authoriser is the Captain.
	var/gives_medal = FALSE
	/// Whether this nuclear bomb should skip the confirmation prompt to arm the bomb. For 'pranks'.
	var/no_warning = FALSE

	/// The image used for the blinking light overlay.
	var/image/image_light = null

/obj/machinery/nuclearbomb/New()
	#ifdef XMAS
	if(src.icon == 'icons/obj/nuclearbomb.dmi') //Big nukes don't have present icons
		src.icon_state = "nuke_gift[rand(1, 2)]"
		src.name = pick("spacemas surprise", "jolly gift", "season's greeting", "nuclear present")
	#endif
	src.image_light = image(src.icon, "nblight1")

	src.UpdateOverlays(src.image_light, "light")
	src.maptext_x = -16
	src.maptext_y = 4
	src.maptext_width = 64

	// For status display updating.
	MAKE_SENDER_RADIO_PACKET_COMPONENT(null, null, FREQ_STATUS_DISPLAY)

	src.get_self_and_decoys() // Links them up.
	src.AddComponent(/datum/component/minimap_marker/minimap, MAP_SYNDICATE | MAP_ADMIN, "nuclear_bomb")

	START_TRACKING
	. = ..()

/obj/machinery/nuclearbomb/disposing()
	STOP_TRACKING
	. = ..()

/obj/machinery/nuclearbomb/proc/get_self_and_decoys()
	RETURN_TYPE(/list/obj)
	. = list(src)

	for_by_tcl(decoy, /obj/bomb_decoy)
		if (decoy.is_linked_to_bomb(src))
			. += decoy

/obj/machinery/nuclearbomb/process()
	if (src.done)
		qdel(src)
		return

	if (!src.armed)
		return

	var/turf/T = get_turf(src)
	if (istype(T))
		for (var/obj/shrub/shrub in T.contents)
			shrub.visible_message(SPAN_ALERT("[shrub] cannot withstand the intense radiation and crumbles to pieces!"))
			qdel(shrub)

	if (src.det_time && src.simple_light && !src.started_light_animation && (src.det_time - TIME <= 2 MINUTES))
		src.started_light_animation = TRUE
		var/matrix/trans = matrix().Scale(3)

		for (var/obj/bomb_or_decoy as anything in src.get_self_and_decoys())
			animate(bomb_or_decoy.simple_light, time = 2 MINUTES, alpha = 255, color = "#ff4444", transform = trans)

	var/timer_string = null
	if (src.det_time && (TIME >= src.det_time))
		SPAWN(0)
			src.explode()

		timer_string = "--:--"
	else
		timer_string = src.get_countdown_timer()

	var/timer_maptext = "<span style=\"color: red; font-family: Fixedsys, monospace; text-align: center; vertical-align: top; -dm-text-outline: 1 black;\">[timer_string]</span>"
	for (var/obj/bomb_or_decoy as anything in src.get_self_and_decoys())
		bomb_or_decoy.maptext = timer_maptext

/obj/machinery/nuclearbomb/proc/set_time_left()
	if (src.armed)
		var/input = global.tgui_input_number(usr, "Modify timer duration (s):", "Set Timer", (src.det_time - TIME) / (1 SECOND))
		if (!isnull(input))
			src.det_time = TIME + input SECONDS

	else
		var/input = global.tgui_input_number(usr, "Enter new timer duration (s):", "Set Timer", src.timer_default / (1 SECOND))
		if (!isnull(input))
			src.timer_default = input SECONDS

/obj/machinery/nuclearbomb/proc/base_desc()
	. = list()

	if (src.armed)
		. += "It is currently counting down to detonation. Ohhhh shit. The timer reads [src.get_countdown_timer()]."
	else
		. += "It is not armed. That's a relief."

	if (istype(src.disk))
		. += "The authentication disk has been inserted."

	if (src.anchored)
		. += "It is firmly anchored to the floor by its floor bolts."
	else
		. += "The floor bolts are unsecure. The bomb can be moved around."

	. = jointext(., " ")

/obj/machinery/nuclearbomb/get_desc(dist, mob/user)
	. = ..() + src.base_desc()
	switch (src._health)
		if (80 to 125)
			. += SPAN_ALERT(" It is a little bit damaged.")
		if (40 to 79)
			. += SPAN_ALERT(" It looks pretty beaten up.")
		if (1 to 39)
			. += SPAN_ALERT(" <b>It seems to be on the verge of falling apart!</b>")

/obj/machinery/nuclearbomb/attack_hand(mob/user)
	if (!user.mind || (BOUNDS_DIST(src, user) > 0) || isintangible(user))
		return

	user.lastattacked = global.get_weakref(src)
	src.attempt_to_arm(user, src.no_warning)

/obj/machinery/nuclearbomb/proc/attempt_to_arm(mob/user, skip_confirmation = FALSE)
	if (!can_reach(user, src) || !can_act(user))
		return

	// If there's no target area, return.
	if (!length(src.target_areas))
		boutput(user, SPAN_ALERT("[src] seems to be completely inert and useless."))
		return

	// If it's already armed, return.
	if (src.armed)
		if (istrainedsyndie(user))
			boutput(user, SPAN_NOTICE("You don't need to do anything else with the bomb."))
		else
			user.visible_message(SPAN_ALERT("<b>[user]</b> kicks [src] uselessly!"))
			playsound(src.loc, 'sound/impact_sounds/Metal_Hit_Light_1.ogg', 100, 1)

		return

	// If the user cannot deploy the bomb, return.
	if (!src.anyone_can_activate && !istrainedsyndie(user))
		boutput(user, SPAN_ALERT("It isn't deployed, and you don't know how to deploy it anyway."))
		return

	// If it's the wrong area, return.
	if (!isturf(src.loc) || !istypes(get_area(src), src.target_areas))
		if (!src.target_areas_label)
			var/list/area_names = list()
			for (var/area/area_type as anything in src.target_areas)
				area_names += area_type::name

			src.target_areas_label = global.english_list(area_names, and_text = " or ")

		boutput(user, SPAN_ALERT("You need to deploy the bomb in [src.target_areas_label]."))
		return

	// If the confirmation should be skipped, arm immediately.
	if (skip_confirmation)
		src.arm(user)
		return

	// If the user chooses to arm the bomb, rerun the previous checks with the confirmation skipped.
	if (global.tgui_alert(user, "Deploy and arm [src] here?", src.name, list("Yes", "No")) == "Yes")
		src.attempt_to_arm(user, TRUE)

/obj/machinery/nuclearbomb/proc/arm(mob/user)
	if (src.armed)
		return

	src.armed = TRUE
	src.anchored = ANCHORED
	src.det_time = TIME + src.timer_default

	if ((src.z == Z_LEVEL_STATION) && isnull(src.boom_size))
		SEND_GLOBAL_SIGNAL(COMSIG_GLOBAL_NUKE_PLANTED)
		src.change_status_display()

	if (!src.image_light)
		src.image_light = image(src.icon, "nblightc")
	else
		src.image_light.icon_state = "nblightc"

	for (var/obj/bomb_or_decoy as anything in src.get_self_and_decoys())
		bomb_or_decoy.UpdateOverlays(src.image_light, "light")
		bomb_or_decoy.add_simple_light("nuke", list(255, 127, 127, 127))

	if (!ON_COOLDOWN(global, "nuke_planted", 20 SECONDS))
		playsound_global(world, 'sound/machines/bomb_planted.ogg', 75)

	if (src.record)
		if (global.is_music_playing())
			src.visible_message(SPAN_NOTICE("[src]'s record player detects conflicting music and ejects the record!"))
			src.record.set_loc(get_turf(src))
			src.record = null

		else
			SPAWN(6 SECONDS) // Length of the "Bomb planted" sound effect.
				if (istype(src.record, /obj/item/record/remote))
					var/obj/item/record/remote/YT = src.record
					if (YT.youtube)
						global.play_youtube_remote_url(user, YT.youtube)
					else
						src.visible_message(SPAN_ALERT("[src] ejects the faulty record. Maybe call an admin."))
						src.record.set_loc(get_turf(src))
						src.record = null
				else
					user.client.play_music_radio(src.record.song, html_encode(src.record.name))

	logTheThing(LOG_GAMEMODE, user, "armed [src] at [log_loc(src)].")
	GHOST.MESSAGE.send("\A [GHOST.MESSAGE.format_atom(src)] has been armed at [GHOST.MESSAGE.format_loc(src)].")
	#ifdef XMAS
	global.command_alert("\A [src] has been delivered in [isturf(src.loc) ? get_area(src) : src.loc]. It will unwrap in [src.get_countdown_timer()] minutes. All personnel must report to [get_area(src)] to celebrate the present immediately.", "Nuclear Present Detected")
	#else
	global.command_alert("\A [src] has been armed in [isturf(src.loc) ? get_area(src) : src.loc]. It will detonate in [src.get_countdown_timer()] minutes. All personnel must report to [get_area(src)] to disarm the bomb immediately.", "Nuclear Weapon Detected")
	#endif
	var/datum/game_mode/nuclear/gamemode = astype(global.ticker?.mode)
	gamemode?.shuttle_available = SHUTTLE_AVAILABLE_DISABLED

/obj/machinery/nuclearbomb/proc/change_status_display()
	var/datum/signal/status_signal = global.get_free_signal()
	status_signal.source = src
	status_signal.transmission_method = TRANSMISSION_RADIO
	status_signal.data["command"] = "nuclear"
	status_signal.data["address_tag"] = "STATDISPLAY"

	SEND_SIGNAL(src, COMSIG_MOVABLE_POST_RADIO_PACKET, status_signal, null, FREQ_STATUS_DISPLAY)

/obj/machinery/nuclearbomb/mouse_drop(atom/over_object as mob|obj)
	if ((over_object == usr) && ishuman(usr) && in_interact_range(src, usr))
		var/mob/living/carbon/human/H = usr
		if (src.record_locked)
			boutput(H, SPAN_ALERT("[src]'s record cannot be removed!"))

		else if (global.tgui_alert(H, "Remove [src]'s stored record?", src.name, list("Yes", "No")) == "Yes")
			H.put_in_hand_or_drop(src.record)
			src.record = null
			return

	. = ..()

/obj/machinery/nuclearbomb/attackby(obj/item/W, mob/user)
	src.add_fingerprint(user)
	user.lastattacked = global.get_weakref(src)

	if (istype(W, /obj/item/disk/data/floppy/read_only/authentication))
		if (istype(src.disk))
			boutput(user, SPAN_ALERT("There's already something in [src]'s disk drive."))
			return

		if(src.authed)
			boutput(user, SPAN_ALERT("[src] already has the authentication codes!"))
			return
		else if(src.timer_modifier_disk <= 0)
			boutput(user, SPAN_ALERT("The authentication codes have no effect on [src]!"))
			return

		if (!user.transfer_item(W, src))
			return

		var/timer_modifier = 0
		if (istrainedsyndie(user))
			timer_modifier = -src.timer_modifier_disk
			user.visible_message(SPAN_ALERT("<b>[user]</b> inserts [W.name], shortening the bomb's timer by [src.timer_modifier_disk / 10] seconds!"))

		else
			timer_modifier = src.timer_modifier_disk
			user.visible_message(SPAN_ALERT("<b>[user]</b> inserts [W.name], extending the bomb's timer by [src.timer_modifier_disk / 10] seconds!"))

			if ((user.mind?.assigned_role == "Captain") && src.gives_medal)
				user.unlock_medal("Brown Pants", TRUE)

			if (istype(global.ticker?.mode, /datum/game_mode/nuclear))
				global.ticker.mode.shuttle_available = SHUTTLE_AVAILABLE_NORMAL

		playsound(src.loc, 'sound/machines/ping.ogg', 100, 0)
		logTheThing(LOG_GAMEMODE, user, "inserted [W.name] into [src] at [log_loc(src)], modifying the timer by [timer_modifier / 10] seconds.")
		src.disk = W
		if (src.armed) // We're already armed, modify the detonation time as well
			src.det_time += timer_modifier
		src.timer_default += timer_modifier // Maybe someone adds a way to disarm eventually, the timer should remain modified even if armed
		src.authed = TRUE // While there's no way to remove the disk currently, lets just make sure you can't keep inserting it
		global.attack_particle(user, src)
		return

	if (istype(W, /obj/item/record))
		if (src.record)
			boutput(user, SPAN_ALERT("[src] already has a record inserted!"))
			return

		if (!user.transfer_item(W, src))
			return

		boutput(user, "You insert the record into the record player.")
		src.visible_message(SPAN_NOTICE("<b>[user] inserts the record into the record player.</b>"))
		src.record = W
		return

	if (istype(W, /obj/item/wrench/battle))
		if (src._health < src._max_health)
			SETUP_GENERIC_ACTIONBAR(user, src, 5 SECONDS, /obj/machinery/nuclearbomb/proc/repair_nuke, null, 'icons/obj/items/tools/wrench.dmi', "battle-wrench", "[user] repairs [src]!", null)
		else
			boutput(user, SPAN_NOTICE("[src] is already fully repaired!"))

		return

	if (istrainedsyndie(user) && !src.anyone_can_activate)
		if (src.armed)
			boutput(user, SPAN_NOTICE("You don't need to do anything else with the bomb."))
		else
			boutput(user, SPAN_ALERT("Why would you want to damage the nuclear bomb?"))

		return

	if (W)
		switch (W.force)
			if (0 to 19)
				src.take_damage(W.force / 4)
			if (20 to 39)
				src.take_damage(W.force / 5)
			if (40 to 59)
				src.take_damage(W.force / 6)
			if (60 to INFINITY)
				src.take_damage(W.force / 7)

		logTheThing(LOG_COMBAT, user, "attacks [src] with [W] at [log_loc(src)].")
		playsound(src.loc, 'sound/impact_sounds/Metal_Hit_Light_1.ogg', 100, 1)
		global.attack_particle(user, src)

// No more suicide-bombing the nuke.
/obj/machinery/nuclearbomb/ex_act(severity)
	return

/obj/machinery/nuclearbomb/blob_act(power)
	if (!isnum(power) || power < 1)
		power = 1

	src.take_damage(power)

/obj/machinery/nuclearbomb/emag_act(mob/user, obj/item/card/emag/E)
	if (src.emagged)
		return FALSE

	boutput(user, SPAN_ALERT("You try jamming [E] into [src]'s authentication disk slot. That's definitely gonna void the warranty."))
	src.name = "buclear nomb"
	src.emagged = TRUE
	return TRUE

/obj/machinery/nuclearbomb/meteorhit()
	src.take_damage(rand(30, 60))

/obj/machinery/nuclearbomb/bullet_act(obj/projectile/P)
	src.material_trigger_on_bullet(src, P)

	var/damage = round((P.power / 6) * P.proj_data.ks_ratio, 1)
	if (damage <= 0)
		return

	switch (P.proj_data.damage_type)
		if (D_KINETIC, D_ENERGY)
			src.take_damage(damage / 3)
		if (D_PIERCING)
			src.take_damage(damage)

/obj/machinery/nuclearbomb/proc/repair_nuke()
	src.update_health(src._health + 5)
	playsound(src.loc, 'sound/items/Ratchet.ogg', 100, 1)

/obj/machinery/nuclearbomb/proc/get_countdown_timer()
	var/timeleft = null
	if (src.det_time)
		timeleft = round((src.det_time - TIME) / 10, 1)
	else
		timeleft = round(src.timer_default / 10, 1)

	timeleft = "[(timeleft / 60) % 60]:[add_zero(num2text(timeleft % 60), 2)]"
	return timeleft

/obj/machinery/nuclearbomb/proc/take_damage(amount)
	if (QDELETED(src) || !isnum(amount) || (amount < 1))
		return

	src.update_health(src._health - amount)
	if (src._health < 1)
		var/mode_bomb = ""
		if (src.counts_towards_end_condition)
			mode_bomb = " (GAMEMODE'S BOMB)"

		src.visible_message("<b>[src]</b> breaks and falls apart into useless pieces!")
		global.robogibs(src.loc)
		playsound(src.loc, 'sound/impact_sounds/Machinery_Break_1.ogg', 50, 2)
		logTheThing(LOG_GAMEMODE, null, "\A [src][mode_bomb] was destroyed at [log_loc(src)].")
		message_admins("<b>[src][mode_bomb]</b> was destroyed at [log_loc(src)].")
		GHOST.MESSAGE.send("\A [GHOST.MESSAGE.format_atom(src, plaintext = TRUE)] was destroyed at [GHOST.MESSAGE.format_loc(src)].")
		global.command_alert("\A [src] has been destroyed in [isturf(src.loc) ? get_area(src) : src.loc]. It was destoyed with [src.get_countdown_timer()] minutes remaining.", "Nuclear Weapon Destroyed", 'sound/misc/announcement_1.ogg')
		qdel(src)

/obj/machinery/nuclearbomb/proc/update_health(new_health)
	src._health = clamp(new_health, 0, src._max_health)

	if (startswith(src.icon_state, "nuclearbomb") && (src.icon == get_initial_icon(src)))
		switch (src._health)
			if (80 to 125)
				src.icon_state = "nuclearbomb1"
			if (40 to 80)
				src.icon_state = "nuclearbomb2"
			if (1 to 40)
				src.icon_state = "nuclearbomb3"

/obj/machinery/nuclearbomb/proc/explode()
	sleep(2 SECONDS)
	if (QDELETED(src) || src.done)
		return

	src.done = TRUE

	if (isnum(src.boom_size))
		var/area/A = get_area(src)
		global.command_alert("\A [src] has been detonated in [A].", "Attention")
		global.explosion_new(src, get_turf(src), src.boom_size)
		qdel(src)
		return

	if (!inonstationz(src) && !istypes(get_area(src), src.target_areas))
		global.command_alert("A nuclear explosive has been detonated nearby. The station was not in range of the blast.", "Attention")
		qdel(src)
		return

	var/datum/hud/cinematic/all_clients/nuclear_bomb/cinematic = new
	cinematic.play()

	// Confirm objectives before ending the round.
	for_by_tcl(objective, /datum/objective/specialist/nuclear)
		objective.detonation_successful = TRUE
		break

	var/datum/game_mode/nuclear/gamemode = astype(global.ticker?.mode)
	gamemode?.nuke_detonated = TRUE

	sleep(5.5 SECONDS)

	global.enter_allowed = FALSE

	for_by_tcl(H, /mob/living/carbon/human)
		if (istype(H.loc, /obj/storage/secure/closet/fridge))
			continue

		if (isalive(H))
			H.emote("scream")

		H.death()

	if (!gamemode)
		ticker.mode.force_round_finished = TRUE
