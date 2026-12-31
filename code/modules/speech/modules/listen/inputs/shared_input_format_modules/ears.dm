/datum/shared_input_format_module/ai_ears
	id = LISTEN_INPUT_EARS_AI

/datum/shared_input_format_module/ai_ears/process(datum/say_message/message)
	. = message

	// Restrict this behaviour to radio messages.
	if (!(message.relay_flags & SAY_RELAY_RADIO))
		return

	message.format_speaker_prefix += "<a href='byond://?src=\ref[src];action=track;heard_name=[message.speaker_to_display]'>"
	message.format_verb_prefix = " ([message.rank_ident])</a>" + message.format_verb_prefix

// I dislike implementing AI tracking here, however the alternative, performing the above formatting per listener and using `/mob/living/silicon/Topic` would incur a performance cost.
/datum/shared_input_format_module/ai_ears/Topic(href, href_list)
	if (usr.stat)
		return

	var/mob/living/silicon/A
	if (isAIeye(usr))
		var/mob/living/intangible/aieye/eye = usr
		A = eye.mainframe
	else
		A = usr

	if (!issilicon(A))
		return

	if ((href_list["action"] == "track") && href_list["heard_name"])
		A.ai_name_track(href_list["heard_name"])
