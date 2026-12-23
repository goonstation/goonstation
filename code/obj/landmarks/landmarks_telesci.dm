// ------------------------------------------------------------------------------------------
// Contains landmarks relevent to telescience and adventure zones reached through telescience
// ------------------------------------------------------------------------------------------


/* ===== LRT Landmarks ===== */

/obj/landmark/lrt //for use with long range teleporter locations, please add new subtypes of this for new locations and use those
	name = "lrt landmark"
	name_override = LANDMARK_LRT

	New()
		src.data = src.name // store name
		..()

/obj/landmark/lrt/gemv
	name = "Geminorum V"

/obj/landmark/lrt/workshop
	name = "Hidden Workshop"

/obj/landmark/lrt/voiddiner
	name = "Void Diner"

/obj/landmark/lrt/icemoon
	name = "Senex"

/obj/landmark/lrt/icemoon2
	name = "Senex II"

/obj/landmark/lrt/solarium
	name = "Sol"

/obj/landmark/lrt/biodome
	name = "Fatuus"

/obj/landmark/lrt/mars_outpost
	name = "Mars"

/obj/landmark/lrt/io
	name = "Io"

/obj/landmark/lrt/luna_museum
	name = "Luna"

/obj/landmark/lrt/ainley
	name = "Ainley Staff Retreat"

/obj/landmark/lrt/meat_derelict
	name = "Derelict Station"

/obj/landmark/lrt/observatory
	name = "Observatory"

/obj/landmark/lrt/watchfuleye
	name = "Watchful-Eye Sensor"

/obj/landmark/telesci // Allowed turf marker for telesci
	name = LANDMARK_TELESCI
	icon_state = "telesci"

// Misc azone landmarks
/obj/landmark/icemoon_medal
	deleted_on_start = FALSE
	add_to_landmarks = FALSE

	Crossed(atom/movable/AM)
		. = ..()
		var/mob/living/L = AM
		if (istype(L) && !isintangible(L))
			L.unlock_medal("Ice Cold", TRUE)

/obj/landmark/samostrel // Hospital chaser warp landmarks
	name = LANDMARK_SAMOSTREL_WARP
	icon_state = "soviet"
