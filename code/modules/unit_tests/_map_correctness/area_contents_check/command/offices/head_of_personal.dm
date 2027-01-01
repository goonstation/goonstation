/datum/map_correctness_check/area_contents/head_of_personnel
	check_name = "Head of Personnel's Office Content Check"
	target_areas = list(
		/area/station/crew_quarters/hop,
	)

	expected_contents = list(
		// Generic head stuff
		CONTENTS_EQ(/obj/storage/secure/closet/command/hop, 1),
		CONTENTS_EQ(/obj/item/stamp/hop, 1),
		CONTENTS_EQ(/obj/decal/poster/wallsign/framed_award/firstbill, 1),
		CONTENTS_OR(
			list(CONTENTS_EQ(/mob/living/critter/small_animal/dog/blair, 1)),
			list(CONTENTS_EQ(/mob/living/critter/small_animal/dog/george/orwell, 1)),
		),

		// HOP stuff
		CONTENTS_EQ(/obj/item/reagent_containers/food/drinks/rum_spaced, 1),
		CONTENTS_EQ(/obj/item/pen/crayon/golden, 1),
	)

/// Photocopier can be in HoP's office, bridge/customs, or courtroom depending on the map.
/datum/map_correctness_check/area_contents/head_of_personnel_photocopier
	check_name = "Head of Personnel Photocopier Content Check"
	target_areas = list(
		/area/station/crew_quarters/hop,
		/area/station/bridge,
		/area/station/crew_quarters/courtroom,
	)

	expected_contents = list(
		CONTENTS_GT(/obj/machinery/photocopier, 0),
	)
