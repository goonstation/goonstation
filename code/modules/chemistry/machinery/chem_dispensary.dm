/*
- chemical dispensary
- dispensary supply chute
*/

#define VEND_CHOICE_TABLET "Tablet (10u)"
#define VEND_CHOICE_PILL "Pill (20u)"
#define VEND_CHOICE_MINIPATCH "Mini-Patch (15u)"
#define VEND_CHOICE_PATCH "Patch (30u)"
#define VEND_CHOICE_AMPOULE "Ampoule (5u)"
#define VEND_CHOICE_PLASTIC_BOTTLE "Bottle (30u)"

ABSTRACT_TYPE(/obj/machinery/dispensary)
/obj/machinery/dispensary
	name = "chemical dispensary"
	icon = 'icons/obj/medchem_vendor.dmi' // TODO: Generic vendor sprite
	icon_state = "medchem-off"
	density = 1
	anchored = ANCHORED
	level = OVERFLOOR
	plane = PLANE_DEFAULT
	layer = OBJ_LAYER - 0.1

	/// List of types we can refill
	var/list/refill_type_list
	/// List of types we can dispense in the format: `list("Name For UI" = /obj/item/type, ...)`
	var/alist/dispense_type_list
	/// List of reagent IDs that can show up here
	var/list/reagents_allowed

	/// Currently inserted item to refill
	var/obj/item/beaker

	/// Our connected fluid port
	var/obj/machinery/fluid_machinery/unary/network

	/// Overlay image
	var/image/fill_image = null
	var/datum/light/light


	var/emagged = FALSE
	var/fallen = FALSE

/obj/machinery/dispensary/New()
	. = ..()
	START_TRACKING

	src.light = new/datum/light/point
	src.light.set_brightness(0.4)
	src.light.set_color(0.7, 1, 0.7)
	src.light.attach(src)

	src.refill_type_list = list()
	src.dispense_type_list = list()
	src.reagents_allowed = list()

	AddComponent(/datum/component/fluid_pipe_interface, PROC_REF(on_connect), PROC_REF(on_disconnect), null, TRUE)

/obj/machinery/dispensary/disposing()
	if (src.beaker)
		src.beaker.set_loc(src.loc)
	src.beaker = null
	QDEL_NULL(src.light)
	. = ..()
	STOP_TRACKING

/obj/machinery/dispensary/initialize()
	. = ..()
	src.UpdateIcon()

/obj/machinery/dispensary/attackby(obj/item/I, mob/user)
	src.remove_distant_beaker()
	src.add_fingerprint(user)

	if (user && !src.allowed(user))
		user.show_message(SPAN_ALERT("You are not authorized to operate this device."))
		return
	if (src.accepts_item(I, user))
		src.add_glassware(I, user)
		return
	return ..()

/obj/machinery/dispensary/proc/on_connect(obj/machinery/dispensary/self, obj/machinery/fluid_machinery/unary/node/fluid_port)
	self.network = fluid_port

/obj/machinery/dispensary/proc/on_disconnect(obj/machinery/dispensary/self, obj/machinery/fluid_machinery/unary/node/fluid_port, turf/new_port_destination)
	self.network = null

/obj/machinery/dispensary/process(mult)
	. = ..()
	src.UpdateIcon() // TODO: Tie to network reagent updates instead


/obj/machinery/dispensary/update_icon(...)
	. = ..()

	if (src.fallen)
		src.UpdateOverlays(null, "fill_image")
		light.disable()
		if (src.status & BROKEN)
			icon_state = "medchem-fallen-broken"
		else
			icon_state = "medchem-fallen"
		return

	if (status & BROKEN)
		src.UpdateOverlays(null, "fill_image")
		icon_state = "medchem-broken"
		light.disable()
		return

	if (src.powered())
		icon_state = "medchem"
		status &= ~NOPOWER
		light.enable()
		var/total_reagents = src.network?.reagents?.total_volume
		var/fluid_state = 0
		if(!total_reagents) //only show it as empty if it truly has Nothing at All, chemically
			fluid_state = 0
		if (src.network?.reagents?.total_volume)
			// use the % of total volume as our shown fluid level,
			fluid_state = round(clamp(((src.network.reagents.total_volume / src.network.reagents.maximum_volume) * 10), 1, 9))
		src.fill_image.icon_state = "medchem-[fluid_state]"
		src.UpdateOverlays(src.fill_image, "fill_image")
	else
		SPAWN(rand(0, 15))
			src.icon_state = "medchem-off"
			status |= NOPOWER
			light.disable()


/obj/machinery/dispensary/allowed(mob/M)
	if (src.emagged)
		return 2
	. = ..()

/obj/machinery/dispensary/emag_act(mob/user, obj/item/card/emag/E)
	if (src.emagged)
		user?.show_message(SPAN_NOTICE("\The [src] is already emagged!"))
		return
	logTheThing(LOG_STATION, src, "is emagged by [user] at [log_loc(src)].")
	user?.show_message(SPAN_NOTICE("You slide \the [E] across [src], breaking the access locks."))
	src.emagged = TRUE


/obj/machinery/dispensary/demag(mob/user)
	if (src.emagged)
		src.emagged = FALSE

/// Checks if we will accept the given item. Returns TRUE if the item can be inserted, and FALSE if it should not.
/obj/machinery/dispensary/proc/accepts_item(obj/item/I, mob/user)
	if (status & (NOPOWER|BROKEN))
		return FALSE
	for (var/refillable_type in src.refill_type_list)
		if (istype(I, refillable_type))
			if (istype(I, /obj/item/reagent_containers))
				var/obj/item/reagent_containers/container = I
				if (container.incompatible_with_chem_dispensers)
					user?.show_message(SPAN_ALERT("\The [container] doesn't fit inside \the [src]."))
					return FALSE
				if (container.current_lid)
					user?.show_message(SPAN_ALERT("You cannot put \the [container] in \the [src] while it has a lid on it."))
					return FALSE
			return TRUE
	return FALSE

/// Attempt to insert a container
/obj/machinery/dispensary/proc/tryInsert(obj/item/I, mob/user)
	if(!src.accepts_item(I, user)) // safeT
		return

	if (src.status & (NOPOWER|BROKEN))
		user.show_text("[src] seems to be out of order.", "red")
		return

	if (src.beaker)
		user?.show_message("\The [src] already contains [src.beaker]!")
		return
	if(user.drop_item(I))
		I.set_loc(src)
		src.beaker = I
		return

/// Attempt to dispense a consumable item
/obj/machinery/dispensary/proc/tryDispense(reagent_id, chosen_vendtype, mob/user)
	if (!src.network)
		return

	var/datum/reagent/R = src.network.reagents.get_reagent(reagent_id)
	if (!R)
		return

	var/obj/item/dispensed
	var/reagent_name = global.reagent_id_to_name(reagent_id)

	switch(chosen_vendtype)
		if (VEND_CHOICE_TABLET)
			var/obj/item/reagent_containers/pill/pill = new(src)
			pill.icon_state = "pill9"
			src.network.reagents.trans_to_direct(pill.reagents, 10, reagent_id=reagent_id)
			var/datum/color/average = pill.reagents.get_average_color()
			pill.color_overlay = image('icons/obj/items/pills.dmi', "pill9")
			pill.color_overlay.color = average.to_rgb()
			pill.color_overlay.alpha = pill.color_overlay_alpha
			pill.AddOverlays(pill.color_overlay, "color_overlay")
			pill.name = "tablet ([reagent_name])"
			dispensed = pill
		if (VEND_CHOICE_PILL)
			var/obj/item/reagent_containers/pill/pill = new(src)
			src.network.reagents.trans_to_direct(pill.reagents, 20, reagent_id=reagent_id)
			var/datum/color/average = pill.reagents.get_average_color()
			pill.color_overlay = image('icons/obj/items/pills.dmi', "pill0")
			pill.color_overlay.color = average.to_rgb()
			pill.color_overlay.alpha = pill.color_overlay_alpha
			pill.AddOverlays(pill.color_overlay, "color_overlay")
			pill.name = "pill ([reagent_name])"
			dispensed = pill
		if (VEND_CHOICE_MINIPATCH)
			var/obj/item/reagent_containers/patch/mini/minipatch = new (src)
			src.network.reagents.trans_to_direct(minipatch.reagents, 15, reagent_id=reagent_id)
			minipatch.medical = TRUE
			minipatch.name = "mini-patch ([reagent_name])"
			minipatch.UpdateIcon()
			dispensed = minipatch
		if (VEND_CHOICE_PATCH)
			var/obj/item/reagent_containers/patch/patch = new(src)
			src.network.reagents.trans_to_direct(patch.reagents, 30, reagent_id=reagent_id)
			patch.medical = TRUE
			patch.name = "patch ([reagent_name])"
			patch.UpdateIcon()
			dispensed = patch
		if (VEND_CHOICE_AMPOULE)
			var/obj/item/reagent_containers/ampoule/ampoule = new(src)
			src.network.reagents.trans_to_direct(ampoule.reagents, 5, reagent_id=reagent_id)
			ampoule.name = "ampoule ([reagent_name])"
			dispensed = ampoule
		if (VEND_CHOICE_PLASTIC_BOTTLE)
			var/obj/item/reagent_containers/glass/bottle/plastic/bottle = new(src)
			src.network.reagents.trans_to_direct(bottle.reagents, 30, reagent_id=reagent_id)
			bottle.name = "plastic bottle ([reagent_name])"
			dispensed = bottle
		else
			user?.show_message("Unable to dispense selected type. Please file a bug!")
			return

	playsound(src.loc, 'sound/machines/vending_dispense_small.ogg', 40, 0, 0.1)

	if (user)
		user.put_in_hand_or_drop(dispensed)
	else
		dispensed.set_loc(get_turf(src))

/// removes the current glassware from the chem dispensary
/obj/machinery/dispensary/proc/remove_glassware(mob/user=null)
	if (user)
		if (src.beaker && !src.beaker.cant_drop)
			user.put_in_hand_or_drop(src.beaker)
	else
		src.beaker.set_loc(src.loc)
	if (src.beaker)
		REMOVE_ATOM_PROPERTY(src.beaker, PROP_ITEM_IN_CHEM_DISPENSER, src)
		src.beaker.reagents?.handle_reactions()
		src.beaker = null

/// Proc for adding a beaker to a dispenser (`user` optional though necessary if one exists).
/obj/machinery/dispensary/proc/add_glassware(obj/item/reagent_containers/container, mob/user=null)
	if(QDELETED(container))
		return

	if (user)
		if(BOUNDS_DIST(src, user) > 0)
			user.show_message( "[src] is too far away.")
			return

		if (container.cant_drop && !isrobot(user))
			user.show_message("You can't add [src.beaker] to the machine!")
			return

	src.remove_glassware(user)

	if (!container.cant_drop)
		user?.drop_item(container)
		container.set_loc(src)
	src.beaker = container
	APPLY_ATOM_PROPERTY(container, PROP_ITEM_IN_CHEM_DISPENSER, src)
	container.reagents?.handle_reactions()
	if(QDELETED(container)) // destroyed in swap reaction
		src.beaker = null
	else
		user?.show_message("You add \the [container] to [src].")
	src.UpdateIcon()
	if (user)
		src.ui_interact(user)

/obj/machinery/dispensary/ui_interact(mob/user, datum/tgui/ui)
	if (src.beaker)
		SEND_SIGNAL(src.beaker.reagents, COMSIG_REAGENTS_ANALYZED, user)

	ui = tgui_process.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemVendor", capitalize_each_word(src.name))
		ui.open()

/obj/machinery/dispensary/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if (.)
		return .

	var/chosen_reagent
	var/datum/reagent/R

	if (ui.user)
		src.add_fingerprint(ui.user)

	if (!isnull(params["reagent_id"]) && params["reagent_id"] != "")
		chosen_reagent = params["reagent_id"]
		if (!src.reagents_allowed.Find(chosen_reagent))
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
			if (!src.beaker)
				return
			src.remove_glassware(ui.user)
			return TRUE

		if ("fill") // filling the inserted container
			if (!R) // asked for a reagent that doesn't exist
				ui.user?.show_message("No matching reagent in fluid network.")
				return
			var/chosen_volume = 0
			if (!isnull(params["volume"]))
				chosen_volume = clamp(params["volume"], 1, 200)
			if (!chosen_volume)
				ui.user?.show_message("Please select the amount to transfer.")
				return
			if (!src.beaker)
				ui.user?.show_message("Please insert a container to refill.")
				return

			// do not fill containers with reagents that will be filtered out immediately
			var/illegal_transfer = FALSE
			switch(src.beaker.type)
				if (/obj/item/reagent_containers/mender)
					var/obj/item/reagent_containers/mender/mender = src.beaker
					if (!mender.tampered)
						if (!mender.whitelist.Find(chosen_reagent))
							illegal_transfer = TRUE

				if (/obj/item/reagent_containers/hypospray)
					var/obj/item/reagent_containers/hypospray/hypospray = src.beaker
					if (hypospray.safe)
						if (!hypospray.whitelist.Find(chosen_reagent))
							illegal_transfer = TRUE

				if (/obj/item/reagent_containers/injector_filler)
					var/obj/item/reagent_containers/injector_filler/injector_filler = src.beaker
					if (injector_filler.safe)
						if (!injector_filler.whitelist.Find(chosen_reagent))
							illegal_transfer = TRUE

				if (/obj/item/reagent_containers/mender_refill_cartridge)
					var/obj/item/reagent_containers/mender_refill_cartridge/mender_refill = src.beaker
					if (!mender_refill.whitelist.Find(chosen_reagent))
						illegal_transfer = TRUE

			if (illegal_transfer)
				ui.user?.show_message(SPAN_ALERT("Unable to fill [src.beaker] with [global.reagent_id_to_name(chosen_reagent)] as it is not allowed."))
				return

			chosen_volume = min(chosen_volume, src.beaker.reagents.maximum_volume - src.beaker.reagents.total_volume)

			switch (chosen_volume)
				if (1 to 50)
					playsound(src, 'sound/effects/zzzt.ogg', 30)
				if (50 to 100)
					playsound(src, 'sound/misc/pourdrink2.ogg', 30)
				if (100 to 200)
					playsound(src, 'sound/effects/splort.ogg', 30)

			src.network.reagents.trans_to_direct(
				target_reagents=src.beaker.reagents,
				amount=chosen_volume,
				reagent_id=chosen_reagent,
			)
			ui.user?.show_message("\The [src] fills [src.beaker] with [chosen_volume] units of [global.reagent_id_to_name(chosen_reagent)].")
			return TRUE

		if ("dispense") // dispensing selected medicine type
			if (!R) // asked for a reagent that doesn't exist
				ui.user?.show_message("No matching reagent in fluid network.")
				return
			var/chosen_vendtype = params["vend_type"]
			if (!chosen_vendtype || chosen_vendtype == "")
				ui.user?.show_message("Please select a vending type.")
				return
			if (!(chosen_vendtype in src.dispense_type_list))
				ui.user?.show_message("Your chosen output type is not in the dispensed type allowed list.")
				return
			src.tryDispense(chosen_reagent, chosen_vendtype, ui.user)
			return TRUE

/obj/machinery/dispensary/ui_static_data(mob/user)
	. = list()
	.["chem_library"] = list()
	for (var/reagent_id in src.reagents_allowed)
		var/datum/reagent/R = reagents_cache[reagent_id]
		if (R)
			.["chem_library"] += list(
				"[R.name]" = "[R.description]",
			)

	// TODO: use iteration to only share what we need
	.["dispensed_types"] = list(
		VEND_CHOICE_TABLET = list(
			"icon" = icon2base64(icon(/obj/item/reagent_containers/pill/tablet::icon, /obj/item/reagent_containers/pill/tablet::icon_state)),
			"tooltip" = "A small tablet for oral ingestion.",
		),
		VEND_CHOICE_PILL = list(
			"icon" = icon2base64(icon(/obj/item/reagent_containers/pill::icon, /obj/item/reagent_containers/pill::icon_state)),
			"tooltip" = "A pill for oral ingestion.",
		),
		VEND_CHOICE_AMPOULE = list(
			"icon" = icon2base64(icon(/obj/item/reagent_containers/ampoule::icon, /obj/item/reagent_containers/ampoule::icon_state)),
			"tooltip" = "A small ampoule for inhalation.",
		),
		VEND_CHOICE_MINIPATCH = list(
			"icon" = icon2base64(icon(/obj/item/reagent_containers/patch/mini::icon, "minipatch_med")),
			"tooltip" = "A small patch for topical treatment.",
		),
		VEND_CHOICE_PATCH = list(
			"icon" = icon2base64(icon(/obj/item/reagent_containers/patch::icon, "patch_med")),
			"tooltip" = "A patch for topical treatment.",
		),
		VEND_CHOICE_PLASTIC_BOTTLE = list(
			"icon" = icon2base64(icon(/obj/item/reagent_containers/glass/bottle/plastic::icon, /obj/item/reagent_containers/glass/bottle/plastic::icon_state)),
			"tooltip" = "A bio-degradable bottle for holding chemicals.",
		)
	)

/obj/machinery/dispensary/ui_data(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = list()
	.["container"] = global.ui_describe_reagents(src.beaker)
	.["network"] = src.get_network_reagent_datum()

/obj/machinery/dispensary/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	. = min(.,
	 tgui_access_state.can_use_topic(src, user),
	 tgui_physical_state.can_use_topic(src, user),
	)

/obj/machinery/dispensary/ex_act(severity)
	switch(severity)
		if(1)
			qdel(src)
			return
		if(2)
			if (prob(50))
				qdel(src)
				return
			if (prob(50))
				SPAWN(0)
					src.set_broken()
					return
				return
			if (prob(50))
				SPAWN(0)
					src.fall()
					return
				return
		if(3)
			if (prob(25))
				SPAWN(0)
					src.set_broken()
					return
				return
			if (prob(25))
				SPAWN(0)
					src.fall()
					return
/obj/machinery/dispensary/proc/fall()

/obj/machinery/dispensary/proc/get_network_reagent_datum()
	if (!src.network)
		return null

	var/list/valid_contents = list()

	// filter for allowed reagents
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

/obj/machinery/dispensary/proc/remove_distant_beaker(force = FALSE)
	// borgs and people with item arms don't insert the beaker into the machine itself
	// but whenever something would happen to the dispenser and the beaker is far it should disappear

	if(src.beaker && (BOUNDS_DIST(src.beaker, src) > 0 || force))
		REMOVE_ATOM_PROPERTY(src.beaker, PROP_ITEM_IN_CHEM_DISPENSER, src)
		src.beaker = null
		src.UpdateIcon()


// TODO: Add to medbay cargo kit!
/obj/machinery/dispensary/medical
	name = "medical auto-dispensary"
	desc = "An ID-selective dispenser for medical chemicals."
	icon_state = "medchem"
	req_access = list(access_pharmacy, access_medical_lockers)

	/// Consistent medical dispensed type list, can be relied on to (re)set the vendor to approved chems, set in `New()`
	var/static/list/medical_dispense_type_list
	/// Consistent medical refillable type list, can be relied on to (re)set the vendor to approved chems, set in `New()`
	var/static/list/medical_refill_type_list


/obj/machinery/dispensary/medical/New()
	. = ..()
	src.fill_image = image(src.icon, "medchem-0", -1)
	src.fill_image.plane = PLANE_ABOVE_LIGHTING
	src.UpdateIcon()

	if (!src.medical_dispense_type_list || !length(src.medical_dispense_type_list))
		src.medical_dispense_type_list = list(
			VEND_CHOICE_TABLET = /obj/item/reagent_containers/pill/tablet,
			VEND_CHOICE_PILL = /obj/item/reagent_containers/pill,
			VEND_CHOICE_MINIPATCH = /obj/item/reagent_containers/patch/mini,
			VEND_CHOICE_PATCH = /obj/item/reagent_containers/patch,
			VEND_CHOICE_AMPOULE = /obj/item/reagent_containers/ampoule,
			VEND_CHOICE_PLASTIC_BOTTLE = /obj/item/reagent_containers/glass/bottle/plastic,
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

	src.reagents_allowed = REAGENT.MEDICAL.get_network_allowlist()



// TODO: mechscan fab cost
// TODO: manudrive?
// TODO: Add to medbay cargo kit?
/obj/machinery/medchem_intake
	name = "dispensary supply chute"
	desc = "A small chute designed to send chemical supplies to medbay. An attached monitoring console shows the levels of supplies present."
	icon = 'icons/obj/disposal.dmi'
	icon_state = "chemlink_on"
	density = 1
	anchored = ANCHORED
	flags = parent_type::flags | NOSPLASH

	// real fake computer
	var/datum/light/light
	var/image/screen_image

	///A dummy object in vis_contents so we can use FLICK() to animate the flush overlay
	var/obj/dummy/flush_dummy = null

	/// Our connected fluid port
	var/obj/machinery/fluid_machinery/unary/network

	/// Our connected barrel
	var/obj/reagent_dispensers/chemicalbarrel/barrel

/obj/machinery/medchem_intake/New()
	. = ..()

	src.light = new/datum/light/point
	src.light.set_brightness(0.2)
	src.light.set_color(0.7, 1, 0.7)
	src.light.attach(src)

	src.screen_image = image('icons/obj/disposal.dmi', "chemlink_screen", -1)
	src.screen_image.plane = PLANE_LIGHTING
	src.screen_image.blend_mode = BLEND_ADD
	src.screen_image.layer = LIGHTING_LAYER_BASE
	src.screen_image.color = list(0.33,0.33,0.33, 0.33,0.33,0.33, 0.33,0.33,0.33)
	src.screen_image.alpha = 100
	src.UpdateOverlays(screen_image, "screen_image")

	src.flush_dummy = new()
	src.flush_dummy.icon = src.icon
	src.flush_dummy.layer = src.layer + 1
	src.flush_dummy.mouse_opacity = FALSE
	src.vis_contents += src.flush_dummy

	AddComponent(/datum/component/fluid_pipe_interface, PROC_REF(on_connect), PROC_REF(on_disconnect), null, TRUE)

/obj/machinery/medchem_intake/initialize()
	. = ..()
	src.UpdateIcon()

/obj/machinery/medchem_intake/disposing()
	. = ..()
	QDEL_NULL(src.light)
	QDEL_NULL(src.screen_image)
	src.vis_contents -= src.flush_dummy
	QDEL_NULL(src.flush_dummy)
	src.network = null

/obj/machinery/medchem_intake/power_change()
	if(src.powered())
		status &= ~NOPOWER
		src.UpdateIcon()
	else
		status |= NOPOWER
		SPAWN(rand(0, 15))
			src.UpdateIcon()

/obj/machinery/medchem_intake/update_icon(...)
	. = ..()
	if (status & NOPOWER)
		src.light.disable()
		src.ClearSpecificOverlays(TRUE, "screen_image")
	else
		src.UpdateOverlays(screen_image, "screen_image")
		src.light.enable()

/obj/machinery/medchem_intake/ui_data(mob/user)
	. = ..()
	.["network"] = src.get_network_reagent_datum()

/obj/machinery/medchem_intake/ui_interact(mob/user, datum/tgui/ui)
	ui = tgui_process.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemIntake", capitalize_each_word(src.name))
		ui.open()

// TODO: emag strips filter? Something.
/obj/machinery/medchem_intake/emag_act(mob/user, obj/item/card/emag/E)
	. = ..()

/obj/machinery/medchem_intake/attackby(obj/item/I, mob/user)
	if (istype(I, /obj/item/reagent_containers/glass))
		src.filtered_transfer(I.reagents, user)
		return
	. = ..()

/// Transfer a volume of reagents from a reagent datum into the attached network, with a max volume *. Takes optional `user`.
/obj/machinery/medchem_intake/proc/filtered_transfer(datum/reagents/reagents, max_transfer_volume=100, mob/user=null)
	if (!istype(src.network))
		user?.show_message(SPAN_ALERT("\The [src] is not hooked up to a fluid port!"))
		return

	if (!istype(reagents))
		return

	var/total_transferred = 0
	var/list/network_allowlist = REAGENT.MEDICAL.get_network_allowlist()

	for (var/reagent_id in reagents.reagent_list)
		if (reagent_id in network_allowlist)
			var/transfer_amount = min(reagents.get_reagent_amount(reagent_id), max_transfer_volume)
			total_transferred += transfer_amount
			reagents.trans_to_direct(src.network.reagents, transfer_amount, reagent_id=reagent_id)
			if (total_transferred > max_transfer_volume)
				break

	if (total_transferred > 0)
		user?.visible_message(SPAN_NOTICE("[src] empties some compatible chemicals into \the [src]."))
		playsound(src, 'sound/misc/pourdrink2.ogg', 30)
		FLICK("chemlink_flush", src.flush_dummy)
	else
		user?.show_message(SPAN_NOTICE("Nothing in this beaker is accepted by the machine!"))

/obj/machinery/medchem_intake/proc/on_connect(obj/machinery/medchem_intake/self, obj/machinery/fluid_machinery/unary/node/fluid_port)
	self.network = fluid_port

/obj/machinery/medchem_intake/proc/on_disconnect(obj/machinery/medchem_intake/self, obj/machinery/fluid_machinery/unary/node/fluid_port, turf/new_port_destination)
	self.network = null

/obj/machinery/medchem_intake/process(mult)
	. = ..()
	if (src.status & (NOPOWER|BROKEN))
		return
	if (src.barrel && src.network)
		src.filtered_transfer(src.barrel.reagents)

/obj/machinery/medchem_intake/proc/get_network_reagent_datum()
	if (!src.network)
		return null

	var/list/valid_contents = list()

	// filter for allowed reagents
	for (var/reagent_index in src.network.reagents.reagent_list)
		var/datum/reagent/R = src.network.reagents.reagent_list[reagent_index]
		if (R.id in REAGENT.MEDICAL.get_network_allowlist())
			valid_contents[reagent_index] = R

	// hack together a reagent holder that the global proc can process
	var/datum/reagents/temp_holder = new(src.network.reagents.maximum_volume)
	temp_holder.total_volume = src.network.reagents.total_volume
	temp_holder.total_temperature = src.network.reagents.total_temperature
	temp_holder.reagent_list = valid_contents
	return global.ui_describe_reagents_datum(temp_holder, "Fluid Network")

/obj/machinery/medchem_intake/proc/try_attach_barrel(obj/reagent_dispensers/chemicalbarrel/new_barrel, mob/user)
	if (src.status & (NOPOWER|BROKEN))
		user?.show_text("[src] seems to be out of order.", "red")
		return

	if (src.barrel == new_barrel)
		user?.show_text("The [barrel.name] is already connected to the [src.name]!", "red")
		return

	if(BOUNDS_DIST(src, user) > 0)
		user?.show_text("The [src.name] is too far away to mess with!", "red")
		return

	if (GET_DIST(new_barrel, src) > 1)
		user?.show_text("The [src.name] is too far away from the [barrel.name] to hook up!", "red")
		return

	src.barrel = new_barrel
	src.barrel.linked_machine = src
	boutput(user, "You hook the [src.barrel] up to the [src.name].")
	RegisterSignal(src.barrel, COMSIG_MOVABLE_MOVED, PROC_REF(remove_barrel))

	var/tube_x = 5 //where the tube connects to the chemmaster (changes with dir)
	var/tube_y = -5
	if(dir == EAST)
		tube_x = 7
		tube_y = 6
	if(dir == WEST)
		tube_x = -8
		tube_y = 0
	var/datum/lineResult/result = drawLineImg(src, barrel, "chemmaster", "chemmaster_end", src.pixel_x + tube_x, src.pixel_y + tube_y, barrel.pixel_x + 6, barrel.pixel_y + 8)
	result.lineImage.pixel_x = -src.pixel_x
	result.lineImage.pixel_y = -src.pixel_y
	if(src.layer > barrel.layer) //this should ensure it renders above both the barrel and chemmaster
		result.lineImage.layer = src.layer + 0.1
	else
		result.lineImage.layer = barrel.layer + 0.1
	src.UpdateOverlays(result.lineImage, "tube")

	global.tgui_process.update_uis(src)
	src.UpdateIcon()

/obj/machinery/medchem_intake/proc/remove_barrel(obj/reagent_dispensers/chemicalbarrel/old_barrel)
	if (old_barrel)
		old_barrel.linked_machine = null
		UnregisterSignal(old_barrel, COMSIG_MOVABLE_MOVED)
	src.barrel = null
	src.UpdateIcon()
	global.tgui_process.update_uis(src)
	src.UpdateOverlays(null, "tube")

/obj/item/electronics/frame/flatpack/medchem_intake
	name = "Dispensary Supply Chute Flatpack Frame"
	desc = "An undeployed dispensary supply chute, looks like it could be deployed by using it in-hand."
	store_type = /obj/machinery/medchem_intake
	viewstat = 2
	secured = 2

#undef VEND_CHOICE_TABLET
#undef VEND_CHOICE_PILL
#undef VEND_CHOICE_MINIPATCH
#undef VEND_CHOICE_PATCH
#undef VEND_CHOICE_AMPOULE
#undef VEND_CHOICE_PLASTIC_BOTTLE
