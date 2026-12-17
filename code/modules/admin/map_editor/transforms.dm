/// stamps and Grab both use block() order. x changes first and a quarter turn swaps the row width
/proc/map_editor_transform_index(index, width, height, operation)
	var/x = (index - 1) % width
	var/y = round((index - 1) / width)
	switch (operation)
		if ("Clockwise")
			return 1 + y + (width - 1 - x) * height
		if ("Counterclockwise")
			return 1 + (height - 1 - y) + x * height
		if ("Mirror")
			return 1 + (width - 1 - x) + y * width
		if ("Flip")
			return 1 + x + (height - 1 - y) * width

/proc/map_editor_transform_dir(direction, operation)
	if (!direction)
		return direction
	switch (operation)
		if ("Clockwise")
			return turn(direction, -90)
		if ("Counterclockwise")
			return turn(direction, 90)
		if ("Mirror")
			return (direction & (EAST | WEST)) ? direction ^ (EAST | WEST) : direction
		if ("Flip")
			return (direction & (NORTH | SOUTH)) ? direction ^ (NORTH | SOUTH) : direction

/datum/map_piece/proc/set_offset(x, y)
	src.pixel_x = clamp(x, -world.icon_size, world.icon_size)
	src.pixel_y = clamp(y, -world.icon_size, world.icon_size)

/datum/map_piece/proc/transform(operation)
	src.direction = map_editor_transform_dir(src.facing(), operation)
	if (!ispath(src.path, /obj))
		return
	var/old_x = src.pixel_x
	switch (operation)
		if ("Clockwise")
			src.pixel_x = src.pixel_y
			src.pixel_y = -old_x
		if ("Counterclockwise")
			src.pixel_x = -src.pixel_y
			src.pixel_y = old_x
		if ("Mirror")
			src.pixel_x = -src.pixel_x
		if ("Flip")
			src.pixel_y = -src.pixel_y

/datum/map_stamp/proc/transform(operation)
	var/list/cells = new /list(length(src.cells))
	for (var/index in 1 to length(src.cells))
		LAGCHECK(LAG_LOW)
		var/datum/map_stamp_cell/cell = src.cells[index]
		if (!cell)
			continue
		var/datum/map_stamp_cell/target = cell
		if (src.shared)
			target = new
			target.terrain = cell.terrain
			target.zone = cell.zone
		cells[map_editor_transform_index(index, src.width, src.height, operation)] = target
		target.direction = map_editor_transform_dir(cell.direction, operation)
		for (var/datum/map_piece/piece as anything in cell.objects)
			LAGCHECK(LAG_LOW)
			if (src.shared)
				piece = piece.template()
				LAZYLISTADD(target.objects, piece)
			piece.transform(operation)
	src.cells = cells
	src.shared = FALSE
	if (operation == "Clockwise" || operation == "Counterclockwise")
		var/old_width = src.width
		src.width = src.height
		src.height = old_width

/datum/map_editor/proc/transform_stamp(operation)
	if (!src.clipboard)
		return
	src.busy = TRUE
	src.clipboard.transform(operation)
	src.busy = FALSE
	if (src.clipboard)
		src.status = "[operation] - Stamp [src.clipboard.size()]."

/datum/map_editor/proc/transform(operation, dx, dy)
	var/tool = src.current_tool()
	if (tool == "Grab" && length(src.selection))
		src.move_selection(operation ? null : src.translate(src.selection, dx, dy), operation)
	else if (tool == "Move")
		var/obj/O = src.targeted ? src.top_object(src.inspected) : src.pointed_object(src.cursor?.loc, "Move")
		if (O)
			src.move_object(O, O.loc, dx, dy, operation = operation)
		else
			src.status = "Click a prop or use Alt+wheel to select one."
	else if (tool == "Paste" && operation)
		src.transform_stamp(operation)
	else if ((tool in src.paint_tools) && !src.brush_area)
		if (operation)
			src.brush.transform(operation)
			src.save_brush_settings("[operation] - Facing [dir2text(src.brush.direction)].")
		else if (ispath(src.brush.path, /obj))
			src.brush.set_offset(src.brush.pixel_x + dx, src.brush.pixel_y + dy)
			src.save_brush_settings("Brush offset [src.brush.pixel_x], [src.brush.pixel_y] px.")

/datum/map_editor/proc/resize_origin(turf/T)
	var/turf/low = src.selection[1]
	var/turf/high = src.selection[length(src.selection)]
	return locate(T.x * 2 < low.x + high.x ? high.x : low.x, T.y * 2 < low.y + high.y ? high.y : low.y, low.z)
