TYPEINFO(/datum/component/becomes_another_bidirectional)
	initialization_args = list(
		ARG_INFO("becomes_that", DATA_INPUT_REF, "The item it becomes")
	)

/datum/component/becomes_another_bidirectional
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/obj/item/othermode = null
	can_transfer = TRUE
	var/is_transfering = FALSE //! a "lock" to prevent mid transfer deletion of the othermode

/datum/component/becomes_another_bidirectional/Initialize(obj/item/becomes_that)
	. = ..()

	if(!isitem(src.parent))
		return COMPONENT_INCOMPATIBLE

	if(!isitem(becomes_that))
		return COMPONENT_INCOMPATIBLE

	// infinte loop prevention
	if(becomes_that.GetComponent(/datum/component/becomes_another_bidirectional))
		return COMPONENT_INCOMPATIBLE

	src.othermode = becomes_that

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


/datum/component/becomes_another_bidirectional/disposing()
	if(src.is_transfering)
		QDEL_NULL(src.othermode)
	. = ..()


/datum/component/becomes_another_bidirectional/proc/swap(datum/source, mob/user)
	if(QDELETED(src) || QDELETED(src.othermode) || !ismob(user))
		return

	var/obj/item/current_held = src.parent

	current_held.forensic_holder.copy_to(src.othermode.forensic_holder)

	if(current_held.material)
		src.othermode.setMaterial(current_held.material)

	user.u_equip(current_held)
	user.put_in_hand_or_drop(src.othermode)

	src.parent.TransferComponents(src.othermode)
