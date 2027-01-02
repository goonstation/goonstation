#define THROW_SPEED_COEFFICIENT 1/1.5

/datum/thrown_thing
	var/atom/movable/thing
	var/atom/target
	var/error
	var/speed
	var/dx
	var/dy
	var/dist_x
	var/dist_y
	var/momentum
	var/range
	var/target_x
	var/target_y
	var/matrix/transform_original
	var/list/params
	var/turf/thrown_from
	var/mob/thrown_by
	var/atom/return_target
	var/bonus_throwforce = 0
	var/datum/callback/end_throw_callback
	var/mob/user
	var/hitAThing = FALSE
	var/dist_travelled = 0
	var/speed_error = 0
	var/throw_type
	var/stops_on_mob_hit = TRUE

	New(atom/movable/thing, atom/target, error, speed, dx, dy, dist_x, dist_y, range,
			target_x, target_y, matrix/transform_original, list/params, turf/thrown_from, mob/thrown_by, atom/return_target,
			bonus_throwforce=0, datum/callback/end_throw_callback=null, throw_type=1)
		src.thing = thing
		src.target = target
		src.error = error
		src.speed = speed * THROW_SPEED_COEFFICIENT
		src.dx = dx
		src.dy = dy
		src.dist_x = dist_x
		src.dist_y = dist_y
		src.range = range
		src.momentum = max(min(range, GET_EUCLIDEAN_DIST(thing, target)),0)
		src.target_x = target_x
		src.target_y = target_y
		src.transform_original = transform_original
		src.params = params
		src.thrown_from = thrown_from
		src.thrown_by = thrown_by
		src.return_target = return_target
		src.bonus_throwforce = bonus_throwforce
		src.end_throw_callback = end_throw_callback
		src.user = usr // ew
		src.throw_type = throw_type
		if (throw_type & (THROW_PHASE | THROW_NO_CLIP))
			src.thing.event_handler_flags |= MOVE_NOCLIP
		if (throw_type & (THROW_ARC) && !thing.avoid_animating)
			var/arc_height = (params && params["arc_height"]) ? params["arc_height"] : 24
			var/arc_duration = (params && params["arc_time"]) ? params["arc_time"] / 2 : 1 SECONDS
			animate(src.thing, pixel_y = arc_height, time = arc_duration, easing=CUBIC_EASING | EASE_OUT, flags = ANIMATION_PARALLEL)
		..()

	proc/get_throw_travelled()
		. = src.dist_travelled //dist traveled is super innacurrate, especially when stacking throws
		if (src.thrown_from && (get_step(src.thrown_from, 0)?.z == get_step(src.thing, 0)?.z)) //if we have this param and we haven't gone cross-z-level we should use it to get the REAL distance.
			. = GET_DIST(get_turf(thing), get_turf(src.thrown_from))

var/global/datum/controller/throwing/throwing_controller = new

/datum/controller/throwing
	var/list/datum/thrown_thing/thrown
	var/running = FALSE

/datum/controller/throwing/proc/start()
	if(src.running)
		return
	src.running = TRUE
	SPAWN(0)
		while(src.tick())
			sleep(0.001 SECONDS)
		src.running = FALSE

/datum/controller/throwing/proc/tick()
	if(!length(thrown))
		return FALSE
	for(var/_thr in thrown)
		var/datum/thrown_thing/thr = _thr
		var/atom/movable/thing = thr.thing

		var/end_throwing = FALSE
		var/temporal_throw = thr.speed > 0 && temporal_field_near(thing, thr.speed * 32 + 32)
		var/int_speed = 0
		var/time_remaining = 1
		var/distance_credit = thr.speed_error
		if (!temporal_throw)
			int_speed = max(0, round(thr.speed + thr.speed_error))
			thr.speed_error += thr.speed - int_speed
		for (var/i = 1; temporal_throw ? time_remaining > 0 : i <= int_speed; i++)
			var/effective_speed = thr.speed
			if (temporal_throw)
				effective_speed *= get_temporal_field_rate(thing)
				if (effective_speed <= 0)
					break
				if (distance_credit + time_remaining * effective_speed < 1)
					thr.speed_error = distance_credit + time_remaining * effective_speed
					break
				time_remaining -= (1 - distance_credit) / effective_speed
				distance_credit = 0
				thr.speed_error = min(0, time_remaining * effective_speed)
			if(!thing || thing.disposed)
				end_throwing = TRUE
				break
			var/turf/T = thing.loc
			if( !(
				thr.target && thing.throwing && isturf(T) && \
					(
						thr.momentum > 0 || \
						T?.get_gforce_current() == GFORCE_GRAVITY_MINIMUM || \
						thing.throw_unlimited
					)
				))
				end_throwing = TRUE
				break
			var/choose_x = thr.error > 0
			if(thr.dist_y > thr.dist_x) choose_x = !choose_x
			var/turf/next = get_step(thing, choose_x ? thr.dx : thr.dy)
			if(!next || next == T) // going off the edge of the map makes get_step return null, don't let things go off the edge
				end_throwing = TRUE
				break
			thing.glide_size = DELAY_TO_GLIDE_SIZE(1 / effective_speed)
			if (thr.throw_type & THROW_THROUGH_WALL)
				var/busted = FALSE
				if (istype(next, /turf/simulated/wall))
					var/turf/simulated/wall/wall = next
					wall.ReplaceWithFloor()
					busted = TRUE
				else
					for (var/obj/object in next.contents)
						if (object.density)
							object.ex_act(1)
							busted = TRUE
				if (busted)
					new /obj/effects/explosion/dangerous(next)
					end_throwing = FALSE
					thr.throw_type = THROW_NORMAL

			if (thr.throw_type & (THROW_PHASE | THROW_NO_CLIP) )
				if ( (thr.throw_type & THROW_PHASE) && thr.get_throw_travelled() > 1)
					thr.throw_type = THROW_NORMAL
					thing.event_handler_flags = initial(thing.event_handler_flags)
				else
					thing.set_loc(next)
			else if (!thing.Move(next))  // Grayshift: Race condition fix. bump proc calls are delayed past the end of the loop and won't trigger end condition
				thr.hitAThing = TRUE // of !throwing on their own, so manually checking if Move failed as end condition
				end_throwing = TRUE
				break

			if ((thr.throw_type & (THROW_ARC)) && (thr.dist_travelled >= (thr.range * 0.5)) && !thing.avoid_animating)
				thr.throw_type &= ~THROW_ARC
				var/arc_duration = (thr.params && thr.params["arc_time"]) ? thr.params["arc_time"] / 2 : 1 SECONDS
				animate(thing, pixel_y = 0, time = arc_duration, easing=CUBIC_EASING | EASE_IN, flags = ANIMATION_PARALLEL)

			thing.glide_size = DELAY_TO_GLIDE_SIZE(1 / (temporal_throw ? thr.speed * get_temporal_field_rate(thing) : thr.speed))
			var/hit_thing = ( thr.throw_type & THROW_NO_CLIP ) ? null : thing.hit_check(thr)
			thr.error += thr.error > 0 ? -min(thr.dist_x, thr.dist_y) : max(thr.dist_x, thr.dist_y)
			thr.dist_travelled++
			thr.momentum -= max(0, T.get_gforce_fractional())
			if(!thing.throwing || hit_thing)
				end_throwing = TRUE
				break

		if(end_throwing)
			if (thr.throw_type & (THROW_PHASE | THROW_NO_CLIP))
				thing.event_handler_flags = initial(thing.event_handler_flags)
			thrown -= thr
			if(thr.end_throw_callback)
				if(thr.end_throw_callback.Invoke(thr)) // pass /datum/thrown_thing, return 1 to continue the throw, might be useful!
					thrown += thr
					continue
			if(!thing || thing.disposed)
				continue
			if(!(thr.throw_type & THROW_PEEL_SLIP) && !thing.avoid_animating)
				animate(thing)

			if(isliving(thing) && (thr.throw_type & THROW_PEEL_SLIP))
				var/mob/living/L = thing
				REMOVE_ATOM_PROPERTY(L, PROP_MOB_CANTMOVE, "peel_slip_\ref[thr]")

			thing.throw_end(thr.params, thrown_from=thr.thrown_from)
			SEND_SIGNAL(thing, COMSIG_MOVABLE_THROW_END, thr)

			var/list/atom/slip_objects = thr.params?["slip_objs"]
			if (length(slip_objects))
				for (var/atom/slip_obj as anything in slip_objects)
					SEND_SIGNAL(slip_obj, COMSIG_ATOM_SLIP_END, thing)

				thr.params["slip_objs"] = null

			var/mob/thrown_by = thr.thrown_by
			if (ismob(thrown_by) && !ON_COOLDOWN(thrown_by, "throw_spam", 5 SECONDS))
				for (var/mob/M in range(3, thrown_by))
					SEND_SIGNAL(M, COMSIG_MOB_THROW_ITEM_NEARBY, thing, thrown_by)

			if(thr.hitAThing)
				thr.params = null// if we hit something don't use the pixel x/y from the click params

			thing.throwing = 0
			thing.throw_unlimited = 0

			thing.throw_impact(get_turf(thing), thr)

			thing.throwforce -= thr.bonus_throwforce

			if(thr.target != thr.return_target && thing.throw_return)
				thing.throw_at(thr.return_target, thing.throw_range, thing.throw_speed)
	return TRUE

/datum/controller/throwing/proc/throws_of_atom(atom/movable/AM)
	RETURN_TYPE(/list/datum/thrown_thing)
	. = list()
	for(var/_thr in thrown)
		var/datum/thrown_thing/thr = _thr
		var/atom/movable/thing = thr.thing
		if(thing == AM)
			. += thr

#undef THROW_SPEED_COEFFICIENT
