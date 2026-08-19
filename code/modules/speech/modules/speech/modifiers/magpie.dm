/datum/speech_module/modifier/magpie
	id = SPEECH_MODIFIER_MAGPIE

/datum/speech_module/modifier/magpie/process(datum/say_message/message)
	. = message
	var/obj/npc/trader/salvager/magpie = message.speaker
	if (!istype(magpie))
		return

	magpie.UpdateOverlays(image('icons/obj/computer_screens.dmi', magpie.loc, "magpie_face_[rand(1,3)]", pixel_x=6), "face")
	if(!ON_COOLDOWN(magpie, "squawk", 15 SECONDS))
		SPAWN(rand(5 SECONDS, 8 SECONDS))
			magpie.UpdateOverlays(image('icons/obj/computer_screens.dmi', magpie.loc, "magpie_face_0", pixel_x=6), "face")
