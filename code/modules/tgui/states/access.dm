/**
 * tgui state: tgui_access_state
 *
 * If a user has access to the machine, allow interacton.
 * Otherwise, only let it update.
 */


var/global/datum/ui_state/tgui_access_state/tgui_access_state = new /datum/ui_state/tgui_access_state

/datum/ui_state/tgui_access_state/can_use_topic(src_object, mob/user)
	. = user.default_can_use_topic(src_object)

	if (isobj(src_object))
		var/obj/O = src_object
		if (length(O.req_access))
			if (O.allowed(user))
				. = min(., UI_INTERACTIVE)
			else
				. = min(., UI_UPDATE)

