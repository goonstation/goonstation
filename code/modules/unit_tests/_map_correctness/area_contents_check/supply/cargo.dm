// TODO: checks based on cargo intake type (ship-from-edge, transception array)
// CONTENTS_GT(/obj/machinery/transception_pad, 1)
// CONTENTS_GT(/obj/machinery/computer/transception, 1)

/datum/map_correctness_check/area_contents/cargo
	check_name = "Cargo Contents Check"
	skip_check_on = list(
		/datum/map_settings/neon,
	)
	target_areas = list(
		/area/station/quartermaster,
		/area/station/hangar/qm,
		/area/station/storage/warehouse,
		/area/station/crew_quarters/supplylobby,
	)
	expected_contents = list(
		// Computers
		CONTENTS_GT(/obj/machinery/computer/supplycomp, 1),
		CONTENTS_EQ(/obj/machinery/computer/chem_requester/science, 1),
		CONTENTS_EQ(/obj/machinery/computer/announcement/station/cargo, 1),
		CONTENTS_GT(/obj/machinery/computer/barcode/qm, 0),

		// Transport
		CONTENTS_GT(/obj/machinery/navbeacon/mule, 0),
		CONTENTS_GT(/obj/machinery/recharger, 0),
		CONTENTS_GT(/obj/item/cargotele, 0),
		CONTENTS_EQ(/obj/submachine/cargopad/qm, 1),

		// Fabs
		CONTENTS_GT(/obj/machinery/manufacturer/general, 0), // refinery area also has some
		CONTENTS_EQ(/obj/machinery/manufacturer/hangar, 1),
		CONTENTS_EQ(/obj/machinery/manufacturer/robotics, 1),
		CONTENTS_EQ(/obj/machinery/manufacturer/mining, 1),
		CONTENTS_EQ(/obj/machinery/manufacturer/qm, 1),

		// Misc
		CONTENTS_GT(/obj/machinery/phone, 0),
		CONTENTS_GT(/obj/storage/secure/closet/engineering/cargo, 1),
		CONTENTS_EQ(/obj/vehicle/tug, 1),
		CONTENTS_EQ(/obj/vehicle/forklift, 1),
	)

// no chem requester on neon, only one cargo locker
/datum/map_correctness_check/area_contents/cargo/neon
	only_check_on = list(
		/datum/map_settings/neon,
	)
	skip_check_on = null
	target_areas = list(
		/area/station/quartermaster,
		/area/station/hangar/qm,
		/area/station/storage/warehouse,
		/area/station/crew_quarters/supplylobby,
	)
	expected_contents = list(
		// Computers
		CONTENTS_GT(/obj/machinery/computer/supplycomp, 1),
		CONTENTS_EQ(/obj/machinery/computer/announcement/station/cargo, 1),
		CONTENTS_GT(/obj/machinery/computer/barcode/qm, 0),

		// Transport
		CONTENTS_GT(/obj/machinery/navbeacon/mule, 0),
		CONTENTS_GT(/obj/machinery/recharger, 0),
		CONTENTS_GT(/obj/item/cargotele, 0),
		CONTENTS_EQ(/obj/submachine/cargopad/qm, 1),

		// Fabs
		CONTENTS_GT(/obj/machinery/manufacturer/general, 0), // refinery area also has some
		CONTENTS_EQ(/obj/machinery/manufacturer/hangar, 1),
		CONTENTS_EQ(/obj/machinery/manufacturer/robotics, 1),
		CONTENTS_EQ(/obj/machinery/manufacturer/mining, 1),
		CONTENTS_EQ(/obj/machinery/manufacturer/qm, 1),

		// Misc
		CONTENTS_GT(/obj/machinery/phone, 0),
		CONTENTS_GT(/obj/storage/secure/closet/engineering/cargo, 0),
		CONTENTS_EQ(/obj/vehicle/tug, 1),
		CONTENTS_EQ(/obj/vehicle/forklift, 1),
	)
