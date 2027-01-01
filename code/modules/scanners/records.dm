TYPEINFO(/obj/item/device/analyzer/records)
	mats =  list(
		"conductive" = 3,
		"metal" = 3,
		"crystal" = 1,
	)

/obj/item/device/analyzer/records
	name = "\improper RecordTrak"
	desc = "A device used to scan crew members to update the station's records."
	icon_state = "recordtrak-com"
	item_state = "recordtrak"
	flags = TABLEPASS | CONDUCT | EXTRADELAY
	c_flags = ONBELT
	hide_attack = ATTACK_PARTIALLY_HIDDEN

	var/scan_distance = 3

	HELP_MESSAGE_OVERRIDE("Click on a human not wearing a face mask to scan them. This one works from up to 3 tiles away.")


/obj/item/device/analyzer/records/attack(mob/target, mob/user, def_zone, is_special = FALSE, params = null)
	src.scan_target(target, user)

/obj/item/device/analyzer/records/pixelaction(atom/target, params, mob/user, reach)
	if (src.scan_distance && ismob(target) && !ON_COOLDOWN(src, "scan", 2 SECONDS))
		if(!(BOUNDS_DIST(user, target) == 0) && IN_RANGE(user, target, src.scan_distance))
			playsound(src, 'sound/weapons/flash.ogg', 100, TRUE)
			if (src.scan_target(target, user))
				user.visible_message(SPAN_NOTICE("<b>[user]</b> takes a distant photo and records scan of [target]."))

/// returns TRUE if scanning succeeds
/obj/item/device/analyzer/records/proc/scan_target(mob/living/carbon/human/target, mob/user)
	if (!istype(target))
		user?.show_message(SPAN_ALERT("The device displays an error about an \"incompatible target\"."))
		return

	if (!target.face_visible())
		user?.show_message(SPAN_ALERT("The device displays an error, the target's face must be visible."))
		return

	global.animate_scanning(target, "#ef0a0a") // matches scan_secrecord
	user?.show_message(SPAN_NOTICE("You scan in [target]."))
	target?.show_message(SPAN_ALERT("[user] scans you with the RecordTrak!"))

	// General
	var/datum/db_record/personnel/general/general = global.data_core.get_general_record(target.real_name, ensure_record = TRUE)
	var/record_id = general["id"]
	general.update_from_scan(target)

	// Medical
	var/datum/db_record/personnel/medical/medical = global.data_core.get_medical_record(id = record_id, ensure_record = TRUE)
	medical.update_from_scan(target)

	// Security
	var/datum/db_record/personnel/security/security = global.data_core.get_security_record(id = record_id, ensure_record = TRUE)
	security.update_from_scan(target)

	// Bank
	var/datum/db_record/personnel/bank/bank = global.data_core.get_bank_record(id = record_id, ensure_record = TRUE)
	bank.update_from_scan(target)

	return TRUE


/obj/item/device/analyzer/records/prisoner
	name = "\improper Security RecordTrak"
	desc = "A device used to scan in prisoners and update their security records."
	icon_state = "recordtrak"

	scan_distance = 0

	HELP_MESSAGE_OVERRIDE("Click on a human not wearing a face mask to scan them.<br>Use in-hand to change the arrest status set on scan.")

	var/list/datum/contextAction/contexts = list()

	///List of security arrest states that scanners can set
	VAR_PRIVATE/list/modes = list(
		SECURITY::ARREST::STATE::NONE,
		SECURITY::ARREST::STATE::PAROLE,
		SECURITY::ARREST::STATE::INCARCERATED,
		SECURITY::ARREST::STATE::RELEASED,
		SECURITY::ARREST::STATE::SUSPECT,
	)
	///The current setting
	var/mode = SECURITY::ARREST::STATE::NONE
	/// The sechud flag that will be applied when scanning someone
	var/sechud_flag = "None"

/obj/item/device/analyzer/records/prisoner/New()
	var/datum/contextLayout/experimentalcircle/context_menu = new
	context_menu.center = TRUE
	src.contextLayout = context_menu
	..()
	src.rebuild_context_actions()

/obj/item/device/analyzer/records/prisoner/get_desc()
	. = ..()

	. += "<br>Arrest mode: [SPAN_NOTICE("[src.mode]")]"
	if (sechud_flag != initial(src.sechud_flag))
		. += "<br>Active SecHUD Flag: [SPAN_NOTICE("[src.sechud_flag]")]"

/obj/item/device/analyzer/records/prisoner/attack_self(mob/user as mob)
	user.showContextActions(src.contexts, src, src.contextLayout)

/obj/item/device/analyzer/records/prisoner/dropped(var/mob/user)
	. = ..()
	if (src.sechud_flag != initial(src.sechud_flag))
		src.sechud_flag = initial(src.sechud_flag)
		tooltip_rebuild = TRUE
	user.closeContextActions()

/obj/item/device/analyzer/records/prisoner/emag_act(mob/user, obj/item/card/emag/E)
	if (SECURITY::ARREST::STATE::CLOWN in src.modes)
		user?.show_message(SPAN_NOTICE("The comedy circuit is already unlocked!"))
		return
	src.modes |= SECURITY::ARREST::STATE::CLOWN
	src.rebuild_context_actions()
	user?.closeContextActions()
	user?.show_message(SPAN_NOTICE("As you slide \the [E] across \the [src] you swear you hear a brief, honk-like sound."))

/obj/item/device/analyzer/records/prisoner/demag(mob/user)
	if (!(SECURITY::ARREST::STATE::CLOWN in src.modes))
		return
	src.modes -= SECURITY::ARREST::STATE::CLOWN
	if (src.mode == SECURITY::ARREST::STATE::CLOWN)
		src.mode = SECURITY::ARREST::STATE::NONE
		src.tooltip_rebuild = TRUE
	src.rebuild_context_actions()
	user?.closeContextActions()
	user?.show_message("The comedy circuit inside \the [src] gets a real job.")

/obj/item/device/analyzer/records/prisoner/scan_target(mob/living/carbon/human/target, mob/user)
	. = ..()
	if (!.)
		return

	var/datum/db_record/personnel/general/general = global.data_core.get_general_record(target.real_name, ensure_record = TRUE)
	var/record_id = general["id"]

	// Process arrests first as they mutate the security database records...
	var/list/datum/db_record/citation/arrest/arrests = global.data_core.get_open_arrests(target.real_name)
	if (length(arrests))
		var/assignment = "Unknown"
		if (ishuman(user))
			var/mob/living/carbon/human/H = user
			assignment = global.get_id_card(H.wear_id)?.assignment

		for (var/datum/db_record/citation/arrest/arrest as anything in arrests)
			arrest.close(user.name, assignment, "Warrant closed via RecordTrak.")

	// ...then set security fields directly based on our settings
	var/datum/db_record/personnel/security/security = global.data_core.get_security_record(id = record_id, ensure_record = TRUE)
	security["criminal"] = src.mode
	security["sec_flag"] = src.sechud_flag

/// Toggle the SecHUD flag & arrest mode
/obj/item/device/analyzer/records/prisoner/proc/switch_mode(var/mode, set_flag, var/mob/user)
	if (set_flag)
		var/flag = tgui_input_text(user, "Flag:", "Set SecHUD Flag", initial(src.sechud_flag), SECURITY::ARREST::SECHUD_FLAG_MAX_CHARS)
		if (!isnull(flag) && src.sechud_flag != flag)
			src.sechud_flag = flag
			tooltip_rebuild = TRUE
	else if (src.mode != mode)
		src.mode = mode
		tooltip_rebuild = TRUE
		user?.show_message(SPAN_NOTICE("You switch the record mode to [src.mode]"))
	add_fingerprint(user)
	return

/obj/item/device/analyzer/records/prisoner/proc/rebuild_context_actions()
	src.contexts.len = 0
	for(var/actionType in childrentypesof(/datum/contextAction/prisoner_scanner))
		var/datum/contextAction/prisoner_scanner/action = new actionType()
		if (action.mode in src.modes)
			src.contexts += action

//// Prisoner Scanner Context Action
/datum/contextAction/prisoner_scanner
	icon = 'icons/ui/context16x16.dmi'
	close_clicked = TRUE
	close_moved = FALSE
	desc = ""
	icon_state = "wrench"
	var/mode = SECURITY::ARREST::STATE::NONE

	execute(obj/item/device/analyzer/records/prisoner/prisoner_scanner, mob/user)
		if(!istype(prisoner_scanner))
			return
		prisoner_scanner.switch_mode(src.mode, istype(src, /datum/contextAction/prisoner_scanner/set_sechud_flag), user)

	checkRequirements(obj/item/device/analyzer/records/prisoner/prisoner_scanner, mob/user)
		if(!can_act(user) || !in_interact_range(prisoner_scanner, user))
			return FALSE
		return prisoner_scanner in user

	// a "mode" that acts as a simple way to set the sechud flag
	set_sechud_flag
		name = "Set Flag"
		icon_state = "flag"
	Paroled
		name = "Paroled"
		icon_state = "paroled"
		mode = SECURITY::ARREST::STATE::PAROLE
	incarcerated
		name = "Incarcerated"
		icon_state = "incarcerated"
		mode = SECURITY::ARREST::STATE::INCARCERATED
	released
		name = "Released"
		icon_state = "released"
		mode = SECURITY::ARREST::STATE::RELEASED
	suspect
		name = "Suspect"
		icon_state = "suspect"
		mode = SECURITY::ARREST::STATE::SUSPECT
	none
		name = "None"
		icon_state = "none"
		mode = SECURITY::ARREST::STATE::NONE

	clown
		name = "Clown"
		icon_state = "clown"
		mode = SECURITY::ARREST::STATE::CLOWN
