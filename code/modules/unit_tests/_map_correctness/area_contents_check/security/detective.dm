/datum/map_correctness_check/area_contents/detective
	check_name = "Detective Office Contents Check"
	target_areas = list(
		/area/station/security/detectives_office,
	)
	expected_contents = list(
		// Storage stuff
		CONTENTS_EQ(/obj/storage/secure/closet/security/forensics, 1),
		CONTENTS_EQ(/obj/storage/cart/forensic/detective, 1),
		 CONTENTS_OR(
			list(
				CONTENTS_EQ(/obj/item/storage/secure/ssafe, 1),
			),
			list(
				CONTENTS_EQ(/obj/item/storage/secure/sbriefcase, 1),
			),
		 ),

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

		// Technically decor but it is a core part of the office's identity
		CONTENTS_EQ(/obj/machinery/light/lamp/green, 1),
		CONTENTS_EQ(/obj/machinery/computer/television, 1),
		CONTENTS_EQ(/obj/item/clothing/head/fedora, 1),

	)
