/datum/map_editor/proc/show_controls(show)
	if (show)
		src.owner.screen |= src.buttons
		src.owner.screen |= src.hint_display
		src.update_toolbar()
	else
		src.owner?.screen -= src.buttons
		src.owner?.screen -= src.context_buttons
		src.owner?.screen -= src.hint_display
		src.context_count = 0

/datum/map_editor/proc/set_hint(text)
	src.hint_display.maptext = "<span class='c ol pixel' style='font-size: 9px;'>[html_encode(text)]</span>"

/datum/map_editor/proc/context_button(offset, action, hint, selected = FALSE, value)
	RETURN_TYPE(/atom/movable/screen/map_editor_button)
	var/atom/movable/screen/map_editor_button/button = src.context_buttons[++src.context_count]
	button.screen_loc = "CENTER[offset < 0 ? "" : "+"][offset],SOUTH"
	button.name = hint
	if (button.action != action || button.value != value)
		button.sprite = null
	button.value = value
	if (value)
		button.icon_state = selected ? "chosen" : "swatch"
	else
		button.icon_state = selected ? "active" : "idle"
		if (button.action != action)
			button.overlays = list(image(button.icon, icon_state = action))
	button.action = action
	src.owner.screen |= button
	return button

/datum/map_editor/proc/size_buttons(start)
	src.context_button(start, "Smaller", "Smaller brush (Ctrl + wheel down)")
	src.context_button(start + 1, "Larger", "Larger brush (Ctrl + wheel up)")

/datum/map_editor/proc/mask_button(offset)
	src.context_button(offset, "Mask", "Restrict painting to the selection (M)", src.mask_enabled)

/datum/map_editor/proc/transform_buttons(start, resize = FALSE)
	src.context_button(start, "Counterclockwise", "Rotate left (Q)")
	src.context_button(start + 1, "Clockwise", "Rotate right (E)")
	if (resize)
		src.size_buttons(start + 2)
		return
	src.context_button(start + 2, "Mirror", "Mirror horizontally (H)")
	src.context_button(start + 3, "Flip", "Flip vertically (V)")

/datum/map_editor/proc/update_context()
	var/previous_count = src.context_count
	src.context_count = 0
	if (src.pending)
		var/count = length(src.pending.changes)
		if (src.confirming)
			src.hint = "Press Y again to accept warnings - Esc cancel"
		else if (length(src.review_warnings))
			src.hint = "[count] change[s_es(count)] - Check warnings - Y twice to apply"
		else if (src.blocked_tile)
			src.hint = "[src.status] F to locate - Y retry - Esc cancel"
		else if (length(src.batch_strokes))
			src.hint = "[count] queued - Z undo last - Y apply - Esc cancel"
		else
			src.hint = "[count] change[s_es(count)] - Y apply - Esc cancel"
		src.context_button(-2, "Apply", src.confirming ? "Apply despite warnings (Y)" : "Apply this edit (Y)", src.confirming)
		src.context_button(0, "focusView", "Focus on highlighted tiles (F)")
		src.context_button(2, "Cancel", "Cancel this edit (Esc)")
	else if (src.inspected)
		src.stack_buttons()
	else if (src.tool == "Grab" && length(src.selection))
		src.hint = "[src.selection_size()] - Drag objects - Alt adds turfs - Ctrl copy - Shift resize"
		src.mask_button(-5)
		src.context_button(-4, "focusView", "Focus on selection (F)")
		src.context_button(-3, "Copy", "Copy selection (Ctrl+C)")
		src.context_button(-2, "Cut", "Cut selection (Ctrl+X)")
		src.transform_buttons(-1)
		src.context_button(3, "deleteSelection", "Delete enabled layers (Delete)")
		src.context_button(4, "Cancel", "Deselect (Esc)")
	else if (src.tool == "Paste")
		src.hint = "Stamp [src.clipboard.size()] - Click its southwest corner - Esc to finish"
		src.transform_buttons(-2)
		src.context_button(2, "Cancel", "Finish stamping (Esc)")
	else if (src.tool == "Move")
		src.hint = "Click or Alt+wheel to select - Alt-drag or Alt+arrows to offset"
		src.transform_buttons(-2)
	else
		src.brush_buttons()
	for (var/slot_index in src.context_count + 1 to previous_count)
		var/atom/movable/screen/map_editor_button/button = src.context_buttons[slot_index]
		src.owner.screen -= button
		button.value = null
	src.set_hint(src.hint)

/datum/map_editor/proc/brush_buttons()
	if (src.tool == "Fill")
		src.context_button(-6, "Border", "Toggle border only (B)", src.borders)
	if (length(src.selection) && src.tool != "Pick")
		src.mask_button(src.tool == "Fill" ? -7 : -6)
	else if (src.tool != "Fill" && src.tool != "Grab")
		src.context_button(-6, "Previous", "Swap to previous brush (X)")

	var/tool = src.current_tool()
	var/size = src.brush_size(tool)
	if (src.masked(tool))
		src.hint = "[tool] inside [src.selection_size()] - M unlocks the mask"
	else if (tool == "Delete")
		src.hint = "Click a prop - Drag to delete stacks - Alt adds turfs"
	else if (size)
		src.hint = "[size] - Ctrl + wheel sizes - C changes shape - X swaps"
	else if (tool == "Fill")
		src.hint = "[src.borders ? "Border" : "Solid"] - B toggles borders - M toggles mask"
	else if (tool == "Grab")
		src.hint = "Drag or click two corners to select - F to focus"
	else if (tool == "Flood")
		src.hint = "Flood - Hover to preview connected tiles - M masks a selection"
	else if (src.brush_area)
		src.hint = "Area - [src.brush_area.name]"
	else
		src.hint = "[src.brush.display_name()] - Alt+1-8 slots - Shift-click a slot to save - X swaps"
	for (var/slot_index in 1 to length(src.brush_slots))
		var/datum/map_piece/slot = src.brush_slots[slot_index]
		var/atom/path = slot.path
		var/atom/movable/screen/map_editor_button/button = src.context_button(slot_index - 6, "Brush", \
			"Alt+[slot_index] - [path][slot.with_grille ? " + grille" : ""] - Shift-click to save", src.brush.matches(slot), slot_index)
		button.show_sprite(path, slot)
	if (src.tool in src.paint_tools)
		src.transform_buttons(3, src.sized_brush(src.tool))
	else if (src.tool == "Delete")
		src.size_buttons(3)
	else
		src.context_button(3, "Cancel", "Deselect (Esc)")

/datum/map_editor/proc/stack_buttons()
	var/count = length(src.stack) - 2
	var/obj/selected = src.targeted?.deref()
	var/index = selected ? src.stack.Find(selected) : 1
	var/start = max(1, min(index - 3, count - 6))
	src.hint = selected ? "[selected.name] - [index]/[count]" : "Click to move"
	src.hint += " - Alt+wheel cycles - Shift-click a swatch to pick"
	var/atom/movable/screen/map_editor_button/terrain = src.context_button(-6, "Stack", "Pick [src.inspected.type]", FALSE, src.inspected)
	terrain.show_sprite(src.inspected.type, sample = src.inspected)
	for (var/slot_index in start to min(start + 6, count))
		var/obj/O = src.stack[slot_index]
		if (!src.stack_entry_valid(O))
			continue
		var/atom/movable/screen/map_editor_button/button = src.context_button(-5 + slot_index - start, "Stack", \
			"[slot_index]/[count] - [O.name] - [O.type]", O == selected, O)
		button.show_sprite(O.type, sample = O)
	if (src.tool == "Move")
		src.transform_buttons(2)
	src.context_button(6, "Cancel", "Close inspection (Esc)")

/datum/map_editor/proc/selection_size()
	if (!length(src.selection))
		return
	var/turf/low = src.selection[1]
	var/turf/high = src.selection[length(src.selection)]
	return "[high.x - low.x + 1] x [high.y - low.y + 1]"
