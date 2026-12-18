/// putting MouseMove on /client would fire this for everyone
/atom/movable/screen/map_editor
	name = ""
	plane = PLANE_ABOVE_HUD
	alpha = 0
	layer = HUD_LAYER_OVER
	screen_loc = "SOUTHWEST to NORTHEAST"
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER
	var/datum/map_editor/editor

	MouseDown(location, control, params)
		if (usr == src.editor?.user)
			src.editor.mouse_down(params2list(params))

	MouseDrag(over_object, src_location, over_location, src_control, over_control, params)
		if (usr == src.editor?.user && src_control == over_control)
			src.editor.mouse_move(params2list(params))

	MouseEntered(location, control, params)
		if (usr == src.editor?.user && !src.editor.anchor)
			src.editor.mouse_move(params2list(params))

	MouseMove(location, control, params)
		if (usr == src.editor?.user)
			src.editor.mouse_move(params2list(params))

	MouseExited()
		if (usr == src.editor?.user && src.editor.active)
			src.editor.hide_cursor()

	MouseWheel(delta_x, delta_y, location, control, params)
		if (usr == src.editor?.user)
			src.editor.wheel(-sign(delta_y), params2list(params))
		return TRUE

/datum/map_editor
	var/static/list/shortcuts = list("Q" = "Counterclockwise", "E" = "Clockwise", "H" = "Mirror", "V" = "Flip", \
		"X" = "previous", "B" = "borders", "M" = "mask", "G" = "grid", "DELETE" = "deleteSelection")
	var/panning = FALSE
	var/held_arrow
	var/arrow_press = 0
	var/apply_held = FALSE
	var/turf/corner
	var/turf/anchor
	var/turf/last
	var/list/stroke
	var/drag_tool
	var/alt
	var/outline
	var/start_pixel_x
	var/start_pixel_y
	var/pointer_pixel_x
	var/pointer_pixel_y
	var/drag_pixel_x
	var/drag_pixel_y
	var/datum/weakref/drag_target
	var/turf/drag_origin

/datum/map_editor/proc/wheel(amount, list/params)
	if (!amount || !src.active || src.busy || !src.authorized() || src.anchor)
		return
	var/turf/T = src.resolve(params)
	// MouseWheel doesn't always give us alt/ctrl
	var/editing = !src.review_locked()
	if (editing && T && (params["alt"] || (src.owner.keys_modifier & MODIFIER_ALT)))
		src.last = src.cursor.loc = T
		src.cycle_stack(T, amount)
	else if (editing && src.sized_brush(src.current_tool()) && (params["ctrl"] || (src.owner.keys_modifier & MODIFIER_CTRL)))
		src.change_size(-amount)
	else
		src.zoom_by(amount, T)
	src.refresh()

/datum/map_editor/proc/refresh()
	if (src.busy)
		return
	src.refresh_marks()
	src.update_toolbar()
	tgui_process.update_uis(src)

/datum/map_editor/proc/arrow_step(key, modifiers, repeating = FALSE)
	src.held_arrow = null
	if (repeating && (src.busy || !src.authorized()))
		return
	var/step_size = modifiers & MODIFIER_SHIFT ? 5 : 1
	var/shift_x = ((key == "EAST") - (key == "WEST")) * step_size
	var/shift_y = ((key == "NORTH") - (key == "SOUTH")) * step_size
	if (modifiers & MODIFIER_CTRL)
		src.pan(0, 0, sign(shift_y))
		src.update_toolbar()
		tgui_process.update_uis(src)
		return
	var/turf/center
	if (modifiers & MODIFIER_ALT)
		if (src.anchor || src.review_locked())
			return
		// holding down an arrow key shouldn't fill the entire undo stack
		var/brush_only = ispath(src.brush.path, /obj) && (src.current_tool() in src.paint_tools)
		if (repeating && !brush_only)
			return
		if (repeating && src.brush.pixel_x == map_editor_offset(src.brush.pixel_x, shift_x) && \
			src.brush.pixel_y == map_editor_offset(src.brush.pixel_y, shift_y))
			return
		src.transform(null, shift_x, shift_y)
		if (src.busy)
			return
		src.refresh_marks()
		src.update_toolbar()
		if (!brush_only)
			tgui_process.update_uis(src)
			return
	else
		center = src.pan(shift_x, shift_y)
		if (!center)
			return
	if (repeating && !src.anchor && !src.inspected)
		var/datum/tgui/ui = tgui_process.get_open_ui(src.user, src)
		if (center)
			ui?.send_update(list("center" = list(center.x, center.y, center.z)))
		else
			ui?.send_update(list("brush" = src.active_brush_data(), "status" = src.status))
	else
		tgui_process.update_uis(src)
	src.held_arrow = key
	// they may have already let go and hit the same key again
	var/press = ++src.arrow_press
	SPAWN(repeating ? 0.1 SECONDS : 0.3 SECONDS)
		if (src?.held_arrow == key && src.arrow_press == press)
			src.arrow_step(key, src.owner.keys_modifier, repeating = TRUE)

/datum/map_editor/proc/key_down(key, modifiers)
	if (!src.authorized())
		src.close()
		return FALSE
	if (key == "SPACE")
		src.panning = TRUE
		// sometimes we get the click before we get space
		if (src.anchor && src.drag_tool != "Pan" && !src.busy)
			src.begin_pan(src.last)
		return TRUE
	if (src.busy)
		return TRUE
	var/ctrl = modifiers & MODIFIER_CTRL
	if (key == "P" && !modifiers && !src.review_locked())
		src.pause()
		tgui_process.update_uis(src)
		return TRUE
	if (key == "ESCAPE")
		src.held_arrow = null
		src.panning = FALSE
		src.cancel_current()
	else if (ctrl && key == "D")
		src.cancel()
	else if (key in list("CTRL", "ALT", "SHIFT"))
		if (key != "SHIFT")
			src.held_arrow = null
		src.refresh_marks()
		return TRUE
	else if (key in list("NORTH", "SOUTH", "EAST", "WEST"))
		if (key != src.held_arrow)
			src.arrow_step(key, modifiers)
		return TRUE
	else if (!ctrl && key == "F")
		src.perform_action("focusView")
	else if (key in list("=", "+", "-", "ADD", "SUBTRACT"))
		var/delta = key == "-" || key == "SUBTRACT" ? -1 : 1
		if (ctrl && src.sized_brush(src.current_tool()) && !src.anchor && !src.review_locked())
			src.change_size(delta)
		else
			src.zoom_by(-delta)
	else if (key == "0")
		src.show_toolbar = !src.show_toolbar
		src.show_controls(src.show_toolbar)
		src.status = src.show_toolbar ? "Map controls shown." : "Press 0 to show map controls."
	else if (!modifiers && key == "Y")
		// eat the second Y so we don't open the radio menu
		if (src.pending && !src.apply_held && !src.anchor)
			src.apply_held = TRUE
			src.start_edit(CALLBACK(src, PROC_REF(apply_review)))
	else if (key == "L" && !ctrl && !src.anchor)
		src.perform_action("lighting")
	else if (src.review_locked() || src.anchor)
		return TRUE
	else if (!src.edit_shortcut(key, modifiers))
		return ctrl || (key in list("W", "A"))
	src.refresh()
	return TRUE

/datum/map_editor/proc/edit_shortcut(key, modifiers)
	var/static/list/facing = list("NUMPAD7" = NORTHWEST, "NUMPAD8" = NORTH, "NUMPAD9" = NORTHEAST, \
		"NUMPAD4" = WEST, "NUMPAD5" = 0, "NUMPAD6" = EAST, "NUMPAD1" = SOUTHWEST, "NUMPAD2" = SOUTH, "NUMPAD3" = SOUTHEAST)
	var/static/list/ctrl_actions = list("Z" = "undo", "Y" = "redo", "C" = "copy", "X" = "cut", "V" = "paste")
	var/ctrl = modifiers & MODIFIER_CTRL
	var/number = length(key) == 1 ? text2num(key) : null
	var/action = ctrl ? ctrl_actions[key] : src.shortcuts[key]
	if ((key in facing) && !src.brush_area)
		src.brush.direction = facing[key]
		if (!src.brush.direction && ispath(src.brush.path, /obj))
			src.brush.set_offset(0, 0)
		src.save_brush_settings()
	else if ((modifiers & MODIFIER_ALT) && number >= 1 && number <= length(src.brush_slots))
		src.brush_slot(number, modifiers & MODIFIER_SHIFT)
	else if (!modifiers && key == "Z")
		if (length(src.batch_strokes))
			src.perform_action("undo")
	else if (key in src.stamps)
		src.stamp_slot(key, ctrl)
	else if (ctrl && number >= 1 && number <= length(src.layers))
		src.toggle_layer(src.layers[number])
	else if (ctrl && key == "Z" && (modifiers & MODIFIER_SHIFT))
		return src.perform_action("redo")
	else if (action in src.tools)
		if (number)
			src.select_tool(action)
		else
			src.held_key = key
	else if (!ctrl && key == "C" && src.sized_brush(src.current_tool()))
		src.round_brush = !src.round_brush
		src.change_size(0)
	else
		return action && src.perform_action(action)
	return TRUE

/datum/map_editor/proc/key_up(key)
	if (key == src.held_arrow || key == "ALT" || key == "CTRL")
		src.held_arrow = null
	if (key == "Y")
		src.apply_held = FALSE
	else if (src.held_key == key)
		src.held_key = null
		src.refresh()
	else if (key == "SPACE")
		src.panning = FALSE
	else if (key in list("CTRL", "ALT", "SHIFT"))
		src.refresh_marks()

/// account for the eye being offset partway into the next tile
/datum/map_editor/proc/resolve(list/params)
	var/static/regex/position = regex(@"^(?:map:)?(\d+):(\d+),(\d+):(\d+)$")
	if (!position.Find(params["screen-loc"]))
		return
	var/turf/center = get_turf(src.owner.virtual_eye)
	var/column = text2num(position.group[1])
	var/row = text2num(position.group[3])
	if (!center || column < 1 || column > src.view_width || row < 1 || row > src.view_height)
		return
	var/pixel_x = src.owner.pixel_x + text2num(position.group[2])
	var/pixel_y = src.owner.pixel_y + text2num(position.group[4])
	src.pointer_pixel_x = fractmodulo(pixel_x, world.icon_size)
	src.pointer_pixel_y = fractmodulo(pixel_y, world.icon_size)
	return locate(center.x + column - (src.view_width + 1) / 2 + round(pixel_x / world.icon_size), \
		center.y + row - (src.view_height + 1) / 2 + round(pixel_y / world.icon_size), center.z)

/datum/map_editor/proc/cancel_drag(clear_corner = FALSE)
	if (clear_corner)
		src.corner = null
	src.anchor = null
	src.last = null
	src.drag_target = null
	src.drag_origin = null
	src.drag_tool = null
	src.stroke = null

/datum/map_editor/proc/pointer_tool(shift = src.owner?.keys_modifier & MODIFIER_SHIFT)
	if (src.drag_tool)
		return src.drag_tool
	var/tool = src.current_tool()
	return tool == "Pick" && shift ? "Pick turf" : tool

/datum/map_editor/proc/targets_object(tool, alt)
	if (tool == "Move" || tool == "Pick")
		return TRUE
	if (src.brush_radius)
		return FALSE
	if (tool == "Delete")
		return !alt
	return (tool == "Replace" || (tool == "Add" && alt)) && ispath(src.brush.path, /obj)

/datum/map_editor/proc/drag_object()
	var/obj/O = src.drag_target?.deref()
	if (src.layers["Objects"] && src.editable_prop(O, src.drag_origin))
		return O

/datum/map_editor/proc/move_destination(turf/end)
	if (src.alt)
		return src.drag_origin
	return locate(src.drag_origin.x + end.x - src.anchor.x, src.drag_origin.y + end.y - src.anchor.y, end.z)

/datum/map_editor/proc/begin_pan(turf/T)
	src.anchor = src.last = T
	src.drag_tool = "Pan"
	src.stroke = null
	src.hide_cursor()

/datum/map_editor/proc/mouse_down(list/params, turf/start, atom/source)
	if (!src.active || src.busy || !src.authorized())
		return
	src.cancel_drag()
	var/turf/T = start || src.resolve(params)
	if (!T)
		return
	if (params["right"])
		if (src.corner || src.review_locked() || src.tool == "Paste")
			src.cancel_current()
		else
			src.inspect_at(T)
			src.status = "[src.inspected.loc.name] - [src.inspected.x], [src.inspected.y], [src.inspected.z]"
		src.refresh()
		return
	if (params["middle"] || src.panning)
		src.begin_pan(T)
		return
	if (src.review_locked())
		return
	if (src.inspected)
		if (src.inspected != T)
			src.dismiss_inspection()
		else if (src.lost_target(T))
			src.refresh()
			return
	src.begin_stroke(T, params, source)
	src.extend(T)

/datum/map_editor/proc/begin_stroke(turf/T, list/params, atom/source)
	var/modifiers = src.owner?.keys_modifier
	var/shift = params["shift"] || (modifiers & MODIFIER_SHIFT)
	src.drag_tool = src.pointer_tool(shift)
	src.anchor = src.corner && src.drag_tool == src.tool ? src.corner : T
	src.last = T
	src.start_pixel_x = src.pointer_pixel_x
	src.start_pixel_y = src.pointer_pixel_y
	src.drag_pixel_x = src.drag_pixel_y = 0
	src.alt = params["alt"]
	if (src.drag_tool == "Move" || src.drag_tool == "Grab")
		src.alt ||= modifiers & MODIFIER_ALT
	src.outline = params["ctrl"] || src.borders
	src.stroke = list()
	if (src.targets_object(src.drag_tool, src.alt))
		var/obj/O = isobj(source) && src.editable_prop(source, T) ? source : src.pointed_object(T, src.drag_tool)
		src.drag_target = get_weakref(O)
		src.drag_origin = O?.loc
	else if (src.drag_tool == "Grab" && !src.corner && length(src.selection))
		var/turf/first = src.selection[1]
		if (shift && first.z == T.z)
			src.anchor = src.resize_origin(T)
			src.drag_tool = "Resize"
		else if (map_editor_in_rectangle(T, src.selection))
			src.drag_tool = params["ctrl"] ? "Duplicate" : "Translate"

/datum/map_editor/proc/hide_cursor()
	if (src.cursor.loc)
		src.cursor.loc = null
		src.flood_preview = null
		if (!src.anchor)
			src.last = null
		src.refresh_marks()

/datum/map_editor/proc/mouse_move(list/params)
	if (!src.active || src.busy || !src.authorized())
		return
	var/turf/T = src.resolve(params)
	if (!T)
		src.hide_cursor()
		return
	if (src.drag_tool == "Pan")
		if (T != src.anchor)
			src.pan(src.anchor.x - T.x, src.anchor.y - T.y, dragging = TRUE)
		return
	var/pixel_move = src.drag_tool == "Move" && src.alt
	var/tool = src.pointer_tool()
	if (!pixel_move && T == src.last && src.cursor.loc == T)
		if (!src.anchor && src.targets_object(tool, src.owner.keys_modifier & MODIFIER_ALT))
			src.show_cursor(T)
		return
	if (src.anchor)
		src.extend(T)
		return
	var/turf/previous = src.last
	src.last = T
	if (src.review_locked())
		src.show_cursor(T)
	else if (tool == "Flood" && src.flood_preview?[previous] && src.cached_flood(T))
		src.show_cursor(T, src.flood_preview)
	else if (src.corner || tool == "Paste" || src.hover_paint(tool))
		src.cursor.loc = T
		src.refresh_marks()
	else
		src.show_cursor(T)

/// panning with the arrow keys doesn't fire MouseMove
/datum/map_editor/proc/update_drag_offset(turf/T)
	var/obj/O = src.drag_target?.deref()
	if (!O)
		return
	var/shift_x = (T.x - src.anchor.x) * world.icon_size + src.pointer_pixel_x - src.start_pixel_x
	var/shift_y = (T.y - src.anchor.y) * world.icon_size + src.pointer_pixel_y - src.start_pixel_y
	src.drag_pixel_x = map_editor_offset(O.pixel_x, shift_x) - O.pixel_x
	src.drag_pixel_y = map_editor_offset(O.pixel_y, shift_y) - O.pixel_y

/datum/map_editor/proc/extend(turf/T, preview = TRUE)
	switch (src.drag_tool)
		if ("Grab", "Resize", "Fill", "Line")
			src.stroke = src.shape_tiles(src.drag_tool, src.anchor, T, src.outline)
		if ("Flood")
			src.stroke = src.flood(T, preview)
			if (QDELETED(src))
				return
		if ("Translate", "Duplicate")
			src.stroke = src.translate(src.selection, T.x - src.anchor.x, T.y - src.anchor.y)
		if ("Add", "Delete", "Replace")
			src.stroke = src.footprint(getline(src.last || src.anchor, T), src.stroke)
		else
			if (src.drag_tool == "Move" && src.alt)
				src.update_drag_offset(T)
			src.stroke = list(T)
	src.last = src.cursor.loc = T
	if (preview)
		src.refresh_marks()

/// occasionally BYOND gives us a turf to turf drag instead
/datum/map_editor/proc/mouse_drop(atom/source, atom/target, turf/start, turf/end, list/params)
	if (source == src.canvas || src.drag_tool == "Pan")
		src.mouse_up(target, params, source == src.canvas ? null : end)
		return
	if (!isturf(start) || !isturf(end) || start == end || !(isturf(source) || isturf(source?.loc)))
		return
	src.mouse_down(params, start, source)
	src.mouse_up(target, params, end)

/datum/map_editor/proc/mouse_up(atom/target, list/params, turf/destination)
	if (!src.active || !src.anchor || src.busy || !src.authorized())
		return
	var/turf/end = destination || src.resolve(params)
	if (!end || end.z != src.anchor.z || !(target == src.canvas || isturf(target) || isturf(target?.loc)))
		src.cancel_drag()
	else if (src.drag_tool in list("Pan", "Grab", "Resize", "Pick", "Pick turf"))
		src.end_stroke(end)
	else
		src.start_edit(CALLBACK(src, PROC_REF(end_stroke), end))
		return
	src.refresh()

/datum/map_editor/proc/end_stroke(turf/end)
	var/list/preview = src.stroke
	var/check_region = src.drag_tool == "Flood" && end == src.last
	src.extend(end, preview = FALSE)
	if (!src.active)
		return
	if (check_region && length(preview) <= src.max_tiles && length(src.stroke) && \
		(length(preview) != length(src.stroke) || length(src.stroke - preview)))
		src.status = "The flood area changed. Check the new preview and click again."
	else
		src.finish_stroke(end)
	src.cancel_drag()

/datum/map_editor/proc/finish_stroke(turf/end)
	if (src.drag_tool in list("Fill", "Line", "Grab"))
		if (!src.corner && src.anchor == end)
			src.corner = end
			src.status = "First corner at [end.x], [end.y], [end.z]. Click the opposite corner."
			return
		src.corner = null
	if (!length(src.stroke))
		if (isnull(src.stroke) && (src.drag_tool == "Fill" || src.drag_tool == "Flood"))
			src.status = src.fill_limit_message(src.drag_tool)
		else if (src.masked(src.drag_tool) && islist(src.stroke))
			src.status = "Outside the paint mask. Press M to unlock."
		else
			src.status = "Outside the map. No changes made."
		return
	switch (src.drag_tool)
		if ("Pan")
			src.pan(src.anchor.x - end.x, src.anchor.y - end.y)
		if ("Grab", "Resize")
			src.selection = src.stroke
			src.status = "Selected [length(src.selection)] tiles. Drag to move objects. Alt includes turfs, Ctrl copies and Shift resizes."
		if ("Translate", "Duplicate")
			if (src.anchor == end)
				return
			if (src.drag_tool == "Duplicate")
				src.paste(src.stroke[1], duplicate = TRUE)
			else
				src.move_selection(src.stroke, include_terrain = src.alt)
		if ("Move")
			var/obj/O = src.drag_object()
			if (!O)
				src.dismiss_inspection()
				src.status = "No object to move."
			else
				src.focus_object(O, clicked = TRUE)
				src.submit(src.plan_object_move(O, src.move_destination(end), src.drag_pixel_x, src.drag_pixel_y))
		if ("Pick", "Pick turf")
			if (src.lost_target(end))
				return
			var/atom/picked = end
			if (src.drag_tool == "Pick")
				picked = (end == src.anchor ? src.drag_object() : src.pointed_object(end, "Pick")) || end
			src.set_brush(picked.type, sample = picked)
		if ("Paste")
			src.paste(end)
		else
			src.paint_tiles(src.stroke, src.drag_tool, src.alt)
