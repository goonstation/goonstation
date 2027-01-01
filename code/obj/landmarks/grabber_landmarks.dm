/obj/landmark/grabber
	name = "ABSTRACT THING GRABBER - DO NOT USE"
	icon = 'icons/mob/hud_human_new.dmi'
	icon_state = "reinforce"
	add_to_landmarks = FALSE
	var/copy_offsets = TRUE //! Copy offsets of this landmark to the grabbed atoms?

	init(delay_qdel = FALSE)
		SPAWN(0)
			for(var/atom/movable/thing_to_grab in src.get_things_to_grab())
				thing_to_grab.set_loc(src.loc)
				if(src.copy_offsets)
					thing_to_grab.pixel_x = src.pixel_x
					thing_to_grab.pixel_y = src.pixel_y

	proc/get_things_to_grab() // Each subtype should override this to determine what things to grab.
		return

// Law racks
/obj/landmark/grabber/default_law_rack
	name = "default AI law rack grabber"
	icon = 'icons/obj/large/32x48.dmi'
	icon_state = "airack_empty"
	color = "#ff8018" // To differ them from the real deal

	get_things_to_grab()
		return list(ticker?.ai_law_rack_manager?.default_ai_rack)

/obj/landmark/grabber/default_law_rack/syndicate
	name = "default syndicate law rack grabber"
	icon_state = "airack_syndicate_empty"

	get_things_to_grab()
		return list(ticker?.ai_law_rack_manager?.default_ai_rack_syndie)

// Program racks
/obj/landmark/grabber/default_program_rack
	name = "default AI program rack grabber"
	icon = 'icons/obj/disk_rack.dmi'
	icon_state = "disk_rack_wide_ai"
	color = "#ff8018" // To differ them from the real deal

	get_things_to_grab()
		return list(ticker?.ai_law_rack_manager?.default_ai_rack?.program_rack)

/obj/landmark/grabber/default_program_rack/syndicate
	name = "default syndicate program rack grabber"
	icon_state = "disk_rack_wide_ai_syn"

	get_things_to_grab()
		return list(ticker?.ai_law_rack_manager?.default_ai_rack_syndie?.program_rack)
