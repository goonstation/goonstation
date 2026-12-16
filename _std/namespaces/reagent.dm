CREATE_NAMESPACE(REAGENT)
CREATE_NAMESPACE(REAGENT, MEDICAL)

ADD_TO_NAMESPACE(REAGENT, MEDICAL)(var/list/tool_allowlist)
ADD_TO_NAMESPACE(REAGENT, MEDICAL)(proc/get_tool_allowlist())
	RETURN_TYPE(/list)
	if (!REAGENT.MEDICAL.tool_allowlist)
		REAGENT.MEDICAL.tool_allowlist = list(
			"antihol",
			"charcoal",
			"epinephrine",
			"insulin",
			"mutadone",
			"teporone",
			"silver_sulfadiazine",
			"salbutamol",
			"perfluorodecalin",
			"omnizine",
			"synaptizine",
			"anti_rad",
			"oculine",
			"mannitol",
			"penteticacid",
			"styptic_powder",
			"methamphetamine",
			"spaceacillin",
			"saline",
			"salicylic_acid",
			"acetylsalicylic_acid",
			"cryoxadone",
			"blood",
			"bloodc",
			"synthflesh",
			"menthol",
			"cold_medicine",
			"antihistamine",
			"ipecac",
			"booster_enzyme",
			"anti_fart",
			"goodnanites",
			"smelling_salt",
			"CBD",
			"promethazine")
	return REAGENT.MEDICAL.tool_allowlist

ADD_TO_NAMESPACE(REAGENT, MEDICAL)(var/list/network_allowlist)
ADD_TO_NAMESPACE(REAGENT, MEDICAL)(proc/get_network_allowlist())
	RETURN_TYPE(/list)
	if (!REAGENT.MEDICAL.network_allowlist)
		var/list/reagents_allowed = list()

		// global medical chem whitelist is a good base
		reagents_allowed |= REAGENT.MEDICAL.get_tool_allowlist()

		// but we also need syringe-only medical regants
		for (var/datum/reagent/R as anything in concrete_typesof(/datum/reagent/medical))
			reagents_allowed |= R.id

		// and other reagents medical needs but isn't in the above lists
		reagents_allowed |= list(
			"formaldehyde", // preserving corpses
		)

		// however there's some we need to remove
		reagents_allowed -= list(
			"blood", // Use IV packs
			"bloodc", // The real reason blood is disabled
			"goodnanites", // Not a medicine
			"booster_enzyme", // Not a medicine
			"necrovirus_cure", // Magic chem, not a medicine
			"methamphetamine", // Not a medicine
			"yobihodazine", // illegal per description
		)
		REAGENT.MEDICAL.network_allowlist = reagents_allowed
	return REAGENT.MEDICAL.network_allowlist
