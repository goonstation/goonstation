//at long last, there is someone to hear
/datum/random_event/menhir/song
	name = "They Sing, They Sing"
	description = "The chorus that dwells in the Crown sings to the world around it, akin to a radio broadcast."
	message_delay = 1 MINUTE
	weight = 70
	var/list/songs = list("song_attuned",
		"song_interfacing",
		"song_kindled",
		"song_rapport",
		"song_serenade")

	is_event_available(ignore_time_lock)
		. = ..()
		if(.)
			if (is_music_playing()) //a song already occupies the air
				. = FALSE
			if (length(src.songs) < 2) //we've sung enough, for the moment
				. = FALSE

	event_effect()
		var/sound_name = pick(src.songs)
		src.songs -= sound_name
		broadcast_radio_music("browserassets/src/audio/menhir/[sound_name].ogg", "Now playing radio tunes...?")

		message_delay = rand(6 SECONDS, 9 SECONDS)
		..()

		logTheThing(LOG_STATION, null, "Menhir event [src.name] triggered, playing [sound_name].")
		message_admins("Menhir event [src.name] triggered, playing [sound_name].")

