/datum/map_editor/proc/import_stamp(prefab)
	var/source
	if (prefab)
		var/static/list/prefabs
		if (!prefabs)
			prefabs = list()
			for (var/path in recursive_flist("assets/maps", list_folders = FALSE))
				if (endswith(lowertext(path), ".dmm"))
					prefabs[copytext(path, length("assets/maps/") + 1)] = path
			sortList(prefabs, /proc/cmp_text_asc)
		var/choice = tgui_input_list(src.user, "Search by folder or filename.", "Choose prefab", prefabs, capitalize = FALSE)
		if (!choice)
			return
		source = prefabs[choice]
	else
		source = input(src.user, "Choose a single-level .dmm file.", "Load stamp") as null|file
	if (!source || !src.active || !src.authorized() || src.busy || src.review_locked())
		return
	src.start_edit(CALLBACK(src, PROC_REF(load_dmm), source))

/datum/map_editor/proc/load_dmm(source)
	var/datum/map_stamp/stamp = new
	var/list/skipped = list()
	var/error = stamp.read_dmm(file2text(source), src.areas_by_path, skipped)
	if (!src.active || !src.authorized())
		return
	if (error)
		src.status = error
		return
	stamp.label = filename_from_path("[source]", strip_extension = TRUE)
	src.load_stamp(stamp)
	if (length(skipped))
		src.status += " Skipped [length(skipped)] unavailable type[s_es(length(skipped))] including [copytext(skipped[1], 1, 80)]."
	logTheThing(LOG_ADMIN, src.user, "Loaded a map editor stamp from [html_encode("[source]")] ([stamp.size()]).")

/// read_map() would actually spawn the prefab. all we want here is parse_model().
/dmm_suite/stamp
	// normal dmm doesn't put each obj on its own line. leave commas inside the var edits alone.
	comma_delim = new(@"[\s\n]*,[\s\n]*(?![^{}]*\})")

	// don't go looking up files from an uploaded map
	loadAttribute(value, list/strings)
		if (value in strings)
			return replacetextEx(replacetextEx(strings[value], "\\\"", "\""), "\\\\", "\\")
		return text2num(value)

/datum/map_stamp/proc/read_dmm(text, list/areas, list/skipped)
	var/const/max_bytes = 1024 * 1024
	if (!length(text) || length(text) > max_bytes)
		return "Choose a non-empty DMM up to 1 MB."

	text = replacetextEx(text, ascii2text(13), "")
	var/list/sections = splittext(text, "\n(")
	var/first_key = findtextEx(sections[1], "\"")
	if (!first_key)
		return "No DMM tile definitions found."
	var/list/definitions = splittext(copytext(sections[1], first_key + 1), "\n\"")
	sections.Cut(1, 2)

	var/dmm_suite/stamp/reader = new
	var/regex/header = regex(@{"^([a-zA-Z]+)"\s*=\s*\("})
	var/list/models = list()
	var/key_size
	for (var/definition in definitions)
		LAGCHECK(LAG_LOW)
		definition = trimtext(definition)
		if (!header.Find(definition) || !endswith(definition, ")"))
			return "Invalid DMM tile definition."
		var/key = header.group[1]
		key_size ||= length(key)
		if (length(key) != key_size || models[key])
			return "Duplicate or inconsistent DMM keys."
		var/datum/map_stamp_cell/cell = new
		models[key] = cell
		var/contents = trimtext(copytext(definition, length(header.match) + 1, -1))
		if (!length(contents))
			continue
		var/list/layers = reader.parse_model(contents, skipped)
		if (!layers)
			return "Invalid DMM properties for key [key]."
		for (var/list/layer as anything in layers)
			for (var/list/entry as anything in layer)
				var/path = entry[1]
				if (!cell.read_atom(path, entry[2], areas))
					skipped["[path]"] = TRUE
	return src.read_grid(sections, models, key_size)

/datum/map_stamp_block
	var/left
	var/bottom
	var/list/rows

/// TGM does a column at a time, regular dmm can give us the whole thing
/datum/map_stamp/proc/read_grid(list/sections, list/models, key_size)
	var/regex/grid = regex(@{"^(\d{1,5}),(\d{1,5}),(\d{1,5})\)=\{"([a-zA-Z\n]+)"\}$"})
	var/list/blocks = list()
	var/level
	var/left = INFINITY
	var/bottom = INFINITY
	var/right = 0
	var/top = 0
	for (var/section in sections)
		LAGCHECK(LAG_LOW)
		if (!grid.Find(replacetextEx(trimtext(section), " ", "")))
			return "Invalid DMM grid."
		var/datum/map_stamp_block/grid_block = new
		grid_block.left = text2num(grid.group[1])
		grid_block.bottom = text2num(grid.group[2])
		var/z_level = text2num(grid.group[3])
		if (!grid_block.left || !grid_block.bottom || !z_level || (level && level != z_level))
			return "Stamps need one z-level and positive coordinates."
		level = z_level
		grid_block.rows = splittext(trimtext(grid.group[4]), "\n")
		var/columns = length(grid_block.rows[1]) / key_size
		if (!columns || columns != round(columns))
			return "Invalid DMM row width."
		left = min(left, grid_block.left)
		bottom = min(bottom, grid_block.bottom)
		right = max(right, grid_block.left + columns - 1)
		top = max(top, grid_block.bottom + length(grid_block.rows) - 1)
		blocks += grid_block

	src.width = right - left + 1
	src.height = top - bottom + 1
	if (!length(blocks) || src.width > world.maxx || src.height > world.maxy)
		return "Missing grid or stamp too large for this map."
	src.cells = new /list(src.width * src.height)
	// otherwise we'd rotate the same obj once for every tile using this key
	src.shared = TRUE
	var/has_content = FALSE
	for (var/datum/map_stamp_block/grid_block as anything in blocks)
		var/offset = grid_block.left - left + (grid_block.bottom - bottom) * src.width
		// dmm starts at the top, block() starts at the bottom
		for (var/row in length(grid_block.rows) to 1 step -1)
			LAGCHECK(LAG_LOW)
			var/line = grid_block.rows[row]
			if (length(line) != length(grid_block.rows[1]))
				return "Uneven DMM grid rows."
			var/index = offset
			for (var/start in 1 to length(line) step key_size)
				var/datum/map_stamp_cell/cell = models[copytext(line, start, start + key_size)]
				index++
				if (!cell || src.cells[index])
					return "Unknown DMM key or overlapping grid blocks."
				src.cells[index] = cell
				src.object_count += length(cell.pieces)
				if (src.object_count > world.maxx * world.maxy)
					return "Too many objects in this stamp."
				if (cell.terrain || cell.zone || length(cell.pieces))
					has_content = TRUE
			offset += src.width
	if (!has_content)
		return "No editable content. Map generation markers can't be pasted."

/datum/map_stamp_cell/proc/read_atom(atom/path, list/values, list/areas)
	if (path == /turf/dmm_suite/clear_turf || path == /area/dmm_suite/clear_area || path == /turf/variableTurf/clear || path == /obj/dmm_suite/comment)
		return TRUE
	if (ispath(path, /area))
		src.zone = areas[path]
		return !!src.zone
	var/facing = values?["dir"]
	if (!(facing in alldirs))
		facing = null
	if (ispath(path, /turf))
		if (src.terrain)
			return TRUE
		if (path == /turf/variableTurf/floor)
			path = /turf/simulated/floor/plating/airless/asteroid
		else if (path == /turf/variableTurf/wall)
			path = /turf/simulated/wall/auto/asteroid
		if (map_editor_turf_error(path))
			return FALSE
		src.terrain = path
		src.direction = facing || initial(path.dir)
		return TRUE
	var/with_grille = ispath(path, /obj/mapping_helper/wingrille_spawn/auto)
	if (with_grille)
		var/obj/mapping_helper/wingrille_spawn/spawner = path
		path = initial(spawner.win_path)
	if (!map_editor_type_allowed(path))
		return FALSE
	var/datum/map_piece/piece = new(path, facing)
	if (ispath(path, /obj))
		piece.with_grille = with_grille
		if (isnum(values?["pixel_x"]))
			piece.pixel_x = values["pixel_x"]
		if (isnum(values?["pixel_y"]))
			piece.pixel_y = values["pixel_y"]
		if (istext(values?["icon_state"]))
			piece.state = values["icon_state"]
		if (is_valid_color_string(values?["color"]))
			piece.tint = values["color"]
	LAZYLISTADD(src.pieces, piece)
	return TRUE
