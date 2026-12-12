ABSTRACT_TYPE(/obj/item/clothing/glasses/classifier)
/obj/item/clothing/glasses/classifier
	icon = 'icons/obj/clothing/classifier_glasses.dmi'
	wear_image_icon = 'icons/mob/clothing/classifier_glasses.dmi'
	inhand_image_icon = 'icons/mob/clothing/classifier_glasses.dmi'
	var/datum/component/visual_classifier/classifier
	var/classifier_type

	New()
		. = ..()
		src.RegisterSignal(src, COMSIG_COMPONENT_ADDED, PROC_REF(bind_classifier))
		src.RegisterSignal(src, COMSIG_COMPONENT_REMOVING, PROC_REF(unbind_classifier))
		src.AddComponent(src.classifier_type)

	proc/bind_classifier(datum/source, datum/component/visual_classifier/scanner)
		if (!src.classifier && istype(scanner, src.classifier_type))
			src.classifier = scanner

	proc/unbind_classifier(datum/source, datum/component/scanner)
		if (scanner == src.classifier)
			src.classifier = null

/obj/item/clothing/glasses/classifier/ratscan
	name = "RAT//SCAN janitorial visor"
	desc = "A janitorial visor with a milspec threat display and a dedicated pest-tracking coprocessor. The lenses are synthetic sapphire. The little boxes it draws around mice are pink."
	icon_state = "ratscan"
	item_state = "ratscan"
	classifier_type = /datum/component/visual_classifier/janitorial

/obj/item/clothing/glasses/classifier/waybill
	name = "WAYBILL# cargo visor"
	desc = "Cargo optics that read routing barcodes, share notes between visors, and estimate the value of a crate's contents."
	icon_state = "waybill"
	item_state = "waybill"
	classifier_type = /datum/component/visual_classifier/cargo

/obj/item/clothing/glasses/classifier/banana
	name = "B@NANA slip detection visor"
	desc = "Professional slip detection equipment. The enclosed training manual recommends walking around the highlighted areas. Someone has crossed out that part."
	icon_state = "banana"
	item_state = "banana"
	classifier_type = /datum/component/visual_classifier/clown

/obj/item/clothing/glasses/classifier/redline
	name = "REDLINE recon visor"
	desc = "A Syndicate reconnaissance visor with a low-profile frame and a polarized lens."
	icon_state = "redline"
	item_state = "redline"
	classifier_type = /datum/component/visual_classifier/redline

/atom/movable/screen/classifier_boot
	name = "boot screen"
	icon = 'icons/effects/classifier_boot.dmi'
	screen_loc = "CENTER-2,CENTER:-9"
	plane = PLANE_ABOVE_HUD
	layer = HUD_LAYER_3
	appearance_flags = PIXEL_SCALE | TILE_BOUND
	mouse_opacity = 0
