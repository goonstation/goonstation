/datum/map_editor
	var/mask_enabled = FALSE
	var/list/outline_images = list()
	var/list/outline_source
	var/outline_tint
	var/brush_radius = 0
	var/round_brush = FALSE
	var/list/flood_preview
	var/flood_type
	var/area/flood_area

/datum/map_editor/proc/toggle_mask()
	if (!length(src.selection))
		src.status = "Grab a rectangle before locking paint to it."
		return
	src.mask_enabled = !src.mask_enabled
	src.flood_preview = null
	src.status = src.mask_enabled ? "Paint and erase only inside the purple selection." : "Paint mask off."

/datum/map_editor/proc/masked(tool)
	return src.mask_enabled && length(src.selection) && (tool == "Delete" || (tool in src.paint_tools))

/// inspecting a tile takes over the regular preview, so keep the selection border separate
/datum/map_editor/proc/update_selection_outline()
	if (!length(src.selection))
		src.mask_enabled = FALSE
	var/list/region = src.active && length(src.selection) && (src.mask_enabled || src.inspected) ? src.selection : null
	var/tint = src.mask_enabled ? "#d791ff" : "#56bdff"
	if (region == src.outline_source && tint == src.outline_tint)
		return
	src.flood_preview = null
	src.outline_source = region
	src.outline_tint = tint
	src.owner?.images -= src.outline_images
	src.outline_images.Cut()
	if (region)
		var/turf/low = region[1]
		var/turf/high = region[length(region)]
		for (var/turf/T as anything in src.rectangle(low, high, TRUE))
			var/image/boundary = src.marker(T, tint)
			boundary.icon_state = "edge[map_editor_edges(T, low, high)]"
			boundary.layer = NOLIGHT_EFFECTS_LAYER_BASE + 3
			src.outline_images += boundary
		src.owner?.images += src.outline_images

/datum/map_editor/proc/sized_brush(tool)
	return tool in list("Add", "Delete", "Replace", "Line")

/datum/map_editor/proc/hover_paint(tool)
	if (src.anchor || (src.corner && !src.held_key) || src.review_locked())
		return FALSE
	return tool == "Flood" || (src.brush_radius && src.sized_brush(tool)) || (tool == "Delete" && (src.owner.keys_modifier & MODIFIER_ALT))

/datum/map_editor/proc/brush_size(tool = src.current_tool())
	if (src.brush_radius && src.sized_brush(tool))
		return "[src.round_brush ? "Round" : "Square"] [2 * src.brush_radius + 1]"

/datum/map_editor/proc/change_size(delta)
	src.brush_radius = clamp(src.brush_radius + delta, 0, 3)
	src.status = src.brush_radius ? "[src.round_brush ? "Round" : "Square"] brush - [2 * src.brush_radius + 1] tiles across." : "Single tile brush."

/// we only want one of whatever we're painting per tile even if we drag back over it
/datum/map_editor/proc/footprint(list/centers, list/tiles = list())
	var/radius = src.brush_radius
	if (!radius)
		for (var/turf/T as anything in centers)
			if (!src.mask_enabled || map_editor_in_rectangle(T, src.selection))
				tiles[T] = TRUE
		return tiles
	var/turf/low = src.mask_enabled ? src.selection[1] : null
	var/turf/high = src.mask_enabled ? src.selection[length(src.selection)] : null
	var/radius_squared = (radius + 0.25) ** 2
	for (var/turf/T as anything in centers)
		if (low && low.z != T.z)
			continue
		for (var/x in max(low?.x || 1, T.x - radius) to min(high?.x || world.maxx, T.x + radius))
			for (var/y in max(low?.y || 1, T.y - radius) to min(high?.y || world.maxy, T.y + radius))
				if (src.round_brush && (x - T.x) ** 2 + (y - T.y) ** 2 > radius_squared)
					continue
				tiles[locate(x, y, T.z)] = TRUE
	return tiles

/datum/map_editor/proc/fill_limit_message(tool)
	return "[tool] cancelled. Limit each fill to [src.max_fill_tiles] tiles. Grab a smaller rectangle and press M to mask it."

/// Grab keeps the SW and NE corners at either end. no need to search the whole selection for each tile
/proc/map_editor_in_rectangle(turf/T, list/rectangle)
	var/turf/low = rectangle[1]
	var/turf/high = rectangle[length(rectangle)]
	return T.z == low.z && T.x >= low.x && T.x <= high.x && T.y >= low.y && T.y <= high.y

/proc/map_editor_clip(list/tiles, list/rectangle)
	var/list/clipped = list()
	if (!length(rectangle))
		return clipped
	for (var/turf/T as anything in tiles)
		if (map_editor_in_rectangle(T, rectangle))
			clipped += T
	return clipped

/// the stroke and review lists are keyed by turf. just look up what's on screen
/proc/map_editor_visible_tiles(list/tiles, list/viewport)
	var/list/visible = list()
	for (var/turf/T as anything in viewport)
		if (tiles[T])
			visible += T
	return visible

/datum/map_editor/proc/shape_tiles(tool, turf/start, turf/end, border)
	if (tool == "Line")
		if (end && start.z == end.z)
			return src.footprint(getline(start, end))
		return
	return src.rectangle(start, end, outline = tool == "Fill" && border, fill = tool == "Fill")

/datum/map_editor/proc/rectangle(turf/start, turf/end, outline = FALSE, fill = FALSE)
	if (!start || !end || start.z != end.z)
		return
	if (!fill && !outline)
		return block(start, end)
	var/left = min(start.x, end.x)
	var/right = max(start.x, end.x)
	var/bottom = min(start.y, end.y)
	var/top = max(start.y, end.y)
	var/z = start.z
	var/masked = fill && src.mask_enabled
	if (outline && right - left >= 2 && top - bottom >= 2)
		// clipping the corners first would draw a new wall along the edge of the mask
		var/list/edges = block(locate(left, bottom, z), locate(right, bottom, z))
		for (var/y in bottom + 1 to top - 1)
			edges += locate(left, y, z)
			edges += locate(right, y, z)
		edges += block(locate(left, top, z), locate(right, top, z))
		return masked ? map_editor_clip(edges, src.selection) : edges

	// don't build a list of the entire drag if we're only filling a few tiles inside the mask
	if (masked)
		var/turf/low = src.selection[1]
		var/turf/high = src.selection[length(src.selection)]
		left = max(left, low.x)
		right = min(right, high.x)
		bottom = max(bottom, low.y)
		top = min(top, high.y)
		if (z != low.z || left > right || bottom > top)
			return list()
	if (fill && (right - left + 1) * (top - bottom + 1) > src.max_fill_tiles)
		return
	return block(locate(left, bottom, z), locate(right, top, z))

/datum/map_editor/proc/cached_flood(turf/T)
	return src.flood_type == T.type && src.flood_area == T.loc && src.flood_preview?[T]

/// hovering over space only needs a preview. on release bail out before we queue the entire z level
/datum/map_editor/proc/flood(turf/start, preview = FALSE)
	var/limited = src.masked("Flood")
	if (limited && !map_editor_in_rectangle(start, src.selection))
		return list()
	if (preview && src.cached_flood(start))
		return src.flood_preview
	// the queue doubles as our list of visited turfs
	var/turf/low = limited ? src.selection[1] : null
	var/turf/high = limited ? src.selection[length(src.selection)] : null
	var/list/tiles = list()
	tiles[start] = TRUE
	for (var/index = 1, index <= length(tiles), index++)
		if (!preview)
			LAGCHECK(LAG_LOW)
			if (QDELETED(src))
				return list()
		var/turf/T = tiles[index]
		for (var/dir in cardinal)
			var/turf/neighbor = get_step(T, dir)
			if (neighbor?.type != start.type || neighbor.loc != start.loc)
				continue
			if (limited && (neighbor.x < low.x || neighbor.x > high.x || neighbor.y < low.y || neighbor.y > high.y))
				continue
			tiles[neighbor] = TRUE
		if (length(tiles) > src.max_fill_tiles)
			src.flood_preview = null
			return
		if (preview && length(tiles) > src.max_tiles)
			break
	src.flood_preview = tiles
	src.flood_type = start.type
	src.flood_area = start.loc
	return tiles
