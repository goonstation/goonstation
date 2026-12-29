//Lovingly Adapted from sleeper agent code
/datum/random_event/major/madness
	name = "Broken Madness"
	description = "Plays a big sea monster effect, then applies a temporary Madness antagonist status to some crew with a common goal"
	disabled = TRUE
	customization_available = TRUE
	var/num_victims = 0

	admin_call(source)
		. = ..()
		src.num_victims = input(usr, "How many minds to break?", src.name, 0) as num|null
		if (isnull(src.num_victims))
			return
		else if (src.num_victims < 1)
			return
		else
			src.num_victims = round(src.num_victims)
		src.event_effect(source)

	event_effect(source)
		set waitfor = FALSE
		. = ..()
		src.disabled = TRUE

		src.sound_event()

		sleep(5 SECONDS)

		src.start_effect()
		src.shake_event()

		sleep(rand(3, 7) SECONDS)

		src.create_announcement()

		sleep(rand(10, 20) SECONDS)

		src.sound_event()

		if (prob(95)) //sometimes all the paranoia was for nothing...
			src.cause_madness(source)
		else
			message_admins("[src.name] was just a scare, no madness caused.")

		var/start_time = TIME
		while (TIME - start_time < 10 MINUTES)
			sleep(rand(20, 60) SECONDS)
			src.sound_event()

		src.end_effect()

	proc/cause_madness(source)
		var/list/potential_victims = list()
		for (var/mob/living/carbon/human/H in global.mobs)
			if (get_z(H) != Z_LEVEL_STATION)
				continue
			if (H.client && !H.mind?.is_antagonist() && !isVRghost(H) && H.client.preferences.be_misc && isalive(H)) //using "misc" prefs for now
				potential_victims += H
		if (src.num_victims <= 0)
			if (length(potential_victims) <= 10) //some concession for not making everything completely insane on lowpop
				src.num_victims = rand(2, 3)
			else
				src.num_victims = rand(4, 8)
		src.num_victims = min(src.num_victims, length(potential_victims))
		//frick u static
		/datum/antagonist/broken::shared_objective_text = null
		var/list/actual_victims = list()
		for (var/i in 1 to src.num_victims)
			actual_victims += pick(potential_victims)

		for (var/mob/living/carbon/human/victim in actual_victims)
			if (!/datum/antagonist/broken::shared_objective_text)
				var/objective_type = pick(concrete_typesof(/datum/objective/madness))
				var/datum/objective/madness/objective = new objective_type(null, victim.mind)
				objective.set_up_from_victims(actual_victims)
				/datum/antagonist/broken::shared_objective_text = objective.explanation_text
			else
				var/datum/objective/specialist/objective = new(null, victim.mind)
				objective.explanation_text = /datum/antagonist/broken::shared_objective_text
			//we're handling objectives manually above so that we can pass the list of victims
			victim.mind.add_antagonist(ROLE_BROKEN, do_objectives = FALSE)
			message_admins("[key_name(victim)] surrendered to madness and became a broken antagonist. Source: [source ? "[source]" : "random event"]")
			logTheThing(LOG_ADMIN, victim, "surrendered to madness and became a broken antagonist. Source: [source ? "[source]" : "random event"]")
			potential_victims -= victim

	proc/shake_event()
		for (var/mob/M in mobs)
			if (M.client)
				shake_camera(M, 2 SECONDS, 20)
			else if (isnpcmonkey(M))
				SPAWN(rand(1, 3) SECONDS)
					M.emote("scream")

	proc/sound_event()
		set waitfor = FALSE
		var/chosen_spook = rand(1,4)
		switch(chosen_spook)
			if (1) // Sounds a little like groaning metal already played with big explosions, excusable noise the station/engine could make
				src.play_to_station('sound/effects/seamonster/groan1.ogg', 40, 1)
				if (prob(50))
					sleep(3 SECONDS)
					src.shake_event()
			if (2) // Kinda sounds like air rushing down the echoey halls, spooky yet excusable as normal
				src.play_to_station('sound/effects/seamonster/breathe1.ogg', 30, 1)
			if (3)
				src.play_to_station('sound/ambience/spooky/Void_Calls.ogg', 75, 1)
			if (4)
				src.play_to_station('sound/ambience/spooky/Void_Hisses.ogg', 75, 1)


	proc/play_to_station(soundin, vol, vary)
		for (var/client/C in global.clients)
			if (get_z(C.mob) == Z_LEVEL_STATION)
				C.mob.playsound_local_not_inworld(soundin, vol, vary)

	proc/start_effect()
		// Make space even purpler
		var/list/matrix = list(1,0,0.3,0,\
								0,1,0,0,\
								0.3,0,1,0,\
								0,0,0,1,\
								0,0,0,0)
		RECOLOUR_PARALLAX_RENDER_SOURCES_IN_GROUP(Z_LEVEL_STATION, matrix, 10 SECONDS)
		return

	proc/end_effect()
		RECOLOUR_PARALLAX_RENDER_SOURCES_IN_GROUP(Z_LEVEL_STATION, list(), 10 SECONDS)
		return

	proc/create_announcement()
		command_alert("A large burst of Fadeev-Popov anhydrous anomalous evaporate (Plasma) has been detected on an approach vector to the [station_or_ship()] originating from the plasma giant Typhon.", \
					"Automated proximity alert", 'sound/machines/proximity_alarm.ogg', alert_origin = ALERT_ANOMALY)

	cleanup()
		src.num_victims = 0

#ifdef MAP_OVERRIDE_NEON //no, you can't have seamonsters on cogmap!
/datum/random_event/major/madness/neon
	name = "Broken Madness - Neon"
	description = "Plays a big sea monster effect, then applies a temporary Madness antagonist status to some crew with a common goal"
	disabled = FALSE
	var/atom/movable/seamonster_overlay/monster

	sound_event()
		set waitfor = FALSE
		var/chosen_spook = rand(1,5)
		switch(chosen_spook)
			if (1)
				var/beats = rand(2,5)
				var/delay = rand(1,3) SECONDS
				for (var/i in 1 to beats)
					var/chosen_boom = pick(list('sound/effects/seamonster/beats/boom1.ogg', 'sound/effects/seamonster/beats/boom2.ogg', 'sound/effects/seamonster/beats/boom3.ogg', 'sound/effects/seamonster/beats/boom4.ogg'))
					src.play_to_station(chosen_boom, 65, 1)
					sleep(delay)
			if (2)
				src.play_to_station('sound/effects/seamonster/groan1.ogg', 40, 1)
				if (prob(50))
					sleep(3 SECONDS)
					src.shake_event()
			if (3)
				src.play_to_station('sound/effects/seamonster/breathe1.ogg', 30, 1)
			if (4)
				src.play_to_station('sound/effects/seamonster/whale1.ogg', 50, 1)
			if (5)
				src.play_to_station('sound/effects/seamonster/whale2.ogg', 50, 1)

	start_effect()
		//TODO: different directions?
		//try to keep it mostly central over the station but with some randomness
		src.monster = new(locate(100, rand(130, 190), Z_LEVEL_STATION))
		src.monster.alpha = 0
		animate(src.monster, 10 SECONDS, alpha = 255)
		//so I went through a full 4 arc hero's journey story for this snippet of code
		//parallax was too jumpy, animate caused flickering issues because it only renders at either end of the animation
		//a Move/glide loop seems like the goldilocks solution for moving large objects (mostly) smoothly across long distances
		SPAWN(0)
			for (var/i in 1 to 100)
				if (QDELETED(src.monster))
					break
				src.monster.glide_size = DELAY_TO_GLIDE_SIZE(3 SECONDS)
				src.monster.set_loc(get_step(src.monster, EAST))
				sleep(3 SECONDS)

	end_effect()
		animate(src.monster, alpha = 0, time = 10 SECONDS)
		sleep(10 SECONDS)
		qdel(src.monster)

	create_announcement()
		//TODO: maybe make these stats affect the event in some way?
		var/distance = pick(300, 500, 750, 1500) //meters
		var/speed = rand(5, 15) //m/s
		var/displacement = pick(500, 2000, 3000, 10000) //tons
		command_alert("An untracked object has been detected on an approach vector to Neon Deepwater Research Facility.<br>Current depth: [distance] meters above seafloor, closing at [speed]m/s.<br>Estimated displacement: [displacement] tons.", "Automated proximity alert", 'sound/machines/proximity_alarm.ogg', alert_origin = "Abzu Sonar Monitoring Array")
#endif

/atom/movable/seamonster_overlay
	icon = 'icons/misc/1024x1024.dmi'
	icon_state = "seamonster1"
	plane = PLANE_ABOVE_FOREGROUND_PARALLAX
	anchored = TRUE
	mouse_opacity = FALSE

	New()
		. = ..()
		src.icon_state = "seamonster[rand(1,7)]"
		src.Scale(2,2)
