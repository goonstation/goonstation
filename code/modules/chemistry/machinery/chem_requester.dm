var/list/datum/chem_request/chem_requests = list()

/datum/chem_request
	var/requester_name = ""
	var/reagent_id = ""
	var/reagent_name = ""
	var/reagent_color = null
	var/note = ""
	var/volume = 5
	var/area_name = "Somewhere"
	var/state = CHEM::REQUEST::STATE::PENDING
	var/address = null //! Address to a PDA that will be messaged when the request is resolved
	var/medical = FALSE //! Filed via medical auto-dispensary
	var/contributed = 0 //! Amount provided via dispensary chutes
	var/id
	var/static/last_id = 0
	// the tick count this request was placed on
	var/time = 0

	New()
		..()
		src.id = ++last_id

	proc/contribute_volume(amount, mob/user, atom/movable/via)
		if (!(src.state == CHEM::REQUEST::STATE::PENDING))
			return
		src.contributed += amount
		if (src.medical)
			if (isliving(user))
				for(var/datum/objective/objective in user.mind?.objectives)
					if (istype(objective, /datum/objective/crew/pharmacist/fulfilled_orders))
						var/datum/objective/crew/pharmacist/fulfilled_orders/orders = objective
						orders.total_fulfilled += amount

		if (src.contributed >= src.volume)
			src.set_state(CHEM::REQUEST::STATE::FULFILLED, user, via)

	proc/set_state(new_state, mob/user, atom/movable/via)
		if (src.state == new_state)
			return
		if (src.state == CHEM::REQUEST::STATE::PENDING)
			logTheThing(LOG_STATION, via, "[constructTarget(user)] [new_state] [src.requester_name]'s chemical request for [src.volume] units of [src.reagent_id] at [log_loc(via)]")

			if (src.medical)
				CHEM.MEDICAL.requested_reagents -= src.reagent_id
				for_by_tcl(chem_chute, /obj/machinery/chem_chute)
					chem_chute.UpdateIcon()

		src.state = new_state

		if (src.address)
			var/datum/signal/pdaSignal = get_free_signal()
			pdaSignal.data = list("address_1"=src.address, "command"="text_message", "sender_name"="RESEARCH-MAILBOT",  "sender"="00000000", "message"="Notification: request for [src.volume]u of [src.reagent_name] was [src.state].")
			radio_controller.get_frequency(FREQ_PDA).post_packet_without_source(pdaSignal)

/obj/machinery/computer/chem_requester
	name = "chemical request console"
	icon = 'icons/obj/computer.dmi'
	icon_state = "chemreq"
	deconstruct_flags = DECON_SCREWDRIVER | DECON_CROWBAR | DECON_WELDER | DECON_WIRECUTTERS | DECON_MULTITOOL
	circuit_type = /obj/item/circuitboard/chem_request
	var/datum/chem_request/request = new
	var/obj/item/card/id/card = null
	var/area_name = null

	get_help_message(dist, mob/user)
		return null

	ui_data(mob/user)
		. = list()
		if (src.card)
			.["card"] = list("name" = src.card.registered, "role" = src.card.assignment)
		else
			.["card"] = null
		.["selected_reagent"] = src.request.reagent_name
		.["notes"] = src.request.note
		.["volume"] = src.request.volume
		.["silicon_user"] = issilicon(user) || isAI(user)

	ui_static_data(mob/user)
		. = list()
		var/list/chems = list()
		for (var/id in chem_reactions_by_id)
			var/datum/chemical_reaction/reaction = chem_reactions_by_id[id]
			if (reaction.hidden)
				continue
			//eventual_result overrides the actual result
			var/result = reaction.eventual_result || reaction.result
			if (!result)
				continue
			if (!islist(result))
				result = list(result)
			for (var/result_id in result)
				var/datum/reagent/reagent = reagents_cache[result_id]
				if (reagent && !istype(reagent, /datum/reagent/fooddrink)) //all the cocktails clog the UI
					chems[lowertext(reagent.name)] = reagent.id
		for (var/id in basic_elements)
			var/datum/reagent/reagent = reagents_cache[id]
			chems[lowertext(reagent.name)] = id
		.["chemicals"] = chems
		.["max_volume"] = CHEM::REQUEST::AMOUNT::MAX

	ui_interact(mob/user, datum/tgui/ui)
		ui = tgui_process.try_update_ui(user, src, ui)
		if (!ui)
			ui = new(user, src, "ChemRequester")
			ui.open()

	ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
		. = ..()
		switch (action)
			if ("reset_id")
				src.card = null
				qdel(src.request)
				src.request = new
				. = TRUE
			if ("silicon_login")
				var/mob/living/silicon/silicon = ui.user
				//handle AIeyes
				if (isAIeye(ui.user))
					var/mob/living/intangible/aieye/eye = ui.user
					silicon = eye.mainframe
				if (istype(silicon))
					//handle shells
					if (silicon.mainframe)
						silicon = silicon.mainframe
					src.card = silicon.botcard
				. = TRUE
			if ("set_reagent")
				src.request.reagent_name = params["reagent_name"]
				src.request.reagent_id = params["reagent_id"]
				var/datum/reagent/reagent = reagents_cache[params["reagent_id"]]
				if (reagent)
					src.request.reagent_color = list(reagent.fluid_r, reagent.fluid_g, reagent.fluid_b)
				. = TRUE
			if ("set_notes")
				src.request.note = strip_html(copytext(params["notes"], 1, 66))
			if ("set_volume")
				src.request.volume = clamp(params["volume"], 1, CHEM::REQUEST::AMOUNT::MAX)
				. = TRUE
			if ("submit")
				src.request.area_name = src.area_name || (get_area(src))?.name || src.request.area_name
				src.request.requester_name = src.card.registered + " ([src.card.assignment])"
				src.request.time = ticker.round_elapsed_ticks
				//byond jank, lists are only associative if they aren't int indexed
				chem_requests["[src.request.id]"] = src.request
				logTheThing(LOG_STATION, src, "[constructTarget(ui.user)] placed a chemical request for [src.request.volume] units of [src.request.reagent_id] using [src.request.requester_name]'s ID at [log_loc(src)], notes: \"[src.request.note]\"")
				boutput(ui.user, SPAN_NOTICE("Request for [src.request.volume] units of [src.request.reagent_id] sent to all Chemical Request Displays. Research will process your order as soon as possible."))
				var/datum/signal/pdaSignal = get_free_signal()
				pdaSignal.data = list("address_1"="00000000", "command"="text_message", "sender_name"="RESEARCH-MAILBOT",  "group"=list(MGD_RESEARCH, MGT_PHARMACY, MGA_CHEMREQUEST), "sender"="00000000", "message"="Notification: new chemical request received. [src.request.volume]u of [src.request.reagent_name] requested by [src.request.requester_name].")
				radio_controller.get_frequency(FREQ_PDA).post_packet_without_source(pdaSignal)
				src.request = new
				. = TRUE

	attackby(var/obj/item/I, mob/user)
		var/obj/item/card/id/id_card = get_id_card(I)
		if (istype(id_card))
			boutput(user, SPAN_NOTICE("You swipe the ID card."))
			src.card = id_card
			tgui_process.try_update_ui(user, src)
		else
			..()

	science
		area_name = "Science"

	medical
		area_name = "Medbay"

/obj/machinery/computer/chem_request_receiver
	name = "chemical request display"
	icon = 'icons/obj/computer.dmi'
	icon_state = "chemreq"
	req_access = list(access_chemistry)
	object_flags = CAN_REPROGRAM_ACCESS
	deconstruct_flags = DECON_SCREWDRIVER | DECON_CROWBAR | DECON_WELDER | DECON_WIRECUTTERS | DECON_MULTITOOL
	circuit_type = /obj/item/circuitboard/chem_request_receiver

	get_help_message(dist, mob/user)
		return null

	proc/get_age(var/datum/chem_request/request)
		var/delta = ticker.round_elapsed_ticks - request.time
		if (delta < 1 MINUTE)
			return "[round(delta / (1 SECOND))]s"
		else
			return "[round(delta / (1 MINUTE))]m"

	ui_interact(mob/user, datum/tgui/ui)
		ui = tgui_process.try_update_ui(user, src, ui)
		if (!ui)
			ui = new(user, src, "ChemRequestReceiver")
			ui.open()

	ui_data(mob/user)
		var/list/requests = list()
		for (var/request_id in chem_requests)
			var/datum/chem_request/request = chem_requests[request_id]
			requests += list(list(
				"id" = request_id,
				"name" = request.requester_name,
				"reagent_name" = request.reagent_name,
				"volume" = request.volume,
				"reagent_color" = request.reagent_color,
				"notes" = copytext(request.note, 1, 80),
				"area" = request.area_name,
				"state" = request.state,
				"age" = src.get_age(request),
			))
		return list(
			"requests" = requests,
			"allowed" = src.allowed(user)
			)

	ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
		. = ..()
		var/datum/chem_request/request = chem_requests["[params["id"]]"]
		switch (action)
			if ("deny")
				if (request)
					request.set_state(CHEM::REQUEST::STATE::DENIED, ui.user, src)
				. = TRUE
			if ("fulfil")
				if (request)
					request.set_state(CHEM::REQUEST::STATE::FULFILLED, ui.user, src)
				. = TRUE
