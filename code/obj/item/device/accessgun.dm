#define ACCESSGUN_MODE_ALL 0
#define ACCESSGUN_MODE_ANY 1

TYPEINFO(/obj/item/device/accessgun)
	mats = list("crystal" = 5,
				"conductive" = 4,
				"metal" = 5)

/obj/item/device/accessgun
	name = "Access Pro"
	desc = "This device can reprogram electronic access requirements. Activate it in-hand to configure."
	icon = 'icons/obj/items/device.dmi'
	icon_state = "accesspro"
	item_state = "accessgun"
	w_class = W_CLASS_SMALL
	rand_pos = 0
	c_flags = ONBELT
	object_flags = parent_type::object_flags | CAN_REPROGRAM_ACCESS
	req_access = list(access_change_ids,access_engineering_chief)

	///Will target door need ALL accesses selected, or ANY of them.
	var/mode = ACCESSGUN_MODE_ANY
	///Currently stored list of accesses that will be set on the target
	var/list/selected_accesses = list()
	var/list/allowed_access_list

	New()
		. = ..()
		src.allowed_access_list = ACCESS.GROUPS.DEPARTMENT.get_all()

	ui_interact(mob/user, datum/tgui/ui)
		ui = tgui_process.try_update_ui(user, src, ui)
		if(!ui)
			ui = new(user, src, "AccessPro", src.name)
			ui.open()

	ui_static_data()
		. = list()

		var/list/civilian_access = list()
		var/list/engineering_access = list()
		var/list/supply_access = list()
		var/list/research_access = list()
		var/list/medical_access = list()
		var/list/security_access = list()
		var/list/maxsec_access = list()
		var/list/command_access = list()

		for(var/A in access_name_lookup)
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.CIVILIAN)
				civilian_access.Add(access_data(A))
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.ENGINEERING)
				engineering_access.Add(access_data(A))
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.SUPPLY)
				supply_access.Add(access_data(A))
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.RESEARCH)
				research_access.Add(access_data(A))
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.MEDICAL)
				medical_access.Add(access_data(A))
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.SECURITY)
				security_access.Add(access_data(A))
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.MAX_SEC)
				maxsec_access.Add(access_data(A))
			if (access_name_lookup[A] in ACCESS.GROUPS.DEPARTMENT.COMMAND)
				command_access.Add(access_data(A))

		.["accesses_by_area"] = list(
			list(name = "Command", color = /datum/job/command::ui_colour, accesses = command_access),
			list(name = "Maximum Security - Cannot be reprogrammed without access", color = TGUI_COLOUR_CRIMSON, accesses = maxsec_access),
			list(name = "Security", color = /datum/job/security::ui_colour, accesses = security_access),
			list(name = "Science", color = /datum/job/research::ui_colour, accesses = research_access),
			list(name = "Medical", color = /datum/job/medical::ui_colour, accesses = medical_access),
			list(name = "Engineering", color = /datum/job/engineering::ui_colour, accesses = engineering_access),
			list(name = "Supply", color = /datum/job/engineering::ui_colour, accesses = supply_access),
			list(name = "Civilian", color = /datum/job/civilian::ui_colour, accesses = civilian_access),
		)

	proc/access_data(var/A)
		. = list(list(
			name = A,
			id = access_name_lookup[A]
		))

	ui_data(mob/user)
		. = list()
		.["selected_accesses"] = src.selected_accesses
		.["mode"] = src.mode

	ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
		. = ..()
		if (.)
			return

		switch(action)
			if("access")
				var/access_type = text2num_safe(params["access"])
				var/access_allowed = text2num_safe(params["allowed"])
				if((access_type in src.allowed_access_list) || (access_type in ACCESS.GROUPS.DEPARTMENT.MAX_SEC))
					if(!access_allowed)
						src.selected_accesses -= access_type
					else
						src.selected_accesses += access_type
			if("change_mode")
				if(src.mode == ACCESSGUN_MODE_ALL)
					src.mode = ACCESSGUN_MODE_ANY
				else if(src.mode == ACCESSGUN_MODE_ANY)
					src.mode = ACCESSGUN_MODE_ALL
		src.UpdateIcon()
		tgui_process.update_uis(src)
		. = TRUE

	attack_self(mob/user as mob)
		ui_interact(user)

	update_icon(...)
		. = ..()
		if (length(src.selected_accesses))
			if(src.mode == ACCESSGUN_MODE_ALL)
				src.UpdateOverlays(image(src.icon, "accessgun_all"), "accessgun_screen")
			else
				src.UpdateOverlays(image(src.icon, "accessgun_any"), "accessgun_screen")
		else
			src.UpdateOverlays(null, "accessgun_screen")

	afterattack(atom/target, mob/user, reach, params)
		..()
		if (!src.selected_accesses || !length(src.selected_accesses))
			playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
			boutput(user, SPAN_NOTICE("You need to configure [src]."))
			return
		if (!isobj(target))
			playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
			boutput(user, SPAN_NOTICE("[src] can't reprogram this."))
			return

		if (!allowed(user))
			playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
			boutput(user, SPAN_NOTICE("Your worn ID fails [src]'s check!"))
			return

		var/obj/O = target
		for(var/access in O.req_access)
			if(access in ACCESS.GROUPS.DEPARTMENT.MAX_SEC)
				var/user_access = user.get_id()?.access
				if(!(length(user_access) && (access in user_access)))
					playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
					boutput(user, SPAN_NOTICE("You must have [get_access_desc(access)] access to reprogram [O]."))
					return
			else if (!(access in src.allowed_access_list))
				playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
				boutput(user, SPAN_NOTICE("[src] doesn't have the access to reprogram [O]."))
				return

		if (is_restricted(O, user))
			playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
			boutput(user, SPAN_NOTICE("[src] can't reprogram this."))
			return

		actions.start(new/datum/action/bar/icon/access_reprog(O,src), user)

	proc/is_restricted(obj/O)
		. = FALSE
		if (!(O.object_flags & CAN_REPROGRAM_ACCESS))
			. = TRUE
			return
		if (istype(O,/obj/machinery/door))
			var/obj/machinery/door/D = O
			if (D.cant_emag || isrestrictedz(D.z))
				. = TRUE

	proc/reprogram(var/obj/O,var/mob/user)
		var/str_contents = jointext(src.selected_accesses, ", ")
		if (mode == ACCESSGUN_MODE_ALL)
			O.set_access_list(list(src.selected_accesses))
		else
			O.set_access_list(src.selected_accesses)
		logTheThing(LOG_STATION, user, "reprograms door access on [constructName(O)] [log_loc(O)] to [str_contents] [mode ? "(AND mode)" : "(OR mode)"]")
		playsound(src, 'sound/machines/reprog.ogg', 70, TRUE)


/datum/action/bar/icon/access_reprog
	duration = 90
	interrupt_flags = INTERRUPT_MOVE | INTERRUPT_ACT | INTERRUPT_STUNNED | INTERRUPT_ACTION
	icon = 'icons/ui/actions.dmi'
	icon_state = "reprog"
	var/obj/O
	var/obj/item/device/accessgun/A
	New(Obj,AccessGun)
		O = Obj
		A = AccessGun
		..()

	onUpdate()
		..()
		if(BOUNDS_DIST(owner, O) > 0 || O == null || owner == null || A == null)
			interrupt(INTERRUPT_ALWAYS)
			return

	onStart()
		..()
		if(BOUNDS_DIST(owner, O) > 0 || O == null || owner == null || A == null)
			interrupt(INTERRUPT_ALWAYS)
			return

	onEnd()
		..()
		if(BOUNDS_DIST(owner, O) > 0 || O == null || owner == null || A == null)
			interrupt(INTERRUPT_ALWAYS)
			return
		if (ismob(owner))
			var/mob/M = owner
			if (!(A in M.equipped_list()))
				interrupt(INTERRUPT_ALWAYS)
				return
		A.reprogram(O,owner)

	onInterrupt()
		if (O && owner)
			boutput(owner, SPAN_ALERT("Access change of [O] interrupted!"))
		..()

/obj/item/device/accessgun/lite
	name = "Access Lite"
	desc = "A device that sets the access requirements of newly constructed airlocks to ones scanned from an existing airlock."
	icon_state = "accesslite"
	req_access = null

	afterattack(obj/target, mob/user, reach, params)
		var/obj/machinery/door/airlock/door_reqs = target
		if (!istype(door_reqs))
			playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
			boutput(user, SPAN_NOTICE("[src] can only reprogram or scan airlocks!"))
			return
		if(target.deconstruct_flags & DECON_BUILT)
			if (length(door_reqs.req_access))
				playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
				boutput(user, SPAN_NOTICE("[src] cannot reprogram [door_reqs.name], access requirements already set."))
				return
			. = ..()
			return
		if(is_restricted(door_reqs))
			playsound(src, 'sound/machines/airlock_deny.ogg', 35, TRUE, 0, 2)
			boutput(user, SPAN_NOTICE("[src] can't scan [door_reqs.name]"))
			return
		selected_accesses = door_reqs.req_access
		boutput(user, SPAN_NOTICE("[src] scans the access requirements of [door_reqs.name]."))
		src.UpdateIcon()

	attackby(obj/item/C, mob/user)
		if (istype(C, /obj/item/card/id))
			return
		. = ..()

	attack_self(mob/user as mob)
		boutput(user, SPAN_NOTICE("You clear the access requirements loaded in the [src]"))
		selected_accesses = null
		icon_state = initial(icon_state)
#undef ACCESSGUN_MODE_ALL
#undef ACCESSGUN_MODE_ANY
