// If the game somtimes isn't registering a win properly, then ticker.mode.check_win() isn't being called somewhere.

/datum/game_mode/revolution
	name = "Revolution"
	config_tag = "revolution"
	starting_escape_shuttle_state_type = /datum/escape_shuttle_state/disabled
	regular = FALSE
	antag_token_support = TRUE

	var/list/datum/mind/head_revolutionaries = list()
	var/list/datum/mind/revolutionaries = list()
	var/finished = 0
	var/waittime = 0
	var/const/waittime_l = 600 //lower bound on time before intercept arrives (in tenths of seconds)
	var/const/waittime_h = 1800 //upper bound on time before intercept arrives (in tenths of seconds)
	/// Has the revolution announcement been sent out yet
	var/waittimed = FALSE
	/// The time to wait till we send out the tracker time
	var/trackertime = 0
	/// lower bound on time before intercept arrives (in tenths of seconds)
	var/trackertime_min = 27 MINUTES
	/// upper bound on time before intercept arrives (in tenths of seconds)
	var/trackertime_max = 30 MINUTES
	/// Has the tracker been sent out yet
	var/trackertimed = FALSE
	var/const/min_revheads = 3
	var/const/max_revheads = 5
	var/const/pop_divisor = 15
	var/win_check_freq = 30 SECONDS //frequency of checks on the win conditions
	var/round_limit = 40 MINUTES //see post_setup
	var/endthisshit = 0
	var/gibwave_started = FALSE
	do_antag_random_spawns = 0
	escape_possible = 0
	var/list/unconvertable_roles = list( //TODO: Replace with job var
		"Captain",
		"Head of Personnel",
		"Head of Security",
		"Research Director",
		"Medical Director",
		"Chief Engineer",
		"Communications Officer",
		"Head of Mining",
		"Nanotrasen Special Operative",
		"Nanotrasen Security Consultant",
		"Security Officer",
		"Security Assistant",
		"Vice Officer",
		"Detective",
		"AI",
		"Cyborg")

	// Variables for RP revolutions that determine the effectiveness of the "revolutionary keywords" mechanic
	var/const/keywords_cooldown_per_message = 1 SECOND //! How long between each message before we can add more time again
	var/const/keywords_time_per_message = 15 SECONDS //! How much duration is added to the status per message heard containing a keyword
	var/const/keywords_required_duration_to_convert = 45 SECONDS //! Weakened loyalty duration must be at least this much for a target to be convertable
	var/const/keywords_maximum_duration = 60 SECONDS //! The most duration a target can have remaining on the weakened loyalty effect

//Has several changes to accomodate the RP experience. See ROLEPLAY_REVOLUTIONARIES define for changes.
/datum/game_mode/revolution/extended
	name = "Revolution (Roleplay)"
	config_tag = "revolution_extended"
	regular = FALSE
	starting_escape_shuttle_state_type = /datum/escape_shuttle_state/awaiting_call/delayed
	trackertime_min = 60 MINUTES
	trackertime_max = 75 MINUTES

/datum/game_mode/revolution/announce()
	boutput(world, "<B>The current game mode is - Revolution!</B>")
	boutput(world, "<B>Some crewmembers are attempting to start a revolution!<BR><br>Revolutionaries - Kill the heads of staff. Convert other crewmembers (excluding synthetics and security) to your cause by flashing them. Protect your leaders.<BR><br>Personnel - Protect the heads of staff. Kill the leaders of the revolution, and brainwash the other revolutionaries (by using an electropack, electric chair or beating them in the head).</B>")

/datum/game_mode/revolution/pre_setup()

	var/list/revs_possible = get_possible_enemies(ROLE_HEAD_REVOLUTIONARY, 1)
	var/num_players = src.roundstart_player_count()

	if (!revs_possible.len)
		return 0

	var/rev_number = 0
	var/ideal_rev_number = clamp(round(num_players / pop_divisor), min_revheads, max_revheads)

	if(length(revs_possible) >= ideal_rev_number)
		rev_number = ideal_rev_number
	else
		rev_number = length(revs_possible)

	token_players = antag_token_list()
	for(var/datum/mind/tplayer in token_players)
		if (!token_players.len)
			break
		head_revolutionaries += tplayer
		token_players.Remove(tplayer)
		rev_number--
		logTheThing(LOG_ADMIN, tplayer.current, "successfully redeems an antag token.")
		message_admins("[key_name(tplayer.current)] successfully redeems an antag token.")

	var/list/chosen_revolutionaries = antagWeighter.choose(pool = revs_possible, role = ROLE_HEAD_REVOLUTIONARY, amount = rev_number, recordChosen = 1)
	head_revolutionaries |= chosen_revolutionaries
	for (var/datum/mind/rev in head_revolutionaries)
		rev.special_role = ROLE_HEAD_REVOLUTIONARY
		revs_possible.Remove(rev)

	return 1

/datum/game_mode/revolution/post_setup()
	waittime = rand(waittime_l, waittime_h)
	trackertime = rand(trackertime_min, trackertime_max)
#ifndef ME_AND_MY_40_ALT_ACCOUNTS
	var/list/heads = get_living_heads()
	if(!head_revolutionaries || !heads)
		boutput(world, SPAN_ALERT("<B>Not enough players for revolution game mode. Restarting world in 5 seconds.</B>"))
		sleep(5 SECONDS)
		Reboot_server()
		return
#endif

	for(var/datum/mind/rev_mind in head_revolutionaries)
		rev_mind.add_antagonist(ROLE_HEAD_REVOLUTIONARY, source = ANTAGONIST_SOURCE_ROUND_START)

/datum/game_mode/revolution/send_intercept()
	..(src.head_revolutionaries)
	waittimed = TRUE

/datum/game_mode/revolution/proc/send_tracker()
	var/datum/random_event/special/command_tracker/command_distribution = locate() in random_events.special_events
	if(!command_distribution.already_released)
		command_distribution.event_effect("Triggered by revolution mode")
	var/datum/random_event/special/headrev_tracker/headrev_distribution = locate() in random_events.special_events
	if(!headrev_distribution.already_released)
		headrev_distribution.event_effect("Triggered by revolution mode")
	trackertimed = TRUE

#ifndef ME_AND_MY_40_ALT_ACCOUNTS
/datum/game_mode/revolution/process()
	..()
	if (!ROLEPLAY_REVOLUTIONARIES && ticker.round_elapsed_ticks >= round_limit && !gibwave_started)
		gibwave_started = TRUE
		start_gibwave()
	if (ticker.round_elapsed_ticks > win_check_freq)
		win_check_freq += win_check_freq
		check_win()
	if (ticker.round_elapsed_ticks >= waittime && !waittimed)
		send_intercept()
	if (ticker.round_elapsed_ticks >= trackertime && !trackertimed)
		send_tracker()
#endif

/datum/game_mode/revolution/check_win()
	if(check_rev_victory())
		finished = 1
	else if(check_heads_victory())
		finished = 2
	else if(check_centcom_victory())
		finished = 3
	return

/datum/game_mode/revolution/check_finished()
	. = ..()
	if(.) // You can't usually call the shuttle, but if it gets to centcom the round should still end
		return .
	if(ROLEPLAY_REVOLUTIONARIES) //Allow an admin or the shuttle call to determine the end instead of automatically ending.
		return 0
	else if(finished != 0)
		return 1
	else
		return 0

/datum/game_mode/revolution/proc/start_gibwave()
	command_alert("A revolution is still ongoing aboard [station_name(1)]. All loyal members of the crew are to ensure the revolution is quelled.","Emergency Riot Update") // first warning 40 minutes in
	sleep(10 MINUTES) // 10 minutes to clean up shop
	command_alert("The Revolutionary heads' biometric signatures have been confirmed. Please stand by for hostile employee termination.", "Emergency Riot Update")
	sleep(5 MINUTES) // 5 minutes until everyone dies
	command_alert("You may feel a slight burning sensation.", "Emergency Riot Update")
	sleep(10 SECONDS) // welp
	for(var/mob/living/carbon/M in mobs)
		M.gib()
	endthisshit = 1

/datum/game_mode/proc/get_living_heads()
	var/list/heads = list()

	for(var/mob/living/carbon/human/player in mobs)
		if(player.mind && !isdead(player))
			var/role = player.mind.assigned_role
			if(role in list("Captain", "Head of Security", "Head of Personnel", "Chief Engineer", "Research Director", "Medical Director"))
				heads += player.mind

	if(length(heads) < 1)
		return null
	else
		return heads


/datum/game_mode/revolution/proc/get_all_heads()
	var/list/heads = list()

	for(var/mob/player in mobs)
		if(player.mind)
			var/role = player.mind.assigned_role
			if(role in list("Captain", "Head of Security", "Head of Personnel", "Chief Engineer", "Research Director", "Medical Director"))
				heads += player.mind

	return heads

/datum/game_mode/revolution/proc/check_rev_victory()
	var/list/head_check = get_all_heads()

	if(endthisshit == 1) // don't count gibbed dudes on centcom win
		return 0

	// Run through all the heads
	for(var/datum/mind/head_mind in head_check)
		// If they exist, have a mob and aren't dead
		if(head_mind?.current && !isdead(head_mind.current))

			// Check to see if they're a robot
			if(issilicon(head_mind.current))
				// If they're a robot don't count them
				continue

			if(isghostcritter(head_mind.current) || isVRghost(head_mind.current))
				continue

			if(istype(head_mind.current.loc, /obj/cryotron))
				continue

			// Check if they're on the current z-level
			var/turf/T = get_turf(head_mind.current)
			if(T.z != 1)
				continue
			// If they are then don't end the round
			// This return means that they're alive and on the first z level and are not a robot
			return 0
	return 1
/*
	for(var/datum/mind/rev_mind in head_revolutionaries)
		for(var/datum/objective/objective in rev_mind.objectives)
			#ifdef CREW_OBJECTIVES
			if (istype(objective, /datum/objective/crew)) continue
			#endif
			if(!(objective.check_completion()))
				return 0

		return 1
*/

/datum/game_mode/revolution/proc/check_heads_victory()
	if(endthisshit == 1)
		return 0

	for(var/datum/mind/rev_mind in head_revolutionaries)
		if(rev_mind?.current && !isdead(rev_mind.current))

			// Check to see if they're a robot
			if(issilicon(rev_mind.current))
				// If they're a robot don't count them
				continue

			var/area/area = get_area(rev_mind.current)
			if(istype(area, /area/afterlife))
				continue

			if(isghostcritter(rev_mind.current) || isVRghost(rev_mind.current))
				continue

			if(ismobcritter(rev_mind.current))
				//mob critters can't revolt because they don't work here.
				continue

			var/turf/T = get_turf(rev_mind.current)
			if(T.z != 1)
				continue

			if(istype(T.loc, /area/station/security/brig) && !rev_mind.current.canmove)
				continue

			if(istype(rev_mind.current.loc, /obj/cryotron))
				continue

			return 0
	return 1

/datum/game_mode/revolution/proc/check_centcom_victory()

	if (!endthisshit)
		return 0
	return 1

/datum/game_mode/revolution/victory_msg()
	return SPAN_ALERT("<FONT size = 3><B>[src.victory_headline()]</B></FONT><br>[src.victory_body()]")

/datum/game_mode/revolution/victory_headline()
	switch (finished)
		if(1)
			return "Revolutionary victory!"
		if(2)
			return "Crew victory!"
		if(3)
			return "CentCom victory!"

/datum/game_mode/revolution/victory_body()
	switch (finished)
		if(1)
			return "The heads of staff were killed or abandoned the [station_or_ship()]!"
		if(2)
			return "The heads of staff managed to stop the revolution!"
		if(3)
			return "Everyone was terminated!"

/datum/game_mode/revolution/declare_completion()
	var/text = ""
	boutput(world, src.victory_msg())

#ifdef DATALOGGER
	var/total = world.load_intra_round_value("rev_total")
	world.save_intra_round_value("rev_total", total + 1)
	switch(finished)
		if(1)
			var/wins = world.load_intra_round_value("rev_win")
			world.save_intra_round_value("rev_win", wins + 1)
			game_stats.Increment("traitorwin")
		if(2)
			var/losses = world.load_intra_round_value("rev_loss")
			world.save_intra_round_value("rev_loss", losses + 1)
			game_stats.Increment("traitorloss")
#endif

	boutput(world, "<FONT size = 2><B>The head revolutionaries were: </B></FONT>")
	for(var/datum/mind/rev_mind in head_revolutionaries)
		text = ""
		if(rev_mind.current)
			text += "[rev_mind.current.real_name]"
			var/turf/T = get_turf(rev_mind.current)
			if(isdead(rev_mind.current))
				text += " (Dead)"
			else if(T.z == 2)
				text += " (Imprisoned!)"
			else if(T.z != 1)
				text += " (Abandoned the cause!)"
			else
				text += " (Survived!)"
		else
			text += "[rev_mind.key] (character destroyed)"

		boutput(world, text)

	text = ""
	boutput(world, "<FONT size = 2><B>The converted revolutionaries were: </B></FONT>")
	for(var/datum/mind/rev_nh_mind in revolutionaries)
		if(rev_nh_mind.current)
			text += "[rev_nh_mind.current.real_name]"
			var/turf/T = get_turf(rev_nh_mind.current)
			if(T.z == 2)
				text += " (Imprisoned!)"
			else if(isdead(rev_nh_mind.current))
				text += " (Dead)"
			else if(T.z != 1)
				text += " (Abandoned the cause!)"
			else
				text += " (Survived!)"
		else
			text += "[rev_nh_mind.key] (character destroyed)"
		text += ", "

	boutput(world, text)

	boutput(world, "<FONT size = 2><B>The heads of staff were: </B></FONT>")
	var/list/heads = list()
	heads = get_all_heads()
	for(var/datum/mind/head_mind in heads)
		text = ""
		if(head_mind.current)
			text += "[head_mind.current.real_name]"
			if(isdead(head_mind.current))
				text += " (Dead)"
			else
				var/turf/T = get_turf(head_mind.current)
				if(T.z != 1)
					text += " (Abandoned the [station_or_ship()]!)"
				else
					text += " (Survived!)"
		else
			text += "[head_mind.key] (character destroyed)"

		boutput(world, text)

	..() // Admin-assigned antagonists or whatever.

	if (finished == 1)
		for(var/datum/mind/rev_mind as anything in head_revolutionaries)
			if(rev_mind.current && !isdead(rev_mind.current))
				rev_mind.current.unlock_medal("This station is ours!", TRUE)
