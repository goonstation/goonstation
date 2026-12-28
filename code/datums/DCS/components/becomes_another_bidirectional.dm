TYPEINFO(/datum/component/becomes_another_bidirectional)
	initialization_args = list(
		ARG_INFO("becomes_that", DATA_INPUT_REF, "The object it becomes")
	)

/datum/component/becomes_another_bidirectional
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/obj/item/othermode = null


/datum/component/becomes_another_bidirectional/Initialize(becomes_that)
	. = ..()

	if(!isitem(src.parent))
		return COMPONENT_INCOMPATIBLE

	if(!isitem(becomes_that))
		return COMPONENT_INCOMPATIBLE

	src.othermode = becomes_that

/datum/component/becomes_another_bidirectional/RegisterWithParent()
	. = ..()
	src.RegisterSignal(src.parent, COMSIG_SWAP_TO_ITEM, PROC_REF(swap))

/datum/component/becomes_another_bidirectional/UnregisterFromParent()
	. = ..()
	src.UnregisterSignal(src.parent, COMSIG_SWAP_TO_ITEM)


/datum/component/becomes_another_bidirectional/PreTransfer()
	src.othermode = src.parent
	return

/datum/component/becomes_another_bidirectional/PostTransfer()
	return

/datum/component/becomes_another_bidirectional/proc/swap(datum/source, mob/user)
	if(!ismob(user))
		return

	var/obj/item/current_held = src.parent

	current_held.forensic_holder.copy_to(src.othermode.forensic_holder)

	user.u_equip(current_held)
	user.put_in_hand_or_drop(src.othermode)

	src.parent.TransferComponents(src.othermode)
