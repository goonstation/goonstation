var/list/vowels_lower = list("a","e","i","o","u")
var/list/vowels_upper = list("A","E","I","O","U")
var/list/consonants_lower = list("b","c","d","f","g","h","j","k","l","m","n","p","q","r","s","t","v","w","x","y","z")
var/list/consonants_upper = list("B","C","D","F","G","H","J","K","L","M","N","P","Q","R","S","T","V","W","X","Y","Z")
var/list/symbols = list("!","?",".",",","'","\"","@","#","$","%","^","&","*","+","-","=","_","(",")","<",">","\[","\]",":",";")
var/list/numbers = list("0","1","2","3","4","5","6","7","8","9")

var/list/stinkDescs = list("nasty","unpleasant","foul","horrible","rotten","unholy",
	"repulsive","noxious","putrid","gross","unsavory","fetid","pungent","vulgar")
var/list/stinkTypes = list("smell","stink","odor","reek","stench","miasma")
var/list/stinkExclamations = list("Ugh","Good lord","Good grief","Christ","Fuck","Eww")
var/list/stinkThings = list("garbage can","trash heap","cesspool","toilet","pile of poo",
	"butt","skunk","outhouse","corpse","fart","devil")
var/list/stinkVerbs = list("took a shit","died","farted","threw up","wiped its ass")
var/list/stinkThingies = list("ass","armpit","excretions","leftovers","administrator")


/proc/stinkString()
	// i am five - ISN
	switch (rand(1,4))
		if (1)
			return "[pick(stinkExclamations)], there's a \a [pick(stinkDescs)] [pick(stinkTypes)] in here..."
		if (2)
			return "[pick(stinkExclamations)], there's a \a [pick(stinkDescs)] [pick(stinkTypes)] in here..."
		if (3)
			return "[pick(stinkExclamations)], it smells like \a [pick(stinkThings)] [pick(stinkVerbs)] in here!"
		else
			return "[pick(stinkExclamations)], it smells like \a [pick(stinkThings)]'s [pick(stinkThingies)] in here!"

// TODO convert the above to use a file/string picker


var/stink_remedy = list("some deodorant","a shower","a bath","a spraydown with a hose","a new bottle of cologne")
/proc/stinkStringHygiene(var/mob/stinker)
	var/someone = "someone"
	var/they = "it"
	var/their = "their"
	var/blank_or_s = "s"
	if(stinker)
		someone = stinker.name
		they = "[he_or_she(stinker)]"
		their = "[his_or_her(stinker)]"
		blank_or_s = "[blank_or_s(stinker)]"
	switch(rand(1,9))
		if(1)
			return "Smells like [someone] needs [pick(stink_remedy)]."
		if(2)
			return "[pick(stinkExclamations)], has anyone here heard of a shower before?"
		if(3)
			return "[capitalize(someone)] smells positively vile."
		if(4)
			return "[capitalize(someone)]'s odor hangs the air. You get a whiff. Disgusting."
		if(5) //You wonder if John Joe even notices how gross he smells anymore.
			return "You wonder if people around here ever notice how gross they smell sometimes."
		if(6)
			return "[pick(stinkExclamations)], what you wouldn't give to be staffed on a station where people bathe..."
		if(7)
			return "You reckon [someone] has [their] very own locker room in [their] backpack, because, damn! [they] REEK[capitalize(blank_or_s)]!"
		if(8)
			return "[capitalize(someone)] must have skipped laundry day for the past month. At least, [they] smell[blank_or_s] like it."
		if(9)
			return "Dirt and grime is practically airborne around you. [capitalize(someone)] must be responsible."


/proc/get_local_apc(O)
	var/turf/T = get_turf(O)
	if (!T)
		return null
	var/area/A = T.loc

	if (area_space_nopower(A))
		// dont search space for an apc
		return null

	if (A.area_apc)
		return A.area_apc

	for (var/obj/machinery/power/apc/APC in machine_registry[MACHINES_POWER])
		if (get_area(APC) != A)
			continue
		if (!(APC.status & BROKEN))
			return APC

	// Lots and lots of APCs use area strings to make the blowout random event possible.
	for (var/obj/machinery/power/apc/APC2 in machine_registry[MACHINES_POWER])
		var/area/A2 = null
		if (!isnull(APC2.areastring))
			A2 = get_area_name(APC2.areastring)
			if (!isnull(A2) && istype(A2) && A == A2 && !(APC2.status & BROKEN))
				return APC2

	return null

/proc/get_area_name(N) //get area by it's name
	for(var/area/A in world)
		if(A.name == N)
			return A
	return 0

/proc/get_area_by_type(var/type_path)
	if (!ispath(type_path))
		return null

	for (var/area/A in world)
		LAGCHECK(LAG_LOW)
		if (A.type == type_path)
			return A

	return null

/// For interacting with stuff.
/proc/in_interact_range(atom/source, atom/user)
	. = FALSE
	var/mob/mobuser = user
	ENSURE_TYPE(mobuser)
	if(mobuser?.client?.holder?.ghost_interaction)
		return TRUE
	if(istype(source, /mob))
		var/mob/target = source
		if (target.next_move > world.time && IN_RANGE(target.prev_loc, user, 1))
			return TRUE
	var/has_telekinesis = FALSE
	var/is_carbon = FALSE
	if (iscarbon(user))
		is_carbon = TRUE
		var/mob/living/carbon/C = user
		if (C.bioHolder?.HasEffect("telekinesis"))
			has_telekinesis = TRUE

	if(BOUNDS_DIST(source, user) == 0 || (IN_RANGE(source, user, 1))) // IN_RANGE is for general stuff, bounds_dist is for large sprites, presumably
		if(!has_telekinesis && mobuser && !istype(mobuser.loc, /turf)) // if we're not on a turf, we can only interact with stuff inside the same object or in ourselves
			if(!((source == mobuser.loc) || (source in mobuser.loc) || (source in mobuser)))
				return FALSE
		return TRUE
	else if (source in bible_contents)
		for_by_tcl(B, /obj/item/bible) // o coder past, quieten your rage
			if(IN_RANGE(user,B,1))
				return TRUE
	else if (source in terminus_storage)
		for_by_tcl(TR, /obj/item/terminus_drive)
			if(IN_RANGE(user,TR,1))
				return TRUE
	else if (has_telekinesis && GET_DIST(source, user) <= 7) //You can only reach stuff within your screen.
		var/X = source:x
		var/Y = source:y
		var/Z = source:z
		if (isrestrictedz(Z) || isrestrictedz(user:z))
			boutput(user, SPAN_ALERT("Your telekinetic powers don't seem to work here."))
			return FALSE
		SPAWN(0)
			//I really shouldnt put this here but i dont have a better idea
			var/obj/overlay/O = new /obj/overlay ( locate(X,Y,Z) )
			O.name = "sparkles"
			O.anchored = ANCHORED
			O.set_density(0)
			O.layer = FLY_LAYER
			O.set_dir(pick(cardinal))
			O.icon = 'icons/effects/effects.dmi'
			O.icon_state = "nothing"
			FLICK("empdisable",O)
			sleep(0.5 SECONDS)
			qdel(O)

		return TRUE
	else if (!is_carbon && isobj(source))
		var/obj/SO = source
		if(SO.can_access_remotely(user))
			return TRUE

	if (mirrored_physical_zone_created) //checking for vistargets if true
		var/turf/T = get_turf(source)
		if (T.vistarget)
			if(BOUNDS_DIST(T.vistarget, user) == 0 || BOUNDS_DIST(T.vistarget, user) == 0)
				return TRUE

		for (var/turf/reachable as anything in T.reachable_turfs)
			if (user in reachable)
				return TRUE

/// Check if three items are all in interact range (i.e. item, source, target click-drags)
/proc/in_interact_range_tri(atom/source, atom/user, atom/target)
	return in_interact_range(source, user) && in_interact_range(source, target) && in_interact_range(target, user)

/proc/test_click(turf/from, turf/target, actually_test_entering=FALSE)
	var/obj/item/dummy/click_dummy = get_singleton(/obj/item/dummy)
	click_dummy.loc = from // bypasing set_loc, we dont actually want the Entered/Crossed side effects/cost
	for (var/atom/A in from)
		if ((A.flags & ON_BORDER) || actually_test_entering)
			if (!A.CheckExit(click_dummy, target))
				click_dummy.loc = null
				return FALSE
	for (var/atom/A in target)
		if ((A.flags & ON_BORDER) || actually_test_entering)
			if (!A.Cross(click_dummy))
				click_dummy.loc = null
				return FALSE
	if(actually_test_entering && !target.Enter(click_dummy) && !from.Exit(click_dummy))
		click_dummy.loc = null
		return FALSE
	click_dummy.loc = null
	return TRUE

proc/reachable_in_n_steps(turf/from, turf/target, n_steps, use_gas_cross=FALSE)
	if(!isturf(from) || !isturf(target))
		CRASH("invalid argument types [from] or [target]")
	if(!IN_RANGE(from, target, n_steps))
		return FALSE
	var/turf/T = from
	while(n_steps-- && T != target)
		var/turf/next_T = get_step_towards(T, target)
		if(use_gas_cross)
			if(!T.gas_cross(next_T))
				return FALSE
		else
			if(!test_click(T, next_T, actually_test_entering=TRUE))
				return FALSE
		if(isnull(T))
			return FALSE
		T = next_T
	return T == target

/proc/can_reach(mob/user, atom/target)
	if(user.client?.holder?.ghost_interaction)
		return TRUE
	if (target in bible_contents)
		target = null
		for_by_tcl(B, /obj/item/bible)
			if(IN_RANGE(user,B,1))
				target = B
				break
		if (!target)
			return 0
	if (target in terminus_storage)
		for_by_tcl(TR, /obj/item/terminus_drive)
			if(IN_RANGE(user,TR,1))
				target = TR
				break
		if (!target)
			return 0
	var/turf/UT = get_turf(user)
	var/turf/TT = get_turf(target)
	if (TT)
		var/obj/cover/C = locate() in TT
		if (C && target != C)
			return 0
	if (UT && TT != UT)
		var/obj/cover/C = locate() in UT
		if (C && target != C)
			return 0
	if (isturf(user.loc))
		return in_interact_range(target, user) && can_reach_from(user.loc, target)
	else if (isobj(target) || ismob(target))
		var/atom/L = target.loc
		while (L && !isturf(L))
			if (L == user || L == user.loc)
				return 1
			L = L.loc
	return 0

/// If something standing on `from` can reach `target` on the same or a neighbouring turf.
/// Mainly to deal with directional blockers. **Doesn't check range!**
/proc/can_reach_from(turf/from, atom/target)
	var/turf/T = get_turf(target)
	if (from == T)
		return TRUE
	var/on_border = target.flags & ON_BORDER // a windoor can't block you from hitting *it*
	var/dir = get_dir(from, T)
	if (!(dir & (dir - 1)))
		return on_border || test_click(from, T)
	// diagonal: reach around either corner. Dense objects in a corner (fabricators) don't block, only walls and border objects
	var/turf/D = get_step(from, dir & (NORTH | SOUTH))
	if (D && !D.density && test_click(from, D) && (on_border || test_click(D, T)))
		return TRUE
	D = get_step(from, dir & (EAST | WEST))
	return D && !D.density && test_click(from, D) && (on_border || test_click(D, T))


/proc/get_viewing_AIs(center = null, distance = 7)
	RETURN_TYPE(/list/mob)
	. = list()

	var/turf/T = get_turf(center)
	if(seen_by_camera(T))
		for_by_tcl(theAI, /mob/living/silicon/ai)
			if (theAI.deployed_to_eyecam)
				var/mob/living/intangible/aieye/AIeye = theAI.eyecam
				if(IN_RANGE(center, AIeye, distance))
					. += theAI

//Kinda sorta like viewers but includes target observers inside viewing mobs
/proc/observersviewers(distance = world.view, center = usr)
	. = viewers(distance, center)

	for_by_tcl(M, /mob/dead/target_observer)
		if(!M.client)
			continue
		if((M.target in .) || (M.target == center))
			. += M

/proc/AIviewers(Depth=world.view, atom/movable/Center=usr)
	if (istype(Depth, /atom))
		var/newDepth = isnum(Center) ? Center : world.view
		Center = Depth
		Depth = newDepth

	. = viewers(Depth, Center) + get_viewing_AIs(Center, 7)
	if (ismob(Center?.loc))
		. |= Center.loc
	for(var/mob/living/intangible/aieye/eye in .)
		. -= eye

	if(length(by_cat[TR_CAT_OMNIPRESENT_MOBS]))
		for(var/mob/M as anything in by_cat[TR_CAT_OMNIPRESENT_MOBS])
			if(get_step(M, 0)?.z == get_step(Center, 0)?.z)
				. |= M

//A unique network ID for devices that could use one
/proc/format_net_id(refstring)
	if(!refstring)
		return
	. = copytext(refstring, 4, (length(refstring)))
	. = add_zero(., 8)


//A little wrapper around format_net_id to account for non-null tag values
/proc/generate_net_id(var/atom/the_atom)
	if(!the_atom) return
	. = format_net_id("\ref[the_atom]")

/mob/proc/get_equipped_items()
	. = list()
	if(src.back) . += src.back
	if(src.ears) . += src.ears
	if(src.wear_mask) . += src.wear_mask

	if(src.l_hand)
		if (src.l_hand.c_flags & EQUIPPED_WHILE_HELD)
			. += src.l_hand


		if (src.l_hand.c_flags & HAS_GRAB_EQUIP)
			for(var/obj/item/grab/G in src.l_hand)
				if (G.c_flags & EQUIPPED_WHILE_HELD)
					. += G

	if(src.r_hand)
		if (src.r_hand.c_flags & EQUIPPED_WHILE_HELD)
			. += src.r_hand

		if (src.r_hand.c_flags & HAS_GRAB_EQUIP)
			for(var/obj/item/grab/G in src.r_hand)
				if (G.c_flags & EQUIPPED_WHILE_HELD)
					. += G

/proc/get_areas(var/areatype)
	//Takes: Area type as text string or as typepath OR an instance of the area.
	//Returns: A list of all areas of that type in the world.
	//Notes: Simple!
	if(!areatype) return null
	if(istext(areatype)) areatype = text2path(areatype)
	if(isarea(areatype))
		var/area/areatemp = areatype
		areatype = areatemp.type

	. = new/list()

	for(var/area/R in world)
		if(istype(R, areatype))
			. += R

/proc/get_areas_with_turfs(var/areatype)
	//Takes: Area type as text string or as typepath OR an instance of the area.
	//Returns: A list of all areas of that type in the world.
	//Notes: Simple!
	if(!areatype) return null
	if(istext(areatype)) areatype = text2path(areatype)
	if(isarea(areatype))
		var/area/areatemp = areatype
		areatype = areatemp.type

	. = new/list()

	for(var/area/R in world)
		LAGCHECK(LAG_LOW)
		if(istype(R, areatype))
			for (var/turf/T in R)
				. += R
				break

/proc/get_areas_with_unblocked_turfs(var/areatype)
	//Takes: Area type as text string or as typepath OR an instance of the area.
	//Returns: A list of all areas of that type in the world that have at least one unblocked turf.
	//Also sets an unblocked turf for each area for the spy thief mode.
	//Notes: Simple!
	if(!areatype) return null
	if(istext(areatype)) areatype = text2path(areatype)
	if(isarea(areatype))
		var/area/areatemp = areatype
		areatype = areatemp.type

	. = list()

	for(var/area/R in world)
		LAGCHECK(LAG_LOW)
		if(istype(R, areatype))
			for (var/turf/T in R)
				if(!is_blocked_turf(T))
					R.spyturf = T
					. += R
					break

/proc/get_area_turfs(var/areatype, var/floors_only)
	//Takes: Area type as text string or as typepath OR an instance of the area.
	//Returns: A list of all turfs in areas of that type of that type in the world.
	//Notes: Simple!

	if(!areatype)
		return null
	if(istext(areatype)) areatype = text2path(areatype)
	if(isarea(areatype))
		var/area/areatemp = areatype
		areatype = areatemp.type

	. = new/list()
	var/list/areas = get_areas(areatype)
	for(var/area/R in areas)
		for(var/turf/T in R)
			if(floors_only && (!isfloor(T) || is_blocked_turf(T)))
				continue
			. += T

/proc/get_area_all_atoms(var/areatype)
	//Takes: Area type as text string or as typepath OR an instance of the area.
	//Returns: A list of all atoms	(objs, turfs, mobs) in areas of that type of that type in the world.
	//Notes: Simple!

	if(!areatype) return null
	if(istext(areatype)) areatype = text2path(areatype)
	if(isarea(areatype))
		var/area/areatemp = areatype
		areatype = areatemp.type

	. = new/list()
	var/list/areas = get_areas(areatype)
	for(var/area/R in areas)
		for(var/atom/A in R)
			. += A


/////
/**
 * Simple datum for RGBA colours
 * used as an alternative to rgb() proc for ease of access to components
 * all stored as 0-255
 */
/datum/color
	var/r = null
	var/g = null
	var/b = null
	var/a = null

	New(_r,_g,_b,_a=255)
		..()
		r = _r
		g = _g
		b = _b
		a = _a

	proc/from_hex(hexstr)
		r = GetRedPart(hexstr)
		g = GetGreenPart(hexstr)
		b = GetBluePart(hexstr)
		a = 255
		return

	// return in #RRGGBB hex form
	proc/to_rgb()
		return rgb(r,g,b)

	// return in #RRGGBBAA hex form
	proc/to_rgba()
		return rgb(r,g,b,a)


/datum/turf_bounds
	var/left = INFINITY
	var/bottom = INFINITY
	var/right = 0
	var/top = 0
	var/z

	New(list/tiles)
		..()
		for (var/turf/T in tiles)
			src.left = min(src.left, T.x)
			src.bottom = min(src.bottom, T.y)
			src.right = max(src.right, T.x)
			src.top = max(src.top, T.y)
			src.z = T.z

/area/proc/copy_turf(turf/source, turf/destination, turftoleave)
	destination.ReplaceWith(source.type, keep_old_material = 0, force = 1)
	destination.appearance = source.appearance
	destination.set_density(source.density)
	destination.set_dir(source.dir)

/area/proc/move_contents_to(var/area/A, var/turftoleave=null, var/ignore_fluid = 0, turf_to_skip=null)
	//Takes: Area. Optional: turf type to leave behind.
	//Returns: Nothing.
	//Notes: Attempts to move the contents of one area to another area.
	//       Movement based on lower left corner. Tiles that do not fit
	//		 into the new area will not be moved.
	if(!A || !src) return 0

	if(!isnull(turf_to_skip) && !islist(turf_to_skip))
		turf_to_skip = list(turf_to_skip)

	var/list/turfs_src = get_area_turfs(src.type)
	var/datum/turf_bounds/source = new(turfs_src)
	var/datum/turf_bounds/destination = new(get_area_turfs(A.type))
	if (!source.z || !destination.z)
		return FALSE
	var/offset_x = destination.left - source.left
	var/offset_y = destination.bottom - source.bottom

	for (var/turf/S as anything in turfs_src)
		var/turf/T = locate(S.x + offset_x, S.y + offset_y, destination.z)
		if(T?.loc != A || istypes(S, turf_to_skip)) continue
		src.copy_turf(S, T, turftoleave)

	for (var/turf/S as anything in turfs_src)
		var/turf/T = locate(S.x + offset_x, S.y + offset_y, destination.z)
		for (var/atom/movable/AM as anything in S)
			if (istype(AM, /obj/effects/precipitation)) continue
			if (istype(AM, /obj/overlay/tile_effect)) continue
			if (istype(AM, /obj/forcefield/event)) continue
			if (!ignore_fluid && istype(AM, /obj/fluid)) continue
			if (istype(AM, /obj/decal/tile_edge) && istypes(S, turf_to_skip)) continue
			AM.set_loc(T)
		if(turftoleave)
			S.ReplaceWith(turftoleave, keep_old_material = 0, force=1)
		else
			S.ReplaceWithSpaceForce()



/// return description of how full a container is
proc/get_fullness(var/percent)
	if(percent == 0)
		return "empty"
	if(percent < 2)
		return "nearly empty"
	if(percent < 24)
		return "less than a quarter full"
	if(percent < 26)
		return "a quarter full"
	if(percent < 37)
		return "more than a quarter full"
	if(percent < 49)
		return "less than half full"
	if(percent < 51)
		return "half full"
	if(percent < 62)
		return "more than half full"
	if(percent < 74)
		return "less than three-quarters full"
	if(percent < 76)
		return "three-quarters full"
	if(percent < 97)
		return "more than three-quarters full"
	if(percent < 99.5)
		return "nearly full"
	return "full"

// return description of transparency/opaqueness

proc/get_opaqueness(var/trans)	// 0=transparent, 255=fully opaque
	if(trans < 25)
		return "clear"
	if(trans < 60)
		return  "transparent"
	if(trans< 150)
		return "mostly transparent"
	if(trans <200)
		return "dense"
	return "opaque"

proc/LoadSavefile(name)
	. = new/savefile(name)

/// Returns a turf at the edge of a squared circle of specified radius around a thing
proc/GetRandomPerimeterTurf(var/atom/A, var/dist = 10, var/dir)
	var/turf/T = get_turf(A)
	if(!isturf(T))
		return
	var/T_x = T.x
	var/T_y = T.y
	var/T_z = T.z
	var/out_x
	var/out_y
	var/x_or_y = pick("x", "y") // Which edge of the squircle isn't randomized
	if(dir)
		if(dir == NORTH || dir == SOUTH)
			x_or_y = "y"
		else
			x_or_y = "x"
	if(x_or_y == "x")
		if(dir)
			if(dir == EAST)
				out_x = clamp(T_x + dist, 1, world.maxx)
			else if (dir == WEST)
				out_x = clamp(T_x - dist, 1, world.maxx)
		else
			out_x = clamp(pick((T_x + dist), (T_x - dist)), 1, world.maxx)
		out_y = clamp(rand(T_y - dist, T_y + dist), 1, world.maxy)
	else
		if(dir)
			if(dir == NORTH)
				out_y = clamp(T_y + dist, 1, world.maxy)
			else if (dir == SOUTH)
				out_y = clamp(T_y - dist, 1, world.maxy)
		else
			out_y = clamp(pick((T_y + dist), (T_y - dist)), 1, world.maxy)
		out_x = clamp(rand(T_x - dist, T_x + dist), 1, world.maxx)
	T = locate(out_x, out_y, T_z)
	if(isturf(T))
		return T

proc/ThrowRandom(atom/movable/A, dist = 10, speed = 1, list/params, thrown_from, throw_type, allow_anchored, bonus_throwforce, datum/callback/end_throw_callback)
	if(istype(A))
		var/turf/Y = GetRandomPerimeterTurf(A, dist)
		A.throw_at(Y, dist, speed, params, thrown_from, throw_type, allow_anchored, bonus_throwforce, end_throw_callback)



/// get_ouija_word_list
// get a list of words for an ouija board
proc/get_ouija_word_list(atom/movable/source = null, words_min = 5, words_max = 8,
		include_nearby_mobs_chance = 40,
		include_most_mobs_chance = 20,
		include_said_phrases_chance = 10,
		filename = "ouija_board.txt",
		strings_category = "ouija_board_words"
	)
	var/list/words = list()

	// Generic Ouija words
	for(var/i in 1 to rand(words_min, words_max))
		var/picked = pick(strings(filename, strings_category))
		words |= picked

	if (prob(include_nearby_mobs_chance))
		var/list/mobs = observersviewers(center = source)
		if (length(mobs))
			var/mob/M = pick(mobs)
			words |= (M.real_name ? M.real_name : M.name)

	if(prob(include_said_phrases_chance))
		words |= phrase_log.random_phrase("say")

	if (prob(include_most_mobs_chance))

		var/roll = rand(0, 200)
		switch (roll)
			if (0)
				// any actual antag
				var/list/player_pool = list()
				for (var/mob/M in mobs)
					if (!M.client || istype(M, /mob/new_player) || !M.mind?.is_antagonist())
						continue
					player_pool += M
				if (length(player_pool))
					var/mob/M = pick(player_pool)
					words |= (M.real_name ? M.real_name : M.name)
			if (1 to 5)
				// fake wraith
				words |= global.get_singleton(/datum/wraith_name_generator/wraith).generate_name()
			if (6 to 10)
				// fake blob (heh)
				var/blobname = phrase_log.random_phrase("name-blob")
				words |= strip_html(copytext(blobname, 1, 26) + " the Blob")
			if (10 to 20)
				// fake nukeop (uses the real nukeop company name, too)
				// Copied from gamemodes/nuclear.dm
				var/list/callsign_pool_keys = list("nato", "melee_weapons", "colors", "birds", "mammals", "moons")
				//Alphabetical agent callsign lists are delcared here, seperated in to catagories.
				var/list/callsign_list = strings("agent_callsigns.txt", pick(callsign_pool_keys))
				words |= "[syndicate_name()] Operative [pick(callsign_list)]"
			if (20 to 30)
				// fake wizard
				var/wizname = phrase_log.random_phrase("name-wizard")
				words |= strip_html(copytext(wizname, 1, 26))

			else
				// any random living mob
				var/list/player_pool = list()
				for (var/mob/M in mobs)
					if (!M.client || istype(M, /mob/new_player))
						continue
					player_pool += M
				if (length(player_pool))
					var/mob/M = pick(player_pool)
					words |= (M.real_name ? M.real_name : M.name)

	return words


// returns initial health of an item or an item type
/proc/get_initial_item_health(obj/item/I)
	if (initial(I.health))
		return initial(I.health)
	else
		var/weight_class = initial(I.w_class)
		switch (weight_class)
			if (W_CLASS_TINY to W_CLASS_NORMAL)
				return weight_class + 1
			else
				return weight_class + 2

/// checks an item for an id card
/proc/get_id_card(obj/item/I)
	RETURN_TYPE(/obj/item/card/id)
	if (istype(I, /obj/item/card/id))
		return I
	if (istype(I, /obj/item/device/pda2))
		var/obj/item/device/pda2/pda = I
		return pda.ID_card
	if (istype(I, /obj/item/clothing/lanyard))
		var/obj/item/clothing/lanyard/lanyard = I
		return lanyard.get_stored_id()
	if (istype(I, /obj/item/magtractor))
		var/obj/item/magtractor/mag = I
		return get_id_card(mag.holding)
