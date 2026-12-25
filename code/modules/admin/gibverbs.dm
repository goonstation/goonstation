
/client/proc/cmd_admin_gib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return
	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has gibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has gibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has gibbed [key_name(M)]")
		M.transforming = 1

		var/atom/movable/overlay/gibs/O = new/atom/movable/overlay/gibs(get_turf(M))
		O.anchored = ANCHORED
		O.name = "Explosion"
		O.layer = NOLIGHT_EFFECTS_LAYER_BASE
		O.pixel_x = -92
		O.pixel_y = -96
		O.icon = 'icons/effects/214x246.dmi'
		O.icon_state = "explosion"
		//SPAWN(0.5 SECONDS)
		M.gib()
		SPAWN(3.5 SECONDS)
			if (O)
				O.delaydispose()


/client/proc/cmd_admin_partygib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Party Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has partygibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has partygibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has partygibbed [key_name(M)]")

		M.partygib()

/client/proc/cmd_admin_owlgib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Owl Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has owlgibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has owlgibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has owlgibbed [key_name(M)]")

		M.owlgib()

/client/proc/cmd_admin_firegib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Fire Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has firegibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has firegibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has firegibbed [key_name(M)]")

		M.firegib()

/client/proc/cmd_admin_elecgib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Elec Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has elecgibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has elecgibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has elecgibbed [key_name(M)]")

		M.elecgib()

/client/proc/cmd_admin_icegib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Ice Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (!ishuman(M))
		boutput(src, SPAN_ALERT("Only humans can be icegibbed."))
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has icegibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has icegibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has icegibbed [key_name(M)]")

		M.become_statue(getMaterial("ice"))

/client/proc/cmd_admin_goldgib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Gold Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (!ishuman(M))
		boutput(src, SPAN_ALERT("Only humans can be goldgibbed."))
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has goldgibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has goldgibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has goldgibbed [key_name(M)]")

		M.become_statue(getMaterial("gold"), "A dumb looking statue. Very shiny, though.")

/client/proc/cmd_admin_spidergib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Spider Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (!ishuman(M))
		boutput(src, SPAN_ALERT("Only humans can be spidergibbed."))
		return

	var/mob/living/carbon/human/spiderman = M

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has spidergibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has spidergibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has spidergibbed [key_name(M)]")

		spiderman.spidergib()

/client/proc/cmd_admin_implodegib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Implode Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (!ishuman(M))
		boutput(src, SPAN_ALERT("Only humans can be imploded."))
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has imploded [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has imploded [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has imploded [key_name(M)]")

		M.implode()

/client/proc/cmd_admin_buttgib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Butt Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has buttgibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has buttgibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has buttgibbed [key_name(M)]")

		M.buttgib()

/client/proc/cmd_admin_anvilgib(mob/M as mob in world, height = 7 as num|null, anvil_type = /obj/table/anvil/gimmick as text|null)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Anvil Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has anvilgibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has anvilgibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has anvilgibbed [key_name(M)]")

		if(istext(anvil_type))
			anvil_type = get_one_match(anvil_type)

		M.anvilgib(height=height, anvil_type=anvil_type)

/client/proc/cmd_admin_gravitygib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Gravity Gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has gravitygibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has gravitygibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has gravitygibbed [key_name(M)]")

		M.gravitygib()

/client/proc/cmd_admin_flockgib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Flockbit gib"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has flockbit gibbed [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has flockbit gibbed [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has flockbit gibbed [key_name(M)]")

		M.flockbit_gib()

/client/proc/cmd_admin_cluwnegib(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Cluwne Gib"
	set desc = "Summon the fearsome floor cluwne..."
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to gib [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		var/duration = input("Input duration in 1/10ths of seconds (10 - 100)", "The Honkening", 30) as num
		if(!duration) return
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has set a floor cluwne upon [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has set a floor cluwne upon [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has set a floor cluwne upon [key_name(M)]")

		SPAWN(0.5 SECONDS) M.cluwnegib(duration)

/client/proc/cmd_admin_ufogib(mob/ufotarget as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "UFO Gib"
	set popup_menu = 0
	var/startx = 1
	var/starty = 1
	if(!isadmin(src))
		boutput(src, "Only administrators may use this command.")
		return

	var/speed = input(usr,"How fast is the UFO? Lower is faster.","speed","3") as num
	if(!speed)
		return

	boutput(ufotarget, "Uh oh.")
	ufotarget.playsound_local_not_inworld('sound/voice/animal/glorp/glorp1.ogg', 100)

	startx = ufotarget.x - rand(-11, 11)
	starty = ufotarget.y - rand(-11, 11)
	var/turf/pickedstart = locate(startx, starty, ufotarget.z)

	new /obj/ufoshark(pickedstart, ufotarget, speed)

// UFO that chases anyone who tinfoil hat suicides
/obj/ufoshark
	name = "Flying Saucer"
	desc = "I Want to Believe."
	icon = 'icons/obj/ship.dmi'
	icon_state = "saucer"
	pixel_y = 64 // float above
	density = 0
	plane = PLANE_NOSHADOW_ABOVE
	event_handler_flags = IMMUNE_SINGULARITY | IMMUNE_OCEAN_PUSH | IMMUNE_TRENCH_WARP | IMMUNE_MINERAL_MAGNET
	anchored = ANCHORED_ALWAYS
	var/mob/target = null
	var/abducting = FALSE

	var/speed = 3
	var/frustration = 0


/obj/ufoshark/New(loc, Target, Speed)
	src.target = Target
	if (Speed)
		src.speed = Speed
	if (Target)
		SPAWN(0)
			src.process()
	else
		src.leave()
	..(loc)

/obj/ufoshark/disposing()
	src.target = null
	..()

/obj/ufoshark/bump(atom/M as turf|obj|mob)
	// god i hate gibshark code
	if(M.density)
		M.density = 0
		SPAWN(0.4 SECONDS)
			M.density = 1
	SPAWN(0.1 SECONDS)
		var/turf/T = get_turf(M)
		src.x = T.x
		src.y = T.y

/obj/ufoshark/proc/process()
	while (!disposed)
		if (QDELETED(target))
			src.leave()
			return

		var/dist_to_target = GET_DIST(src, get_turf(target))

		// zlevel differs, follow the nerd
		if (dist_to_target == INFINITY)
			src.change_zlevel()
		else if (dist_to_target == 0)
			src.gibproc()
		else
			// doh i missed
			if (prob(20) && (dist_to_target <= 2))
				src.visible_message(SPAN_ALERT("<B>[src]</B> starts to pick up [target] but misses!"))
				showswirl(get_turf(src))
			else if (prob(10))
				src.visible_message(SPAN_ALERT("<B>[src]</B> makes a weird noise!"))
				playsound(src.loc, 'sound/voice/animal/glorp/glorp1.ogg', 50, 0)

			// not too fast, not too slow. increases in speed as it fails to catch them.
			var/delay = clamp(src.speed - floor(frustration/10), 1, src.speed)

			frustration += 1
			walk_towards(src, target, delay)

		sleep(1 SECOND)

/obj/ufoshark/proc/abduct(atom/A)
	src.abducting = TRUE

	if (ismob(A))
		APPLY_ATOM_PROPERTY(A, PROP_MOB_CANTMOVE, "ufogib_abduct")

	src.visible_message(SPAN_ALERT("<B>[src]</B> starts to pick up [target]!"))
	showswirl(get_turf(src))

	// save this before we fuck it up
	var/matrix/restore = A.transform
	var/matrix/shrink = A.transform.Scale(0.1)
	animate(A, pixel_y = 64, time = 50, easing = SINE_EASING, flags = ANIMATION_PARALLEL)
	sleep(1 SECOND)
	// play a glorp sound
	playsound(src.loc, 'sound/voice/animal/glorp/glorp1.ogg', 50, 0)
	sleep(2 SECONDS)
	// time it so they shrink roughly as they approach the UFO. if they still exist that is.
	if (!QDELETED(A))
		animate(A, transform = shrink, time = 10, easing = QUAD_EASING, flags = ANIMATION_PARALLEL)
	sleep(2 SECONDS)

	if (QDELETED(A))
		return

	// if its not the target, it's their hiding spot. put it back down.
	if (A != src.target)
		animate(A, pixel_y = 0, time = 10, easing = QUAD_EASING | EASE_IN, flags = ANIMATION_PARALLEL)
		animate(A, transform = restore, time = 10, easing = QUAD_EASING | EASE_IN, flags = ANIMATION_PARALLEL)
		// we're going to be doing other stuff while the object falls.
		SPAWN(0.9 SECONDS)
			playsound(src.loc, 'sound/impact_sounds/Metal_Hit_Heavy_1.ogg', 50, -1)
			// thats A LOT OF DAMAGE
			if (istype(A, /obj/storage))
				var/obj/storage/hiding_spot = A
				hiding_spot.bust_out()
		src.abducting = FALSE
		return

	// have they somehow moved despite us trying to prevent them
	if (GET_DIST(src, get_turf(target)) != 0)
		src.abducting = FALSE
		animate(A, pixel_y = 0, time = 10, easing = QUAD_EASING | EASE_IN, flags = ANIMATION_PARALLEL)
		animate(A, transform = restore, time = 10, easing = QUAD_EASING | EASE_IN, flags = ANIMATION_PARALLEL)
		return

/obj/ufoshark/proc/shake_object(atom/A)
	var/original_x = A.pixel_x
	var/original_y = A.pixel_y
	var/wiggle = 6

	// we want this to take its time
	while (wiggle > 0)
		wiggle--
		animate(A, pixel_x = rand(-3,3), pixel_y = rand(-3,3), time = 2, easing = EASE_IN)
		sleep(0.1 SECONDS)

	animate(A, pixel_x = original_x, pixel_y = original_y, time = 2, easing = EASE_OUT)

/obj/ufoshark/proc/gibproc()
	// don't do stuff while we're busy
	if (src.abducting)
		return

	// copied from base gibshark
	sleep(0.5 SECONDS)

	if (QDELETED(target))
		src.leave()
		return

	if (GET_DIST(src, get_turf(target)) != 0)
		return

	// try to lift whatever they're hiding in first
	if (ismovable(target.loc))
		var/atom/movable/AM = target.loc

		// locker is bolted to the floor
		if (istype(AM, /obj/storage) && AM.anchored)
			var/obj/storage/hiding_spot = AM
			src.shake_object(AM)
			hiding_spot.bust_out()
			return

		// sorry but you get yoinked out anyway for your nerdery,
		// your hiding spot is probably turbo illegal
		if (!istype(AM, /obj/storage))
			src.shake_object(AM)
			// we slept. make sure we're okay to abduct them still
			if (!QDELETED(target) && GET_DIST(src, get_turf(target)) == 0 && target.loc == AM)
				target.set_loc(get_turf(target))
				src.abduct(target)
			else
				return
		else
			src.abduct(target.loc)
	else
		src.abduct(target)

	// are we still abducting
	if (src.abducting)
		src.leave(TRUE)

// if the person we're tasked with gibbing crossed a zlevel, follow them.
/obj/ufoshark/proc/change_zlevel()
	if (QDELETED(target))
		src.leave()
		return

	// dissapear and reappear
	animate(src, alpha=0, time=20)
	sleep(2 SECONDS)
	if (!QDELETED(target))
		animate(src, alpha=255, time=20)

		// you can't escape.
		var/startx = target.x - rand(-11, 11)
		var/starty = target.y - rand(-11, 11)

		var/turf/near_target = locate(startx, starty, target.z)
		src.set_loc(near_target)
	else
		// we're still invisible. we dont have to do much else.
		qdel(src)


// bye bye
/obj/ufoshark/proc/leave(with_target=FALSE)
	if (with_target && !QDELETED(target))
		// sanity checks, because this failing is BAD
		if (GET_DIST(src, get_turf(target)) != 0)
			return

		// remove whatever we applied abducting them
		target.set_loc(src)
		REMOVE_ATOM_PROPERTY(target, PROP_MOB_CANTMOVE, "ufogib_abduct")
		src.visible_message(SPAN_ALERT("<B>[src]</B> flies off with [target]!"))
		target.ghostize()
		qdel(target)
	else
		src.visible_message(SPAN_ALERT("<B>[src]</B> flies off!"))
	animate(src, pixel_x = prob(50) ? -160 : 160, pixel_y = 500, time = 50, easing = SINE_EASING, flags = ANIMATION_PARALLEL)
	animate(src, alpha=0, time=50)
	sleep(5 SECONDS)

	qdel(src)

/client/proc/cmd_admin_admindamn(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Damn"
	set desc = "Darn them right to heck"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to damn [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has damned [constructTarget(M,"admin")] to hell")
			logTheThing(LOG_DIARY, usr, "has damned [constructTarget(M,"diary")] to hell", "admin")
			message_admins("[key_name(usr)] has damned [key_name(M)]")

		SPAWN(0.5 SECONDS) M.damn()

/client/proc/cmd_admin_adminundamn(mob/M as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "UnDamn"
	set desc = "Un-Darn them right out of heck"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to undamn [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has undamned [constructTarget(M,"admin")] from hell")
			logTheThing(LOG_DIARY, usr, "has undamned [constructTarget(M,"diary")] from hell", "admin")
			message_admins("[key_name(usr)] has undamned [key_name(M)]")

		M.un_damn()

/client/proc/cmd_admin_smitegib(mob/M as mob)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Smite"
	set popup_menu = 0

	if (!src.holder)
		boutput(src, "Only administrators may use this command.")
		return

	if (tgui_alert(src.mob, "Are you sure you want to smite [M]?", "Confirmation", list("Yes", "No")) == "Yes")
		if(usr.key != M.key && M.client)
			logTheThing(LOG_ADMIN, usr, "has smited [constructTarget(M,"admin")]")
			logTheThing(LOG_DIARY, usr, "has smited [constructTarget(M,"diary")]", "admin")
			message_admins("[key_name(usr)] has smited [key_name(M)]")

		M.smite_gib()

/client/proc/cmd_admin_gib_self()
	set name = "Gibself"
	SET_ADMIN_CAT(ADMIN_CAT_SELF)
	set popup_menu = 0
	ADMIN_ONLY
	SHOW_VERB_DESC
	var/turf/T = get_turf(src.mob)
	if(T)
		var/obj/overlay/O = new/obj/overlay(T)
		O.anchored = ANCHORED
		O.name = "Explosion"
		O.layer = NOLIGHT_EFFECTS_LAYER_BASE
		O.pixel_x = -92
		O.pixel_y = -96
		O.icon = 'icons/effects/214x246.dmi'
		O.icon_state = "explosion"
		O.mouse_opacity = 0
		SPAWN(3.5 SECONDS)
			qdel(O)
	src.mob.gib(FALSE, TRUE)

/client/proc/cmd_admin_tysonban(mob/tysontarget as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_UNUSED)
	set name = "Tyson Ban"
	set popup_menu = 0
	var/startx = 1
	var/starty = 1
//	var/startside = pick(cardinal)
//	var/pickstarter = null
	if(!isadmin(src))
		boutput(src, "Only administrators may use this command.")
		return
	else
		switch(tgui_alert(src.mob, "Ban [tysontarget]?", "Confirmation", list("Yes", "No")))
			if("Yes")
				var/tysonmins = input(usr,"How long (in minutes)?","Ban time",1440) as num
				if(!tysonmins)
					return
				if(tysonmins >= 2441) tysonmins = 2440
				var/reason = input(usr,"Reason?","reason","Griefer") as text
				if(!reason)
					return
				var/speed = input(usr,"How fast is Tyson? Lower is faster.","speed","5") as num
				if(!speed)
					return
				var/time = input(usr,"How long until it gives up and cheats? No relation to real time.","time","4") as num
				if(!time)
					return

				boutput(tysontarget, "Uh oh.")
				tysontarget.playsound_local_not_inworld('sound/misc/Boxingbell.ogg', 100)
				sleep(20 SECONDS)
				startx = tysontarget.x - rand(-11, 11)
				starty = tysontarget.y - rand(-11, 11)
				var/turf/pickedstart = locate(startx, starty, tysontarget.z)
				var/obj/bantyson/Q = new /obj/bantyson(pickedstart)
				Q.tysonmins2 = tysonmins
				Q.tysontarget2 = tysontarget
				Q.caller_mob = usr
				Q.tysonreason = reason
				Q.timelimit = time
				Q.tysonspeed = speed
				logTheThing(LOG_DIARY, usr, "has tysoned [constructTarget(tysontarget,"diary")]. Reason: [reason]. This will be removed in [tysonmins] minutes.", "admin")

/client/proc/cmd_admin_tysongib(mob/tysontarget as mob in world)
	SET_ADMIN_CAT(ADMIN_CAT_NONE)
	set name = "Tyson Gib"
	set popup_menu = 0
	var/startx = 1
	var/starty = 1
	if(!isadmin(src))
		boutput(src, "Only administrators may use this command.")
		return

	var/speed = input(usr,"How fast is Mike Tyson? Lower is faster.","speed","5") as num
	if(!speed)
		return

	boutput(tysontarget, "Uh oh.")
	tysontarget.playsound_local_not_inworld('sound/misc/Boxingbell.ogg', 100)
	startx = tysontarget.x - rand(-11, 11)
	starty = tysontarget.y - rand(-11, 11)
	var/turf/pickedstart = locate(startx, starty, tysontarget.z)
	var/obj/gibtyson/Q = new /obj/gibtyson(pickedstart)
	Q.tysontarget2 = tysontarget
	Q.caller_mob = usr
	Q.tysonspeed = speed

/obj/bantyson
	name = "Mike Tyson"
	desc = "Oh shit!!!"
	icon = 'icons/misc/Tyson4real.dmi'
	icon_state = "idle"
	layer = EFFECTS_LAYER_2
	density = 1
	anchored = UNANCHORED
	var/mob/tysontarget2 = null
	var/tysonmins2 = null
	var/mob/caller_mob = null
	var/tysonreason = null
	var/tysoncantreach = 0
	var/timelimit = 6
	var/tysonspeed = 1

	New()
		SPAWN(0) process()
		..()

	bump(atom/M as turf|obj|mob)
		if(M.density)
			M.density = 0
			SPAWN(0.4 SECONDS)
				M.density = 1
		SPAWN(0.1 SECONDS)
			var/turf/T = get_turf(M)
			src.x = T.x
			src.y = T.y

	proc/process()
		while (!disposed && tysontarget2)
			if (tysoncantreach >= timelimit)
				if (tysoncantreach >= 20)
					qdel(src)
					return
				src.x = tysontarget2.x
				src.y = tysontarget2.y
				src.z = tysontarget2.z
				banproc()
				return
			else if (BOUNDS_DIST(src, src.tysontarget2) == 0)
				for(var/mob/O in AIviewers(src, null))
					O.show_message(SPAN_ALERT("<B>[src]</B> punches [tysontarget2]!"), 1)
				tysontarget2.changeStatus("knockdown", 10 SECONDS)
				tysontarget2.changeStatus("stunned", 10 SECONDS)
				playsound(src.loc, 'sound/impact_sounds/Generic_Hit_3.ogg', 50, 1, -1)
				banproc()
				return
			else
				walk_towards(src, src.tysontarget2, tysonspeed)
				sleep(1 SECOND)
				tysoncantreach++

	proc/banproc()
		// drsingh for various cannot read null.
		for(var/mob/O in AIviewers(src, null))
			O.show_message(SPAN_ALERT("<B>[src]</B> bans [tysontarget2] in one punch!"), 1)
		playsound(src.loc, 'sound/impact_sounds/Generic_Hit_3.ogg', 30, 1, -2)
		if(tysontarget2?.client)
			if(tysontarget2.client.holder)
				boutput(tysontarget2, "Here is where you'd get banned.")
				qdel(src)
				return
			bansHandler.add(
				caller_mob.ckey,
				null,
				tysontarget2.ckey,
				tysontarget2.computer_id,
				tysontarget2.client.address,
				tysonreason,
				tysonmins2 * 60 * 10
			)
			boutput(tysontarget2, SPAN_ALERT("<BIG><B>You have been tysoned by [usr.client.ckey].<br>Reason: [tysonreason] and he couldn't escape the tyson.</B></BIG>"))
			boutput(tysontarget2, SPAN_ALERT("This is a temporary tysonban, it will be removed in [tysonmins2] minutes."))
			logTheThing(LOG_ADMIN, caller_mob, "has tysonbanned [constructTarget(tysontarget2,"admin")]. Reason: [tysonreason] and he couldn't escape the tyson. This will be removed in [tysonmins2] minutes.")
			logTheThing(LOG_DIARY, caller_mob, "has tysonbanned [constructTarget(tysontarget2,"diary")]. Reason: [tysonreason] and he couldn't escape the tyson. This will be removed in [tysonmins2] minutes.", "admin")
			message_admins(SPAN_INTERNAL("[key_name(caller_mob)] has tysonbanned [key_name(tysontarget2)].<br>Reason: [tysonreason] and he couldn't escape the tyson.<br>This will be removed in [tysonmins2] minutes."))
			del(tysontarget2.client)
			tysontarget2.gib()
		playsound(src.loc, pick('sound/misc/Boxingbell.ogg'), 50, 0)
		qdel(src)

/obj/gibtyson
	name = "Mike Tyson"
	desc = "Oh shit!"
	icon = 'icons/misc/Tyson4real.dmi'
	icon_state = "idle"
	layer = EFFECTS_LAYER_2
	density = 1
	anchored = UNANCHORED
	var/mob/tysontarget2 = null
	var/tysonspeed = 1
	var/mob/caller_mob = null

	New()
		SPAWN(0) process()
		..()

	bump(atom/M as turf|obj|mob)
		if(M.density)
			M.density = 0
			SPAWN(0.4 SECONDS)
				M.density = 1
		SPAWN(0.1 SECONDS)
			var/turf/T = get_turf(M)
			src.x = T.x
			src.y = T.y

	proc/process()
		while (!disposed)
			if (BOUNDS_DIST(src, src.tysontarget2) == 0)
				for(var/mob/O in AIviewers(src, null))
					O.show_message(SPAN_ALERT("<B>[src]</B> punches [tysontarget2]!"), 1)
				tysontarget2.changeStatus("knockdown", 10 SECONDS)
				tysontarget2.changeStatus("stunned", 10 SECONDS)
				playsound(src.loc, 'sound/impact_sounds/Generic_Hit_3.ogg', 50, 1, -1)
				icon_state = "punch"
				sleep(0.5 SECONDS)
				icon_state = "idle"
				gibproc()
				return
			else
				walk_towards(src, src.tysontarget2, tysonspeed)
				sleep(1 SECOND)

	proc/gibproc()
		// drsingh for various cannot read null.
		sleep(1.5 SECONDS)
		if (BOUNDS_DIST(src, src.tysontarget2) == 0)
			for(var/mob/O in AIviewers(src, null))
				O.show_message(SPAN_ALERT("<B>[src]</B> KOs [tysontarget2] in one punch!"), 1)
			playsound(src.loc, 'sound/impact_sounds/Generic_Hit_3.ogg', 30, 1, -2)
			logTheThing(LOG_ADMIN, caller_mob, "tysongibbed [constructTarget(tysontarget2,"admin")]")
			logTheThing(LOG_DIARY, caller_mob, "tysongibbed [constructTarget(tysontarget2,"diary")]", "admin")
			message_admins(SPAN_INTERNAL("[key_name(caller_mob)] has tysongibbed [key_name(tysontarget2)]."))
			tysontarget2.gib()
			sleep(0.5 SECONDS)
			playsound(src.loc, pick('sound/misc/knockout.ogg'), 50, 0)
			sleep(0.5 SECONDS)
			qdel(src)
		else
			process()
