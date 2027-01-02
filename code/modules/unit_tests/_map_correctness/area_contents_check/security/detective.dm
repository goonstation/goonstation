/datum/map_correctness_check/area_contents/detective
	check_name = "Detective Office Contents Check"
	target_areas = list(
		/area/station/security/detectives_office,
	)
	skip_check_on = list(
		// Probstation's detective office is attached to the interrogation room
		/datum/map_settings/probstation,
	)
	expected_contents = list(
		// Storage stuff
		CONTENTS_EQ(/obj/storage/secure/closet/security/forensics, 1),
		CONTENTS_EQ(/obj/storage/cart/forensic/detective, 1),

		// Items (mostly for detgadget)
		CONTENTS_GT(/obj/item/camera, 0), // in case someone is promoted to detective, then this is their fallback of the /obj/item/camera/large
		CONTENTS_GT(/obj/item/device/camera_viewer, 0),
		CONTENTS_GT(/obj/item/device/light/zippo, 0),
		CONTENTS_GT(/obj/item/cigpacket, 0),
		CONTENTS_GT(/obj/item/audio_tape, 0),
		CONTENTS_GT(/obj/item/device/audio_log, 0),

		// Mainsec stuff the detective needs
		CONTENTS_EQ(/obj/machinery/computer3/generic/secure_data, 1),
		CONTENTS_EQ(/obj/machinery/vending/security, 1),

		// Easily missible stuff
		CONTENTS_EQ(/obj/noticeboard/persistent/detectives_office, 1),

		// hardcore alcohol only
		CONTENTS_OR(
			list(
				CONTENTS_GT(/obj/item/reagent_containers/food/drinks/bottle/bojackson, 0)
			),
			list(
				CONTENTS_GT(/obj/item/reagent_containers/food/drinks/bottle/vodka, 0),
				CONTENTS_EQ(/obj/item/reagent_containers/food/drinks/bottle/vodka/vr, 0),
			),
		),
	)

/// Seperate test for the TV for a clearer name of an unintuative name
/datum/map_correctness_check/area_contents/detective/if_tv_then_fedora
	check_name = "Detective Office TV Has a Fedora If Exists Contents Check"
	expected_contents = list(
		CONTENTS_OR(
			list(
				CONTENTS_GT(/obj/machinery/computer/television, 0), // GT 0 instead of EQ 1 since some offices have several TVs
				CONTENTS_EQ(/obj/item/clothing/head/fedora, 1),
			),
			list(
				CONTENTS_EQ(/obj/machinery/computer/television, 0)
			)
		)
	)

/datum/map_correctness_check/area_contents/detective/probstation
	only_check_on = list(
		/datum/map_settings/probstation,
	)
	skip_check_on = null
	target_areas = list(
		/area/station/security/detectives_office,
		/area/station/security/interrogation,
	)
