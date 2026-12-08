ABSTRACT_TYPE(/datum/escape_shuttle_state)
/datum/escape_shuttle_state
	var/shuttle_status = "Unknown" //! text description of the shuttle status, non-player facing
	var/location = SHUTTLE::ESCAPE::LOCATION::UNKNOWN //! shuttle location this state represents, use SHUTTLE::ESCAPE::LOCATION
	var/default_duration = -1 //! how long this state should last, by default
	var/next_state_type = null //! The next state type we should be generated with
	var/call_state_type = null //! The state when called
	var/recall_state_type = null //! The state when called
	var/end_tick = null //! At this time the controller will attempt to move us to our next_state_type
	var/stat_prefix = null

	/// Runs when the state is entered into
	proc/enter(datum/escape_shuttle_state/old_state)
		SHOULD_CALL_PARENT(TRUE)
		if (default_duration >= 0)
			src.end_tick = global.ticker.round_elapsed_ticks + src.default_duration

	/// Run every time our parent processes
	proc/process()
		return

	/// Attempt to call the shuttle to the station
	proc/try_call(mob/user=null, given_reason=null, admin=FALSE)
		return "Shuttle is [src.shuttle_status]"

	/// Attempt to recall the shuttle from station to
	proc/try_recall(mob/user=null, given_reason=null, admin=FALSE)
		return "Shuttle is [src.shuttle_status]"

	/// Handle auto-calls from round timer
	proc/try_autocall()
		message_admins("The emergency shuttle would have been called automatically now, but shuttle calling was disabled by being in state'[src.shuttle_status]'.")
		logTheThing(LOG_STATION, "The emergency shuttle would have been called automatically now, but shuttle calling was disabled by being in state '[src.shuttle_status]'.")
		return "The emergency shuttle would have been called automatically now, but shuttle is '[src.shuttle_status]'."

	/// Number of deciticks before the state progresses to its next_state_type
	proc/get_time_left()
		return end_tick ? end_tick - global.ticker.round_elapsed_ticks : null

	/// Returns the duration in a text-friendly mm:ss format
	proc/text_time_left()
		var/elapsedSeconds = round(src.get_time_left()/10, 1)
		var/elapsedMinutes = round(elapsedSeconds / 60)
		return "[elapsedMinutes % 60]:[add_zero(elapsedSeconds % 60, 2)]"

	/// Checks if a pleyr can call/recall the shuttle
	proc/player_call_check()
		if (global.signal_loss > SHUTTLE::ESCAPE::SIGNAL_LOSS_MAX)
			return "Severe signal interference is preventing contact with the Emergency Shuttle."

		if (world.time < SHUTTLE::ESCAPE::MINIMUM_SHIFT_CALL_TIME)
			return "Central Command will not allow the shuttle to be called this early."

	proc/get_stat_string()
		if (stat_prefix)
			return "[stat_prefix]: [src.text_time_left()]"


// standard round shuttle cycle

/datum/escape_shuttle_state/awaiting_call
	shuttle_status = "Awaiting Call"
	location = SHUTTLE::ESCAPE::LOCATION::AWAITING_CALL
	next_state_type = /datum/escape_shuttle_state/enroute_station
	call_state_type = /datum/escape_shuttle_state/enroute_station

	try_call(mob/user, given_reason, admin)
		if (!admin)
			return src.player_call_check()

	try_autocall()
		return null

/datum/escape_shuttle_state/recalled
	shuttle_status = "Recalled to Origin"
	location = SHUTTLE::ESCAPE::LOCATION::RECALL_ORIGIN
	next_state_type = /datum/escape_shuttle_state/awaiting_call
	call_state_type = /datum/escape_shuttle_state/enroute_station
	default_duration = SHUTTLE::ESCAPE::ENROUTE_STATION_DURATION
	stat_prefix = "RCL"

	var/title = "Emergency Shuttle Recall"
	var/reason = "No reason given."
	var/origin = ALERT_COMMAND

	enter(datum/escape_shuttle_state/old_state)
		. = ..()
		// start the recall end timer where the shuttle call timer is at. e.g. 2 minutes into the call => recall takes 2 minutes to go back
		if (old_state.location == SHUTTLE::ESCAPE::LOCATION::ENROUTE_STATION)
			// set the end tick to now plus the remaining time left we would normally have
			src.end_tick = global.ticker.round_elapsed_ticks + global.ticker.round_elapsed_ticks - (old_state.end_tick - old_state.default_duration)

		// don't re-announce if our recall state changes mid-recall
		if (!istype(old_state, /datum/escape_shuttle_state/recalled))
			command_announcement(
				"<b>[SPAN_ALERT("Alert: The shuttle is going back!")]</b><br><b>Reason: [src.reason]",
				"Emergency Shuttle Recall",
				sound_to_play='sound/misc/shuttle_recalled.ogg',
				alert_origin=src.origin
			)

	get_time_left()
		return src.default_duration - (src.end_tick - global.ticker.round_elapsed_ticks)

	try_call(mob/user, given_reason, admin)
		if (!admin)
			return src.player_call_check()

/datum/escape_shuttle_state/enroute_station
	shuttle_status = "Enroute to Station"
	location = SHUTTLE::ESCAPE::LOCATION::ENROUTE_STATION
	stat_prefix = "ETA"
	next_state_type = /datum/escape_shuttle_state/docked_station
	default_duration = SHUTTLE::ESCAPE::ENROUTE_STATION_DURATION

	recall_state_type = /datum/escape_shuttle_state/recalled

	var/title = "The Emergency Shuttle Has Been Called"
	var/reason = "No reason given."
	var/origin = ALERT_COMMAND

	enter(datum/escape_shuttle_state/old_state)
		. = ..()
		// if we are called while the shuttle is still recalling, start the timer from where it left off
		if (old_state.location == SHUTTLE::ESCAPE::LOCATION::RECALL_ORIGIN)
			var/time_left = old_state.end_tick - global.ticker.round_elapsed_ticks
			var/remaining_duration = src.default_duration - time_left
			src.end_tick = global.ticker.round_elapsed_ticks + remaining_duration

		command_announcement(
			text=src.reason,
			title=src.title,
			sound_to_play = 'sound/misc/shuttle_enroute.ogg',
			alert_origin = src.origin,
		)

	try_recall(mob/user, given_reason, admin)
		if (!admin)
			return src.player_call_check()

/datum/escape_shuttle_state/docked_station
	shuttle_status = "Docked With Station"
	location = SHUTTLE::ESCAPE::LOCATION::DOCKED_STATION
	stat_prefix = "ETD"
	default_duration = SHUTTLE::ESCAPE::DOCKED_STATION_DURATION
	next_state_type = /datum/escape_shuttle_state/enroute_terminus
	var/depart_sequence_stage = SHUTTLE::ESCAPE::SEQUENCE::START
	var/turf/sound_turf = null //! where to play takeoff sounds, defined by landmark

	disposing()
		. = ..()
		src.sound_turf = null

	enter(datum/escape_shuttle_state/old_state)
		. = ..()
		for_by_tcl(S, /obj/machinery/computer/airbr)
			if (S.emergency)
				S.establish_bridge()

		src.sound_turf = pick_landmark(LANDMARK_SHUTTLE_SOUND)
		if (!istype(src.sound_turf))
			logTheThing(LOG_DEBUG, null, "Shuttle sound landmark not found, trying station shuttle area turfs")
			var/area/start_location = locate(map_settings ? map_settings.escape_station : /area/shuttle/escape/station)
			for (var/turf/new_target in start_location)
				if(istype(new_target))
					src.sound_turf = new_target
					break
		command_announcement("The Emergency Shuttle has docked with the station! You have [ceil(src.get_time_left()/600)] minutes to board the Emergency Shuttle.", \
			"Emergency Shuttle Arrival", \
			'sound/misc/shuttle_arrive1.ogg', \
			alert_origin=ALERT_COMMAND)
		global.ircbot.event("shuttledock")
		global.processScheduler.disableProcess("Fluid_Turfs")

		var/area/start_location = locate(map_settings ? map_settings.escape_centcom : /area/shuttle/escape/centcom)
		var/area/end_location = locate(map_settings ? map_settings.escape_station : /area/shuttle/escape/station)

		var/list/dstturfs = list()
		var/northBound = 1
		var/southBound = world.maxy
		var/westBound = world.maxx
		var/eastBound = 1

		// explode everything that exists where the shuttle is landing
		for (var/atom/A as obj|mob in end_location)
			SPAWN(0)
				if (isliving(A) && !isintangible(A))
					var/mob/living/M = A
					M.unlock_medal("Reserved Parking", TRUE)
				A.ex_act(1)

		end_location.color = null //Remove the colored shuttle!

		for (var/turf/T in end_location)
			dstturfs += T
			if (T.y > northBound)
				northBound = T.y
			if (T.y < southBound)
				southBound = T.y
			if (T.x < westBound)
				westBound = T.x
			if (T.x > eastBound)
				eastBound = T.x

		// hey you, get out of the way!
		var/shuttle_dir = map_settings ? map_settings.escape_dir : SOUTH
		for (var/turf/T in dstturfs)
			// find the turf to move things to
			var/turf/D = locate(shuttle_dir == EAST ? eastBound + 1 : T.x, // X
								shuttle_dir == NORTH ? northBound + 1 : shuttle_dir == EAST ? T.y : southBound - 1, // Y
								1) // Z
			for (var/atom/movable/AM as mob|obj in T)
				if (isobserver(AM))
					continue // skip ghosties
				if (istype(AM, /obj/overlay/tile_effect))
					continue
				if (istype(AM, /obj/effects/precipitation))
					continue
				if (istype(AM, /atom/movable/buried_storage))
					var/atom/movable/buried_storage/buried_storage = AM
					buried_storage.move_storage_contents_to_turf(D)
					continue
				AM.set_loc(D)

		end_location.set_gforce_minimum(GFORCE_EARTH_GRAVITY)

		var/filler_turf = text2path(start_location.filler_turf)
		if (!filler_turf)
			filler_turf = global.escape_shuttle.centcom_turf
		start_location.move_contents_to(end_location, filler_turf, turf_to_skip=/turf/unsimulated/floor/shuttlebay)
		for (var/turf/P in end_location)
			if (istype(P, filler_turf))
				P.ReplaceWith(global.escape_shuttle.map_turf, keep_old_material = 0, force = 1)

		start_location.set_gforce_minimum(GFORCE_GRAVITY_MINIMUM)

		for_by_tcl(S, /obj/machinery/computer/airbr)
			if (S.emergency)
				S.establish_bridge()

		for(var/client/C in global.clients)
			if (istype(C.mob, /mob/living/carbon/human/tutorial))
				C.mob.playsound_local_not_inworld('sound/misc/clock_tick.ogg', 50, FALSE)
				tgui_alert(C.mob, {"The round is ending in five minutes. You can restart the tutorial next round and use the top-left arrow buttons to skip ahead."}, "Five Minute Warning!")

		processScheduler.enableProcess("Fluid_Turfs")

	process()
		var/time_left = src.get_time_left()
		switch (src.depart_sequence_stage)
			if (SHUTTLE::ESCAPE::SEQUENCE::START)
				if (time_left <= (1 MINUTE))
					var/display_time = ceil(time_left/600)
					command_announcement("The Emergency Shuttle will be entering the Channel in [display_time] minute[s_es(display_time)]! Please prepare for Channel traversal.", \
							"Emergency Shuttle Departing", \
							alert_origin=ALERT_COMMAND);
					src.depart_sequence_stage = SHUTTLE::ESCAPE::SEQUENCE::ANNOUNCE
			if (SHUTTLE::ESCAPE::SEQUENCE::ANNOUNCE)
				if (time_left <= (30 SECONDS))
					if (istype(src.sound_turf))
						playsound(src.sound_turf, 'sound/effects/ship_charge.ogg', 100)
					src.depart_sequence_stage = SHUTTLE::ESCAPE::SEQUENCE::CHARGE
			if (SHUTTLE::ESCAPE::SEQUENCE::CHARGE)
				if (time_left <= (4 SECONDS))
					if (istype(src.sound_turf))
						playsound(src.sound_turf, 'sound/effects/ship_engage.ogg', 100)
					src.depart_sequence_stage = SHUTTLE::ESCAPE::SEQUENCE::ENGAGE
			if (SHUTTLE::ESCAPE::SEQUENCE::ENGAGE)
				if (time_left <= (1 SECOND))
					if (istype(src.sound_turf))
						playsound(src.sound_turf, 'sound/effects/explosion_new4.ogg', 75)
						playsound(src.sound_turf, 'sound/effects/flameswoosh.ogg', 75)
					src.depart_sequence_stage = SHUTTLE::ESCAPE::SEQUENCE::IGNITION
			if (SHUTTLE::ESCAPE::SEQUENCE::IGNITION)
				src.depart_sequence_stage = SHUTTLE::ESCAPE::SEQUENCE::FINAL

/datum/escape_shuttle_state/enroute_terminus
	shuttle_status = "Escaping To Central Command"
	default_duration = SHUTTLE::ESCAPE::ENROUTE_TERMINUS_DURATION
	location = SHUTTLE::ESCAPE::LOCATION::ENROUTE_TERMINUS
	next_state_type = /datum/escape_shuttle_state/docked_terminus/centcom
	stat_prefix = "ESC"

	enter(datum/escape_shuttle_state/old_state)
		. = ..()

		var/area/start_location = locate(map_settings ? map_settings.escape_station : /area/shuttle/escape/station)
		var/area/end_location = locate(map_settings ? map_settings.escape_transit : /area/shuttle/escape/transit)

		var/door_type = map_settings ? map_settings.ext_airlocks : /obj/machinery/door/airlock/external
		for (var/obj/machinery/door/D in start_location)
			if (istype(D, door_type))
				D.set_density(1)
				D.locked = 1
				D.UpdateIcon()

		for (var/atom/A in start_location)
			if(istype(A, /obj/stool))
				var/obj/stool/O = A
				if(!O.anchored)
					var/atom/target = get_edge_target_turf(O, pick(alldirs))
					if(O.buckled_guy)
						boutput(O.buckled_guy, SPAN_ALERT("The [O] shoots off due to being unsecured!"))
						O.unbuckle()
					if(target)
						O.throw_at(target, 25, 1) //dear god I am sorry in advance for doing this
			else if(istype(A, /mob))
				var/mob/M = A
				shake_camera(M, 32, 32)
				if (!isturf(M.loc) || !isliving(M) || isintangible(M))
					continue
				SPAWN(1 DECI SECOND)
					var/bonus_stun = 0
					if (ishuman(M))
						var/mob/living/carbon/human/H = M
						bonus_stun = (H?.buckled && H.on_chair)
						//DEBUG_MESSAGE("[M] is human and bonus_stun is [bonus_stun]")
					if (!M.buckled || bonus_stun)
						M.changeStatus("stunned", 2 SECONDS)
						M.changeStatus("knockdown", 2 SECONDS)

						if (prob(50) || bonus_stun)
							var/atom/target = get_edge_target_turf(M, pick(alldirs))
							if (target)
								if (M.buckled) M.buckled.unbuckle()
								M.throw_at(target, 25, 1)
								if (bonus_stun)
									M.changeStatus("unconscious", 6 SECONDS)
									M.playsound_local(target, 'sound/impact_sounds/Flesh_Break_1.ogg', 50, 1)
									M.show_text("You are thrown off the chair! [prob(50) ? "Standing on that during takeoff was a terrible idea!" : null]", "red")

						if (!bonus_stun)
							M.show_text("You are thrown about as the shuttle launches due to not being securely buckled in!", "red")

		var/area/shuttle_particle_spawn/particle_spawn = locate(/area/shuttle_particle_spawn) in world
		if (particle_spawn)
			particle_spawn.start_particles()

		end_location.set_gforce_minimum(GFORCE_EARTH_GRAVITY)

		var/filler_turf = text2path(start_location.filler_turf)
		if (!filler_turf)
			filler_turf = global.escape_shuttle.map_turf

		start_location.move_contents_to(end_location, filler_turf, turf_to_skip = list(/turf/simulated/floor/plating, global.escape_shuttle.map_turf))

		if(station_repair.station_generator)
			var/list/turf/turfs_to_fix = get_area_turfs(start_location)
			if(length(turfs_to_fix))
				station_repair.repair_turfs(turfs_to_fix, force_floor=TRUE)

		start_location.set_gforce_minimum(GFORCE_GRAVITY_MINIMUM)

		for_by_tcl(S, /obj/machinery/computer/airbr)
			if (S.emergency)
				S.remove_bridge()

		command_announcement("The Emergency Shuttle has left for Central Command! It will arrive in [ceil(src.get_time_left() / 600)] minute[s_es(src.get_time_left() / 60)]!", \
			"Emergency Shuttle Departed", \
			'sound/misc/shuttle_enroute.ogg', \
			alert_origin=ALERT_COMMAND);

/datum/escape_shuttle_state/docked_terminus
	shuttle_status = "Landed at Destination"
	location = SHUTTLE::ESCAPE::LOCATION::DOCKED_TERMINUS

/datum/escape_shuttle_state/docked_terminus/centcom
	shuttle_status = "Docked at Central Command"

	enter(datum/escape_shuttle_state/old_state)
		. = ..()
		var/area/start_location = locate(map_settings ? map_settings.escape_transit : /area/shuttle/escape/transit)
		var/area/end_location = locate(map_settings ? map_settings.escape_centcom : /area/shuttle/escape/centcom)

		for (var/mob/M in start_location)
			M.removeOverlayComposition(/datum/overlayComposition/shuttle_warp)
			M.removeOverlayComposition(/datum/overlayComposition/shuttle_warp/ew)

		var/door_type = map_settings ? map_settings.ext_airlocks : /obj/machinery/door/airlock/external
		for (var/obj/machinery/door/D in start_location)
			if (istype(D, door_type))
				D.set_density(0)
				D.locked = 0
				D.UpdateIcon()

		var/filler_turf = text2path(end_location.filler_turf)
		if (!filler_turf)
			filler_turf = global.escape_shuttle.centcom_turf

		end_location.set_gforce_minimum(GFORCE_EARTH_GRAVITY)

		start_location.move_contents_to(end_location, global.escape_shuttle.transit_turf, turf_to_skip=/turf/space)
		for (var/turf/G in end_location)
			if (istype(G, global.escape_shuttle.transit_turf))
				G.ReplaceWith(filler_turf, keep_old_material = 0, force = 1)

		start_location.set_gforce_minimum(GFORCE_GRAVITY_MINIMUM)

		command_announcement("The Emergency Shuttle has arrived at CentCom!", \
			"Emergency Shuttle Arrived", \
			'sound/misc/shuttle_centcom.ogg', \
			alert_origin=ALERT_COMMAND);
		logTheThing(LOG_STATION, null, "The emergency shuttle has arrived at Centcom.")


// No Transit Time from station to destination

/datum/escape_shuttle_state/awaiting_call/no_travel
	shuttle_status = "Awaiting Call (Instant Escape)"
	next_state_type = /datum/escape_shuttle_state/enroute_station/no_travel
	call_state_type = /datum/escape_shuttle_state/awaiting_call/no_travel
/datum/escape_shuttle_state/recalled/no_travel
	shuttle_status = "Recalled (Instant Escape)"
	next_state_type = /datum/escape_shuttle_state/awaiting_call/no_travel
	call_state_type = /datum/escape_shuttle_state/awaiting_call/no_travel
/datum/escape_shuttle_state/enroute_station/no_travel
	shuttle_status = "Enroute to Station (Instant Escape)"
	next_state_type = /datum/escape_shuttle_state/docked_station/no_travel
	recall_state_type = /datum/escape_shuttle_state/recalled/no_travel
/datum/escape_shuttle_state/docked_station/no_travel
	shuttle_status = "Docked with Station (Instant Escape)"
	next_state_type = /datum/escape_shuttle_state/docked_terminus/centcom/no_travel
/datum/escape_shuttle_state/docked_terminus/centcom/no_travel
	shuttle_status = "Docking With Central Immediately"

	enter(datum/escape_shuttle_state/old_state)
		. = ..()
		var/area/start_location = locate(map_settings ? map_settings.escape_station : /area/shuttle/escape/station)
		var/area/end_location = locate(map_settings ? map_settings.escape_centcom : /area/shuttle/escape/centcom)

		start_location.move_contents_to(end_location, global.escape_shuttle.map_turf)
		for (var/turf/O in end_location)
			if (istype(O, global.escape_shuttle.transit_turf))
				O.ReplaceWith(global.escape_shuttle.centcom_turf, keep_old_material = 0, force = 1)
		command_announcement("The Emergency Shuttle has arrived at CentCom!", \
			"Emergency Shuttle at CentCom", \
			alert_origin=ALERT_COMMAND);
		logTheThing(LOG_STATION, null, "The emergency shuttle has arrived at Centcom.")

// Shuttle Disabled

/datum/escape_shuttle_state/disabled
	shuttle_status = "All Calls Disabled"
	location = SHUTTLE::ESCAPE::LOCATION::AWAITING_CALL
	call_state_type = /datum/escape_shuttle_state/enroute_station

	try_call(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command has disabled calling the shuttle."

/datum/escape_shuttle_state/disabled/allow_auto
	shuttle_status = "Player Calls Disabled"

	try_autocall()
		return null

/datum/escape_shuttle_state/recalled/disabled
	shuttle_status = "Recall Shuttle (All Calls Disabled)"
	reason = "Central Command has received reports of unusual activity on the station. The shuttle has been returned to base as a precaution, and will not be usable."
	next_state_type = /datum/escape_shuttle_state/disabled

	try_call(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command has disabled calling the shuttle."

/datum/escape_shuttle_state/recalled/disabled/allow_auto
	shuttle_status = "Recall Shuttle (Player Calls Disabled)"
	next_state_type = /datum/escape_shuttle_state/disabled/allow_auto

// Delayed Call Sequence

/datum/escape_shuttle_state/awaiting_call/delayed
	shuttle_status = "Awaiting Call (Off Course Arrival)"
	next_state_type = /datum/escape_shuttle_state/enroute_station/delayed
	call_state_type = /datum/escape_shuttle_state/enroute_station/delayed

/datum/escape_shuttle_state/recalled/delayed
	next_state_type = /datum/escape_shuttle_state/awaiting_call/delayed
	call_state_type = /datum/escape_shuttle_state/enroute_station/delayed

/datum/escape_shuttle_state/enroute_station/delayed
	shuttle_status = "Enroute Station (Off Course Arrival)"
	next_state_type = /datum/escape_shuttle_state/awaiting_call
	recall_state_type = /datum/escape_shuttle_state/recalled/delayed
	var/call_delay_threshold = 20 MINUTES

	try_call(mob/user, given_reason, admin)
		if (!admin)
			if (global.ticker.round_elapsed_ticks < call_delay_threshold)
				command_alert("Central Command reports that the emergency shuttle has veered off course due to unknown interference. The next shuttle will be equipped with electronic countermeasures to break through.")
				return null // Advance to the awaiting call phase, don't cancel ?

// Auto-Calls

/datum/escape_shuttle_state/enroute_station/auto_call
	shuttle_status = "Enroute to Station (Auto: Shift Change)"
	title = "Shift Shuttle Update"
	reason = "The shuttle has automatically been called for a shift change. Please recall the shuttle to extend the shift."
	origin = ALERT_GENERAL

/datum/escape_shuttle_state/enroute_station/no_recall
	shuttle_status = "Enroute to Station (Auto: Shift Change, Mo Recall)"
	title = "Shift Shuttle Update"
	reason = "The shuttle has automatically been called for a shift change. Central Command has prohibited further recalls."
	origin = ALERT_GENERAL

	try_recall(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command will not allow the shuttle to be recalled."

/datum/escape_shuttle_state/enroute_station/death_call
	shuttle_status = "Enroute to Station (Auto: Death)"
	reason = "Reason: Crew shortages and fatalities."

// Disaster

/datum/escape_shuttle_state/awaiting_call/disaster
	shuttle_status = "Auto-Call Only (Disaster)"
	call_state_type = /datum/escape_shuttle_state/enroute_station/disaster
	try_call(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command will automatically dispatch the shuttle."

/datum/escape_shuttle_state/enroute_station/disaster
	shuttle_status = "Enroute To Station (Disaster)"
	title = "Emergency Al&RT"
	reason = "Ev4C**!on shu9999999__ called. Prepare fo# evacua ****SIGNAL LOST****"

	try_recall(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command will not allow the shuttle to be recalled."

// Flock

/datum/escape_shuttle_state/recalled/flock
	shuttle_status = "Disentagling Radio Interference"
	reason = "Emergency shuttle approach aborted due to anomalous radio signal interference. The shuttle has been returned to base as a precaution."
	next_state_type = /datum/escape_shuttle_state/disabled
	call_state_type = /datum/escape_shuttle_state/enroute_station/flock // admin only

	try_call(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command will automatically dispatch the shuttle when able."

/datum/escape_shuttle_state/enroute_station/flock
	shuttle_status = "Emergency Flock Evacuation"
	default_duration = 1 MINUTE
	reason = "Hostile transmission intercepted. Sending rapid response emergency shuttle."
	recall_state_type = /datum/escape_shuttle_state/recalled/flock

	try_recall(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command will not allow the shuttle to be recalled."


// Battle Royale

/datum/escape_shuttle_state/awaiting_call/battle_royale
	shuttle_status = "Observing Battlers"
	default_duration = -1
	call_state_type = /datum/escape_shuttle_state/enroute_station/battle_royale

	try_call(mob/user, given_reason, admin)
		if (!admin)
			return "Central Command will automatically dispatch the shuttle, now get back out there and FIGHT."

/datum/escape_shuttle_state/enroute_station/battle_royale
	shuttle_status = "Approaching Battlers"
	reason = "Escape on the shuttle, kill everyone else or die!"
	next_state_type = /datum/escape_shuttle_state/docked_station/battle_royale
	recall_state_type = /datum/escape_shuttle_state/awaiting_call/battle_royale // admin only

	try_recall(mob/user, given_reason, admin)
		if (!admin)
			return "You cannot escape the approaching battle!"

/datum/escape_shuttle_state/docked_station/battle_royale
	shuttle_status = "Letting the Battlers Board"
	next_state_type = /datum/escape_shuttle_state/enroute_terminus/battle_royale

/datum/escape_shuttle_state/enroute_terminus/battle_royale
	shuttle_status = "Awaiting The Best Battler"
	default_duration = -1


// TODO: Other Termini

/datum/escape_shuttle_state/docked_terminus/crash
	shuttle_status = "Landed at ???"

/datum/escape_shuttle_state/docked_terminus/void
	shuttle_status = "Shuttle Lost..?"

/datum/escape_shuttle_state/docked_terminus/syndicate
	shuttle_status = "Shuttle Hijacked"
