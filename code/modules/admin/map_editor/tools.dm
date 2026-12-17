/// queued deletes are still on the turf. ignore them so we can get at the next obj in the stack
/datum/map_editor/proc/editable_prop(obj/O, turf/T)
	if (!O || O.loc != T || O.invisibility > src.user.see_invisible)
		return FALSE
	if (length(src.batch_strokes) && src.pending.removals[O.weakref])
		return FALSE
	return map_editor_type_allowed(O.type)

/datum/map_editor/proc/stack_entry_valid(atom/A)
	if (!src.inspected || !A)
		return FALSE
	if (isobj(A))
		return src.layers["Objects"] && src.editable_prop(A, src.inspected)
	return A == src.inspected || A == src.inspected.loc

/datum/map_editor/proc/above(obj/O, obj/other)
	return O.plane > other.plane || (O.plane == other.plane && O.layer >= other.layer)

/datum/map_editor/proc/top_object(turf/T)
	if (!T || !src.layers["Objects"])
		return
	if (T == src.inspected && src.targeted)
		var/obj/focus = src.targeted.deref()
		return src.editable_prop(focus, T) ? focus : null
	var/obj/top
	for (var/obj/O in T)
		if (src.editable_prop(O, T) && (!top || src.above(O, top)))
			top = O
	return top

/// the canvas eats the mouse events so we have to check the icon ourselves
/datum/map_editor/var/list/hit_icons = list()

/datum/map_editor/proc/pointed_object(turf/T, tool = src.current_tool())
	if (!T || !src.layers["Objects"])
		return
	// a click shouldn't lock us out of clicking a different object on the same tile
	var/check_pixel = src.target_from_click && (tool == "Move" || tool == "Pick")
	if ((src.inspected == T && src.targeted && !check_pixel) || isnull(src.pointer_pixel_x))
		return src.top_object(T)
	var/masked = src.masked(tool)
	var/obj/top
	for (var/obj/O in range(1, T))
		if (!O.icon || !O.alpha || !isturf(O.loc) || (top && !src.above(O, top)))
			continue
		var/x = src.pointer_pixel_x + 1 + (T.x - O.x) * world.icon_size - O.pixel_x
		var/y = src.pointer_pixel_y + 1 + (T.y - O.y) * world.icon_size - O.pixel_y
		if (x < 1 || y < 1 || (masked && !map_editor_in_rectangle(O.loc, src.selection)))
			continue
		var/key = "\ref[O.icon] [O.dir] [O.icon_state]"
		var/icon/frame = src.hit_icons[key]
		if (!frame)
			if (length(src.hit_icons) >= 64)
				src.hit_icons.Cut()
			frame = icon(O.icon, O.icon_state, O.dir, 1)
			// auto windows face NE but the dmi only has a south sprite
			if (O.dir != SOUTH && !length(icon_states(frame)))
				frame = icon(O.icon, O.icon_state, SOUTH, 1)
			src.hit_icons[key] = frame
		if (x <= frame.Width() && y <= frame.Height() && frame.GetPixel(x, y) && src.editable_prop(O, O.loc))
			top = O
	return top

/datum/map_editor/proc/paint_target(turf/T, list/tiles, tool)
	if (src.brush_radius || length(tiles) > 1 || !(tool in list("Add", "Replace", "Delete")))
		return src.top_object(T)
	return src.anchor ? src.drag_object() : src.pointed_object(T, tool)

/datum/map_editor/proc/dismiss_inspection()
	src.inspected = null
	src.targeted = null
	src.stack.Cut()

/datum/map_editor/proc/inspect_at(turf/T)
	src.targeted = null
	src.target_from_click = FALSE
	var/obj/O = src.pointed_object(T, "Inspect")
	src.inspect_tile(O?.loc || T)
	if (O in src.stack)
		src.targeted = get_weakref(O)

/datum/map_editor/proc/inspect_tile(turf/T)
	var/const/stack_limit = 32
	if (T != src.inspected)
		src.targeted = null
	src.variants = null
	src.inspected = T
	src.stack.Cut()
	if (src.layers["Objects"])
		for (var/obj/O in T)
			if (!src.editable_prop(O, T))
				continue
			var/index = 1
			for (var/obj/other as anything in src.stack)
				if (src.above(O, other))
					break
				index++
			if (index <= stack_limit)
				src.stack.Insert(index, O)
				if (length(src.stack) > stack_limit)
					src.stack.Cut(stack_limit + 1)
	if (src.targeted && !(src.targeted.deref() in src.stack))
		src.targeted = null
	src.stack += T
	src.stack += T.loc

/datum/map_editor/proc/stack_action(action, atom/A, list/params)
	if (!(A in src.stack) || !src.stack_entry_valid(A))
		src.status = "The tile changed. Inspect it again."
		src.dismiss_inspection()
		return
	switch (action)
		if ("variables")
			src.owner.debug_variables(A)
		if ("replaceAll")
			if ((isobj(A) && ispath(src.brush.path, /obj)) || (isturf(A) && ispath(src.brush.path, /turf)))
				src.paint_tiles(src.selection, "Replace", match_type = A.type)
		if ("pick")
			src.set_brush(A.type, zone = isarea(A) ? A : null, sample = A)
		if ("focus")
			if (isobj(A))
				src.focus_object(A)
		if ("adjust")
			var/direction = params["direction"]
			if (isobj(A) && isnum(params["x"]) && isnum(params["y"]) && (direction in alldirs))
				src.move_object(A, src.inspected, round(params["x"]) - A.pixel_x, round(params["y"]) - A.pixel_y, direction)
		if ("delete", "replace")
			if (isobj(A) && (action == "delete" || ispath(src.brush.path, /obj)))
				src.paint_tiles(list(src.inspected), capitalize(action), specific = A)

/datum/map_editor/proc/focus_object(obj/O, clicked = FALSE)
	if (clicked)
		src.inspect_tile(O.loc)
	src.target_from_click = clicked
	src.targeted = get_weakref(O)
	src.corner = null
	src.tool = "Move"
	src.status = "[O.name] - Drag to move or Alt-drag to offset."

/datum/map_editor/proc/cycle_stack(turf/T, step)
	if (T != src.inspected || !src.targeted)
		src.inspect_at(T)
	else
		src.inspect_tile(T)
	var/count = length(src.stack) - 2
	if (!count)
		src.status = "No editable objects here."
		return
	var/current = src.targeted ? src.stack.Find(src.targeted.deref()) : 1
	src.focus_object(src.stack[1 + (current - 1 + step + count) % count])

/// don't delete whatever happened to be underneath it
/datum/map_editor/proc/lost_target(turf/T)
	if (src.targeted && src.inspected == T && !src.top_object(T))
		src.dismiss_inspection()
		src.status = "The selected object moved or disappeared. Inspect the tile again."
		return TRUE
	return FALSE

/datum/map_editor/proc/erase_targets(turf/T, list/tiles, whole_tile, obj/specific, match_type)
	if (specific)
		return list(specific)
	var/list/targets
	if (src.layers["Objects"])
		if (!match_type && !whole_tile && !src.brush_radius && length(tiles) <= 1)
			var/obj/O = src.paint_target(T, tiles, "Delete")
			return O ? list(O) : null
		for (var/obj/O in T)
			if ((!match_type || O.type == match_type) && src.editable_prop(O, T))
				LAZYLISTADD(targets, O)
	if (src.layers["Turfs"] && (whole_tile || !src.layers["Objects"]) && T.type != /turf/space)
		LAZYLISTADD(targets, T)
	return targets

/datum/map_editor/proc/paint_tiles(list/tiles, tool, alt, obj/specific, match_type)
	if (src.busy)
		return
	src.busy = TRUE
	var/datum/map_edit/edit = src.plan_paint(tiles, tool, alt, specific, match_type)
	src.busy = FALSE
	src.submit(edit)

/datum/map_editor/proc/plan_paint(list/tiles, tool, alt, obj/specific, match_type)
	if (tiles != src.selection && tool != "Flood" && src.masked(tool))
		tiles = map_editor_clip(tiles, src.selection)
		if (!length(tiles))
			src.status = "Outside the paint mask. Press M to unlock."
			return
	if ((tool == "Fill" || tool == "Flood") && length(tiles) > src.max_fill_tiles)
		src.status = src.fill_limit_message(tool)
		return
	var/replace = tool == "Replace" || alt
	var/layer = src.brush_layer()
	var/replace_stack = ispath(match_type, /obj)
	if (tool != "Delete" && !src.layers[layer])
		src.status = "Enable [layer] to paint this layer."
		return
	var/datum/map_edit/edit = new("[tool] [src.brush.path]")
	if (tool == "Delete")
		edit.label = alt ? "Delete tiles" : "Delete"
	else if (match_type)
		edit.label = "Replace [match_type] with [src.brush.path]"
		edit.destructive = TRUE

	for (var/turf/T as anything in tiles)
		LAGCHECK(LAG_LOW)
		if (QDELETED(src))
			return
		if (src.targeted && !match_type && (tool == "Delete" || replace) && src.lost_target(T))
			return
		if (tool == "Delete" || replace_stack)
			var/list/targets = src.erase_targets(T, tiles, alt, specific, match_type)
			for (var/atom/target as anything in targets)
				if (isturf(target))
					edit.paint(T, /turf/space)
				// a single click can hit a sprite hanging over from the next tile
				else if (length(targets) == 1 || target?.loc == T)
					edit.remove(target, src.get_piece(target), replace_stack ? src.brush : null)
				LAGCHECK(LAG_LOW)
				if (QDELETED(src))
					return
			continue
		switch (layer)
			if ("Areas")
				edit.assign_area(T, src.brush_area)
			if ("Turfs")
				if (!match_type || T.type == match_type)
					edit.paint(T, src.brush.path, src.brush.direction)
			if ("Mobs")
				edit.add(new /datum/map_change/mob_spawn(T, src.brush.path, src.brush.direction), "Spawn [src.brush.path]")
			if ("Objects")
				var/obj/target = replace ? (specific || src.paint_target(T, tiles, tool)) : null
				if (target)
					edit.remove(target, src.get_piece(target), src.brush)
				else if (tool != "Replace")
					edit.place(T, src.brush)
	return edit

/datum/map_editor/proc/move_object(obj/O, turf/end, dx, dy, direction, operation)
	if (!O || !isturf(O.loc) || !end)
		return
	var/datum/map_change/move/move = new(src.get_piece(O), end, dx, dy, direction, operation)
	if (!move.has_changes())
		return
	var/datum/map_edit/edit = new("[operation || "Move"] [O.type]")
	edit.add(move, edit.label)
	src.submit(edit)

/datum/map_editor/proc/translate(list/tiles, dx, dy)
	var/turf/low = tiles[1]
	var/turf/high = tiles[length(tiles)]
	return src.rectangle(locate(low.x + dx, low.y + dy, low.z), locate(high.x + dx, high.y + dy, high.z))

/datum/map_editor/proc/move_selection(list/destinations, operation, include_terrain = FALSE)
	src.busy = TRUE
	var/datum/map_edit/edit = src.plan_move(destinations, operation, include_terrain)
	src.busy = FALSE
	src.submit(edit)

/datum/map_editor/proc/plan_move(list/destinations, operation, include_terrain = FALSE)
	var/turf/low = src.selection[1]
	var/turf/high = src.selection[length(src.selection)]
	var/width = high.x - low.x + 1
	var/height = high.y - low.y + 1
	if (operation)
		include_terrain = TRUE
		destinations = src.selection
		if (width != height && (operation == "Clockwise" || operation == "Counterclockwise"))
			// round each half separately so turning an odd by even selection back doesn't shift it a tile
			var/shift = round(width / 2) - round(height / 2)
			var/left = low.x + shift
			var/bottom = low.y - shift
			destinations = src.rectangle(locate(left, bottom, low.z), locate(left + height - 1, bottom + width - 1, low.z))
	if (!length(destinations))
		src.status = "The selection would extend beyond the map."
		return
	var/datum/map_edit/edit = new("[operation || "Move"] selection")
	edit.selection_before = src.selection
	edit.selection_after = destinations
	for (var/index in 1 to length(src.selection))
		LAGCHECK(LAG_LOW)
		if (QDELETED(src))
			return
		var/turf/T = src.selection[index]
		var/turf/destination = destinations[operation ? map_editor_transform_index(index, width, height, operation) : index]
		if (include_terrain && src.layers["Areas"])
			edit.assign_area(destination, T.loc)
		if (include_terrain && src.layers["Turfs"])
			edit.paint(destination, T.type, operation ? map_editor_transform_dir(T.dir, operation) : T.dir)
			if (destinations != src.selection && !map_editor_in_rectangle(T, destinations))
				edit.paint(T, /turf/space)
		if (src.layers["Objects"])
			for (var/obj/O in T)
				LAGCHECK(LAG_LOW)
				if (QDELETED(src))
					return
				if (!src.editable_prop(O, T))
					continue
				var/datum/map_change/move/move = new(src.get_piece(O), destination, operation = operation)
				if (move.has_changes())
					edit.add(move, "Move [O.type]")
	return edit
