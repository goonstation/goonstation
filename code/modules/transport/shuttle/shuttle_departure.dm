/area/shuttle/escape/move_contents_to(area/A, turftoleave, ignore_fluid, turf_to_skip)
	if (!A)
		return FALSE

	// Moving the walls changes what strip() gets back from view()
	var/list/lights = list()
	for (var/area/bay as anything in list(src, A))
		var/datum/turf_bounds/b = new(bay.contents)
		if (!b.z)
			continue
		for (var/turf/T as anything in block(b.left - RL_MaxRadius, b.bottom - RL_MaxRadius, b.z, \
				b.right + RL_MaxRadius, b.top + RL_MaxRadius, b.z))
			if (!T.RL_Lights)
				continue
			var/distance = max(b.left - T.x, T.x - b.right, b.bottom - T.y, T.y - b.top)
			for (var/datum/light/L as anything in T.RL_Lights)
				if (!L.enabled || L.radius < distance)
					continue
				L.disable(queued_run = TRUE)
				if (L.dirty_flags & D_ENABLE) // pending disable
					L.dirty_flags &= ~D_ENABLE
				else
					lights += L

	var/area/shuttle/escape/station/station = A
	if (istype(station))
		station.exposed_floor.Cut()
		for (var/turf/T in station)
			station.exposed_floor[T] = T.type

	// turf/New() updates all 8 neighbors too
	var/list/updates = list()
	src.pending_parallax_updates = updates
	A.pending_parallax_updates = updates
	. = ..()
	src.pending_parallax_updates = null
	A.pending_parallax_updates = null
	for (var/datum/light/L as anything in lights)
		if (!QDELETED(L))
			L.enable(queued_run = !(L.dirty_flags & D_MOVE))
	for (var/turf/T as anything in updates)
		T.update_parallax_occlusion_overlay(FALSE)

/area/shuttle/escape/station
	// Don't take the ground under the engines with us.
	var/list/exposed_floor = list()

	copy_turf(turf/source, turf/destination, turftoleave)
		var/original = src.exposed_floor[source]
		if (original == source.type)
			return
		// Terrainify can run while we're docked.
		if (ispath(original, /turf/space) && (source in station_repair.preconvert_turfs))
			return
		..()

/area/shuttle/escape/copy_turf(turf/source, turf/destination, turftoleave)
	var/area/shuttle/escape/station/station = destination.loc
	if (istype(station))
		station.exposed_floor -= destination

	if (turftoleave == /turf/space && istype(destination.loc, /area/shuttle/escape/transit) \
		&& source.RL_MulOverlay && !destination.RL_MulOverlay)
		destination.RL_MulOverlay = source.RL_MulOverlay
		source.RL_MulOverlay = null
		destination.RL_MulOverlay.set_loc(destination)

	..()
	var/image/mask = source.GetOverlayImage("foreground_parallax_occlusion_overlay")
	if (mask)
		destination.overlays -= mask
	if (istype(source, /turf/simulated/wall/auto))
		var/turf/simulated/wall/auto/wall = source
		if (wall.connect_image)
			destination.overlays -= wall.connect_image

/area/shuttle/escape/transit/new_parallax_occlusion_overlay(turf/T)
	var/image/overlay = ..()
	if (!istype(T, /turf/space))
		overlay.appearance_flags |= KEEP_APART // KEEP_TOGETHER draws the mask as a solid tile
	return overlay

/proc/set_shuttle_warp(mob/M, direction, enabled)
	if (!ismob(M))
		return
	var/warp = (direction & (NORTH | SOUTH)) ? /datum/overlayComposition/shuttle_warp : /datum/overlayComposition/shuttle_warp/ew
	var/datum/overlayComposition/effect = screenOverlayLibrary[warp]
	// update client.screen now, Life() can take a bit
	if (enabled)
		M.addOverlayComposition(warp)
		if (M.client && effect)
			M.client.screen |= effect.instances
	else
		M.removeOverlayComposition(warp)
		if (M.client && effect)
			M.client.screen -= effect.instances

/proc/shuttle_light(turf/T, turf/origin, source, layer = FLOAT_LAYER)
	var/image/light = image(source)
	light.appearance_flags = PIXEL_SCALE
	light.plane = FLOAT_PLANE
	light.layer = layer
	light.pixel_x += (T.x - origin.x) * world.icon_size
	light.pixel_y += (T.y - origin.y) * world.icon_size
	return light

/datum/shuttle_flight
	var/const/TILE_TIME = 1 SECOND / 8
	var/const/ACCEL_TIME = 6 SECONDS
	var/const/APPROACH_TIME = 7 SECONDS
	var/const/SKY_DELAY = 0.3 SECONDS
	var/const/RUNUP = ACCEL_TIME / (2 * TILE_TIME)
	var/const/PORTAL_TIME = 1.3 SECONDS
	var/const/PORTAL_RADIUS = 3
	var/const/DOCK_MARGIN = 10
	var/const/ENTRY_DEPTH = 4 // exhaust
	var/const/WINDOW_MARGIN = 15

	var/heading
	var/dx
	var/dy
	var/ship_length
	var/beam
	var/bow_offset
	var/datum/turf_bounds/bounds
	var/turf/center // transit
	var/turf/dock_center // station or centcom
	var/icon/vortex
	var/icon/rim
	var/icon/halo
	var/icon/lens
	var/icon/sky_mask
	var/icon/ship_mask
	var/list/lighting = list()
	var/list/glow = list()
	var/obj/overlay/tile_effect/shuttle_departure/view/dock/scenery
	var/obj/overlay/tile_effect/shuttle_departure/view/ship/ship
	var/list/skies = list()

	var/list/bay = list()
	var/list/rows = list()
	var/to_station
	var/landing = FALSE
	var/departure_distance
	var/approach_distance
	var/dock_time // world.time at takeoff or landing
	var/portal_offset
	var/braking_time
	var/braking_distance
	var/last_distance
	var/list/leading_edge = list()
	var/list/hit = list()

	New(turf/engine, to_station = FALSE)
		..()
		src.to_station = to_station
		src.heading = map_settings.escape_dir
		src.dx = (src.heading == EAST) - (src.heading == WEST)
		src.dy = (src.heading == NORTH) - (src.heading == SOUTH)

		var/area/dock = locate(to_station ? map_settings.escape_centcom : map_settings.escape_station)
		if (!src.set_dock(dock))
			return

		src.vortex = icon('icons/effects/64x64.dmi', "whole-massive")
		src.vortex.Blend(icon('icons/effects/64x64.dmi', "whole-unstable"), ICON_ADD)

		var/icon/front = icon('icons/effects/white.dmi', "")
		front.Scale(64, 64)
		for (var/i in 1 to 64)
			var/cut = 32 + round(6 - ((i - 32.5) / 8) ** 2, 1)
			front.DrawBox(null, i, 1, i, cut)
		front.Turn(dir_to_angle(src.heading))
		src.rim = new(src.vortex)
		src.rim.MapColors(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 8, 0, 0, 0, -7)
		src.rim.Blend(fcopy_rsc(front), ICON_MULTIPLY)

		src.halo = icon('icons/effects/160x160.dmi', "whole")
		src.halo.Scale(64, 64)
		src.lens = icon('icons/effects/overlays/lensing.dmi', "lensing_med2_hole")
		src.lens.Scale(64, 64)

		var/size = max(32, src.ship_length + 6, src.beam + 6) * world.icon_size
		src.sky_mask = icon('icons/effects/white.dmi', "")
		src.sky_mask.Scale(size, size)
		var/icon/strip = icon('icons/effects/white.dmi', "")
		strip.Scale(1, size)
		for (var/i in 1 to world.icon_size)
			strip.DrawBox(rgb(255, 255, 255, 255 * i / world.icon_size), 1, i, 1, i)
		src.ship_mask = icon(fcopy_rsc(strip)) // cheaper to fcopy_rsc() the 1px strip
		src.ship_mask.Scale(size, size)
		src.ship_mask.Turn(dir_to_angle(src.heading))

		if (!engine)
			return
		src.passenger_skies(dock, preparing = TRUE)
		var/obj/overlay/tile_effect/shuttle_departure/preview = new(engine)
		preview.render_target = "*shuttle_channel"
		preview.icon = src.sky_mask
		preview.overlays = list(image(src.ship_mask), image(src.vortex), image(src.rim), image(src.halo), image(src.lens))
		src.prepare_scenery(preview)
		SPAWN(5 SECONDS)
			qdel(preview)

	// min x and min y aren't necessarily on the same turf
	proc/set_dock(area/dock)
		var/area/transit = locate(map_settings.escape_transit)
		if (!dock || !transit || !(src.heading in cardinal))
			return FALSE
		var/datum/turf_bounds/bay = new(dock.contents)
		var/datum/turf_bounds/deck = new(transit.contents)
		if (!bay.z || !deck.z)
			return FALSE
		src.bounds = bay
		var/width = bay.right - bay.left + 1
		var/height = bay.top - bay.bottom + 1
		src.ship_length = src.dx ? width : height
		src.beam = src.dx ? height : width
		src.bow_offset = round(src.ship_length / 2)
		var/mid_x = round((width - 1 + (src.heading == WEST)) / 2)
		var/mid_y = round((height - 1 + (src.heading == SOUTH)) / 2)
		src.dock_center = locate(bay.left + mid_x, bay.bottom + mid_y, bay.z)
		src.center = locate(deck.left + mid_x, deck.bottom + mid_y, deck.z)
		return src.center && src.dock_center

	proc/dock_tiles(margin = src.DOCK_MARGIN, ahead = 0)
		var/datum/turf_bounds/bay = src.bounds
		var/forward_x = src.dx * ahead
		var/forward_y = src.dy * ahead
		return block(bay.left - margin + min(0, forward_x), bay.bottom - margin + min(0, forward_y), bay.z, \
			bay.right + margin + max(0, forward_x), bay.top + margin + max(0, forward_y), bay.z)

	proc/project_turf(turf/T, turf/origin, turf/target, distance = 0)
		return locate(target.x + T.x - origin.x + src.dx * distance, target.y + T.y - origin.y + src.dy * distance, target.z)

	proc/along_heading(turf/point, turf/origin)
		return (point.x - origin.x) * src.dx + (point.y - origin.y) * src.dy

	proc/distance_from_dock(elapsed, accel_time, runup)
		if (elapsed < accel_time)
			return runup * (elapsed / accel_time) ** 2
		return runup + (elapsed - accel_time) * (2 * runup / accel_time)

	proc/flight_distance()
		if (src.landing)
			return -src.distance_from_dock(max(0, src.dock_time - world.time), src.braking_time, src.braking_distance)
		return src.distance_from_dock(world.time - src.dock_time, src.ACCEL_TIME, src.RUNUP)

	proc/refresh_ship()
		if (src.ship.refresh())
			src.leading_edge.Cut()
			for (var/turf/T as anything in src.ship.tiles)
				if (!(get_step(T, src.heading) in src.ship.tiles))
					src.leading_edge += T

		var/distance = round(src.flight_distance(), 1)
		while (src.last_distance < distance)
			src.last_distance++
			for (var/turf/T as anything in src.leading_edge)
				// Some corners are mapped on /turf/space
				var/turf/front = get_step(T, src.heading)
				var/turf/deck = ((front in src.ship.space) && src.blocked(front)) ? front : T
				var/turf/outside = src.crossing_turf(deck, distance = src.last_distance)
				for (var/mob/living/M in outside)
					if (M.anchored || M.buckled || isintangible(M) || isdead(M) || (M in src.hit))
						continue
					if (src.blocked(deck))
						src.ram(M)
					else
						src.board(M, deck)

	proc/ram(mob/living/M)
		src.hit += M
		var/runup = src.landing ? src.braking_distance : src.RUNUP
		var/time = src.landing ? src.braking_time : src.ACCEL_TIME
		var/speed = 2 * runup * (1 SECOND) / time // tiles per second
		speed *= sqrt(min(1, abs(src.last_distance - 0.5) / runup))
		var/force = clamp(round(speed, 1), 1, 8)
		M.visible_message(SPAN_ALERT("The emergency shuttle slams into [M]!"), SPAN_ALERT("The emergency shuttle slams into you!"))
		M.TakeDamageAccountArmor("chest", 5 * force, 0, 0, DAMAGE_BLUNT)
		M.throw_at(get_edge_target_turf(M, src.heading), force, force / 10)

	// is_blocked_turf() includes mobs
	proc/blocked(turf/T, anchored_only = FALSE)
		if (T?.density)
			return TRUE
		for (var/obj/O in T)
			if (O.density && (!anchored_only || O.anchored))
				return TRUE
		return FALSE

	proc/stop_boarding()
		src.dock_time = null
		src.hit.Cut()
		for (var/mob/M in src.signal_procs)
			src.UnregisterSignal(M, COMSIG_MOVABLE_PRE_MOVE)

	proc/try_board(mob/living/M, turf/target, direction)
		if (M.z != src.dock_center.z || !M.client || M.buckled || !isturf(M.loc) || isdead(M))
			return
		if (!is_cardinal(direction) || get_step(M, direction) != target)
			return
		if ((M.event_handler_flags & MOVE_NOCLIP) || (M.throwing && (M in src.hit)))
			return
		var/turf/deck = src.crossing_turf(target, boarding = TRUE)
		if (!deck)
			return
		if (src.blocked(deck))
			return TRUE
		if (istype(deck, /turf/space))
			return
		var/turf/edge = get_step(deck, turn(direction, 180))
		if ((edge?.loc == deck.loc && !istype(edge, /turf/space)) || src.blocked(edge))
			return
		src.board(M, deck, target)

	proc/board(mob/living/M, turf/deck, turf/outside = M.loc)
		var/turf/start = M.loc
		var/atom/movable/screen/parallax_anchor/shuttle/sky
		if (!src.landing && M.client)
			sky = src.passenger_sky(M.client, preparing = TRUE)
		SPAWN(world.tick_lag)
			if (!M || M.buckled || isdead(M) || isnull(src.dock_time) || \
				(M.loc != outside && (M.loc == start || M.loc != get_step(outside, src.heading))) || \
				istype(deck, /turf/space) || src.blocked(deck))
				if (sky?.boarding)
					qdel(sky)
				return
			if (sky && M.client)
				src.move_sky(src.passenger_sky(M.client), deck)
			M.set_loc(deck)

	proc/crossing_turf(turf/T, boarding = FALSE, distance = src.flight_distance())
		if (isnull(src.dock_time) || T?.z != (boarding ? src.dock_center.z : src.center.z))
			return
		var/tiles = round(distance, 1)
		var/turf/deck = T
		if (boarding)
			deck = src.project_turf(T, src.dock_center, src.center, -tiles)
			if (!istype(deck?.loc, /area/shuttle/escape/transit))
				return

		var/ahead = distance + src.along_heading(deck, src.center)
		if (src.landing ? ahead < src.portal_offset : ahead > src.portal_offset)
			return
		return boarding ? deck : src.project_turf(T, src.center, src.dock_center, tiles)

	proc/prepare_scenery(atom/holder)
		if (!src.to_station)
			var/offset = src.bow_offset + src.launch_clearance()
			if (src.portal_offset != offset)
				src.portal_offset = offset
				QDEL_NULL(src.scenery)
		if (QDELETED(src.scenery))
			src.scenery = new(holder)
			src.scenery.origin = src.dock_center
			var/runway = src.to_station ? -src.DOCK_MARGIN : src.DOCK_MARGIN
			src.scenery.tiles = src.dock_tiles() - src.dock_tiles(0, ahead = runway)
			var/short_launch = !src.to_station && src.portal_offset < src.bow_offset + src.DOCK_MARGIN
			if (short_launch || station_repair.station_generator)
				for (var/turf/T as anything in src.scenery.tiles)
					if (short_launch && src.along_heading(T, src.dock_center) > src.portal_offset)
						src.scenery.tiles -= T
					else if (station_repair.station_generator && istype(T.loc, /area/space))
						src.scenery.tiles -= T
		else
			src.scenery.set_loc(holder)
		src.scenery.refresh()

	proc/prepare_ship(area/dock, area/transit)
		if (!src.center)
			return
		if (!src.to_station)
			src.passenger_skies(dock)
			src.prepare_scenery(src.center)
		src.ship = new
		src.ship.origin = src.center

		var/list/lights = list()
		var/list/ship_overlays = list()
		for (var/turf/T as anything in src.dock_tiles(1)) // +1 for starlight
			var/turf/deck
			if (T.loc == dock)
				deck = src.project_turf(T, src.dock_center, src.center)
				if (deck?.loc != transit)
					continue
				src.ship.tiles += deck
			// Donut 3's thrusters sit on the bay floor
			if (src.to_station && (!deck || (istype(T, /turf/unsimulated/floor/shuttlebay) && !T.opaque_atom_count)))
				continue
			var/image/light
			if (T.RL_MulOverlay)
				light = shuttle_light(T, src.dock_center, T.RL_MulOverlay.appearance)
				lights += light
			else if (istype(T, /turf/space) && T.fullbright && length(T.underlays))
				var/image/star = shuttle_light(T, src.dock_center, T.underlays[1])
				if (star.icon_state == "starlight")
					lights += star

			if (!deck)
				continue
			if (light)
				src.lighting[deck] = light
			if (T.RL_AddOverlay)
				var/image/glow = shuttle_light(T, src.dock_center, T.RL_AddOverlay.appearance, OVERLAY_EFFECT_LAYER_BASE + 1)
				ship_overlays += glow
				src.glow[deck] = glow

		var/image/light_map = new
		light_map.appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
		light_map.plane = FLOAT_PLANE
		light_map.layer = OVERLAY_EFFECT_LAYER_BASE
		light_map.blend_mode = BLEND_MULTIPLY
		if (src.to_station)
			light_map.alpha = 170 // no starlight at CentCom
		light_map.overlays = lights
		ship_overlays += light_map
		src.ship.overlays = ship_overlays

	// Check the whole width. The nose can clear a building that the wings won't.
	proc/launch_clearance()
		var/datum/turf_bounds/bay = src.bounds
		var/turf/edge = locate(src.dx > 0 ? bay.right : bay.left, src.dy > 0 ? bay.top : bay.bottom, bay.z)
		var/clearance = 0
		while ((edge = get_step(edge, src.heading)))
			var/turf/T = edge
			for (var/j in 1 to src.beam)
				if (!istype(T?.loc, /area/space) || src.blocked(T, anchored_only = TRUE))
					return max(0, clearance - src.PORTAL_RADIUS)
				T = get_step(T, src.dx ? NORTH : EAST)
			clearance++
		return max(0, clearance - src.PORTAL_RADIUS)

	proc/time_at_distance(distance)
		if (distance < src.RUNUP)
			return src.ACCEL_TIME * sqrt(distance / src.RUNUP)
		return src.ACCEL_TIME + (distance - src.RUNUP) * src.TILE_TIME

	proc/launch(area/transit)
		if (!src.ship)
			return
		var/distance = src.portal_offset - src.bow_offset + src.ship_length - 1 + src.ENTRY_DEPTH
		var/duration = src.time_at_distance(distance)
		src.departure_distance = distance + src.WINDOW_MARGIN

		var/list/plumes = list()
		for (var/obj/O in transit)
			if ((istype(O, /obj/fakeobject/shuttlethruster) || istype(O, /obj/machinery/shuttle/engine/propulsion)) && (O.loc in src.ship.tiles))
				plumes += src.exhaust_plume(O)
		if (length(plumes))
			var/obj/overlay/tile_effect/shuttle_departure/exhaust = new(src.center)
			exhaust.overlays = plumes
			src.ship.overlays += plumes
			exhaust.fade_after(duration, 0.5 SECONDS)
		src.fade_lighting(src.center)

		var/obj/overlay/tile_effect/shuttle_departure/carrier = src.project_ship(world.time)
		src.fly(src.ship, 1)
		src.fly(src.scenery, -1)
		for (var/atom/movable/screen/parallax_anchor/shuttle/sky as anything in src.skies)
			var/mob/passenger = sky.viewer?.mob
			if (get_area(passenger) == transit)
				src.move_sky(sky, get_turf(passenger))

		var/turf/portal_turf = get_steps(src.dock_center, src.heading, src.portal_offset)
		// keep the anchor in view for anyone boarding mid-flight
		var/obj/overlay/tile_effect/shuttle_departure/portal/channel = new(src.center)
		var/obj/overlay/tile_effect/shuttle_departure/ground = src.flight_ground()
		if (ground)
			src.fly(ground, -1)
		for (var/front in list(FALSE, TRUE))
			src.portal(portal_turf || src.dock_center, front, portal_turf ? 0 : src.portal_offset, duration)
			src.fly(src.portal(channel, front, src.portal_offset, duration), -1)

		SPAWN(src.ACCEL_TIME)
			if (src.scenery)
				var/limit = src.RUNUP + src.bow_offset - src.ship_length - src.WINDOW_MARGIN
				var/list/behind = list()
				for (var/turf/T as anything in src.scenery.tiles)
					if (src.along_heading(T, src.scenery.origin) < limit)
						behind += T
				src.scenery.tiles -= behind
				src.scenery.lights -= behind
				src.scenery.refresh(rebuild = TRUE)

		var/end = world.time + duration
		SPAWN(0.1 SECONDS)
			while (!isnull(src.dock_time) && !src.landing && world.time < end)
				src.scenery.refresh()
				src.refresh_ship()
				for (var/atom/movable/screen/parallax_anchor/shuttle/sky as anything in src.skies)
					if (get_area(sky.viewer?.mob) != transit)
						src.skies -= sky
						qdel(sky)
				sleep(0.1 SECONDS)
			qdel(carrier)
			QDEL_NULL(src.scenery)
			if (src.ship)
				src.ship.overlays -= plumes
			if (!isnull(src.dock_time) && !src.landing)
				src.stop_boarding()
				sleep(src.time_at_distance(src.departure_distance) - duration)
			qdel(channel)
			qdel(ground)
			QDEL_LIST(src.skies)
			src.sky_mask = null

	proc/project_ship(time)
		src.dock_time = time
		src.last_distance = round(src.flight_distance(), 1)
		for (var/client/C in clients)
			if (isliving(C.mob) && !isintangible(C.mob))
				src.RegisterSignal(C.mob, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(try_board))

		var/obj/overlay/tile_effect/shuttle_departure/view = new(src.dock_center)
		// 1 tile fade starting 1/4 tile past the portal
		var/edge = (src.portal_offset + (src.landing ? -1.25 : 0.25)) * world.icon_size + src.ship_mask.Width() / 2
		view.add_filter("channel", 1, alpha_mask_filter(x = src.dx * edge, y = src.dy * edge, icon = src.ship_mask, flags = src.landing ? 0 : MASK_INVERSE))
		view.vis_contents += src.ship
		src.refresh_ship()
		return view

	proc/exhaust_plume(obj/engine)
		var/image/plume = image('icons/effects/fire_chemical.dmi', "blue_full")
		// blue_full is 32x48 facing north
		var/length_scale = 1.65
		var/offset = world.icon_size / 2 + round(24 * length_scale) - 2
		plume.pixel_x = (engine.x - src.center.x) * world.icon_size - src.dx * offset
		plume.pixel_y = (engine.y - src.center.y) * world.icon_size - src.dy * offset - 8
		var/matrix/transform = matrix().Scale(0.6, length_scale)
		transform.Turn(dir_to_angle(turn(src.heading, 180)))
		plume.transform = transform
		plume.blend_mode = BLEND_ADD
		return plume

	proc/approach(seconds_left)
		var/remaining = seconds_left SECONDS
		// Long launch check
		if (!src.to_station && src.sky_mask && remaining > src.APPROACH_TIME)
			return
		if (seconds_left > SHUTTLETRANSITTIME - 15 || (src.landing && remaining > src.APPROACH_TIME))
			if (length(src.bay))
				src.clear_bay()
			return
		if (!length(src.bay))
			src.prepare_bay()
		if (src.landing || !length(src.bay))
			return

		var/seconds_to_load = max(1, (remaining - src.APPROACH_TIME) / (1 SECOND))
		for (var/i in 1 to ceil(length(src.rows) / seconds_to_load))
			src.prepare_row()
		if (remaining > src.APPROACH_TIME)
			return

		src.landing = TRUE
		src.braking_distance = min(16, src.approach_distance)
		src.braking_time = remaining * 2 * src.braking_distance / (src.approach_distance + src.braking_distance)
		src.ship.pixel_x = -src.dx * src.approach_distance * world.icon_size
		src.ship.pixel_y = -src.dy * src.approach_distance * world.icon_size
		src.bay += src.project_ship(world.time + remaining)
		src.dock(src.ship, remaining, 1)
		for (var/front in list(FALSE, TRUE))
			src.bay += src.portal(src.dock_center, front, src.portal_offset)
		SPAWN(0.1 SECONDS)
			while (src.landing && src.ship)
				src.scenery?.refresh()
				src.refresh_ship()
				sleep(0.1 SECONDS)

		var/closing_time = min(remaining, src.PORTAL_TIME)
		for (var/obj/overlay/tile_effect/shuttle_departure/effect as anything in src.bay)
			if (effect.loc == src.center)
				src.dock(effect, remaining, -1)
			if (istype(effect, /obj/overlay/tile_effect/shuttle_departure/portal))
				var/matrix/closed = matrix(effect.transform).Scale(0.1)
				if (src.to_station && effect.loc == src.dock_center && remaining > 2 * closing_time)
					var/matrix/open = effect.transform
					effect.transform = closed
					effect.alpha = 1 // BYOND skips the animation if alpha starts and ends at 0
					animate(effect, transform = open, alpha = 255, time = closing_time, easing = SINE_EASING)
					animate(time = remaining - 2 * closing_time)
					animate(transform = closed, alpha = 1, time = closing_time, easing = SINE_EASING)
				else
					animate(effect, transform = closed, alpha = 0, delay = remaining - closing_time, \
						time = closing_time, easing = SINE_EASING, flags = ANIMATION_PARALLEL)
			else if (!effect.alpha)
				animate(effect, alpha = 255, delay = remaining - closing_time, time = closing_time, easing = SINE_EASING, flags = ANIMATION_PARALLEL)

	proc/dock(atom/movable/effect, remaining, direction)
		var/cruise = (src.approach_distance - src.braking_distance) * world.icon_size * direction
		var/brake = src.braking_distance * world.icon_size * direction
		animate(effect, pixel_x = src.dx * cruise, pixel_y = src.dy * cruise, time = remaining - src.braking_time, flags = ANIMATION_RELATIVE)
		animate(pixel_x = src.dx * brake, pixel_y = src.dy * brake, time = src.braking_time, easing = QUAD_EASING | EASE_OUT, flags = ANIMATION_RELATIVE)

	proc/prepare_bay()
		src.stop_boarding()
		var/area/dock = locate(src.to_station ? map_settings.escape_station : map_settings.escape_centcom)
		if (!src.ship || !src.set_dock(dock))
			return

		var/lead = src.bow_offset + src.WINDOW_MARGIN
		var/stern = src.ship_length - 1 - src.bow_offset
		src.approach_distance = lead + stern + 0.5
		src.portal_offset = lead - src.approach_distance
		for (var/front in list(FALSE, TRUE))
			src.bay += src.portal(src.center, front, lead)

		if (src.to_station)
			src.prepare_scenery(src.center)
			src.scenery.pixel_x = src.dx * src.approach_distance * world.icon_size
			src.scenery.pixel_y = src.dy * src.approach_distance * world.icon_size
			src.bay += src.scenery
			var/obj/overlay/tile_effect/shuttle_departure/ground = src.flight_ground()
			if (ground)
				ground.pixel_x = src.scenery.pixel_x
				ground.pixel_y = src.scenery.pixel_y
				src.bay += ground
			if (station_repair.station_generator)
				return

		for (var/turf/T as anything in src.dock_tiles(src.to_station ? 0 : src.DOCK_MARGIN))
			if (istype(T, /turf/space) || (!src.to_station && T.loc != dock && !istype(T.loc, /area/centcom)))
				continue
			var/key = "[stern + src.along_heading(T, src.dock_center)]"
			src.rows[key] ||= list()
			src.rows[key] += T

	proc/prepare_row()
		var/key = src.rows[length(src.rows)]
		var/obj/overlay/tile_effect/shuttle_departure/strip = new(src.center)
		strip.name = "shuttle landing bay"
		strip.plane = PLANE_FLOOR
		strip.layer = AREA_LAYER
		strip.pixel_x = src.dx * src.approach_distance * world.icon_size
		strip.pixel_y = src.dy * src.approach_distance * world.icon_size
		if (text2num(key) < 0)
			strip.alpha = 0
		var/list/parts = list()
		for (var/turf/T as anything in src.rows[key])
			src.add_bay_tile(parts, T)
		strip.overlays = parts
		src.bay += strip
		src.rows -= key

	proc/add_bay_tile(list/parts, turf/T)
		var/image/floor_tile = src.bay_image(T)
		var/image/mask = T.GetOverlayImage("foreground_parallax_occlusion_overlay")
		if (mask)
			floor_tile.overlays -= mask
		parts += floor_tile
		for (var/obj/O in T)
			if (!O.anchored || !O.alpha || O.invisibility || istype(O, /obj/overlay/tile_effect))
				continue
			if (O.plane != PLANE_LIGHTING && O.plane != PLANE_SELFILLUM)
				parts += src.bay_image(O)

		if (T.opacity || !T.RL_MulOverlay)
			return
		var/image/light = shuttle_light(T, src.dock_center, T.RL_MulOverlay.appearance, OVERLAY_EFFECT_LAYER_BASE)
		// appearance doesn't include vis_contents
		var/obj/ambient/daylight = locate(/obj/ambient) in T.vis_contents
		if (daylight?.color && length(light.color) == 20)
			var/list/rgb = rgb2num(daylight.color)
			var/list/levels = light.color
			for (var/i in 1 to 3)
				levels[16 + i] += rgb[i] * daylight.alpha / (255 * 255)
			light.color = levels
		light.blend_mode = BLEND_MULTIPLY
		parts += light
		src.lighting[T] = light
		if (T.RL_AddOverlay)
			parts += shuttle_light(T, src.dock_center, T.RL_AddOverlay.appearance, OVERLAY_EFFECT_LAYER_BASE + 1)

	proc/bay_image(atom/A)
		var/image/part = image(A.appearance, dir = A.dir)
		part.pixel_x += (A.x - src.dock_center.x) * world.icon_size
		part.pixel_y += (A.y - src.dock_center.y) * world.icon_size
		part.plane = FLOAT_PLANE
		part.appearance_flags &= ~(TILE_BOUND | RESET_TRANSFORM | RESET_ALPHA | KEEP_APART)
		return part

	proc/land()
		if (src.landing)
			src.fade_lighting(src.dock_center)
		src.clear_bay()
		QDEL_NULL(src.ship)

	proc/clear_bay()
		src.stop_boarding()
		QDEL_LIST(src.bay)
		src.scenery = null
		src.rows.Cut()
		src.lighting.Cut()
		src.glow.Cut()
		src.landing = FALSE

	proc/capture_lighting(area/deck)
		for (var/turf/T in deck)
			if (istype(T, /turf/space))
				continue
			var/turf/target = src.project_turf(T, src.center, src.dock_center)
			if (target && T.RL_MulOverlay)
				src.lighting[target] = shuttle_light(T, src.center, T.RL_MulOverlay.appearance)
			if (target && T.RL_AddOverlay)
				src.glow[target] = shuttle_light(T, src.center, T.RL_AddOverlay.appearance)

	proc/fade_lighting(turf/destination)
		for (var/list/light_map in list(src.lighting, src.glow))
			if (!length(light_map))
				continue
			var/additive = light_map == src.glow
			var/obj/overlay/tile_effect/shuttle_departure/lights = new(destination)
			lights.name = "shuttle lighting"
			lights.plane = additive ? PLANE_SELFILLUM : PLANE_LIGHTING
			lights.layer = src.landing || additive ? LIGHTING_LAYER_FULLBRIGHT : LIGHTING_LAYER_ROBUST + 0.5
			if (additive)
				lights.blend_mode = BLEND_ADD
			var/list/overlays = list()
			for (var/turf/T as anything in light_map)
				var/image/light = light_map[T]
				light.layer = FLOAT_LAYER
				light.blend_mode = BLEND_OVERLAY
				overlays += light
			if (src.to_station && src.landing && !additive)
				overlays += src.scenery.overlays
			lights.overlays = overlays
			lights.fade_after(additive ? 0 : 0.5 SECONDS, additive ? 0.15 SECONDS : 2 SECONDS)
			light_map.Cut()

	proc/portal(atom/anchor, front, lead, duration = 0)
		var/obj/overlay/tile_effect/shuttle_departure/portal/face = new(anchor)
		var/outside = isturf(anchor) && anchor != src.center
		if (isobj(anchor))
			var/obj/channel = anchor
			face.vis_flags = 0
			channel.vis_contents += face
		face.icon = src.vortex
		face.layer = front ? NOLIGHT_EFFECTS_LAYER_BASE : AREA_LAYER + 0.5
		if (front)
			face.blend_mode = BLEND_ADD
			if (outside)
				face.color = "#241843"
			else
				face.icon = src.rim
				face.alpha = 128
		else
			var/image/spiral = image(src.halo)
			spiral.transform = matrix().Scale(1.6, 1.35)
			spiral.color = "#6e79ff"
			spiral.alpha = 205
			spiral.blend_mode = BLEND_ADD
			face.underlays += spiral
			var/image/distortion = image(src.lens)
			distortion.plane = PLANE_DISTORTION
			distortion.transform = matrix().Scale(2.5, 1.95)
			distortion.alpha = outside ? 88 : 52
			distortion.blend_mode = BLEND_OVERLAY
			face.underlays += distortion
			if (!outside)
				face.plane = PLANE_FLOOR
		var/center_offset = (src.beam % 2) / 2
		face.pixel_x += (src.dx ? src.dx * lead - 0.5 : -center_offset) * world.icon_size
		face.pixel_y += (src.dy ? src.dy * lead - 0.5 : -center_offset) * world.icon_size
		var/span = (src.beam + 6) / 2
		var/matrix/open = matrix().Scale(src.dx ? src.PORTAL_RADIUS : span, src.dy ? src.PORTAL_RADIUS : span)
		if (!duration)
			face.name = "Channel exit"
			if (front && !outside)
				open.Turn(180)
		if (!outside || !duration)
			face.transform = open
			return face
		face.alpha = 0
		var/arrival = src.time_at_distance(src.portal_offset - src.bow_offset)
		var/delay = max(0, arrival - 2 * src.PORTAL_TIME)
		var/open_time = clamp(arrival, 0.5 SECONDS, src.PORTAL_TIME)
		animate(face, delay = delay, transform = open, alpha = 255, time = open_time, easing = SINE_EASING)
		animate(time = duration - delay - open_time)
		animate(transform = matrix(), alpha = 1, time = src.PORTAL_TIME, easing = SINE_EASING)
		SPAWN(duration + src.PORTAL_TIME)
			qdel(face)

	proc/flight_ground()
		var/list/tiles = list()
		var/ahead = src.to_station ? 0 : max(0, src.portal_offset - src.bow_offset - src.WINDOW_MARGIN)
		for (var/turf/T as anything in src.dock_tiles(src.WINDOW_MARGIN, ahead))
			if (istype(T, /turf/space) && T.fullbright)
				continue
			if (T in src.scenery.tiles)
				continue
			var/offset = src.along_heading(T, src.dock_center)
			if (src.to_station ? offset < src.portal_offset : offset >= src.portal_offset)
				continue
			var/image/tile = src.bay_image(T)
			// Otherwise the ambient overlay covers the whole tile.
			for (var/image/overlay as anything in T.overlays)
				if (overlay.plane != FLOAT_PLANE)
					tile.overlays -= overlay
			tiles += tile
		if (!length(tiles))
			return

		var/obj/overlay/tile_effect/shuttle_departure/ground = new(src.center)
		ground.plane = PLANE_UNDERFLOOR
		ground.layer = TURF_LAYER
		ground.appearance_flags = PIXEL_SCALE
		var/datum/daynight_controller/daylight = daynight_controllers[map_settings.z_level_ambient_lighting["[src.dock_center.z]"]]
		ground.color = station_repair.ambient_light?.color || daylight?.light.color
		ground.overlays = tiles
		return ground

	proc/passenger_skies(area/dock, preparing = FALSE)
		for (var/client/viewer in clients)
			if (get_area(viewer.mob) == dock && (!preparing || viewer.parallax_controller))
				src.passenger_sky(viewer, preparing)

	proc/passenger_sky(client/viewer, preparing = FALSE)
		var/atom/movable/screen/parallax_anchor/shuttle/sky = locate() in viewer.screen
		if (!sky)
			sky = new(null, viewer, src.sky_mask)
		if (!preparing && sky.boarding)
			sky.boarding = FALSE
			viewer.parallax_controller?.remove_parallax_layer(sky.sources)
			src.skies += sky
		return sky

	proc/move_sky(atom/movable/screen/parallax_anchor/shuttle/sky, turf/deck)
		SPAWN(src.SKY_DELAY)
			if (QDELETED(sky) || isnull(src.dock_time) || src.landing)
				return
			var/elapsed = world.time - src.dock_time
			var/start = (src.portal_offset - src.along_heading(deck, src.center)) * world.icon_size + src.sky_mask.Width() / 2
			// Negative delays only work on the first animate()
			if (elapsed > src.ACCEL_TIME)
				start -= (elapsed - src.ACCEL_TIME) * world.icon_size / src.TILE_TIME
				elapsed = src.ACCEL_TIME
			var/edge = max(0, start - src.RUNUP * world.icon_size)
			var/accel_time = min(src.ACCEL_TIME, src.time_at_distance(start / world.icon_size))
			var/dm_filter/mask = sky.get_filter("channel")
			mask.x = src.dx * start
			mask.y = src.dy * start
			animate(mask, x = src.dx * edge, y = src.dy * edge, time = accel_time, delay = -elapsed, easing = QUAD_EASING | EASE_IN)
			if (edge)
				animate(x = 0, y = 0, time = edge / world.icon_size * src.TILE_TIME)
			for (var/atom/movable/screen/parallax_layer/stars in sky.vis_contents)
				var/speed = stars.parallax_render_source.parallax_value
				if (speed)
					src.fly(stars, -speed, elapsed)

	proc/fly(atom/movable/target, speed, elapsed = 0)
		var/pixels_x = src.dx * world.icon_size * speed
		var/pixels_y = src.dy * world.icon_size * speed
		if (elapsed)
			var/travelled = src.distance_from_dock(elapsed, src.ACCEL_TIME, src.RUNUP)
			target.pixel_x -= pixels_x * travelled
			target.pixel_y -= pixels_y * travelled
		animate(target, pixel_x = pixels_x * src.RUNUP, pixel_y = pixels_y * src.RUNUP, time = src.ACCEL_TIME, \
			delay = -elapsed, easing = QUAD_EASING | EASE_IN, flags = ANIMATION_RELATIVE | ANIMATION_PARALLEL)
		var/cruise = src.departure_distance - src.RUNUP
		if (cruise > 0)
			animate(pixel_x = pixels_x * cruise, pixel_y = pixels_y * cruise, time = cruise * src.TILE_TIME, flags = ANIMATION_RELATIVE)
		animate(time = 2 SECONDS) // otherwise it snaps back for a frame

/atom/movable/screen/parallax_anchor/shuttle
	// Changing planes restarts the animation
	layer = BACKGROUND_LAYER + 1
	var/client/viewer
	var/list/sources = list()
	var/boarding = TRUE

	New(loc, client/passenger, icon/mask)
		..()
		src.viewer = passenger
		var/datum/parallax_controller/controller = passenger.parallax_controller
		for (var/atom/movable/screen/parallax_render_source/source as anything in controller?.parallax_render_sources)
			if (source.plane != PLANE_PARALLAX)
				continue
			var/atom/movable/screen/parallax_layer/stars = controller.parallax_render_sources[source]
			src.vis_contents += list(source, stars)
			src.sources += source
			controller.anchor.vis_contents -= list(stars, source)
		if (!length(src.sources))
			var/datum/parallax_render_source_group/group = get_parallax_render_source_group(passenger.mob.z)
			for (var/atom/movable/screen/parallax_render_source/source as anything in group?.parallax_render_sources)
				if (source.plane != PLANE_PARALLAX || !source.tessellate)
					continue
				var/image/background = image(source.parallax_icon, source.parallax_icon_state)
				background.pixel_x = (world.icon_size - source.icon_width) / 2
				background.pixel_y = (world.icon_size - source.icon_height) / 2
				background.transform = matrix().Scale(2)
				src.underlays += background
				break
		src.add_filter("channel", 1, alpha_mask_filter(x = mask.Width(), icon = mask, flags = MASK_INVERSE))
		passenger.screen += src
		SPAWN(5 SECONDS)
			if (!QDELETED(src) && src.boarding)
				qdel(src)

	disposing()
		var/datum/parallax_controller/controller = src.viewer?.parallax_controller
		if (src.viewer)
			src.viewer.screen -= src
		for (var/atom/movable/screen/parallax_layer/stars in src.vis_contents)
			if (src.boarding)
				var/atom/movable/screen/parallax_render_source/source = stars.parallax_render_source
				if (controller?.parallax_render_sources[source] == stars)
					controller.anchor.vis_contents |= list(source, stars)
			else
				qdel(stars)
		src.viewer = null
		src.sources = null
		src.vis_contents = null
		..()

// vistarget also passes speech
/obj/overlay/tile_effect/shuttle_departure/view
	var/turf/origin
	var/list/tiles = list() // turf => RL_MulOverlay.appearance
	var/list/space = list()
	var/list/lights = list()
	var/obj/overlay/shuttle_mirror/terrain
	var/mirror_type = /obj/overlay/shuttle_mirror

	proc/refresh(rebuild = !src.terrain)
		for (var/turf/space/T in src.tiles)
			src.swap_tile(T, src.tiles, src.space)
			rebuild = TRUE

		// skip the starlight on /turf/space
		for (var/turf/T as anything in src.space)
			var/obj/overlay/shuttle_mirror/mirror = src.space[T]
			if (!istype(T, /turf/space))
				qdel(mirror)
				src.swap_tile(T, src.space, src.tiles)
				rebuild = TRUE
				continue
			if (!mirror)
				if (!length(T.contents) || (length(T.contents) == 1 && T.RL_MulOverlay))
					continue
				mirror = new src.mirror_type(src)
				mirror.pixel_x = (T.x - src.origin.x) * world.icon_size
				mirror.pixel_y = (T.y - src.origin.y) * world.icon_size
				src.space[T] = mirror
				src.vis_contents += mirror
			if (mirror.vis_contents ~! T.contents)
				mirror.vis_contents = T.contents

		if (rebuild)
			if (!src.terrain)
				src.terrain = new src.mirror_type(src)
				src.vis_contents += src.terrain
			// vis_contents lines up turfs relative to the bottom left corner
			src.terrain.vis_contents = src.tiles
			if (length(src.tiles))
				var/datum/turf_bounds/bounds = new(src.tiles)
				src.terrain.pixel_x = (bounds.left - src.origin.x) * world.icon_size
				src.terrain.pixel_y = (bounds.bottom - src.origin.y) * world.icon_size
		if (istype(src, /obj/overlay/tile_effect/shuttle_departure/view/dock))
			src.refresh_lights(rebuild)
		return rebuild

	proc/swap_tile(turf/T, list/old_tiles, list/new_tiles)
		old_tiles -= T
		new_tiles += T
		if (length(src.lights))
			src.lights -= T
			for (var/turf/neighbor in orange(1, T))
				if (src.lights[neighbor])
					src.tiles[neighbor] = null

	proc/refresh_lights(changed)
		for (var/turf/T as anything in src.tiles)
			if (src.tiles[T] == T.RL_MulOverlay?.appearance)
				continue
			src.tiles[T] = T.RL_MulOverlay?.appearance
			src.lights[T] = src.tile_lights(T)
			changed = TRUE
		if (changed)
			var/list/overlays = list()
			for (var/turf/T as anything in src.lights)
				if (src.lights[T])
					overlays += src.lights[T]
			src.overlays = overlays

	proc/tile_lights(turf/T)
		if (!src.tiles[T])
			return
		. = list(shuttle_light(T, src.origin, src.tiles[T], LIGHTING_LAYER_ROBUST))
		for (var/turf/space/space in orange(1, T))
			if (!space.fullbright || !length(space.underlays))
				continue
			var/image/star = image(space.underlays[1])
			if (star.icon_state != "starlight")
				continue
			var/static/list/edges = list()
			var/key = "[get_dir(space, T)]"
			if (!edges[key])
				var/icon/edge = icon(star.icon, star.icon_state)
				var/x_offset = (1 + T.x - space.x) * world.icon_size
				var/y_offset = (1 + T.y - space.y) * world.icon_size
				edge.Crop(x_offset + 1, y_offset + 1, x_offset + world.icon_size, y_offset + world.icon_size)
				edges[key] = edge
			var/image/spill = shuttle_light(T, src.origin, edges[key], LIGHTING_LAYER_BASE)
			spill.color = star.color
			spill.alpha = star.alpha
			spill.blend_mode = BLEND_ADD
			. += spill

/obj/overlay/tile_effect/shuttle_departure/view/ship
	vis_flags = VIS_INHERIT_ID | VIS_INHERIT_PLANE
	mirror_type = /obj/overlay/shuttle_mirror/ship

/obj/overlay/tile_effect/shuttle_departure/view/dock
	name = "shuttle dock"
	plane = PLANE_LIGHTING
	layer = TILE_EFFECT_OVERLAY_LAYER_LIGHTING
	blend_mode = BLEND_OVERLAY

/obj/overlay/shuttle_mirror
	mouse_opacity = 0
	vis_flags = VIS_INHERIT_ID

/obj/overlay/shuttle_mirror/ship
	vis_flags = VIS_INHERIT_ID | VIS_INHERIT_PLANE
	plane = FLOAT_PLANE

/obj/overlay/tile_effect/shuttle_departure/portal
	name = "Channel entrance"
	appearance_flags = 0

// move_contents_to() skips tile effects
/obj/overlay/tile_effect/shuttle_departure
	name = "departing emergency shuttle"
	plane = PLANE_ABOVE_LIGHTING
	layer = EFFECTS_LAYER_BASE
	appearance_flags = PIXEL_SCALE | KEEP_TOGETHER
	vis_flags = VIS_HIDE
	mouse_opacity = 0

	proc/fade_after(delay, duration)
		animate(src, alpha = 0, delay = delay, time = duration)
		SPAWN(delay + duration)
			qdel(src)
