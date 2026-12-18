/datum/map_editor
	var/const/preview_limit = 40
	var/const/palette_limit = 40
	var/list/catalogue
	var/list/palette = list()
	var/list/areas_by_path = list()
	var/previous_splitter

/// some people have chat shrunk down to 10%
/datum/map_editor/proc/dock_panel()
	var/list/layout = params2list(winget(src.owner, "mainwindow.mainvsplit", "size;splitter"))
	if (!src.authorized())
		return FALSE
	var/width = text2num(splittext(layout["size"] || "0", "x")[1])
	var/splitter = text2num(layout["splitter"])
	var/settings = "mainwindow.mainvsplit.right=mapeditorworkspace;mainwindow.mainvsplit.is-vert=true"
	if (width > 0 && splitter)
		var/const/panel_width = 400
		var/fit = max(55, round(100 * (width - panel_width) / width))
		if (splitter > fit)
			src.previous_splitter = splitter
			settings += ";mainwindow.mainvsplit.splitter=[fit]"
	winset(src.owner, null, settings)
	return TRUE

/datum/map_editor/proc/show_editor_panel()
	winset(src.owner, null, "rpane.rpanewindow.right=;mapeditorworkspace.editorsplit.right=outputwindow;mapeditorworkspace.editorsplit.splitter=74")

/datum/map_editor/proc/show_stats_panel()
	winset(src.owner, null, "mapeditorworkspace.editorsplit.right=rpane;rpane.rpanewindow.right=outputwindow;mapeditorworkspace.editorsplit.splitter=10")

/datum/map_editor/proc/undock_panel()
	var/settings = "mapeditorworkspace.editorsplit.right=;rpane.rpanewindow.right=outputwindow"
	settings += ";mainwindow.mainvsplit.right=rpane;mainwindow.mainvsplit.is-vert=[src.owner.vert_split ? "true" : "false"]"
	if (src.previous_splitter)
		settings += ";mainwindow.mainvsplit.splitter=[src.previous_splitter]"
	winset(src.owner, null, settings)

/datum/map_editor/ui_state(mob/user)
	return tgui_admin_state

/datum/map_editor/ui_status(mob/user, datum/ui_state/state)
	return user == src.user && src.authorized() ? UI_INTERACTIVE : UI_CLOSE

/datum/map_editor/ui_interact(mob/user, datum/tgui/ui)
	if (user != src.user || !src.authorized())
		src.close()
		return
	if (ui)
		tgui_process.try_update_ui(user, src, ui)
		return
	if (!src.dock_panel())
		src.close()
		return
	src.resume()
	ui = new(user, src, "MapEditor", "Map Editor")
	ui.set_autoupdate(FALSE)
	if (!ui.open("mapeditortools"))
		qdel(src)

/datum/map_editor/ui_close(mob/user)
	if (user == src.user)
		qdel(src)

/datum/map_editor/proc/brush_data(atom/path, datum/map_piece/preset, atom/sample)
	var/static/list/icon_ids = list()
	var/area_sample = isarea(sample)
	var/resource = area_sample ? null : sample?.icon
	resource ||= get_initial_icon(path)
	var/icon_path = "[resource]"
	var/icon_id = icon_ids[icon_path]
	if (!icon_id && is_public_tgui_icon_path(icon_path))
		icon_id = get_tgui_icon(resource)
		icon_ids[icon_path] = icon_id
	if (sample)
		return list("path" = "[path]", "icon" = icon_id, "name" = sample.name, "state" = area_sample ? initial(path.icon_state) : sample.icon_state, \
			"dir" = sample.dir, "x" = sample.pixel_x, "y" = sample.pixel_y)
	var/list/item = list("path" = "[path]", "icon" = icon_id,
		"name" = preset ? preset.display_name() : initial(path.name),
		"state" = preset ? preset.display_state() : initial(path.icon_state),
		"dir" = preset ? preset.facing() : initial(path.dir))
	if (preset?.tint)
		item["tint"] = preset.tint
	return item

/datum/map_editor/proc/brush_list(list/types)
	var/list/items = list()
	for (var/path in types)
		items += list(src.brush_data(path, types[path]))
	return items

/datum/map_editor/proc/active_brush_data()
	var/list/item = src.brush_data(src.brush.path, src.brush, src.brush_area)
	item["x"] = src.brush.pixel_x
	item["y"] = src.brush.pixel_y
	return item

/datum/map_editor/ui_static_data(mob/user)
	var/static/list/paths
	if (!paths)
		var/list/types = list()
		for (var/root in list(/turf, /obj, /mob))
			for (var/path in filtered_concrete_typesof(root, /proc/map_editor_spawnable))
				types += "[path]"
		paths = types
	// multiple areas can have the same type. right click if you want a specific one
	src.areas_by_path.Cut()
	var/list/area_paths = list()
	for_by_tcl(zone, /area)
		if (!src.areas_by_path[zone.type])
			area_paths += "[zone.type]"
			src.areas_by_path[zone.type] = zone
	src.catalogue = paths + area_paths
	return list("paths" = src.catalogue, "maxTiles" = src.max_tiles, "maxObjects" = src.max_objects, "maxMobs" = src.max_mobs, \
		"limits" = list(world.maxx, world.maxy, world.maxz), "toolbarIcon" = get_tgui_icon('icons/misc/map_editor.dmi'), \
		"previewLimit" = src.preview_limit, "maxFillTiles" = src.max_fill_tiles)

/datum/map_editor/ui_data(mob/user)
	if (user != src.user || !src.authorized())
		return
	var/turf/center = get_turf(src.owner.virtual_eye)
	var/list/slots = list()
	for (var/key in src.stamps)
		var/datum/map_stamp/stamp = src.stamps[key]
		slots[key] = stamp ? "[stamp.label] - [stamp.size()]" : ""
	var/list/stack = list()
	for (var/atom/A in src.stack)
		if (src.stack_entry_valid(A))
			var/list/item = src.brush_data(A.type, sample = A)
			item["id"] = ref(A)
			item["targeted"] = A == src.targeted?.deref()
			stack += list(item)
	var/datum/map_edit/undo = length(src.undo_stack) ? src.undo_stack[length(src.undo_stack)] : null
	var/datum/map_edit/redo = length(src.redo_stack) ? src.redo_stack[length(src.redo_stack)] : null
	return list(
		"active" = src.active, "busy" = src.busy, "status" = src.status,
		"center" = list(center?.x, center?.y, center?.z), "zoom" = src.zoom,
		"fixedIconSize" = text2num(src.owner.preferences.client_settings[CLIENT_SETTING_ICON_SIZE]) > 0,
		"maxZoom" = src.max_zoom(), "zoomUnlocked" = src.zoom_unlocked,
		"layers" = src.layers, "tool" = src.current_tool(), "pickId" = src.pick_id,
		"brush" = src.active_brush_data(), "direction" = src.brush.direction,
		"brushSize" = src.brush_size(), "variants" = src.variants,
		"recent" = src.brush_list(src.recent), "palette" = src.brush_list(src.palette),
		"inspection" = src.inspected ? "[src.inspected.x], [src.inspected.y], [src.inspected.z]" : null,
		"stack" = stack,
		"borders" = src.borders, "mask" = src.mask_enabled,
		"selection" = length(src.selection), "selectionSize" = src.selection_size(),
		"stamp" = src.clipboard?.size(), "slots" = slots,
		"undo" = undo?.label, "redo" = redo?.label,
		"review" = src.review, "reviewId" = src.review_id, "skipConfirmations" = src.skip_confirmations,
		"pending" = src.pending?.label, "replay" = src.pending_replay,
		"warnings" = src.review_warnings, "blocked" = !!src.blocked_tile,
		"strokes" = length(src.batch_strokes), "summary" = src.pending?.summary,
		"affected" = length(src.pending?.tiles), "changes" = length(src.pending?.changes),
		"destructive" = src.pending?.destructive, "mobSpawns" = !!src.pending?.mob_spawns,
	)

/datum/map_editor/proc/toggle_layer(layer)
	if (layer in src.layers)
		src.layers[layer] = !src.layers[layer]
		src.clipboard?.preview_blocks.Cut()
		if (layer == "Objects" && src.active)
			src.update_lighting()
		src.update_layers()
		if (src.inspected)
			src.inspect_tile(src.inspected)

/datum/map_editor/ui_act(action, list/params, datum/tgui/ui)
	if (..() || ui.user != src.user || !src.authorized() || (src.busy && action != "previews"))
		return FALSE
	if (action == "close")
		src.close()
		return FALSE
	if (action == "pause")
		if (src.active)
			src.pause()
		else if (src.owner.buildmode?.is_active)
			src.status = "Exit Build Mode to resume editing."
		else
			src.resume()
		return TRUE
	if (!src.active)
		return FALSE
	if (src.review_locked() && !(action in list("apply", "cancel", "focusView", "lighting", "skipConfirmations", "unlockZoom")))
		return FALSE
	if (action == "previews")
		var/list/indices = params["indices"]
		if (!islist(indices) || length(indices) > src.preview_limit)
			return FALSE
		var/list/types = list()
		for (var/index in indices)
			if (isnum(index) && index >= 1 && index <= length(src.catalogue))
				types |= text2path(src.catalogue[round(index)])
		ui.send_update(list("previews" = src.brush_list(types)))
		return FALSE
	if (!src.perform_action(action, params) || src.busy)
		return FALSE
	src.refresh_marks()
	src.update_toolbar()
	return TRUE

/datum/map_editor/proc/perform_action(action, list/params)
	switch (action)
		if ("pin")
			if (src.brush.path in src.palette)
				src.palette -= src.brush.path
			else if (length(src.palette) < src.palette_limit && !src.brush_area)
				src.palette[src.brush.path] = src.brush
			else
				src.status = "Palette full. Unpin a brush to add another."
		if ("unpin")
			if (istext(params["path"]))
				src.palette -= text2path(params["path"])
		if ("variants")
			if (src.variants)
				src.variants = null
			else if (ispath(src.brush.path, /obj))
				var/resource = get_initial_icon(src.brush.path)
				src.variants = list()
				// icon_states returns an assoc list on 516
				if (is_public_tgui_icon_path("[resource]"))
					for (var/state in icon_states(resource))
						if (istext(state))
							src.variants += state
				src.dismiss_inspection()
		if ("style", "tint")
			if (!src.variants)
				return FALSE
			if (action == "tint")
				var/datum/map_piece/brush = src.brush
				var/tint = tgui_color_picker(src.user, "Choose a tint for [brush.path].", "Brush tint", brush.tint || "#ffffff")
				if (!tint || !src.active || !src.authorized() || src.busy || src.review_locked() || src.brush != brush || !src.variants)
					return FALSE
				brush.tint = tint
			else if (params["reset"])
				src.brush.state = null
				src.brush.tint = null
			else if (params["state"] in src.variants)
				src.brush.state = params["state"]
			src.save_brush_settings()
		if ("grid")
			src.show_grid = !src.show_grid
			if (src.show_grid)
				src.owner.screen += src.grid
			else
				src.owner.screen -= src.grid
		if ("lighting")
			if (!src.layers["Objects"])
				src.status = "Show Objects to preview lighting."
				return TRUE
			src.show_lighting = !src.show_lighting
			src.update_lighting()
		if ("apply")
			if (isnum(params["id"]))
				src.start_edit(CALLBACK(src, PROC_REF(apply_review), params["id"]))
		if ("cancel")
			src.cancel_current()
		if ("focusView")
			src.focus_view()
		if ("brush")
			if (!istext(params["path"]))
				return FALSE
			var/path = text2path(params["path"])
			var/datum/map_piece/preset
			switch (params["source"])
				if ("recent")
					preset = src.recent[path]
				if ("palette")
					preset = src.palette[path]
			src.set_brush(path, zone = src.areas_by_path[path], preset = preset)
		if ("position")
			var/direction = params["direction"] || 0
			if (!isnum(params["x"]) || !isnum(params["y"]) || (direction != 0 && !(direction in alldirs)))
				return FALSE
			src.brush.direction = direction
			if (ispath(src.brush.path, /obj))
				src.brush.set_offset(round(params["x"]), round(params["y"]))
			src.save_brush_settings()
		if ("layer")
			src.toggle_layer(params["layer"])
		if ("mask")
			src.toggle_mask()
		if ("previous")
			src.swap_brush()
		if ("borders")
			if (src.tool != "Fill")
				src.select_tool("Fill")
			src.borders = !src.borders
			src.status = src.borders ? "Border only." : "Solid rectangle."
		if ("review")
			if (!src.pending)
				src.review = !src.review
		if ("skipConfirmations")
			src.start_edit(CALLBACK(src, PROC_REF(toggle_confirmations)))
		if ("undo", "redo")
			src.start_edit(CALLBACK(src, PROC_REF(history), capitalize(action)))
		if ("copy", "cut", "deleteSelection", "paint", "export")
			src.start_edit(CALLBACK(src, PROC_REF(edit_selection), action))
		if ("loadPrefab", "uploadDmm")
			src.import_stamp(action == "loadPrefab")
		if ("saveStamp", "loadStamp")
			src.stamp_slot(params["key"], action == "saveStamp", params["label"])
		if ("clearStamp")
			if (params["key"] in src.stamps)
				src.stamps[params["key"]] = null
				src.status = "Stamp deleted."
		if ("paste")
			src.select_tool("Paste")
		if ("Clockwise", "Counterclockwise", "Mirror", "Flip")
			if (params?["stamp"])
				src.start_edit(CALLBACK(src, PROC_REF(transform_stamp), action))
			else
				src.transform(action)
		if ("pick", "variables", "delete", "replace", "replaceAll", "adjust", "focus")
			for (var/atom/A in src.stack)
				if (ref(A) != params["id"])
					continue
				if (action in list("pick", "focus", "variables"))
					src.stack_action(action, A, params)
				else
					src.start_edit(CALLBACK(src, PROC_REF(stack_action), action, A, params))
				break
		if ("dismiss")
			src.dismiss_inspection()
		if ("unlockZoom")
			if (src.anchor)
				return FALSE
			src.zoom_unlocked = !src.zoom_unlocked
			if (!src.zoom_unlocked)
				src.zoom_by(initial(src.zoom) - src.zoom)
		if ("zoom")
			src.zoom_by(params["out"] ? 1 : -1)
		if ("goto")
			var/turf/center = get_turf(src.owner.virtual_eye)
			if (center && isnum(params["x"]) && isnum(params["y"]) && isnum(params["z"]))
				src.pan(round(params["x"]) - center.x, round(params["y"]) - center.y, round(params["z"]) - center.z)
		if ("level")
			src.pan(0, 0, params["up"] ? 1 : -1)
		if ("home")
			src.cancel_drag()
			src.cursor.loc = null
			src.user.set_eye(src.previous_eye, src.previous_x, src.previous_y)
			src.update_layers()
		else
			return FALSE
	return TRUE

/datum/map_editor/proc/edit_selection(action)
	switch (action)
		if ("copy")
			src.copy_selection()
		if ("cut", "deleteSelection")
			if (action == "cut" && !src.copy_selection())
				return
			if (length(src.selection))
				src.paint_tiles(src.selection, "Delete", alt = TRUE)
		if ("paint")
			if (src.tool == "Fill" && length(src.selection))
				var/list/tiles = src.borders ? src.rectangle(src.selection[1], src.selection[length(src.selection)], TRUE) : src.selection
				src.paint_tiles(tiles, "Fill")
		if ("export")
			src.export_selection()
