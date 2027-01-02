/obj/machinery/fluid_regulator
	name = "fluid regulator"
	desc = "A fancy piece of machinery that attempts to regulate the temperature of an attached fluid network."
	icon = 'icons/obj/fluidpipes/fluid_machines.dmi'
	icon_state = "regulator-off"

	density = TRUE
	anchored = ANCHORED
	power_usage = 10

	deconstruct_flags = DECON_SCREWDRIVER | DECON_WRENCH | DECON_CROWBAR | DECON_WELDER | DECON_WIRECUTTERS | DECON_MULTITOOL

	flags = parent_type::flags | NOSPLASH

	var/target_temperature = T20C
	var/temperature_min = T0C
	var/temperature_max = CHEM::MEDICAL::TEMPERATURE_MAX
	var/affected_volume = 1000

	/// Our connected fluid port
	var/obj/machinery/fluid_machinery/unary/network

	var/active = TRUE
	var/emagged = FALSE

/obj/machinery/fluid_regulator/New()
	. = ..()
	src.AddComponent(/datum/component/fluid_pipe_interface, PROC_REF(on_fluid_pipe_connect), PROC_REF(on_fluid_pipe_disconnect), PROC_REF(on_fluid_pipe_process), TRUE)

/obj/machinery/fluid_regulator/disposing()
	src.network = null
	. = ..()

/obj/machinery/fluid_regulator/attack_hand(mob/user)
	. = ..()

/obj/machinery/fluid_regulator/attackby(obj/item/I, mob/user)
	. = ..()

/obj/machinery/fluid_regulator/update_icon()
	. = ..()
	if (src.status & (NOPOWER|BROKEN) || !src.active)
		src.icon_state = "regulator-off"
		return
	src.icon_state = "regulator-on"

/obj/machinery/fluid_regulator/ui_interact(mob/user, datum/tgui/ui)
	ui = tgui_process.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemRegulator", capitalize_each_word(src.name))
		ui.open()

/obj/machinery/fluid_regulator/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	switch(action)
		if ("toggle")
			src.toggle_active()
			return TRUE
		if ("setTemperature")
			src.set_target_temperature(params["temperature"])
			return TRUE

/obj/machinery/fluid_regulator/ui_data(mob/user)
	. = ..()
	.["active"] = src.active
	.["current"] = src.network?.reagents?.total_temperature
	.["target"] = src.target_temperature
	.["minumum"] = src.temperature_min
	.["maximum"] = src.temperature_max

/obj/machinery/fluid_regulator/ui_status(mob/user, datum/ui_state/state)
	. = ..()
	. = min(.,
	 tgui_access_state.can_use_topic(src, user),
	)

/obj/machinery/fluid_regulator/emag_act(mob/user, obj/item/card/emag/E)
	if (src.emagged)
		user?.show_message(SPAN_NOTICE("The temperature locks on \the [src] are already fried!"))
		return
	user?.show_message(SPAN_NOTICE("You slide \the [E] across \the [src], breaking the temperature locks."))
	logTheThing(LOG_STATION, src, "is emagged by [user] at [log_loc(src)].")
	// switches max range to beaker heater/cooler range
	src.temperature_min = 0
	src.temperature_max = 1000
	src.emagged = TRUE

/obj/machinery/fluid_regulator/demag(mob/user)
	if (!src.emagged)
		return
	logTheThing(LOG_STATION, src, "is DE-magged by [user] at [log_loc(src)].")
	src.temperature_min = initial(src.temperature_min)
	src.temperature_max = initial(src.temperature_max)
	src.emagged = FALSE

	// make sure we're set back in range
	src.target_temperature = clamp(src.target_temperature, src.temperature_min, src.temperature_max)

/obj/machinery/fluid_regulator/has_access_requirements()
	if (src.emagged)
		return FALSE
	. = ..()

// fluid pipe component

/obj/machinery/fluid_regulator/proc/on_fluid_pipe_connect(obj/machinery/fluid_regulator/self, obj/machinery/fluid_machinery/unary/node/fluid_port)
	self.network = fluid_port

/obj/machinery/fluid_regulator/proc/on_fluid_pipe_disconnect(obj/machinery/fluid_regulator/self, obj/machinery/fluid_machinery/unary/node/fluid_port, turf/new_port_destination)
	self.network = null

/obj/machinery/fluid_regulator/proc/on_fluid_pipe_process(obj/machinery/fluid_regulator/self, obj/machinery/fluid_machinery/unary/node/fluid_port, mult)
	if (src.status & (BROKEN | NOPOWER))
		return
	if (!src.network)
		return
	if (!src.active)
		return

	src.network.reagents.temperature_reagents(src.target_temperature, exposed_volume = affected_volume * mult, change_cap = 100, do_reaction=FALSE)

// ui actions

/obj/machinery/fluid_regulator/proc/toggle_active()
	src.active = !src.active
	src.UpdateIcon()

/obj/machinery/fluid_regulator/proc/set_target_temperature(new_temp)
	src.target_temperature = clamp(new_temp, src.temperature_min, src.temperature_max)

/obj/machinery/fluid_regulator/medical
	name = "medical fluid regulator"
	req_access = list(access_pharmacy, access_medical_director)

/obj/item/electronics/frame/flatpack/fluid_regulator
	name = "Fluid Regulator Flatpack Frame"
	desc = "An undeployed fluid regulator frame, looks like it could be deployed by using it in-hand. Fluid intake port not included!"
	store_type = /obj/machinery/fluid_regulator
	viewstat = 2
	secured = 2
