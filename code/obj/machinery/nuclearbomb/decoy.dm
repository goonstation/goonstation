/obj/bomb_decoy
	name = "nuclear bomb"
	desc = ""
	icon = 'icons/obj/nuclearbomb.dmi'
	icon_state = "nuclearbomb"
	density = TRUE
	anchored = UNANCHORED
	_health = 10
	/// A weakref pointing to the nuclear bomb that this decoy is imitating.
	var/datum/weakref/our_bomb = null
	/// The range at which non-operatives recognise this balloon as a decoy.
	var/recognizable_range = 2
	/// If set to TRUE, this decoy will always fool examiners, including trained Syndicate operatives.
	var/extremely_convincing = FALSE

/obj/bomb_decoy/New()
	#ifdef XMAS
	src.icon_state = "nuke_gift[rand(1, 2)]"
	#endif

	src.UpdateOverlays(image(src.icon, "nblight1"), "light")
	src.maptext_x = -16
	src.maptext_y = 4
	src.maptext_width = 64

	var/list/obj/machinery/nuclearbomb/bombs = global.by_type[/obj/machinery/nuclearbomb]
	if (length(bombs))
		src.our_bomb = global.get_weakref(pick(bombs))

	START_TRACKING
	. = ..()

/obj/bomb_decoy/disposing()
	STOP_TRACKING
	. = ..()

/obj/bomb_decoy/get_desc(dist, mob/user)
	var/obj/machinery/nuclearbomb/bomb = src.our_bomb?.deref()
	var/user_can_recognize = !src.extremely_convincing && (istrainedsyndie(user) || (dist <= src.recognizable_range))

	if (isnull(bomb) || user_can_recognize)
		return "<br>An extremely powerful balloon capable of deceiving the whole station."
	else
		return list("<br>" + bomb.desc, " " + bomb.base_desc())

/obj/bomb_decoy/attackby(obj/item/W, mob/user)
	. = ..()

	if (iswrenchingtool(W))
		src.anchored = !src.anchored
		boutput(user, SPAN_NOTICE("[src] is now [src.anchored ? "anchored" : "unanchored"]."))
		return

	user.lastattacked = global.get_weakref(src)
	playsound(src.loc, 'sound/impact_sounds/Slimy_Hit_1.ogg', 100, 1)
	global.attack_particle(user, src)
	src._health -= W.force
	src.checkhealth()

/obj/bomb_decoy/proc/is_linked_to_bomb(obj/machinery/nuclearbomb/bomb)
	var/obj/machinery/nuclearbomb/linked_bomb = src.our_bomb?.deref()

	if (isnull(linked_bomb))
		src.our_bomb = global.get_weakref(bomb)
		return TRUE

	if (linked_bomb == bomb)
		return TRUE

	return FALSE

/obj/bomb_decoy/proc/checkhealth()
	if (src._health > 0)
		return

	src.visible_message(SPAN_ALERT("<b>[src] pops!</b>"))
	playsound(src.loc, 'sound/impact_sounds/Slimy_Splat_1.ogg', 100, 1)
	var/obj/decal/cleanable/balloon/decal = global.make_cleanable(/obj/decal/cleanable/balloon, src.loc)
	decal.icon_state = "balloon_green_pop"
	qdel(src)
