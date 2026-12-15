/obj/machinery/macrofab/syndicate
	name = "Pod Fabricator"
	desc = "A sophisticated machine that fabricates vehicles from a nearby reserve of supplies."
	createdObject = /obj/machinery/vehicle/miniputt/syndiputt
	itemName = "Syndicate pod"
	sound_volume = 15

/obj/machinery/macrofab/syndicate/attack_hand(mob/user)
	if (!istrainedsyndie(user))
		boutput(user, SPAN_ALERT("This machine's design makes no sense to you, you can't figure out how to use it!"))
		return

	. = ..()





/obj/machinery/vending/syndicate_teleporter
	name = "TeleVend"
	desc = "An ID-selective dispenser for Syndicate teleporter remotes."
	icon_state = "standard"
	req_access = list(access_syndicate_shuttle)
	acceptcard = FALSE
	pay = FALSE

/obj/machinery/vending/syndicate_teleporter/create_products(restocked)
	. = ..()
	product_list += new /datum/data/vending_product(/obj/item/remote/syndicate_teleporter, 1, infinite = TRUE)


/obj/machinery/vending/syndicate_injectors
	name = "Subcutanea Plus"
	desc = "An ID-selective dispenser for specialist autoinjectors."
	icon_state = "med"
	icon_panel = "standard-panel"
	icon_deny = "med-deny"
	req_access = list(access_medical_lockers)
	acceptcard = 0
	light_r = 1
	light_g = 0.88
	light_b = 0.88

/obj/machinery/vending/syndicate_injectors/create_products(restocked)
	. = ..()
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/epinephrine, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/salbutamol, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/salicylic_acid, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/acetylsalicylic_acid, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/saline, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/atropine, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/pentetic, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/charcoal, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/mannitol, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/cardiac, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/bloodloss, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/lifesupport, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/juggernaut, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/high_capacity/donk_injector, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/bloodbak, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/qwikheal, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/painstop, 20)
	product_list += new /datum/data/vending_product(/obj/item/reagent_containers/emergency_injector/bringbak, 20)





// These layer under catwalks. Silly but pretty.
/obj/cable/under_mesh
#ifndef IN_MAP_EDITOR
	plane = PLANE_FLOOR
	layer = CATWALK_LAYER - 0.001
#endif


/turf/unsimulated/floor/plating/with_grille
	icon = 'icons/turf/floors.dmi'
#ifdef IN_MAP_EDITOR
	icon_state = "plating_grille"
#else
	icon_state = "plating_jen"
#endif

/turf/unsimulated/floor/plating/with_grille/New()
	. = ..()

	if (!(locate(/obj/mesh/catwalk/base) in src))
		new /obj/mesh/catwalk/base(src)


/obj/mesh/catwalk/base
	name = "floor mesh"
	icon = 'icons/obj/catwalk_base.dmi'
	icon_state_prefix = "S"
	icon_state = "S-15"

/obj/mesh/catwalk/base/update_icon()
	if (src.ruined)
		return

	var/typeinfo/obj/mesh/typeinfo = src.get_typeinfo()
	var/connectdir = 0
	for (var/dir in global.cardinal)
		var/turf/T = get_step(src, dir)
		for (var/i in 1 to length(typeinfo.connects_to_obj))
			var/atom/movable/AM = locate(typeinfo.connects_to_obj[i]) in T
			if (AM?.anchored)
				connectdir |= dir
				break

	var/ordir = null
	for (var/i = 1 to 4)
		ordir = global.ordinal[i]
		if ((ordir & connectdir) != ordir)
			continue
		var/turf/OT = get_step(src, ordir)
		for (var/j in 1 to length(typeinfo.connects_to_obj))
			var/atom/movable/AM = locate(typeinfo.connects_to_obj[j]) in OT
			if (AM?.anchored)
				connectdir |= 8 << i
				break

	src.icon_state = "[src.icon_state_prefix]-[connectdir]"





//------------ Areas ------------//
ABSTRACT_TYPE(/area/braeriach)
/area/braeriach
