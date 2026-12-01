/obj/item/shovel
	name = "rusty old shovel"
	desc = "It's seen better days."
	icon = 'icons/obj/items/items.dmi'
	icon_state = "shovel"
	inhand_image_icon = 'icons/mob/inhand/hand_tools.dmi'
	item_state = "shovel"
	w_class = W_CLASS_NORMAL
	c_flags = ONBELT
	tool_flags = TOOL_DIGGING
	force = 15
	hitsound = 'sound/impact_sounds/Metal_Hit_1.ogg'

	New()
		..()
		BLOCK_SETUP(BLOCK_ROD)

/obj/item/shovel/entrenching_tool
	name = "entrenching tool"
	desc = "A portable tool for making holes in the earth and on people's faces in equal measure."
	icon_state = "entrenching_tool"
	item_state = "entrenching_tool"
