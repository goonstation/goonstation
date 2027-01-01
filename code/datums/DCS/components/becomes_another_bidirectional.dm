TYPEINFO(/datum/component/becomes_another_bidirectional)
	initialization_args = list(
		ARG_INFO("becomes_that", DATA_INPUT_REF, "The item it becomes"),
		ARG_INFO("transform_sound", DATA_INPUT_TEXT, "sound the item makes when transforming (optional)", null),
	)

/datum/component/becomes_another_bidirectional
	dupe_mode = COMPONENT_DUPE_UNIQUE
	can_transfer = TRUE
	var/obj/item/othermode = null
	var/transform_sound = null
	var/is_transfering = FALSE //! a "lock" to prevent mid transfer deletion of the othermode

/datum/component/becomes_another_bidirectional/Initialize(obj/item/becomes_that, transform_sound)
	. = ..()

	if(!isitem(src.parent))
		return COMPONENT_INCOMPATIBLE

	if(!isitem(becomes_that))
		return COMPONENT_INCOMPATIBLE

	// infinte loop prevention
	if(becomes_that.GetComponent(/datum/component/becomes_another_bidirectional))
		return COMPONENT_INCOMPATIBLE

	src.othermode = becomes_that
	src.transform_sound = transform_sound

/datum/component/becomes_another_bidirectional/RegisterWithParent()
	. = ..()
	src.RegisterSignal(src.parent, COMSIG_SWAP_TO_ITEM, PROC_REF(swap))

/datum/component/becomes_another_bidirectional/UnregisterFromParent()
	. = ..()
	src.UnregisterSignal(src.parent, COMSIG_SWAP_TO_ITEM)

/datum/component/becomes_another_bidirectional/PreTransfer()
	src.is_transfering = TRUE
	src.othermode = src.parent

/datum/component/becomes_another_bidirectional/PostTransfer()
	src.is_transfering = FALSE

	if(!isnull(src.transform_sound))
		playsound(src.parent, src.transform_sound, 20, 1)

/datum/component/becomes_another_bidirectional/disposing()
	if(src.is_transfering)
		QDEL_NULL(src.othermode)
	. = ..()

/datum/component/becomes_another_bidirectional/proc/swap(datum/source, mob/user)
	var/obj/item/current_held = src.parent

	if(ON_COOLDOWN(current_held, "becomes_another_bidirectional", 0.1 SECONDS))
		return

	if(QDELETED(src) || QDELETED(src.othermode) || !ismob(user))
		return

	current_held.forensic_holder.copy_to(src.othermode.forensic_holder)

	if(current_held.material)
		src.othermode.setMaterial(current_held.material)

	user.u_equip(current_held)
	user.put_in_hand_or_drop(src.othermode)

	src.parent.TransferComponents(src.othermode)
