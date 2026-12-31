/obj/machinery/chem_chute
	name = "dispensary supply chute"
	desc = "A small chute designed to send chemical supplies to medbay. An attached monitoring console shows the levels of supplies present."
	icon = 'icons/obj/disposal.dmi'
	icon_state = "chemlink_on"
	density = TRUE
	anchored = ANCHORED
	flags = parent_type::flags | NOSPLASH
	power_usage = 20
	deconstruct_flags = DECON_WRENCH | DECON_WELDER | DECON_CROWBAR |  DECON_MULTITOOL

	// real fake computer
	var/datum/light/light
	var/image/screen_image

	///A dummy object in vis_contents so we can use FLICK() to animate the flush overlay
	var/obj/dummy/flush_dummy = null

	/// Our connected fluid port
	var/obj/machinery/fluid_machinery/unary/network

	/// Our connected barrel
	var/obj/reagent_dispensers/chemicalbarrel/barrel

	var/emagged = FALSE

/obj/machinery/chem_chute/New()
	. = ..()
	START_TRACKING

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

	src.AddComponent(/datum/component/fluid_pipe_interface, PROC_REF(on_connect), PROC_REF(on_disconnect), null, TRUE)

/obj/machinery/chem_chute/initialize()
	. = ..()
	src.UpdateIcon()

/obj/machinery/chem_chute/disposing()
	. = ..()
	STOP_TRACKING
	QDEL_NULL(src.light)
	QDEL_NULL(src.screen_image)
	src.vis_contents -= src.flush_dummy
	QDEL_NULL(src.flush_dummy)
	src.network = null

/obj/machinery/chem_chute/power_change()
	if(src.powered())
		REMOVE_FLAG(src.status, NOPOWER)
		src.UpdateIcon()
	else
		ADD_FLAG(src.status, NOPOWER)
		SPAWN(rand(0, 15))
			src.UpdateIcon()

/obj/machinery/chem_chute/update_icon(...)
	. = ..()
	if (HAS_FLAG(src.status, BROKEN))
		src.icon_state = "chemlink-broken"
		src.light.disable()
		src.ClearSpecificOverlays(TRUE, "screen_image", "chemlink_light")
	else if (HAS_FLAG(src.status, NOPOWER))
		src.icon_state = "chemlink_off"
		src.light.disable()
		src.ClearSpecificOverlays(TRUE, "screen_image", "chemlink_light")
	else
		src.icon_state = "chemlink_on"
		src.UpdateOverlays(screen_image, "screen_image")
		src.light.enable()
		if (length(CHEM.MEDICAL.requested_reagents))
			var/image/overlay = image(src.icon, "chemlink_light")
			overlay.color = "#c00"
			overlay.plane = PLANE_SELFILLUM
			src.UpdateOverlays(overlay, "chemlink_light")
		else
			src.ClearSpecificOverlays("chemlink_light")

/obj/machinery/chem_chute/ui_data(mob/user)
	. = ..()
	.["network"] = src.get_network_reagent_datum()
	.["req_reagents"] = CHEM.MEDICAL.requested_reagents

/obj/machinery/chem_chute/ui_static_data(mob/user)
	. = list()
	.["chem_library"] = list()
	for (var/reagent_id in CHEM.MEDICAL.get_network_allowlist())
		var/datum/reagent/R = global.reagents_cache[reagent_id]
		if (R)
			.["chem_library"] += list(
				"[R.name]" = "[R.description]",
			)

/obj/machinery/chem_chute/ui_interact(mob/user, datum/tgui/ui)
	ui = tgui_process.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemChute", capitalize_each_word(src.name))
		ui.open()

/obj/machinery/chem_chute/emag_act(mob/user, obj/item/card/emag/E)
	if (src.emagged)
		user?.show_message(SPAN_NOTICE("The safety locks on \the [src] are already broken."))
		return
	user?.show_message(SPAN_NOTICE("You slide \the [E] across \the [src], breaking the safety locks."))
	logTheThing(LOG_STATION, src, "is emagged by [user] at [log_loc(src)].")
	src.emagged = TRUE

/obj/machinery/chem_chute/demag(mob/user)
	if (!src.emagged)
		return
	logTheThing(LOG_STATION, src, "is DE-magged by [user] at [log_loc(src)].")
	src.emagged = FALSE

/obj/machinery/chem_chute/attackby(obj/item/I, mob/user)
	if (istype(I, /obj/item/reagent_containers/glass))
		user.lastattacked = get_weakref(src)
		src.filtered_transfer(I.reagents, user=user)
		return
	. = ..()

/// Transfer a volume of reagents from a reagent datum into the attached network, with a max volume *. Takes optional `user`.
/obj/machinery/chem_chute/proc/filtered_transfer(datum/reagents/reagents, max_transfer_volume=100, mob/user=null)
	if (!istype(src.network))
		user?.show_message(SPAN_ALERT("\The [src] is not hooked up to a fluid port!"))
		return

	if (!istype(reagents))
		return

	if (!src.emagged) // emag disables medical safety features
		if (reagents.total_temperature > CHEM::MEDICAL::TEMPERATURE_MAX)
			user?.show_message(SPAN_ALERT("The chemicals are rejected for being too hot!"))
			playsound(src, 'sound/machines/buzz-two.ogg', 30)
			return

		if (reagents.total_temperature < T0C)
			user?.show_message(SPAN_ALERT("The chemicals are rejected for being too cold!"))
			playsound(src, 'sound/machines/buzz-two.ogg', 30)
			return

	var/total_transferred = 0
	var/fulfilled_request = FALSE
	var/list/network_allowlist = CHEM.MEDICAL.get_network_allowlist()

	for (var/reagent_id in reagents.reagent_list)
		if (src.emagged || (reagent_id in network_allowlist)) // emag disables medical safety features
			var/transfer_amount = min(reagents.get_reagent_amount(reagent_id), max_transfer_volume-total_transferred)
			total_transferred += transfer_amount
			reagents.trans_to_direct(src.network.reagents, transfer_amount, reagent_id=reagent_id)

			for (var/request_id in global.chem_requests)
				var/datum/chem_request/existing_request = global.chem_requests[request_id]
				if (existing_request.medical && existing_request.state == CHEM::REQUEST::STATE::PENDING && existing_request.reagent_id == reagent_id)
					fulfilled_request = TRUE
					existing_request.contribute_volume(transfer_amount, user, src)

			if (total_transferred > max_transfer_volume)
				break

	if (total_transferred > 0)
		if (fulfilled_request)
			playsound(src, 'sound/machines/ding.ogg', 30)
			src.UpdateIcon() // potentially clear request light
		else
			playsound(src, 'sound/machines/disposalflush.ogg', 30)
		FLICK("chemlink_flush", src.flush_dummy)
	else
		user?.show_message(SPAN_NOTICE("Nothing in this beaker is accepted by the machine!"))

/obj/machinery/chem_chute/proc/on_connect(obj/machinery/chem_chute/self, obj/machinery/fluid_machinery/unary/node/fluid_port)
	self.network = fluid_port

/obj/machinery/chem_chute/proc/on_disconnect(obj/machinery/chem_chute/self, obj/machinery/fluid_machinery/unary/node/fluid_port, turf/new_port_destination)
	self.network = null

/obj/machinery/chem_chute/process(mult)
	. = ..()
	if (HAS_ANY_FLAGS(src.status, BROKEN | NOPOWER))
		return
	if (src.barrel && src.network)
		src.filtered_transfer(src.barrel.reagents)

/obj/machinery/chem_chute/proc/get_network_reagent_datum()
	if (!src.network)
		return null

	var/list/valid_contents = list()

	// actual reagents first
	for (var/reagent_index in src.network.reagents.reagent_list)
		var/datum/reagent/R = src.network.reagents.reagent_list[reagent_index]
		if (R.id in CHEM.MEDICAL.get_network_allowlist())
			valid_contents[reagent_index] = R

	// then empty ones
	for (var/reagent_id in CHEM.MEDICAL.get_network_allowlist())
		if (isnull(valid_contents[reagent_id]))
			valid_contents[reagent_id] = reagents_cache[reagent_id]

	// hack together a reagent holder that the global proc can process
	var/datum/reagents/temp_holder = new(maximum=src.network.reagents.maximum_volume)
	temp_holder.total_volume = src.network.reagents.total_volume
	temp_holder.total_temperature = src.network.reagents.total_temperature
	temp_holder.reagent_list = valid_contents
	return global.ui_describe_reagents_datum(temp_holder, "Fluid Network")

/obj/machinery/chem_chute/proc/try_attach_barrel(obj/reagent_dispensers/chemicalbarrel/new_barrel, mob/user)
	if (HAS_ANY_FLAGS(src.status, BROKEN | NOPOWER))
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
	boutput(user, "You hook \the [src.barrel] up to the [src.name].")
	src.RegisterSignal(src.barrel, COMSIG_MOVABLE_MOVED, PROC_REF(remove_barrel))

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

/obj/machinery/chem_chute/proc/remove_barrel(obj/reagent_dispensers/chemicalbarrel/old_barrel)
	if (old_barrel)
		old_barrel.linked_machine = null
		src.UnregisterSignal(old_barrel, COMSIG_MOVABLE_MOVED)
	src.barrel = null
	src.UpdateIcon()
	global.tgui_process.update_uis(src)
	src.UpdateOverlays(null, "tube")

/obj/item/electronics/frame/flatpack/chem_chute
	name = "Dispensary Supply Chute Flatpack Frame"
	desc = "An undeployed dispensary supply chute, looks like it could be deployed by using it in-hand. Fluid intake port not included!"
	store_type = /obj/machinery/chem_chute
	viewstat = 2
	secured = 2
