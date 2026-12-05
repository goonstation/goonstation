ABSTRACT_TYPE(/obj/machinery/fluid_machinery/unary/chem_vendor)
/obj/machinery/fluid_machinery/unary/chem_vendor
	name = "liquid dispensing machine"
	icon = 'icons/obj/medchem_vendor.dmi'
	icon_state = "medchem-off"
	density = 1
	level = OVERFLOOR
	plane = PLANE_DEFAULT
	layer = OBJ_LAYER - 0.1

	/// List of types we can refill
	var/list/refill_type_list
	/// List of types we can dispense in the format: `list("Name For UI" = /obj/item/type, ...)`
	var/alist/dispense_type_list
	/// List of reagent IDs that can show up here.
	var/list/reagents_allowed

	/// Currently inserted item to refill
	var/obj/item/container

/obj/machinery/fluid_machinery/unary/chem_vendor/New()
	. = ..()
	START_TRACKING
	src.refill_type_list = list()
	src.dispense_type_list = list()
	src.reagents_allowed = list()

/obj/machinery/fluid_machinery/unary/chem_vendor/initialize()
	. = ..()
	src.UpdateIcon()

// TODO: cyborg support, may need to deny recharging items like some cyborg tools
/obj/machinery/fluid_machinery/unary/chem_vendor/attackby(obj/item/I, mob/user)
	if (src.accepts_item(I)) // we only want to interacept items we can handle
		src.tryInsert(I, user)
		return
	return ..()

/// Checks if we will accept the given item. Returns TRUE if the item can be inserted, and FALSE if it should not.
/obj/machinery/fluid_machinery/unary/chem_vendor/proc/accepts_item(obj/item/I)
	for (var/refillable_type in src.refill_type_list)
		if (istype(I, refillable_type))
			return TRUE
	return FALSE

/// Attempt to insert a container
/obj/machinery/fluid_machinery/unary/chem_vendor/proc/tryInsert(obj/item/I, mob/user)
	if(!src.accepts_item(I)) // safeT
		user.show_text("\The [I] does not fit in \the [src]")
		return

	if (src.status & (NOPOWER|BROKEN))
		user.show_text("[src] seems to be out of order.", "red")
		return

	if (src.container)
		user?.show_message("\The [src] already contains [src.container]!")
		return
	if(user.drop_item(I))
		I.set_loc(src)
		src.container = I
		return

/// Attempt to dispense a consumable item
/obj/machinery/fluid_machinery/unary/chem_vendor/proc/tryDispense(reagent_id, dispense_typepath, amount, count, mob/user)
	if (!src.network)
		return

	var/datum/reagent/R = src.network.reagents.get_reagent(reagent_id)
	if (!R)
		return

	var/obj/item/dispensed = new dispense_typepath(src)

	var/sfx_file = "sound/effects/splort.ogg"

	if (istype(dispensed, /obj/item/reagent_containers))
		var/obj/item/reagent_containers/single = dispensed
		src.network.reagents.trans_to_direct(single.reagents, amount, reagent_id=reagent_id)
		if (istype(dispensed, /obj/item/reagent_containers/mender))
			sfx_file = "sound/items/mender_refill_juice.ogg"

	else if (istype(dispensed, /obj/item/chem_pill_bottle))
		var/obj/item/chem_pill_bottle/bottle = dispensed
		var/datum/reagents/temp_holder = new(src.network.reagents.maximum_volume)
		temp_holder.total_volume = src.network.reagents.total_volume
		temp_holder.total_temperature = src.network.reagents.total_temperature
		temp_holder.reagent_list = list("[R.name]" = R)
		bottle.create_from_reagents(temp_holder, "[R.name]", amount, count)
		sfx_file = "sound/machines/driveclick.ogg"

	else if (istype(dispensed, /obj/item/item_box/medical_patches))
		var/obj/item/item_box/medical_patches/patches = dispensed
		for (var/i in 1 to count)
			var/obj/item/reagent_containers/patch/patch = new(patches)
			src.network.reagents.trans_to_direct(patch.reagents, amount, reagent_id=reagent_id)
		sfx_file = "sound/machines/vending_dispense.ogg"
	else
		user?.show_message("Unable to dispense selected type. Please file a bug!")
		qdel(dispensed)
		return

	playsound(src, sfx_file, 40, TRUE)

	if (user)
		user.put_in_hand_or_drop(dispensed)
	else
		dispensed.set_loc(get_turf(src))

/obj/machinery/fluid_machinery/unary/chem_vendor/ui_interact(mob/user, datum/tgui/ui)
	if (src.container)
		SEND_SIGNAL(src.container.reagents, COMSIG_REAGENTS_ANALYZED, user)

	ui = tgui_process.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemVendor", capitalize_each_word(src.name))
		ui.open()

/obj/machinery/fluid_machinery/unary/chem_vendor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if (.)
		return

	var/chosen_reagent
	var/datum/reagent/R

	if (!isnull(params["reagent_id"]) && params["reagent_id"] != "")
		chosen_reagent = params["reagent_id"]
		var/deny = TRUE
		for (var/reagent_id in src.reagents_allowed)
			if (chosen_reagent == reagent_id)
				deny = FALSE
		if (deny)
			ui.user?.show_message("This reagent cannot be dispensed from this vendor.")
			return TRUE
		R = src.network.reagents.get_reagent(chosen_reagent)

	switch(action)
		if ("insert")
			if (!ui.user)
				return
			if (src.allowed(ui.user) && ui.user.equipped())
				src.Attackby(ui.user.equipped(), ui.user)
				return TRUE
		if ("eject")
			if (!src.container)
				return
			ui.user?.put_in_hand_or_drop(src.container)
			if (src.container.loc == src) // no user
				src.container.set_loc(get_turf(src))
			src.container = null
			return TRUE

		if ("fill") // filling the inserted container
			if (!R) // asked for a reagent that doesn't exist
				ui.user?.show_message("No matching reagent in fluid network.")
				return
			var/chosen_volume = 0
			if (!isnull(params["volume"]))
				chosen_volume = min(params["volume"], 200)
			if (!chosen_volume)
				ui.user?.show_message("Please select the amount to transfer.")
				return
			if (!src.container)
				ui.user?.show_message("Please insert a container to refill.")
				return

			chosen_volume = min(chosen_volume, src.container.reagents.maximum_volume - src.container.reagents.total_volume)

			playsound(src, 'sound/effects/zzzt.ogg', 30)
			src.network.reagents.trans_to_direct(
				target_reagents=src.container.reagents,
				amount=chosen_volume,
				reagent_id=chosen_reagent,
			)
			return TRUE

		if ("dispense") // dispensing selected medicine type
			if (!R) // asked for a reagent that doesn't exist
				ui.user?.show_message("No matching reagent in fluid network.")
				return
			var/chosen_volume = 0
			if (!isnull(params["volume"]))
				chosen_volume = min(params["volume"], 30)
			if (!chosen_volume)
				ui.user?.show_message("Please select the amount to transfer.")
				return
			var/chosen_count = 0
			if (!isnull(params["count"]))
				chosen_count = min(params["count"], 10)
			var/chosen_vendtype = params["vend_type"]
			if (!chosen_vendtype || chosen_vendtype == "")
				ui.user?.show_message("Please select")
			if (!(chosen_vendtype in src.dispense_type_list))
				ui.user?.show_message("Your chosen output type is not in the dispensed type allowed list.")
				return
			src.tryDispense(chosen_reagent, src.dispense_type_list[chosen_vendtype], chosen_volume, chosen_count, ui.user)
			return TRUE

/obj/machinery/fluid_machinery/unary/chem_vendor/proc/generate_allowed_reagent_datum()
	if (!src.network)
		return null

	var/list/valid_contents = list()

	for (var/reagent_index in src.network.reagents.reagent_list)
		var/datum/reagent/R = src.network.reagents.reagent_list[reagent_index]
		if (R.id in src.reagents_allowed)
			valid_contents[reagent_index] = R

	// hack together a reagent holder that the global proc can process
	var/datum/reagents/temp_holder = new(src.network.reagents.maximum_volume)
	temp_holder.total_volume = src.network.reagents.total_volume
	temp_holder.total_temperature = src.network.reagents.total_temperature
	temp_holder.reagent_list = valid_contents
	return global.ui_describe_reagents_datum(temp_holder, "Fluid Network")

/obj/machinery/fluid_machinery/unary/chem_vendor/ui_static_data(mob/user)
	. = list()
	.["chem_library"] = list()


	.["dispensed_types"] = src.dispense_type_list
	for (var/reagent_id in src.reagents_allowed)
		var/datum/reagent/R = reagents_cache[reagent_id]
		if (R)
			.["chem_library"] += list(
				"[R.name]" = "[R.description]",
			)


/obj/machinery/fluid_machinery/unary/chem_vendor/ui_data(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = list()
	.["container"] = ui_describe_reagents(src.container)
	.["network"] = generate_allowed_reagent_datum()


/obj/machinery/fluid_machinery/unary/chem_vendor/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	. = min(.,
	 tgui_access_state.can_use_topic(src, user),
	 tgui_physical_state.can_use_topic(src, user),
	)

/obj/machinery/fluid_machinery/unary/chem_vendor/disposing()
	if (src.container)
		src.container.set_loc(src.loc)
	src.container = null
	. = ..()
	STOP_TRACKING


/obj/machinery/fluid_machinery/unary/chem_vendor/refresh_network(datum/flow_network/network)
	. = ..()
	src.UpdateIcon()


// medical dispensary

/obj/machinery/fluid_machinery/unary/chem_vendor/medical
	name = "medical auto-dispensary"
	desc = "An ID-selective dispenser for medical chemicals."
	icon_state = "medchem"
	req_access = list(access_pharmacy, access_medical_lockers)

	/// Consistent medical dispensed type list, can be relied on to (re)set the vendor to approved chems, set in `New()`
	var/static/list/medical_dispense_type_list
	/// Consistent medical refillable type list, can be relied on to (re)set the vendor to approved chems, set in `New()`
	var/static/list/medical_refill_type_list
	/// Consistent medical reagent allow list, see `configure_allowlist()`
	var/static/list/medical_reagents_allowed

	/// Overlay image
	var/image/fill_image = null

/obj/machinery/fluid_machinery/unary/chem_vendor/medical/New()
	. = ..()
	src.fill_image = image(src.icon, "medchem-0", -1)
	src.fill_image.plane = PLANE_ABOVE_LIGHTING
	src.UpdateIcon()

	if (!src.medical_dispense_type_list || !length(src.medical_dispense_type_list))
		src.medical_dispense_type_list = list(
			"Pill" = /obj/item/reagent_containers/pill,
			"Patch" = /obj/item/reagent_containers/patch,
			"Ampoule" = /obj/item/reagent_containers/ampoule,
		)
	src.dispense_type_list = src.medical_dispense_type_list

	if (!src.medical_refill_type_list || !length(src.medical_refill_type_list))
		src.medical_refill_type_list = list(
			/obj/item/reagent_containers/mender,
			/obj/item/reagent_containers/hypospray,
			/obj/item/reagent_containers/injector_filler,
			/obj/item/reagent_containers/glass/bottle,
			/obj/item/reagent_containers/glass/beaker,
			/obj/item/reagent_containers/syringe,
			/obj/item/reagent_containers/mender_refill_cartridge,
		)
	src.refill_type_list = src.medical_refill_type_list

	if (!src.medical_reagents_allowed || !length(src.medical_reagents_allowed))
		src.setup_reagent_allow_list()
	src.reagents_allowed = src.medical_reagents_allowed

/obj/machinery/fluid_machinery/unary/chem_vendor/medical/proc/setup_reagent_allow_list()
	// we remove some, so don't override the var until we're ready
	var/list/reagents_allowed = list()

	// global medical chem whitelist is a good base
	if (global.chem_whitelist && length(global.chem_whitelist))
		reagents_allowed |= global.chem_whitelist

	// but we also need syringe-only medical regants
	for (var/datum/reagent/R as anything in concrete_typesof(/datum/reagent/medical))
		reagents_allowed |= R.id

	// and other reagents medical needs but isn't in the above lists
	reagents_allowed |= list(
		"formaldehyde", // preserving corpses
	)

	// however there's some we need to remove
	reagents_allowed -= list(
		"blood", // Blood should be fridged, use IV packs
		"bloodc", // The real reason blood is disabled
		"goodnanites", // Not a medicine
		"booster_enzyme", // Not a medicine
		"necrovirus_cure", // Magic chem, not a medicine
		"methamphetamine", // Not in a medical vendor. If we make an adderall analogue, add that
		"yobihodazine", // illegal per description
	)
	src.medical_reagents_allowed  = reagents_allowed


/obj/machinery/fluid_machinery/unary/chem_vendor/medical/update_icon(...)
	. = ..()
	if (src.status & (BROKEN|NOPOWER))
		src.UpdateOverlays(null, "fill_image")
		return
	var/total_reagents = src.network?.reagents?.total_volume
	var/fluid_state = 0
	if(!total_reagents) //only show it as empty if it truly has Nothing at All, chemically
		fluid_state = 0
	if (src.network?.reagents?.total_volume)
		// use the % of total volume as our shown fluid level,
		fluid_state = round(clamp(((src.network.reagents.total_volume / src.network.reagents.maximum_volume) * 10), 1, 9))
	src.fill_image.icon_state = "medchem-[fluid_state]"
	src.UpdateOverlays(src.fill_image, "fill_image")

/obj/machinery/fluid_machinery/unary/chem_vendor/process(mult)
	. = ..()
	src.UpdateIcon() // TODO: Tie to network reagent updates instead

// TODO: pre-bake reagent math
// what's currently in a nanomed
/obj/fluid_pipe/fluid_tank/see_fluid/nanomed // 7155u
	initialize()
		. = ..()
		src.network.reagents.add_reagent("styptic_powder", 10 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/patch/bruise, 10)
		src.network.reagents.add_reagent("silver_sulfadiazine", 10 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/patch/burn, 10)
		src.network.reagents.add_reagent("styptic_powder", 10 * 200) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/mender_refill_cartridge/brute, 10)
		src.network.reagents.add_reagent("silver_sulfadiazine", 10 * 200) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/mender_refill_cartridge/burn, 10)
		src.network.reagents.add_reagent("antihistamine", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/antihistamine, 3)
		src.network.reagents.add_reagent("atropine", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/atropine, 3)
		src.network.reagents.add_reagent("calomel", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/calomel, 3)
		src.network.reagents.add_reagent("charcoal", 5 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/antitoxin, 5)
		src.network.reagents.add_reagent("epinephrine", 5 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/epinephrine, 5)
		src.network.reagents.add_reagent("filgrastim", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/filgrastim, 3)
		src.network.reagents.add_reagent("heparin", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/heparin, 3)
		src.network.reagents.add_reagent("insulin", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/insulin, 3)
		src.network.reagents.add_reagent("morphine", 4 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/morphine, 4)
		src.network.reagents.add_reagent("oculine", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/eyedrops, 3)
		src.network.reagents.add_reagent("anti_rad", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/antirad, 3)
		src.network.reagents.add_reagent("proconvertin", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/proconvertin, 3)
		src.network.reagents.add_reagent("salicylic_acid", 4 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/aspirin, 4)
		src.network.reagents.add_reagent("saline", 5 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/saline, 5)
		src.network.reagents.add_reagent("synaptizine", 4 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/synaptizine, 4)
		src.network.reagents.add_reagent("spaceacillin", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/spaceacillin, 3)
		src.network.reagents.add_reagent("cold_medicine", 3 * 30) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/coldmedicine, 3)
		src.network.reagents.add_reagent("formaldehyde", 3 * 50) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/glass/bottle/formaldehyde, 3)
		src.network.reagents.add_reagent("mannitol", 8 * 20) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/pill/mannitol, 8)
		src.network.reagents.add_reagent("mutadone", 5 * 20) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/pill/mutadone, 5)
		src.network.reagents.add_reagent("salbutamol", 8 * 20) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/pill/salbutamol, 8)
		src.network.reagents.add_reagent("ipecac", 8 * 20) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/pill/ipecac, 8)
		src.network.reagents.add_reagent("smelling_salt", 5 * 5) // product_list += new/datum/data/vending_product(/obj/item/reagent_containers/ampoule/smelling_salts, 5)

// just a dressed up port
/obj/machinery/fluid_machinery/unary/input/medichem
	name = "medical dispensary intake"
	desc = "Pour medical chems here to add them to medical's auto-dispensaries."
	icon = 'icons/obj/disposal.dmi'
	icon_state = "chemlink_on"
	level = OVERFLOOR
	density = 1
