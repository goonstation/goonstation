/obj/machinery/nuclearbomb/gamemode
	gives_medal = TRUE

/obj/machinery/nuclearbomb/gamemode/New()
	. = ..()

	var/datum/game_mode/nuclear/gamemode = global.ticker?.mode
	if (!istype(gamemode))
		CRASH("Attempted to spawn the gamemode nuclear bomb outside of the Nuclear Emergency gamemode.")

	src.AddElement(/datum/element/ghost_observable)
	src.target_areas = gamemode.target_location_type
	src.target_areas_label = gamemode.concatenated_location_names
	gamemode.the_bomb = src

/obj/machinery/nuclearbomb/gamemode/disposing()
	var/datum/game_mode/nuclear/gamemode = astype(global.ticker?.mode)
	if (gamemode?.the_bomb == src)
		gamemode.the_bomb = null

	. = ..()


/obj/machinery/nuclearbomb/event
	anyone_can_activate = TRUE
	target_areas = list(/area)
	target_areas_label = "anywhere"


/obj/machinery/nuclearbomb/event/micronuke
	name = "micronuke"
	desc = "A moderately powerful bomb capable of levelling most of a room."
	boom_size = 250
	_health = 75
	_max_health = 75
	timer_default = 5 MINUTES
	timer_modifier_disk = 1.5 MINUTES
	p_class = 1

/obj/machinery/nuclearbomb/event/micronuke/New()
	. = ..()
	src.SafeScale(0.75, 0.75)


/obj/machinery/nuclearbomb/event/micronuke/defended/arm(mob/user)
	. = ..()
	for (var/turf/T in orange(1, get_turf(src)))
		if (isfloor(T))
			new /obj/critter/gunbot/drone/miniature_syndie/robust(T)
