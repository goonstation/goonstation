
var/global/list/list/turf/landmarks = list()

proc/pick_landmark(name, default = null, ignorespecific = list())
	if(!(name in landmarks))
		return default
	if (ignorespecific == list())
		return pick(landmarks[name])
	else
		return pick(landmarks[name] - ignorespecific)

TYPEINFO(/obj/landmark)
	analyser_flags = ANALYSER_BLACKLIST //Please stop trying to give these analyzer components
/obj/landmark
	name = "landmark"
	icon = 'icons/map-editing/landmarks.dmi'
	icon_state = "x2"
	anchored = ANCHORED
	invisibility = INVIS_ALWAYS
	layer = ABOVE_OBJ_LAYER
	var/deleted_on_start = TRUE
	var/add_to_landmarks = TRUE
	var/data = null // data to associatively save with the landmark
	var/name_override = null

	ex_act()
		return

/obj/landmark/proc/init(delay_qdel=FALSE)
	if(src.add_to_landmarks)
		if(src.name == "landmark")
			CRASH("Landmark [src] at [log_loc(src)] has no name override!")
		if(!landmarks)
			landmarks = list()
		var/name = src.name_override ? src.name_override : src.name
		if(!landmarks[name])
			landmarks[name] = list()
		landmarks[name][src.loc] = src.data
	if(src.deleted_on_start)
		if(delay_qdel)
			SPAWN(0)
				qdel(src)
		else
			qdel(src)

/obj/landmark/New()
	..()
	if(current_state > GAME_STATE_MAP_LOAD)
		src.init(delay_qdel=TRUE)
	else
		src.init()

/* ===== Misc Spawn/Start ===== */
/obj/landmark/pest
	name = LANDMARK_PESTSTART
	icon_state = "pest_start"

/obj/landmark/observer
	name = LANDMARK_OBSERVER
	icon_state = "observer"

/obj/landmark/kudzu
	name = LANDMARK_KUDZUSTART
	icon_state = "kudzu"

/obj/landmark/arcadevr
	name = LANDMARK_VR_ARCADE
	icon_state = "arcade"

/obj/landmark/bill_spawn
	name = LANDMARK_TWITCHY_BILL_RESPAWN
	icon_state = "bill_spawn"

/obj/landmark/halloween
	name = LANDMARK_HALLOWEEN_SPAWN
	icon_state = "halloween"

/obj/landmark/battle_royale
	name = LANDMARK_BATTLE_ROYALE_SPAWN
	icon_state = "battle_royale"

/obj/landmark/tutorial_start
	name = LANDMARK_TUTORIAL_START
	icon_state = "tutorial_start"

/obj/landmark/ass_arena_spawn
	name = LANDMARK_ASS_ARENA_SPAWN
	icon_state = "x"

/obj/landmark/bubs_job
	name = LANDMARK_BUBS_BEE_JOB
	icon_state = "bubs_job"

/* ===== Misc ===== */

/obj/landmark/cruiser_entrance
	name = LANDMARK_CRUISER_ENTRANCE

/obj/landmark/cruiser_center
	name = LANDMARK_CRUISER_CENTER

/obj/landmark/shuttle_transit
	name = LANDMARK_SHUTTLE_TRANSIT

/obj/landmark/menhir/doorway
	name = LANDMARK_MENHIR_DOOR

/obj/landmark/menhir/extrusion
	name = LANDMARK_MENHIR_EXTRUSION

/obj/landmark/menhir/node
	name = LANDMARK_MENHIR_NODE

/obj/landmark/menhir/outreach
	name = LANDMARK_MENHIR_OUTREACH

/obj/landmark/menhir/penance
	name = LANDMARK_MENHIR_PENANCE

/obj/landmark/menhir/coalesce
	name = LANDMARK_MENHIR_COALESCE

/obj/landmark/menhir/beyond
	name = LANDMARK_MENHIR_BEYOND

/obj/landmark/menhir/passage
	name = LANDMARK_MENHIR_PASSAGE
	icon_state = "x3"

/obj/landmark/menhir/dark
	name = LANDMARK_MENHIR_DARK
	icon_state = "x"

/obj/landmark/menhir/stuckscan
	name = LANDMARK_MENHIR_STUCKSCAN
	icon_state = "x4"

/obj/landmark/menhir/room
	name = "room vismirror landmark (tag me)"
	deleted_on_start = FALSE
	add_to_landmarks = FALSE

///emergency shuttle launch sound origin
/obj/landmark/shuttle_subwoofer
	name = LANDMARK_SHUTTLE_SOUND
	icon = 'icons/turf/areas.dmi'
	icon_state = "shuttle_transit_sound"



/obj/landmark/escape_pod_succ
	name = LANDMARK_ESCAPE_POD_SUCCESS
	icon_state = "escape_pod_succ"

	New()
		src.data = src.dir
		..()

	north
		dir = NORTH

	south
		dir = SOUTH

	east
		dir = EAST

	west
		dir = WEST

/obj/landmark/asteroid_spawn_blocker //Blocks the creation of an asteroid on this tile, as you would expect
	name = "asteroid blocker"
	icon_state = "x4"
	deleted_on_start = FALSE
	add_to_landmarks = FALSE

/obj/landmark/magnet_center
	name = LANDMARK_MAGNET_CENTER
	icon_state = "magnet-center"
	var/width = 15
	var/height = 15
	var/obj/machinery/mining_magnet/magnet

	New()
		var/turf/T = locate(src.x-round(width/2), src.y-round(height/2), src.z)
		var/obj/magnet_target_marker/M = new /obj/magnet_target_marker(T)
		M.width = src.width
		M.height = src.height
		..()

/obj/landmark/magnet_shield
	name = LANDMARK_MAGNET_SHIELD
	icon_state = "magnet-shield"

/obj/landmark/interesting
	// Use this to place cryptic clues to be picked up by the T-ray, because trying to remember which floortile you varedited is shit. For objects and mobs, just varedit.
	name = "Interesting turf spawner"
	desc = "Sets the var/interesting of the target turf, then deletes itself"
	interesting = ""
	add_to_landmarks = FALSE

	New() //use initialize() later and test ok
		var/turf/T = src.loc
		T.interesting = src.interesting
		..()

/obj/landmark/artifact
	name = LANDMARK_ARTIFACT_SPAWN
	icon_state = "artifact-spawn"
	var/spawnchance = 100 // prob chance out of 100 to spawn artifact at game start
	New()
		src.data = src.spawnchance
		..()

	random_room
		name = LANDMARK_RANDOM_ROOM_ARTIFACT_SPAWN

		New()
			if (prob(src.spawnchance))
				Artifact_Spawn(get_turf(src))
			..()

/* ===== Spawner ===== */

// TODO REMOVE ALL THIS REPLACE WITH SOMETHING SANE

/obj/landmark/spawner
	name = "spawner"
	add_to_landmarks = FALSE
	deleted_on_start = FALSE
	/// Type this landmark should spawn. Do not edit this on a map instance. Create a subtype.
	var/type_to_spawn = null
	var/spawnchance = 100

	New()
		if(current_state >= GAME_STATE_WORLD_INIT && prob(spawnchance) && !src.disposed)
			SPAWN(6 SECONDS) // bluh, replace with some `initialize` variant later when someone makes it (needs to work with dmm loader)
				if(!src.disposed)
					initialize()
		..()

	initialize()
		if(prob(spawnchance))
			spawn_the_thing()
		..()

	proc/spawn_the_thing()
		if(isnull(src.type_to_spawn))
			CRASH("Spawner [src] at [src.x] [src.y] [src.z] had no type.")

		#ifdef BAD_MONKEY_NO_BANANA
		if (findtext("[src.type_to_spawn]", "monkey")) //ugly
			qdel(src)
			return
		#endif

		new type_to_spawn(src.loc)
		qdel(src)

/obj/landmark/spawner/inside
	New()
		var/obj/storage/S = locate() in src.loc
		src.set_loc(S)
		..()

/obj/landmark/spawner/inside/monkey
	name = "monkeyspawn_inside"
	type_to_spawn = /mob/living/carbon/human/npc/monkey

/obj/landmark/spawner/loot
	name = "Loot Spawn (10%)"
	icon_state = "loot"
	type_to_spawn = /obj/storage/crate/loot
	spawnchance = 10

/obj/landmark/spawner/artifact
	name = "Artifact Spawn"
	icon_state = "artifact"

	spawn_the_thing()
		Artifact_Spawn(get_turf(src))
		qdel(src)

/obj/landmark/spawner/artifact/one_in_ten
	name = "Artifact Spawn (10%)"
	icon_state = "artifact_10"
	spawnchance = 10

/obj/landmark/spawner/artifact/more_precursor
	name = "Artifact Spawn (More Often Precursor)"

	spawn_the_thing()
		if(prob(40))
			Artifact_Spawn(get_turf(src),"precursor")
		else
			Artifact_Spawn(get_turf(src))
		qdel(src)


/obj/landmark/character_preview_spawn
	name = LANDMARK_CHARACTER_PREVIEW_SPAWN

/obj/landmark/tutorial/flock_conversion
	name = LANDMARK_TUTORIAL_FLOCK_CONVERSION
	icon_state = "tutorial"

/* ===== Falling Landmarks ===== */

/obj/landmark/fall
	icon_state = "fall"

// Icemoon

/obj/landmark/fall/ice
	name = LANDMARK_FALL_ICE

/obj/landmark/fall/ice/elevator
	name = LANDMARK_FALL_ICE_ELE

/obj/landmark/fall/ice/deep
	name = LANDMARK_FALL_DEEP

// Biodome

/obj/landmark/fall/biodome
	name = LANDMARK_FALL_BIO_ELE

/obj/landmark/fall/biodome/ancient
	name = LANDMARK_FALL_ANCIENT

// Underwater

/obj/landmark/fall/sea/elevator
	name = LANDMARK_FALL_SEA

/obj/landmark/fall/sea/polaris
	name = LANDMARK_FALL_POLARIS

/obj/landmark/fall/sea/marj
	name = LANDMARK_FALL_MARJ

/obj/landmark/fall/sea/cult
	name = LANDMARK_FALL_CULTIST

/obj/landmark/syndicate_facility_designator
	name = "Syndicate Facility Designator"
	icon_state = "x"
	add_to_landmarks = FALSE
	var/facility_name = "Syndicate Facility"

	init(delay_qdel = FALSE)
		SPAWN(0)
			for(var/area/syndicate_station/setpiece/setpiece_area in get_areas(/area/syndicate_station/setpiece))
				setpiece_area.set_setpiece_name(src.facility_name)
			qdel(src)
