/datum/map_editor
	var/image/cursor
	var/list/marks = list()
	var/list/stamp_images = list()
	var/list/review_images = list()
	var/list/review_blocks = list()
	var/const/stamp_block_size = 8
	var/list/ghosts = list()
	var/ghost_count = 0
	var/ghost_limit

/datum/map_editor/proc/next_ghost(atom/target)
	RETURN_TYPE(/image)
	var/image/ghost
	if (++src.ghost_count > length(src.ghosts))
		ghost = src.marker(target)
		src.ghosts += ghost
		src.owner.images += ghost
	else
		ghost = src.ghosts[src.ghost_count]
		if (ghost.loc != target)
			ghost.loc = target
	ghost.override = isobj(target)
	return ghost

/datum/map_editor/proc/project(atom/target, atom/path, direction, offset_x = 0, offset_y = 0, atom/source, datum/map_piece/piece, removing = FALSE, selected = FALSE, grouped = FALSE)
	if (!grouped && (!target || src.ghost_count >= src.ghost_limit))
		return
	var/resource = source?.icon || get_initial_icon(path)
	if (!resource)
		return
	var/image/ghost
	if (grouped)
		ghost = image(resource, dir = direction || initial(path.dir))
	else
		ghost = src.next_ghost(target)
		ghost.icon = resource
		ghost.dir = direction || initial(path.dir)
	ghost.alpha = selected ? 255 : 175
	ghost.layer = NOLIGHT_EFFECTS_LAYER_BASE + (ispath(path, /turf) ? 1 : 2)
	ghost.icon_state = source ? source.icon_state : (piece ? piece.display_state() : initial(path.icon_state))
	ghost.color = removing ? "#ff7777" : (source ? source.color : piece?.tint)
	if (!grouped && (removing || selected))
		ghost.filters = filter(type = "outline", size = 1, color = removing ? "#ff5454" : "#7cf5ff")
	else if (length(ghost.filters))
		ghost.filters = null
	ghost.pixel_x = offset_x
	ghost.pixel_y = offset_y
	return ghost

/datum/map_editor/proc/project_piece(turf/T, datum/map_piece/piece, atom/source, grouped = FALSE)
	return src.project(T, piece.path, piece.direction, piece.pixel_x, piece.pixel_y, source, piece, grouped = grouped)

/datum/map_editor/proc/clear_review_blocks()
	if (length(src.review_images))
		src.owner?.images -= src.review_images
		src.review_images = list()
	src.review_blocks.Cut()

/// hafgan alone was moving some 9000 images per mousemove
/datum/map_editor/proc/preview_blocks(turf/origin, review = FALSE)
	var/list/visible = list()
	var/list/missing
	var/list/bounds
	if (review)
		bounds = src.visible_tiles(bounds_only = TRUE)
	else if (origin)
		var/turf/corner = src.clipboard.far_corner(origin)
		if (corner)
			bounds = src.visible_tiles(0, origin, corner, bounds_only = TRUE)
	if (length(bounds))
		var/turf/low = bounds[1]
		var/turf/high = bounds[2]
		if (review)
			origin = locate(1, 1, low.z)
		var/size = src.stamp_block_size
		var/left = low.x - origin.x
		var/bottom = low.y - origin.y
		for (var/row in bottom - (bottom % size) to high.y - origin.y step size)
			for (var/column in left - (left % size) to high.x - origin.x step size)
				var/turf/start = review ? locate(column + 1, row + 1, origin.z) : null
				var/image/group = src.stamp_block(column, row, start)
				if (!group)
					continue
				group.loc = locate(origin.x + max(column, left), origin.y + max(row, bottom), origin.z)
				group.pixel_x = min(0, column - left) * world.icon_size
				group.pixel_y = min(0, row - bottom) * world.icon_size
				visible += group
				if (!length(group.overlays))
					LAZYLISTADD(missing, group)
	var/list/previous = review ? src.review_images : src.stamp_images
	if (length(previous))
		src.owner?.images -= previous - visible
	if (length(visible))
		src.owner.images += visible - previous
	if (review)
		src.review_images = visible
	else
		src.stamp_images = visible
	if (length(missing))
		SPAWN(0)
			for (var/image/group as anything in missing)
				if (src.busy || (review ? src.review_images : src.stamp_images) != visible)
					return
				var/x = group.loc.x + group.pixel_x / world.icon_size
				var/y = group.loc.y + group.pixel_y / world.icon_size
				if (review)
					src.draw_review_block(group, locate(x, y, origin.z))
				else
					src.draw_stamp_block(group, x - origin.x, y - origin.y)
				LAGCHECK(LAG_LOW)

/datum/map_editor/proc/stamp_block(left, bottom, turf/start)
	RETURN_TYPE(/image)
	var/list/cache = start ? src.review_blocks : src.clipboard.preview_blocks
	var/key = start || "[left],[bottom]"
	if (key in cache)
		return cache[key]
	var/image/group = src.marker()
	group.icon = null
	cache[key] = group
	return group

/datum/map_editor/proc/draw_review_block(image/group, turf/start)
	var/list/sprites = list()
	var/undo = src.pending_replay == "Undo"
	var/removals = src.pending.only_removals(undo)
	var/size = src.stamp_block_size
	var/turf/end = locate(min(world.maxx, start.x + size - 1), min(world.maxy, start.y + size - 1), start.z)
	for (var/turf/T as anything in block(start, end))
		var/list/changes = src.pending.tiles[T]
		if (!length(changes))
			continue
		var/mutable_appearance/mark = mutable_appearance('icons/misc/map_editor.dmi', "marker", NOLIGHT_EFFECTS_LAYER_BASE)
		mark.color = T == src.blocked_tile ? "#ff4646" : (removals ? "#ff7777" : "#ffbc51")
		mark.pixel_x = (T.x - start.x) * world.icon_size
		mark.pixel_y = (T.y - start.y) * world.icon_size
		sprites += mark
		if (removals)
			continue
		for (var/datum/map_change/change as anything in changes)
			var/image/sprite = change.preview(src, T, undo, grouped = TRUE)
			if (sprite)
				sprite.pixel_x += mark.pixel_x
				sprite.pixel_y += mark.pixel_y
				sprites += sprite
	if (length(sprites))
		group.overlays = sprites
	else
		src.review_blocks[start] = null

/datum/map_editor/proc/draw_stamp_block(image/group, left, bottom)
	var/datum/map_stamp/stamp = src.clipboard
	var/list/sprites = list()
	for (var/row in bottom to min(bottom + src.stamp_block_size, stamp.height) - 1)
		for (var/column in left to min(left + src.stamp_block_size, stamp.width) - 1)
			var/datum/map_stamp_cell/cell = stamp.cells[1 + column + row * stamp.width]
			var/edges = (column == 0 ? WEST : 0) | (column == stamp.width - 1 ? EAST : 0) | \
				(row == 0 ? SOUTH : 0) | (row == stamp.height - 1 ? NORTH : 0)
			var/offset_x = (column - left) * world.icon_size
			var/offset_y = (row - bottom) * world.icon_size
			var/mutable_appearance/mark = mutable_appearance('icons/misc/map_editor.dmi', "edge[edges]", NOLIGHT_EFFECTS_LAYER_BASE)
			mark.color = "#56bdff"
			mark.pixel_x = offset_x
			mark.pixel_y = offset_y
			sprites += mark
			if (src.layers["Turfs"] && cell?.terrain)
				src.stamp_sprite(sprites, offset_x, offset_y, cell.terrain, cell.direction)
			if (src.layers["Areas"] && cell?.zone)
				src.stamp_sprite(sprites, offset_x, offset_y, cell.zone.type)
			for (var/datum/map_piece/piece as anything in cell?.pieces)
				if (src.layers[piece.layer()])
					src.stamp_sprite(sprites, offset_x, offset_y, piece.path, piece.direction, piece)
	group.overlays = sprites

/datum/map_editor/proc/stamp_sprite(list/sprites, offset_x, offset_y, atom/path, direction, datum/map_piece/piece)
	var/image/sprite = src.project(null, path, direction, offset_x + piece?.pixel_x, offset_y + piece?.pixel_y, piece = piece, grouped = TRUE)
	if (sprite)
		sprites += sprite

/datum/map_editor/proc/preview_stroke(list/tiles, list/visible, tool)
	switch (tool)
		if ("Fill", "Line", "Add", "Replace", "Flood")
			if (src.layers[src.brush.layer()])
				var/replace = ispath(src.brush.path, /obj) && (tool == "Replace" || (src.anchor && src.alt))
				var/image/sample
				for (var/turf/T as anything in visible)
					if (src.ghost_count >= src.ghost_limit)
						break
					var/obj/target = replace ? src.paint_target(T, tiles, tool) : null
					if (replace && tool == "Replace" && !target)
						continue
					var/turf/destination = target?.loc || T
					if (!sample)
						sample = src.project_piece(destination, src.brush)
					else
						var/image/ghost = src.next_ghost(destination)
						ghost.appearance = sample.appearance
						// apparently copying appearance doesn't copy dir
						ghost.dir = sample.dir
		if ("Delete")
			// an outline filter per obj gets expensive real quick
			if (length(tiles) > src.review_threshold)
				return
			var/clear = src.anchor ? src.alt : (src.owner.keys_modifier & MODIFIER_ALT)
			for (var/turf/T as anything in visible)
				if (src.ghost_count >= src.ghost_limit)
					break
				for (var/atom/target as anything in src.erase_targets(T, tiles, clear))
					src.project_removal(target)
		if ("Move")
			var/obj/O = src.drag_object()
			if (!O)
				return
			if (src.alt)
				src.project(O, O.type, O.dir, src.drag_pixel_x, src.drag_pixel_y, O, selected = TRUE)
			else
				src.project(src.move_destination(src.last), O.type, O.dir, O.pixel_x, O.pixel_y, O, selected = TRUE)
		if ("Translate", "Duplicate")
			var/offset_x = src.last.x - src.anchor.x
			var/offset_y = src.last.y - src.anchor.y
			for (var/turf/destination as anything in visible)
				if (src.ghost_count >= src.ghost_limit)
					break
				var/turf/T = locate(destination.x - offset_x, destination.y - offset_y, destination.z)
				if ((tool == "Duplicate" || src.alt) && src.layers["Turfs"])
					src.project(destination, T.type, T.dir, source = T)
				if ((tool == "Duplicate" || src.alt) && src.layers["Areas"])
					src.project(destination, T.loc.type)
				if (src.layers["Objects"])
					for (var/obj/O in T)
						if (src.editable_prop(O, T))
							src.project(destination, O.type, O.dir, O.pixel_x, O.pixel_y, O)

/datum/map_editor/proc/project_removal(atom/target, grouped = FALSE)
	return src.project(get_turf(target), target.type, target.dir, target.pixel_x, target.pixel_y, target, removing = TRUE, grouped = grouped)

/datum/map_editor/proc/marker(atom/target, tint)
	var/image/mark = image('icons/misc/map_editor.dmi', target, "marker")
	mark.plane = PLANE_OVERLAY_EFFECTS
	mark.layer = NOLIGHT_EFFECTS_LAYER_BASE
	mark.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | NO_CLIENT_COLOR | PIXEL_SCALE
	mark.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	mark.color = tint
	return mark

/datum/map_editor/proc/move_label(include_terrain)
	if (!include_terrain || !src.layers["Turfs"])
		return src.layers["Objects"] ? "Move objects" : "Alt to move turfs"
	return src.layers["Objects"] ? "Move turfs + objects" : "Move turfs"

/datum/map_editor/proc/show_cursor(turf/T, list/tiles)
	var/tool = src.pointer_tool()
	src.cursor.overlays = null
	if (src.review_locked())
		src.cursor.color = "#ffbc51"
		src.position_cursor(T, src.confirming ? "Y again to confirm" : "Y to apply - Right-click to cancel")
		return
	var/label = "[tool]  [T.x], [T.y], [T.z]"
	var/turf/start = src.anchor || (tool == src.tool ? src.corner : null)
	if (tool == "Translate" || tool == "Duplicate")
		var/action = tool == "Duplicate" ? tool : src.move_label(src.alt)
		label = "[action] [src.selection_size()] - [T.x - start.x], [T.y - start.y]"
	else if (tool == "Move" && src.anchor && src.alt)
		label = "Offset [src.drag_pixel_x], [src.drag_pixel_y] px"
	else if (start && (tool in list("Grab", "Resize", "Fill", "Line")))
		label = "[abs(start.x - T.x) + 1] x [abs(start.y - T.y) + 1]"
		if (length(tiles))
			label += "  -  [length(tiles)]"
	else if (tool == "Paste")
		label = "Paste [src.clipboard.size()] - [T.x], [T.y]"
	else if (tool == "Grab" && !src.anchor && length(src.selection))
		if (src.owner.keys_modifier & MODIFIER_SHIFT)
			label = "Resize [src.selection_size()]"
		else if (map_editor_in_rectangle(T, src.selection))
			label = "[src.owner.keys_modifier & MODIFIER_CTRL ? "Duplicate" : src.move_label(src.owner.keys_modifier & MODIFIER_ALT)] [src.selection_size()]"
	else if (src.anchor && (tool in list("Add", "Delete", "Replace")))
		label = "[tool] - [length(src.stroke)] tiles"
	if (tool == "Fill" && start && (isnull(tiles) || length(tiles) > src.max_fill_tiles))
		src.cursor.color = "#ff6565"
		src.position_cursor(T, "Fill too large - [src.max_fill_tiles] tiles max")
		return
	var/outside_mask = src.masked(tool) && !length(tiles) && (islist(tiles) || !map_editor_in_rectangle(T, src.selection))
	var/outside_map = tool == "Paste" ? !src.clipboard.far_corner(T) : (start && !length(tiles) && tool != "Pan")
	if (outside_mask || outside_map)
		src.cursor.color = "#ff6565"
		src.position_cursor(T, outside_mask ? "Outside mask - M unlocks" : "Outside map")
		return
	src.cursor.color = tool == "Delete" ? "#ff6565" : "#93eeff"
	var/atom/target
	if (tool == "Flood")
		label = "Flood - [length(tiles)] tiles"
		if (length(tiles) > src.max_tiles)
			label = "Flood - Over [src.max_tiles] tiles - [src.max_fill_tiles] max"
	else if (tool == "Delete")
		var/clear = src.anchor ? src.alt : (src.owner.keys_modifier & MODIFIER_ALT)
		if (clear || src.brush_radius || length(tiles) > 1)
			var/list/layers = list()
			if (src.layers["Objects"])
				layers += "objects"
			if (src.layers["Turfs"] && (clear || !src.layers["Objects"]))
				layers += "turfs"
			label = length(layers) ? "Delete [jointext(layers, " and ")] - [length(tiles)] tile[s_es(length(tiles))]" : "No enabled layers"
		else
			var/list/targets = src.erase_targets(T)
			if (length(targets))
				target = targets[1]
			else
				label += "<br>No target"
	else if (!start && src.brush_size(tool))
		label = "[src.brush_size(tool)] - [length(tiles)] tiles"
	if (!src.anchor && tool != "Delete" && src.targets_object(tool, src.owner.keys_modifier & MODIFIER_ALT))
		target = src.pointed_object(T, tool)
		if (tool == "Pick" && !target)
			target = T
	else if (!src.anchor && (tool == "Pick turf" || (tool == "Replace" && ispath(src.brush.path, /turf))))
		target = T
	if (target)
		label += "<br>[html_encode(target.name)]"
		if (!src.anchor && isobj(target) && target.icon && !(tool == "Move" && target == src.targeted?.deref()))
			src.cursor_sprite(T, target.loc, target, tool == "Delete")
	src.position_cursor(T, label)
	if (start || src.hover_paint(tool) || !src.layers[src.brush.layer()])
		return
	if (tool == "Replace" && ispath(src.brush.path, /obj) && !target)
		return
	if (tool in list("Add", "Fill", "Line", "Replace"))
		src.cursor_sprite(T, isobj(target) ? target.loc : T)

/datum/map_editor/proc/cursor_sprite(turf/T, turf/origin, obj/target, removing)
	var/image/sprite
	if (target)
		sprite = image(target.icon, icon_state = target.icon_state, dir = target.dir)
		sprite.color = target.color
		sprite.filters = filter(type = "outline", size = 1, color = removing ? "#ff6565" : "#7cf5ff")
	else
		sprite = image(get_initial_icon(src.brush.path), icon_state = src.brush.display_state(), dir = src.brush.facing())
		sprite.alpha = 145
		sprite.color = src.brush.tint
	sprite.pixel_x = (target ? target.pixel_x : src.brush.pixel_x) + (origin.x - T.x) * world.icon_size
	sprite.pixel_y = (target ? target.pixel_y : src.brush.pixel_y) + (origin.y - T.y) * world.icon_size
	sprite.appearance_flags = RESET_COLOR
	src.cursor.overlays += sprite

/datum/map_editor/proc/position_cursor(turf/T, label)
	src.cursor.loc = T
	var/turf/center = get_turf(src.owner.virtual_eye)
	var/align = "l vb"
	if (center)
		var/right = T.x - center.x > round(src.view_width / 2) - 6
		var/below = T.y - center.y >= round(src.view_height / 2) - 2
		src.cursor.maptext_x = right ? world.icon_size - src.cursor.maptext_width : 0
		src.cursor.maptext_y = below ? -src.cursor.maptext_height : world.icon_size
		align = "[right ? "r" : "l"] [below ? "vt" : "vb"]"
	src.cursor.maptext = "<span class='ol pixel [align]' style='font-size: 9px;'>[label]</span>"

/proc/map_editor_edges(turf/T, turf/low, turf/high)
	return (T.x == low.x ? WEST : 0) | (T.x == high.x ? EAST : 0) | (T.y == low.y ? SOUTH : 0) | (T.y == high.y ? NORTH : 0)

/datum/map_editor/proc/refresh_marks()
	// keyup can fire mid rotation if we hit a lagcheck
	if (src.active && src.busy)
		return
	src.update_selection_outline()
	var/tool = src.pointer_tool()
	var/list/tiles
	var/list/preview
	var/tint = "#56bdff"
	var/rectangle = FALSE
	var/turf/stamp_origin
	if (src.active)
		var/turf/end = src.cursor.loc
		if (src.review_locked())
			stamp_origin = src.stamp_review_origin
			if (stamp_origin && src.blocked_tile)
				tiles = list(src.blocked_tile)
		else if (tool == "Paste" && end)
			stamp_origin = end
		else if (src.anchor && tool != "Pan")
			preview = src.stroke
			rectangle = (tool in list("Grab", "Resize", "Translate", "Duplicate", "Fill")) && !src.masked(tool)
			tint = tool == "Delete" ? "#ff5656" : "#66e9a9"
		else if (src.corner && tool == src.tool)
			rectangle = tool != "Line" && !src.masked(tool)
			preview = src.shape_tiles(src.tool, src.corner, end, src.borders || (src.owner.keys_modifier & MODIFIER_CTRL))
			if (!length(preview))
				tiles = list(src.corner)
		else if (end && src.hover_paint(tool))
			preview = tool == "Flood" ? src.flood(end, TRUE) : src.footprint(list(end))
			tint = tool == "Delete" ? "#ff5656" : "#66e9a9"
		else if (src.inspected)
			tiles = list(src.inspected)
		else if (!src.mask_enabled)
			tiles = src.selection
			rectangle = TRUE
		if (end && tool != "Pan")
			src.show_cursor(end, preview)
	if (stamp_origin || length(src.stamp_images))
		src.preview_blocks(stamp_origin)
	// clipping first puts a border along the edge of the screen
	tiles ||= preview || list()
	var/turf/low = rectangle && length(tiles) ? tiles[1] : null
	var/turf/high = low ? tiles[length(tiles)] : null
	var/list/queued = src.stamp_review_origin ? null : src.pending?.tiles
	var/large_review = length(queued) > src.max_tiles
	if (large_review)
		src.preview_blocks(null, review = TRUE)
		queued = null
	else if (length(queued) && length(tiles) > src.max_tiles)
		queued = map_editor_visible_tiles(queued, src.visible_tiles(1))
	if (length(tiles) > src.max_tiles)
		if (low && length(tiles) == (high.x - low.x + 1) * (high.y - low.y + 1))
			tiles = src.visible_tiles(1, low, high)
		else if (tool == "Fill")
			tiles = map_editor_clip(tiles, src.visible_tiles(1))
		else
			tiles = map_editor_visible_tiles(tiles, src.visible_tiles(1))
	var/bulk_delete = length(src.pending?.changes) > src.review_threshold && src.pending.only_removals(src.pending_replay == "Undo")
	src.draw_marks(tiles, tint, low, high, queued, bulk_delete)
	src.ghost_count = 0
	src.ghost_limit = src.view_width * src.view_height + src.max_objects
	if (src.active && src.current_tool() == "Move" && src.targeted && !src.review_locked() && src.drag_tool != "Move")
		var/obj/selected = src.top_object(src.inspected)
		if (selected)
			src.project(selected.loc, selected.type, selected.dir, selected.pixel_x, selected.pixel_y, selected, selected = TRUE)
	if (length(preview) && length(tiles))
		src.preview_stroke(preview, tiles, tool)
	if (!bulk_delete)
		for (var/turf/T as anything in queued)
			if (src.ghost_count >= src.ghost_limit)
				break
			for (var/datum/map_change/change as anything in src.pending.tiles[T])
				change.preview(src, T, src.pending_replay == "Undo")
	if (length(src.ghosts) > src.ghost_count)
		src.owner?.images -= src.ghosts.Copy(src.ghost_count + 1)
		src.ghosts.Cut(src.ghost_count + 1)

/datum/map_editor/proc/draw_marks(list/tiles, tint, turf/low, turf/high, list/queued, bulk_delete)
	src.trim_images(src.marks, length(queued) ? tiles + queued : tiles)
	for (var/turf/T as anything in queued)
		src.draw_mark(T, bulk_delete ? "#ff7777" : "#ffbc51", "marker")
	for (var/turf/T as anything in tiles)
		var/color = bulk_delete && src.pending.tiles[T] ? "#ff7777" : tint
		src.draw_mark(T, color, low ? "edge[map_editor_edges(T, low, high)]" : "marker")
	if (src.blocked_tile)
		var/image/blocker = src.marks[src.blocked_tile]
		blocker?.color = "#ff4646"

/datum/map_editor/proc/draw_mark(turf/T, tint, state)
	var/image/mark = src.marks[T]
	if (!mark)
		mark = src.marker(T, tint)
		src.marks[T] = mark
		src.owner.images += mark
	else if (mark.color != tint)
		mark.color = tint
	if (mark.icon_state != state)
		mark.icon_state = state
