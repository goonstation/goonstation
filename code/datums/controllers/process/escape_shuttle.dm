var/global/datum/controller/process/escape_shuttle/escape_shuttle

/datum/controller/process/escape_shuttle
	/// Current state of the escape shuttle
	var/datum/escape_shuttle_state/current_state = null

	/// At what shift time will the shuttle be auto-called
	#ifdef RP_MODE
	var/auto_call_time = 90 MINUTES
	#else
	var/auto_call_time = 60 MINUTES
	#endif
	/// Have players extended the round?
	var/has_player_extended = FALSE
	/// Are players allowed to call the shutle

	var/can_player_call = TRUE //! Admin override
	var/can_player_recall = TRUE //! Admin override
	var/will_auto_call = TRUE //! Admin override

	var/prevent_recall_after = 120 MINUTES

	var/map_turf = /turf/space //! The replacement turf when leaving station z
	var/transit_turf = /turf/space/no_replace //! The replacement turf when leaving transit z
	var/centcom_turf = /turf/unsimulated/floor/shuttlebay //! The replacement turf when leaving origin

/datum/controller/process/escape_shuttle/copyStateFrom(datum/controller/process/target)
	var/datum/controller/process/escape_shuttle/old = target
	src.current_state = old.current_state
	src.auto_call_time = old.auto_call_time
	src.has_player_extended = old.has_player_extended
	src.can_player_call = old.can_player_call
	src.can_player_recall = old.can_player_recall
	src.will_auto_call = old.will_auto_call
	src.prevent_recall_after = old.prevent_recall_after
	src.map_turf = old.map_turf
	src.transit_turf = old.transit_turf
	src.centcom_turf = old.centcom_turf

/datum/controller/process/escape_shuttle/setup()
	. = ..()
	src.name = "Escape Shuttle"
	src.schedule_interval = 0.1 SECONDS

	global.escape_shuttle = src

	if (isnull(src.current_state))
		if (global.ticker?.mode?.starting_escape_shuttle_state_type)
			src.current_state = new global.ticker.mode.starting_escape_shuttle_state_type
		else
			src.current_state = new /datum/escape_shuttle_state/awaiting_call
			logTheThing(LOG_GAMEMODE, null, "Ticker or game mode not found, defaulting to [src.current_state.shuttle_status]")
		// if (istype(src.current_state, /datum/escape_shuttle_state/awaiting_call))
		// 	src.current_state.end_tick = src.auto_call_time

/datum/controller/process/escape_shuttle/doWork()
	if (QDELETED(src.current_state) || !istype(src.current_state))
		// TODO: Attempt to fix state by checking shuttle landmarks/turfs/areas
		src.current_state = new /datum/escape_shuttle_state/awaiting_call
		logTheThing(LOG_GAMEMODE, null, "No current state found, defaulting to [src.current_state.shuttle_status]")
	src.current_state.process()
	if (!isnull(src.current_state.end_tick))
		if (global.ticker.round_elapsed_ticks > src.current_state.end_tick)
			if (ispath(src.current_state.next_state_type, /datum/escape_shuttle_state))
				src.apply_state(new src.current_state.next_state_type)

	// TODO: These are backwards compat procs, remove when the associated vars are no longer used
	// BEGIN backwards compat
	src.set_online()
	src.set_direction()
	src.set_location()
	// END backwards compat

/datum/controller/process/escape_shuttle/proc/apply_state(datum/escape_shuttle_state/new_state)
	src.disable()
	try
		var/datum/escape_shuttle_state/old_state = src.current_state
		src.current_state = new_state
		new_state.enter(old_state)
		qdel(old_state)
	catch
		if (QDELETED(src.current_state) || !istype(src.current_state))
			// TODO: Attempt to fix state by checking shuttle landmarks/turfs/areas
			src.current_state = new /datum/escape_shuttle_state/awaiting_call
			logTheThing(LOG_GAMEMODE, null, "No current state found, defaulting to [src.current_state.shuttle_status]")

	// handle auto-call durations
	// if (istype(src.current_state, /datum/escape_shuttle_state/awaiting_call))
	// 	src.current_state.end_tick = src.auto_call_time

	src.enable()

/datum/controller/process/escape_shuttle/proc/try_autocall()
	if(src.will_auto_call)
		src.current_state.try_autocall()

/datum/controller/process/escape_shuttle/proc/try_call_shuttle(mob/user=null, given_reason=null, admin=FALSE)
	var/blocked_reason
	if (!admin && !src.can_player_call)
		blocked_reason = "Central Command has blocked calling the shuttle."
	if (!blocked_reason)
		blocked_reason = src.current_state.try_call(user, given_reason, admin)

	if (blocked_reason)
		user?.visible_message(blocked_reason)
		return

	var/datum/escape_shuttle_state/new_state = new src.current_state.call_state_type
	if (istype(new_state, /datum/escape_shuttle_state/enroute_station))
		var/datum/escape_shuttle_state/enroute_station/new_enroute_state = new_state
		if(given_reason) // sanitize
			new_enroute_state.reason = copytext(html_decode(trimtext(strip_html(html_decode(given_reason)))), 1, 140)

	src.apply_state(new_state)

	if (user)
		message_admins(SPAN_INTERNAL("[key_name(user)] called the Emergency Shuttle to the station"))
		logTheThing(LOG_STATION, null, "[key_name(user)] called the Emergency Shuttle to the station")
	else
		message_admins(SPAN_INTERNAL("The Emergency Shuttle was called to the station without a given user"))
		logTheThing(LOG_STATION, null, "The Emergency Shuttle was called to the station without a given user")

/datum/controller/process/escape_shuttle/proc/try_recall_shuttle(mob/user=null, given_reason=null, admin=FALSE)
	var/blocked_reason
	if (!admin && !src.can_player_recall)
		blocked_reason = "Central Command has blocked recalling the shuttle."
	if (!blocked_reason)
		src.current_state.try_recall(given_reason, admin)
	if (blocked_reason)
		user?.visible_message(blocked_reason)
		return TRUE

	if (!admin)
		if (global.ticker.round_elapsed_ticks > src.prevent_recall_after)
			return "Central Command will not allow the shuttle to be recalled."
		if (global.ticker.round_elapsed_ticks > src.auto_call_time)
			src.auto_call_time = src.auto_call_time + src.has_player_extended ? initial(src.auto_call_time) / 2 : initial(src.auto_call_time) / 4
			src.has_player_extended = TRUE


	var/new_state_type = src.current_state.recall_state_type

	var/datum/escape_shuttle_state/enroute_station/enroute_state = src.current_state
	if (istype(enroute_state))
		new_state_type = enroute_state.recall_state_type

	var/datum/escape_shuttle_state/new_state = new new_state_type
	src.apply_state(new_state)

	logTheThing(LOG_STATION, user, "recalled the Emergency Shuttle")
	message_admins(SPAN_INTERNAL("[key_name(user)] recalled the Emergency Shuttle"))

/// Sets the next state shift to the given duration
/datum/controller/process/escape_shuttle/proc/set_time_left(duration)
	src.current_state.end_tick = global.ticker.round_elapsed_ticks + duration

/// Sets the next state shift to the given duration
/datum/controller/process/escape_shuttle/proc/get_time_left()
	return src.current_state.get_time_left()

/// Sets the next state shift to the given duration
/datum/controller/process/escape_shuttle/proc/text_time_left()
	return src.current_state.text_time_left()

/datum/controller/process/escape_shuttle/proc/get_stat_string()
	return src.current_state.get_stat_string()

// BEGIN backwards compat

/// Is this shuttle in motion? (Boolean)
/datum/controller/process/escape_shuttle/var/legacy_online // experience the legendary legacy online
/datum/controller/process/escape_shuttle/proc/set_online()
	src.legacy_online = src.current_state.location > SHUTTLE::ESCAPE::LOCATION::RECALL_ORIGIN && src.current_state.location < SHUTTLE::ESCAPE::LOCATION::DOCKED_TERMINUS

#define SHUTTLE_LOC_CENTCOM 0
#define SHUTTLE_LOC_STATION 1
#define SHUTTLE_LOC_TRANSIT 1.5
#define SHUTTLE_LOC_RETURNED 2

/// Where is the shuttle located? (SHUTTLE_LOC_*)
/datum/controller/process/escape_shuttle/var/legacy_location
/datum/controller/process/escape_shuttle/proc/set_location()
	if (src.current_state.location < SHUTTLE::ESCAPE::LOCATION::ENROUTE_STATION)
		src.legacy_location = SHUTTLE_LOC_CENTCOM // at or headed to centcom
	if (src.current_state.location <= SHUTTLE::ESCAPE::LOCATION::DOCKED_STATION)
		src.legacy_location = SHUTTLE_LOC_STATION
	if (src.current_state.location == SHUTTLE::ESCAPE::LOCATION::ENROUTE_TERMINUS)
		src.legacy_location = SHUTTLE_LOC_TRANSIT
	if (src.current_state.location == SHUTTLE::ESCAPE::LOCATION::DOCKED_TERMINUS)
		src.legacy_location = SHUTTLE_LOC_RETURNED

#undef SHUTTLE_LOC_CENTCOM
#undef SHUTTLE_LOC_STATION
#undef SHUTTLE_LOC_TRANSIT
#undef SHUTTLE_LOC_RETURNED


#define SHUTTLE_DIRECTION_TO_STATION 1
#define SHUTTLE_DIRECTION_TO_CENTCOMM -1

/// Is the shuttle headed to or from the station? (SHUTTLE_DIRECTION_TO_*)
/datum/controller/process/escape_shuttle/var/legacy_direction
/datum/controller/process/escape_shuttle/proc/set_direction()
	if (src.current_state.location < SHUTTLE::ESCAPE::LOCATION::ENROUTE_STATION)
		src.legacy_direction = SHUTTLE_DIRECTION_TO_CENTCOMM // at or headed to centcom
	if (src.current_state.location <= SHUTTLE::ESCAPE::LOCATION::DOCKED_STATION)
		src.legacy_direction = SHUTTLE_DIRECTION_TO_STATION
	if (src.current_state.location >= SHUTTLE::ESCAPE::LOCATION::ENROUTE_TERMINUS)
		src.legacy_direction = SHUTTLE_DIRECTION_TO_CENTCOMM

#undef SHUTTLE_DIRECTION_TO_STATION
#undef SHUTTLE_DIRECTION_TO_CENTCOMM

// END backwards compat
