#define PLAYERS_PER_UPLINK_POINT 20

/obj/item/uplink/syndicate/commander
	name = "nuclear commander uplink"
	desc = "A nifty device used by the commander to order powerful equipment for their team."
	icon = 'icons/obj/items/device.dmi'
	icon_state = "uplink_commander"
	flags = TABLEPASS | CONDUCT
	c_flags = ONBELT
	w_class = W_CLASS_SMALL
	item_state = "uplink_commander"
	throw_speed = 4
	throw_range = 20
	uses = 2
	can_selfdestruct = FALSE
	purchase_flags = UPLINK_NUKE_COMMANDER
#ifdef BONUS_POINTS
	points = 9999
#endif

	New()
		. = ..()
		var/num_players
		for(var/client/C in clients)
			var/mob/client_mob = C.mob
			if (!istype(client_mob))
				continue
			num_players++
		src.uses = max(2, floor(num_players / PLAYERS_PER_UPLINK_POINT))
#ifdef BONUS_POINTS
		src.uses = 9999
#endif

	attackby(obj/item/W, mob/user, params) // Commander tokens =/= TC, don't let people CCU for more commander tokens.
		if (istype(W, /obj/item/uplink_telecrystal))
			playsound(src, 'sound/machines/buzz-two.ogg', 50, 1)
			boutput(user, SPAN_ALERT("\The [src] cannot receive additional credits!"))
		return


	ui_static_data(mob/user)
		. = ..()
		.["currency_name"] = "Commander Credit"

#undef PLAYERS_PER_UPLINK_POINT
