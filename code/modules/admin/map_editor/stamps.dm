/client/var/list/map_editor_stamps

/datum/map_editor
	var/turf/stamp_review_origin
	var/list/stamps = list("5" = null, "6" = null, "7" = null, "8" = null, "9" = null)

/datum/map_editor/proc/stamp_slot(key, save, label)
	if (!(key in src.stamps))
		return
	var/datum/map_stamp/source = save ? src.clipboard : src.stamps[key]
	if (!source)
		src.status = save ? "Copy a selection first with Ctrl+C." : "Empty slot. Ctrl+[key] saves your clipboard here."
		return
	var/datum/map_stamp/stamp = new(source)
	if (save)
		var/const/label_limit = 32
		if (istext(label) && length(trimtext(label)))
			stamp.label = trimtext(copytext(label, 1, label_limit + 1))
		stamp.label ||= "Stamp [key]"
		src.stamps[key] = stamp
		src.status = "Saved [stamp.size()]. Press [key] to paste."
	else
		src.load_stamp(stamp)

/datum/map_editor/proc/load_stamp(datum/map_stamp/stamp)
	src.clipboard = stamp
	src.select_tool("Paste")
	src.status = "[stamp.label] - [stamp.size()]. Click the southwest corner."

/datum/map_stamp
	var/label
	var/width
	var/height
	var/object_count = 0
	var/list/cells
	var/list/preview_blocks = list()
	var/shared = FALSE

	/// no sense copying the entire room every time we pull it out of a slot
	New(datum/map_stamp/source)
		..()
		if (source)
			src.label = source.label
			src.width = source.width
			src.height = source.height
			src.object_count = source.object_count
			src.cells = source.cells
			src.shared = source.shared = TRUE

	proc/size()
		return "[src.width] x [src.height]"

	proc/far_corner(turf/origin)
		return locate(origin.x + src.width - 1, origin.y + src.height - 1, origin.z)

/datum/map_stamp_cell
	var/terrain
	var/direction
	var/area/zone
	var/list/pieces

/datum/map_editor/proc/capture_selection()
	if (!length(src.selection))
		src.status = "Use Grab to select a rectangle first."
		return
	var/objects_only = !src.layers["Areas"] && !src.layers["Turfs"]
	if (objects_only && !src.layers["Objects"])
		src.status = "Enable a map layer to copy."
		return
	var/turf/low = src.selection[1]
	var/turf/high = src.selection[length(src.selection)]
	var/datum/map_stamp/stamp = new
	stamp.width = high.x - low.x + 1
	stamp.height = high.y - low.y + 1
	stamp.cells = new /list(length(src.selection))
	for (var/index in 1 to length(src.selection))
		LAGCHECK(LAG_LOW)
		if (QDELETED(src))
			return
		var/turf/T = src.selection[index]
		if (objects_only && !length(T.contents))
			continue
		var/datum/map_stamp_cell/cell = new
		if (src.layers["Areas"])
			cell.zone = T.loc
		if (src.layers["Turfs"] && !map_editor_turf_error(T.type))
			cell.terrain = T.type
			cell.direction = T.dir
		if (src.layers["Objects"])
			for (var/obj/O in T)
				if (!src.editable_prop(O, T))
					continue
				stamp.object_count++
				LAZYLISTADD(cell.pieces, src.sample_piece(O))
				LAGCHECK(LAG_LOW)
				if (QDELETED(src))
					return
		stamp.cells[index] = cell
	return stamp

/datum/map_editor/proc/copy_selection()
	var/datum/map_stamp/stamp = src.capture_selection()
	if (!stamp)
		return
	src.clipboard = stamp
	src.status = "Copied [stamp.size()] with [stamp.object_count] objects. Ctrl+V to paste."
	return TRUE

/datum/map_editor/proc/paste(turf/anchor, duplicate = FALSE)
	var/datum/map_stamp/stamp = duplicate ? src.capture_selection() : src.clipboard
	if (!stamp)
		return
	if (length(stamp.cells) > src.max_tiles && src.hint_display)
		src.set_hint("Checking [stamp.size()] stamp...")
	var/datum/map_edit/edit = stamp.plan(anchor, src.layers)
	if (QDELETED(src))
		return
	if (!edit)
		src.status = "The stamp would extend beyond the map."
		return
	if (duplicate)
		edit.label = "Duplicate selection"
	edit.selection_before = src.selection
	src.submit(edit)
	if (!duplicate && src.pending == edit && src.review_locked() && length(edit.tiles) > src.max_tiles)
		src.stamp_review_origin = anchor

/datum/map_stamp/proc/plan(turf/anchor, list/layers)
	var/turf/corner = src.far_corner(anchor)
	if (!corner)
		return
	var/datum/map_edit/edit = new("Paste [src.size()]")
	edit.selection_after = block(anchor, corner)
	for (var/index in 1 to length(src.cells))
		LAGCHECK(LAG_LOW)
		var/datum/map_stamp_cell/cell = src.cells[index]
		if (!cell)
			continue
		var/turf/T = edit.selection_after[index]
		if (layers["Areas"])
			edit.assign_area(T, cell.zone)
		if (cell.terrain && layers["Turfs"])
			edit.paint(T, cell.terrain, cell.direction)
		for (var/datum/map_piece/piece as anything in cell.pieces)
			LAGCHECK(LAG_LOW)
			if (layers[piece.layer()])
				edit.place(T, piece)
	return edit

/datum/map_stamp/proc/to_dmm()
	var/list/templates = list()
	var/list/indices = new /list(length(src.cells))
	for (var/index in 1 to length(src.cells))
		LAGCHECK(LAG_LOW)
		var/datum/map_stamp_cell/cell = src.cells[index]
		var/list/atoms = list()
		for (var/datum/map_piece/piece as anything in cell?.pieces)
			LAGCHECK(LAG_LOW)
			atoms += src.format_atom(piece.path, piece.direction, piece)
		atoms += cell?.terrain ? src.format_atom(cell.terrain, cell.direction) : "[/turf/dmm_suite/clear_turf]"
		atoms += cell?.zone ? "[cell.zone.type]" : "[/area/dmm_suite/clear_area]"
		var/template = jointext(atoms, ",\n")
		templates[template] ||= length(templates) + 1
		indices[index] = templates[template]
	var/dmm_suite/writer = new
	return writer.writeDimensions(1, 1, 1, src.width, src.height, 1, templates, indices)

/datum/map_stamp/proc/format_atom(atom/path, direction, datum/map_piece/piece)
	var/list/attributes = list()
	if (direction != initial(path.dir))
		attributes += "dir = [direction]"
	if (piece)
		if (piece.pixel_x != initial(path.pixel_x))
			attributes += "pixel_x = [piece.pixel_x]"
		if (piece.pixel_y != initial(path.pixel_y))
			attributes += "pixel_y = [piece.pixel_y]"
		if (!isnull(piece.state) && piece.state != initial(path.icon_state))
			attributes += "icon_state = [json_encode(piece.state)]"
		if (piece.tint)
			attributes += "color = [json_encode(piece.tint)]"
	if (!length(attributes))
		return "[path]"
	return "[path]{\n\t[jointext(attributes, ";\n\t")]\n\t}"

/datum/map_editor/proc/export_selection()
	var/datum/map_stamp/stamp = src.capture_selection()
	if (!stamp)
		return
	var/turf/low = src.selection[1]
	var/turf/high = src.selection[length(src.selection)]
	logTheThing(LOG_ADMIN, src.user, "Map Editor exported [log_loc(low)] to [log_loc(high)].")
	var/text = stamp.to_dmm()
	if (!text || !src.authorized())
		return
	var/path = "data/map_editor_[rustg_generate_uuid_v4()].dmm"
	rustg_file_write(text, path)
	src.owner << ftp(file(path), "selection_[low.x]_[low.y]_[low.z].dmm")
	src.status = "Exported [stamp.size()] with [stamp.object_count] objects."
	SPAWN(30 SECONDS)
		fdel(path)
