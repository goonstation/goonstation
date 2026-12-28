/* ===== Antagonist Starts ===== */

/obj/landmark/antagonist
	icon = 'icons/map-editing/antag_start.dmi'
	add_to_landmarks = TRUE

// Nuclear Operatives
/obj/landmark/antagonist/operative
	name = LANDMARK_SYNDICATE
	icon_state = "operative"

/obj/landmark/antagonist/operative/commander
	name = LANDMARK_SYNDICATE_BOSS
	icon_state = "commander"

/obj/landmark/antagonist/operative/ai
	name = LANDMARK_SYNDICATE_AI
	icon = 'icons/map-editing/job_start.dmi'
	icon_state = "ai"
	color = "#ff5555"

// Pirates
/obj/landmark/antagonist/pirate
	name = LANDMARK_PIRATE
	icon_state = "pirate"

/obj/landmark/antagonist/pirate/first_mate
	name = LANDMARK_PIRATE_FIRST_MATE
	icon_state = "first_mate"

/obj/landmark/antagonist/pirate/captain
	name = LANDMARK_PIRATE_CAPTAIN
	icon_state = "pirate_captain"

// Wizard
/obj/landmark/antagonist/wizard
	name = LANDMARK_WIZARD
	icon_state = "wizard"

/* ===== Salvager ===== */

/obj/landmark/salvager_spawn
	name = LANDMARK_SALVAGER

/obj/landmark/salvager_tele
	name = LANDMARK_SALVAGER_TELEPORTER

/obj/landmark/salvager_beacon
	name = LANDMARK_SALVAGER_BEACON


// Blob
/obj/landmark/antagonist/blob
	name = LANDMARK_BLOBSTART
	icon_state = "blob"
