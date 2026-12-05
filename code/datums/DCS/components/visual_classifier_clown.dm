#define BANANA_PINK "#ff5896"
#define BANANA_YELLOW "#ffde52"
#define BANANA_CREAM "#fff3d8"

/datum/component/visual_classifier/clown
	display_name = "B@NANA"
	boot_state = "banana"
	hud_type = /datum/hud/visual_classifier/clown
	callout_type = /datum/classifier_callout/banana
	control_types = list(/datum/targetable/classifier/power/banana, /datum/targetable/classifier/banananalysis, /datum/targetable/classifier/toggle_labels/banana)
	category_types = list(
		"PEEL" = list(/obj/item/bananapeel),
		"ICE" = list(/obj/decal/icefloor),
		"WET" = list(/obj/fluid),
	)
	category_colors = list("FUNNY" = BANANA_PINK, "SLIPS" = BANANA_CREAM, "PEEL" = BANANA_YELLOW, "ICE" = BANANA_CREAM, "SLICK" = BANANA_YELLOW, "WET" = BANANA_YELLOW, "LUBE" = BANANA_PINK, "LUBE+" = BANANA_PINK)
	var/tmp/list/impact_targets
	var/tmp/list/slip_by_group
	var/analysis_enabled = TRUE
	var/peel_limit = 3
	var/mob_marker_limit = 12

	scan_view(category)
		var/list/scene = view(src.viewer)
		var/list/visible = src.indexed_view(global.classifier_registry.slip_index, scene)
		if (src.analysis_enabled && visible != scene)
			for (var/mob/living/occupant in scene)
				visible += occupant
		return visible

	refresh_callouts(list/visible_atoms, announce = FALSE)
		src.slip_by_group = list()
		if (src.analysis_enabled && src.target_limit > 0 && src.can_scan())
			if (isnull(visible_atoms))
				visible_atoms = src.scan_view()
			src.impact_targets = list()
			src.update_guide(visible_atoms)
			visible_atoms |= src.impact_targets
			global.classifier_registry.banana_scanners |= src
		else
			src.clear_analysis()
		. = ..()
		src.impact_targets = null
		src.slip_by_group = null

	reset_display()
		src.clear_analysis()
		. = ..()

	proc/clear_analysis()
		global.classifier_registry.banana_scanners -= src
		var/datum/hud/visual_classifier/clown/hud = src.classifier_hud
		hud?.remove_old_marks(null)

	proc/saw_slip(atom/movable/hazard)
		if (!src.can_scan() || !src.analysis_enabled)
			return FALSE
		if (src.callouts?[hazard])
			return TRUE
		var/obj/fluid/spill = hazard
		if (istype(spill))
			for (var/obj/fluid/anchor in src.callouts)
				if (anchor.group == spill.group)
					return (get_turf(spill) in view(src.viewer))
		return FALSE

	proc/update_guide(list/visible_atoms)
		var/list/peels = list()
		for (var/obj/item/bananapeel/peel in visible_atoms)
			if (src.can_mark(peel, src.classify(peel)))
				peels[peel.loc] = TRUE
		var/datum/hud/visual_classifier/clown/hud = src.classifier_hud
		if (!length(peels) || src.peel_limit <= 0)
			hud.remove_old_marks(null)
			return
		var/list/marked = list()
		var/list/occupied = list()
		for (var/mob/living/occupant in visible_atoms)
			if (!occupant.alpha || occupant.invisibility > src.wearer.see_invisible || !isturf(occupant.loc))
				continue
			if (occupant.throws_can_hit_me && !occupant.lying && !occupant.buckled)
				occupied[occupant.loc] = occupant
			else
				occupied[occupant.loc] ||= TRUE
			if (length(marked) >= src.mob_marker_limit || occupant == src.wearer || !iscarbon(occupant))
				continue
			if (!occupant.GetComponent(/datum/component/banana_slip_counter) && src.can_mark(occupant, TRUE) && !occupant.lying && !occupant.buckled && !occupant.throwing && occupant.can_slip())
				hud.mark(occupant, "nearby", SOUTH)
				marked += occupant

		var/list/remaining = peels.Copy()
		for (var/i in 1 to min(src.peel_limit, length(peels)))
			var/turf/nearest
			var/best_distance = INFINITY
			for (var/turf/tile as anything in remaining)
				var/distance = get_dist(src.wearer, tile)
				if (distance < best_distance)
					nearest = tile
					best_distance = distance
			remaining -= nearest
			for (var/direction in cardinal)
				src.mark_route(nearest, direction, visible_atoms, peels, occupied, marked)
		hud.remove_old_marks(marked)

	proc/mark_route(turf/origin, direction, list/visible_atoms, list/peels, list/occupied, list/marked)
		var/list/lane = list()
		var/turf/previous = origin
		for (var/distance in 1 to 4)
			var/turf/tile = get_step(previous, direction)
			if (!(tile in visible_atoms) || peels[tile] || tile.density || LinkBlocked(previous, tile) || isliving(occupied[tile]))
				return
			var/obj/obstacle = src.first_obstacle(tile)
			if (obstacle)
				if (src.is_punchline(obstacle) && src.can_mark(obstacle, TRUE))
					src.impact_targets |= obstacle
					var/datum/hud/visual_classifier/clown/hud = src.classifier_hud
					for (var/turf/step_tile as anything in lane)
						if (!(step_tile in marked))
							hud.mark(step_tile, "arrow", direction)
							marked += step_tile
				return
			if (!occupied[tile])
				lane += tile
			previous = tile

	proc/first_obstacle(turf/tile)
		var/obj/storage/closet/catch_locker
		for (var/obj/obstacle in tile)
			if (obstacle.density && !istype(obstacle, /obj/window))
				return obstacle
			if (istype(obstacle, /obj/storage/closet))
				var/obj/storage/closet/locker = obstacle
				if (locker.open && locker.auto_close)
					catch_locker = locker
		return catch_locker

	proc/is_punchline(atom/obstacle)
		if (istype(obstacle, /obj/storage/closet))
			var/obj/storage/closet/locker = obstacle
			return locker.open && locker.auto_close && locker.can_close()
		if (istype(obstacle, /obj/table/glass))
			return TRUE
		if (istype(obstacle, /obj/machinery/vending))
			var/obj/machinery/vending/vendor = obstacle
			var/area/location = get_area(vendor)
			return vendor.can_fall && !vendor.fallen && !location.sanctuary
		return FALSE

	classify(atom/movable/target)
		if (src.analysis_enabled && ismob(target) && target.GetComponent(/datum/component/banana_slip_counter))
			return "SLIPS"
		if (target in src.impact_targets)
			return "FUNNY"
		. = ..()
		if (isitem(target))
			if (target.HasElement(/datum/element/slippery) && !istype(target.loc, /turf/space))
				return . || "SLICK"
			if (. == "PEEL")
				return null
		if (. != "WET" || !istype(target, /obj/fluid))
			return

		var/obj/fluid/puddle = target
		if (puddle.amt <= 0 || puddle.amt > puddle.max_slip_volume || puddle.avg_viscosity > puddle.max_slip_viscosity)
			return null
		var/datum/fluid_group/group = puddle.group
		if (!group?.reagents?.total_volume)
			return null
		var/slip = src.slip_by_group?[group]
		if (isnull(slip))
			slip = group.reagents.get_master_reagent_slippy()
			if (src.slip_by_group)
				src.slip_by_group[group] = slip
		switch (slip)
			if (0)
				return puddle.avg_viscosity < puddle.max_slip_viscosity ? "WET" : null
			if (-1)
				return "LUBE"
			if (-2)
				return "LUBE+"
		return null

	prefer_tile_target(atom/movable/target, category, atom/movable/previous)
		if (category == "SLIPS" && !ismob(previous))
			return TRUE
		if (ismob(previous) && !ismob(target))
			return FALSE
		return ..()

	caption_for(atom/movable/target, category)
		if (category == "SLIPS")
			var/datum/component/banana_slip_counter/counter = target.GetComponent(/datum/component/banana_slip_counter)
			var/caption = "SLIPS [counter.count]"
			if (length(caption) * CLASSIFIER_GLYPH_WIDTH > CLASSIFIER_LABEL_WIDTH - 4)
				return "[counter.count]X"
			return caption
		return ..()

/datum/component/banana_slip_counter
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/count = 0

	Initialize()
		. = ..()
		if (!ismob(src.parent))
			return COMPONENT_INCOMPATIBLE

/datum/visual_classifier_registry
	var/list/banana_scanners = list()

	proc/record_slip(atom/movable/hazard, mob/victim, peel_slide = FALSE)
		if (!istype(hazard, /obj/item/bananapeel) && !src.is_marked_slip_hazard(hazard))
			return
		if (peel_slide)
			for (var/datum/thrown_thing/slide as anything in global.throwing_controller.throws_of_atom(victim))
				if (!(slide.throw_type & THROW_PEEL_SLIP))
					continue
				if (slide.params["banana_slip_counted"])
					return
				slide.params["banana_slip_counted"] = TRUE
				break
		var/datum/component/banana_slip_counter/counter = victim.LoadComponent(/datum/component/banana_slip_counter)
		counter.count++

	proc/is_marked_slip_hazard(atom/movable/hazard)
		for (var/datum/component/visual_classifier/clown/scanner as anything in src.banana_scanners)
			if (scanner.saw_slip(hazard))
				return TRUE
		return FALSE

/datum/targetable/classifier/power/banana
	icon_state = "banana_survey"
	standby_icon_state = "banana_standby"

/image/classifier_frame/banana/set_frame_color(tint)
	var/static/list/palettes = list()
	var/icon/brackets = palettes[tint]
	if (!brackets)
		var/accent = tint == BANANA_PINK ? BANANA_YELLOW : BANANA_PINK
		brackets = icon(/image/classifier_frame::icon)
		brackets.SwapColor("#dadada", accent)
		brackets.SwapColor("#b2b2b2", accent)
		brackets.SwapColor("#ffffff", tint)
		palettes[tint] = brackets
	src.icon = brackets

/datum/classifier_callout/banana
	image_type = /image/classifier_frame/banana

	build_readout(left, bottom)
		var/mutable_appearance/chip = ..()
		chip.color = src.tint
		return chip

/datum/targetable/classifier/toggle_labels/banana
	icon_state = "banana_labels"

/datum/targetable/classifier/banananalysis
	name = "Banananalysis"
	desc = "Toggle automatic slide routes and slip counts. Chevrons lead from nearby peels to objects marked FUNNY."
	icon_state = "banana_analyze"

	refresh_state()
		var/datum/component/visual_classifier/clown/scanner = src.scanner
		src.icon_state = scanner.enabled && scanner.analysis_enabled ? initial(src.icon_state) : "banana_analyze_off"

	cast()
		. = ..()
		var/datum/component/visual_classifier/clown/scanner = src.scanner
		scanner.analysis_enabled = !scanner.analysis_enabled
		scanner.update_controls()
		if (scanner.classifier_hud)
			scanner.refresh_callouts()
		boutput(src.holder.owner, SPAN_NOTICE("Banananalysis [scanner.analysis_enabled ? "enabled" : "disabled"]."))

/datum/hud/visual_classifier/clown
	var/list/marks = list()

	add_client(client/viewer)
		. = ..()
		for (var/atom/anchor as anything in src.marks)
			viewer.images |= src.marks[anchor]

	remove_client(client/viewer)
		for (var/atom/anchor as anything in src.marks)
			viewer.images -= src.marks[anchor]
		. = ..()

	proc/mark(atom/anchor, state, direction)
		var/image/classifier_frame/mark = src.marks[anchor]
		if (!mark)
			mark = new('icons/effects/classifier_banana_guide.dmi', anchor, state, dir = direction)
			src.marks[anchor] = mark
			for (var/client/viewer as anything in src.clients)
				viewer.images += mark
		else if (mark.dir != direction)
			mark.dir = direction

	proc/remove_old_marks(list/keep)
		for (var/atom/anchor as anything in src.marks)
			if (anchor in keep)
				continue
			var/image/mark = src.marks[anchor]
			for (var/client/viewer as anything in src.clients)
				viewer.images -= mark
			src.marks -= anchor
			qdel(mark)

#undef BANANA_PINK
#undef BANANA_YELLOW
#undef BANANA_CREAM
