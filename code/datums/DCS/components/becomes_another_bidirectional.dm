TYPE_INFO(/datum/component/becomes_another_bidirectional)
	initialization_args - list(
		ARG_INFO("other_mode", DATA_INPUT_REF, "The object it becomes")
	)

/datum/component/becomes_another_bidirectional
	dupe_mode = COMPONENT_DUPE_UNIQUE
	can_transfer = TRUE
	var/obj/item/othermode = null


/datum/component/becomes_another_bidirectional/Initialize(/obj/item/becomes_that)
	if(!isitem(src.parent))
		return COMPONENT_INCOMPATIBLE

	if(!isitem(becomes_that))
		return COMPONENT_INCOMPATIBLE

	src.othermode = becomes_that

	src.RegisterSignal(src.parent, COMSIG_SWAP_TO_ITEM, PROC_REF(todo))

	. = ..()
