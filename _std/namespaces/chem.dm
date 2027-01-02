/// For chemical stuff
CREATE_NAMESPACE(CHEM)

/// REQUESTS
CREATE_NAMESPACE(CHEM, REQUEST)

/// Different stages of chemical requests
CREATE_NAMESPACE(CHEM, REQUEST, STATE)
ADD_TO_NAMESPACE(CHEM, REQUEST, STATE)(var/const/PENDING = "PENDING")
ADD_TO_NAMESPACE(CHEM, REQUEST, STATE)(var/const/DENIED = "DENIED")
ADD_TO_NAMESPACE(CHEM, REQUEST, STATE)(var/const/FULFILLED = "FULFILLED")

CREATE_NAMESPACE(CHEM, REQUEST, AMOUNT)
ADD_TO_NAMESPACE(CHEM, REQUEST, AMOUNT)(var/const/MAX = 400)

/// Medical Chem Interactions
CREATE_NAMESPACE(CHEM, MEDICAL)

/// Shared allow-list for medical tools i.e. hypos, automenders
ADD_TO_NAMESPACE(CHEM, MEDICAL)(var/list/_tool_allowlist)
/// Shared allow-list for medical tools i.e. hypos, automenders
ADD_TO_NAMESPACE(CHEM, MEDICAL)(proc/get_tool_allowlist())
	RETURN_TYPE(/list)
	if (!CHEM.MEDICAL._tool_allowlist)
		CHEM.MEDICAL._tool_allowlist = list(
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
	return CHEM.MEDICAL._tool_allowlist

/// Shared allow-list for medical chemical network
ADD_TO_NAMESPACE(CHEM, MEDICAL)(var/list/_network_allowlist)
/// Shared allow-list for medical chemical network
ADD_TO_NAMESPACE(CHEM, MEDICAL)(proc/get_network_allowlist())
	RETURN_TYPE(/list)
	if (!CHEM.MEDICAL._network_allowlist)
		var/list/reagents_allowed = list()

		// global medical chem whitelist is a good base
		reagents_allowed |= CHEM.MEDICAL.get_tool_allowlist()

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
		CHEM.MEDICAL._network_allowlist = reagents_allowed
	return CHEM.MEDICAL._network_allowlist

/// A list of reagents requested by medical dispensaries, to be fulfilled by medical chem chutes
ADD_TO_NAMESPACE(CHEM, MEDICAL)(var/list/requested_reagents = list())

/// Maximum temperature allowed for dispensed medication
ADD_TO_NAMESPACE(CHEM, MEDICAL)(var/const/TEMPERATURE_MAX = T0C + 40)

/// Returns a TGUI-ready representation of the medical chems in a given reagents datum, with empty entries for medical chems that do not exist
ADD_TO_NAMESPACE(CHEM, MEDICAL)(proc/get_medical_reagents_datum(datum/reagents/reagents))
	if (!reagents)
		return null

	var/list/valid_contents = list()

	// actual reagents first
	for (var/reagent_index in reagents.reagent_list)
		var/datum/reagent/R = reagents.reagent_list[reagent_index]
		if (R.id in CHEM.MEDICAL.get_network_allowlist())
			valid_contents[reagent_index] = R

	// then empty ones
	for (var/reagent_id in CHEM.MEDICAL.get_network_allowlist())
		if (isnull(valid_contents[reagent_id]))
			valid_contents[reagent_id] = reagents_cache[reagent_id]

	// hack together a reagent holder that the global proc can process
	var/datum/reagents/temp_holder = new(maximum=reagents.maximum_volume)
	temp_holder.total_volume = reagents.total_volume
	temp_holder.total_temperature = reagents.total_temperature
	temp_holder.reagent_list = valid_contents
	return global.ui_describe_reagents_datum(temp_holder, "Fluid Network")
