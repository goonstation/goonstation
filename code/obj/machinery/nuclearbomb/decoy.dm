/obj/bomb_decoy
	name = "nuclear bomb"
	desc = ""
	icon = 'icons/obj/nuclearbomb.dmi'
	icon_state = "nuclearbomb"
	density = 1
	anchored = UNANCHORED
	_health = 10
	var/datum/weakref/our_bomb = null
	var/recognizable_range = 2 //! people this far away and closer will see that this is a balloon in the description
	var/extremely_convincing = FALSE //! set to true to fool everyone in description, includidng nukies (using it will give it away still)

	New()
		..()
		#ifdef XMAS
		icon_state = "nuke_gift[rand(1,2)]"
		#endif
		START_TRACKING
		src.UpdateOverlays(image(src.icon, "nblight1"), "light")
		src.maptext_x = -16
		src.maptext_y = 4
		src.maptext_width = 64
		if(length(by_type[/obj/machinery/nuclearbomb]))
			src.our_bomb = get_weakref(pick(by_type[/obj/machinery/nuclearbomb]))

	proc/is_linked_to_bomb(obj/machinery/nuclearbomb/bomb)
		if(isnull(src.our_bomb?.deref()))
			src.our_bomb = get_weakref(bomb)
			return TRUE
		if(src.our_bomb.deref() == bomb)
			return TRUE
		return FALSE

	get_desc(dist, mob/user)
		var/can_user_recognize = !extremely_convincing && (istrainedsyndie(user) || dist <= src.recognizable_range)
		if(isnull(src.our_bomb?.deref()) || can_user_recognize)
			. = "<br>An extremely powerful balloon capable of deceiving the whole station."
		else
			var/obj/machinery/nuclearbomb/bomb = src.our_bomb.deref()
			. = list("<br>" + bomb.desc, " " + bomb.base_desc())

	disposing()
		STOP_TRACKING
		..()

	proc/checkhealth()
		if (src._health <= 0)
			src.visible_message(SPAN_ALERT("<b>[src] pops!</b>"))
			playsound(src.loc, 'sound/impact_sounds/Slimy_Splat_1.ogg', 100, 1)
			var/obj/decal/cleanable/balloon/decal = make_cleanable(/obj/decal/cleanable/balloon,src.loc)
			decal.icon_state = "balloon_green_pop"
			qdel(src)

	attackby(var/obj/item/W, mob/user)
		..()
		if(iswrenchingtool(W))
			src.anchored = !src.anchored
			boutput(user, SPAN_NOTICE("[src] is now [src.anchored ? "anchored" : "unanchored"]."))
			return
		user.lastattacked = get_weakref(src)
		playsound(src.loc, 'sound/impact_sounds/Slimy_Hit_1.ogg', 100, 1)
		src._health -= W.force
		checkhealth()
