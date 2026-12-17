/atom/movable/screen/map_editor_button
	icon = 'icons/misc/map_editor.dmi'
	icon_state = "idle"
	plane = PLANE_ABOVE_HUD
	layer = HUD_LAYER_OVER + 1
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	appearance_flags = NO_CLIENT_COLOR | PIXEL_SCALE
	var/action
	var/value
	var/image/sprite
	var/unsimulated = FALSE

	New(action, offset, shortcut)
		..()
		if (!action)
			return
		src.action = action
		src.name = shortcut ? "[action] ([shortcut])" : action
		src.overlays += image(src.icon, icon_state = action == "Lighting" ? "Bright" : action)
		src.screen_loc = "CENTER[offset < 0 ? "" : "+"][offset],NORTH"

	MouseEntered()
		var/datum/map_editor/editor = usr?.client?.map_editor
		if (editor?.active)
			editor.set_hint(src.name)

	MouseExited()
		var/datum/map_editor/editor = usr?.client?.map_editor
		if (editor?.active)
			editor.set_hint(editor.hint)

	proc/show_sprite(atom/path, datum/map_piece/preset, atom/sample)
		var/resource = sample?.icon || get_initial_icon(path)
		var/state = sample ? sample.icon_state : preset.display_state()
		var/direction = sample ? sample.dir : preset.facing()
		var/tint = sample ? sample.color : preset.tint
		var/warn = ispath(path, /turf/unsimulated)
		if (src.sprite && src.unsimulated == warn && src.sprite.icon == resource && src.sprite.icon_state == state && src.sprite.dir == direction && src.sprite.color == tint)
			return
		src.overlays = null
		src.unsimulated = warn
		src.sprite = null
		if (resource)
			var/icon/frame = icon(resource, state, direction, 1)
			var/width = frame.Width()
			var/height = frame.Height()
			src.sprite = image(resource, icon_state = state, dir = direction)
			src.sprite.color = tint
			src.sprite.appearance_flags = PIXEL_SCALE
			src.sprite.transform = matrix().Scale(26 / max(26, width, height))
			src.sprite.pixel_x = (world.icon_size - width) / 2
			src.sprite.pixel_y = (world.icon_size - height) / 2
			src.overlays += src.sprite
		if (src.action == "Brush")
			src.overlays += image(src.icon, icon_state = "key[src.value]")
		if (warn)
			src.overlays += image(src.icon, icon_state = "unsimulated")

/atom/movable/screen/map_editor_hint
	name = ""
	screen_loc = "CENTER,SOUTH+1"
	plane = PLANE_ABOVE_HUD
	layer = HUD_LAYER_OVER + 1
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = NO_CLIENT_COLOR | PIXEL_SCALE
	maptext_width = 448
	maptext_height = 48
	maptext_x = -208
	maptext_y = 2

	New()
		..()
		var/image/backing = image('icons/misc/map_editor.dmi', icon_state = "caption")
		backing.transform = matrix().Scale(14, 1)
		src.underlays += backing

/atom/movable/screen/map_editor_grid
	screen_loc = "SOUTHWEST to NORTHEAST"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	plane = PLANE_OVERLAY_EFFECTS
	layer = NOLIGHT_EFFECTS_LAYER_BASE
	appearance_flags = NO_CLIENT_COLOR | PIXEL_SCALE
	icon = 'icons/misc/map_editor.dmi'
	icon_state = "grid"

	color = list(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2.25)

/datum/map_editor
	var/list/buttons = list()
	var/list/context_buttons = list()
	var/context_count = 0
	var/atom/movable/screen/map_editor_hint/hint_display
	var/hint
	var/show_toolbar = TRUE
	var/atom/movable/screen/map_editor_grid/grid
	var/show_grid = FALSE
	var/list/layer_images = list()
	var/list/area_images = list()

/datum/map_editor/proc/create_toolbar()
	var/list/actions = src.tools + list(
		"Lighting" = "L", "Copy" = "Ctrl+C", "Paste" = "Ctrl+V", "Undo" = "Ctrl+Z", "Redo" = "Ctrl+Y", "Grid" = "G")
	src.grid = new
	src.hint_display = new
	for (var/i in 1 to 14)
		src.context_buttons += new /atom/movable/screen/map_editor_button()
	var/center = round(length(actions) / 2) + 1
	for (var/i in 1 to length(actions))
		var/action = actions[i]
		src.buttons += new /atom/movable/screen/map_editor_button(action, i - center, actions[action])

/datum/map_editor/proc/update_toolbar()
	if (!src.active || !src.show_toolbar)
		return
	var/tool = src.current_tool()
	var/locked = src.review_locked()
	for (var/atom/movable/screen/map_editor_button/button as anything in src.buttons)
		var/action = button.action
		var/selected = action == tool || (action == "Grid" && src.show_grid)
		if (action == "Lighting")
			selected = src.show_lighting && src.layers["Objects"]
			if (selected != (button.icon_state == "active"))
				button.overlays = list(image(button.icon, icon_state = selected ? "Dim" : "Bright"))
		var/disabled = (action == "Lighting" ? !src.layers["Objects"] : locked) || (action == "Paste" && !src.clipboard) || (action == "Copy" && !length(src.selection)) || \
			(action == "Undo" && !length(src.batch_strokes) && !length(src.undo_stack)) || (action == "Redo" && (src.pending || !length(src.redo_stack)))
		button.alpha = disabled ? 140 : 255
		button.icon_state = selected ? "active" : "idle"
	src.update_context()

/datum/map_editor/proc/click_button(atom/movable/screen/map_editor_button/button, list/params)
	if (!src.active || !src.show_toolbar || src.busy || !src.authorized() || !(button in src.owner.screen))
		return
	if (!(button in src.buttons) && !(button in src.context_buttons))
		return
	if (src.review_locked() && !(button.action in list("Apply", "Cancel", "focusView", "Lighting")))
		return
	switch (button.action)
		if ("Apply")
			src.apply_review()
		if ("focusView", "deleteSelection", "Clockwise", "Counterclockwise", "Mirror", "Flip")
			src.perform_action(button.action)
		if ("Smaller", "Larger")
			src.change_size(button.action == "Larger" ? 1 : -1)
		if ("Border")
			src.perform_action("borders")
		if ("Brush")
			src.brush_slot(button.value, params["shift"])
		if ("Stack")
			var/pick = isturf(button.value) || params["shift"] || src.current_tool() == "Pick"
			src.stack_action(pick ? "pick" : "focus", button.value, params)
		else
			if (button.action in src.tools)
				src.select_tool(button.action)
			else
				src.perform_action(lowertext(button.action), params)
	src.refresh()

/datum/map_editor/proc/visible_tiles(padding = 0, turf/low, turf/high)
	var/turf/center = get_turf(src.owner.virtual_eye)
	if (!center || (low && low.z != center.z))
		return list()
	var/dx = round(src.view_width / 2) + padding
	var/dy = round(src.view_height / 2) + padding
	var/left = max(low ? low.x : 1, center.x - dx)
	var/right = min(high ? high.x : world.maxx, center.x + dx)
	var/bottom = max(low ? low.y : 1, center.y - dy)
	var/top = min(high ? high.y : world.maxy, center.y + dy)
	if (left > right || bottom > top)
		return list()
	return block(locate(left, bottom, center.z), locate(right, top, center.z))

/// hide these with client images so we don't actually change anything on the map
/datum/map_editor/proc/update_layers()
	var/hide_turfs = src.active && !src.layers["Turfs"]
	var/hide_objects = src.active && !src.layers["Objects"]
	var/hide_mobs = src.active && !src.layers["Mobs"]
	var/show_areas = src.active && src.layers["Areas"]
	if (!hide_turfs && !hide_objects && !hide_mobs && !show_areas && !length(src.layer_images) && !length(src.area_images))
		return
	var/list/visible = src.active ? src.visible_tiles() : list()
	src.sync_layer(src.area_images, show_areas ? visible : list(), TRUE)
	var/list/hidden = hide_turfs ? visible.Copy() : list()
	if (hide_objects)
		for (var/turf/T as anything in visible)
			for (var/obj/O in T)
				hidden += O
				if (istype(O, /obj/machinery/light))
					var/obj/machinery/light/fixture = O
					if (fixture.light_overlay)
						hidden += fixture.light_overlay
	if (hide_mobs)
		for (var/turf/T as anything in visible)
			for (var/mob/M in T)
				hidden += M
	src.sync_layer(src.layer_images, hidden)

/// panning one tile shouldn't replace the images for the whole screen
/datum/map_editor/proc/trim_images(list/images, list/targets)
	if (!length(images))
		return
	if (!length(targets))
		src.owner?.images -= assoc_list_to_list(images)[2]
		images.Cut()
		return
	var/list/unused = images.Copy()
	for (var/atom/A as anything in targets)
		if (unused[A])
			unused[A] = null
	var/list/expired = list()
	for (var/atom/A as anything in unused)
		if (unused[A])
			expired += unused[A]
			images -= A
	if (length(expired))
		src.owner?.images -= expired

/datum/map_editor/proc/sync_layer(list/images, list/targets, areas = FALSE)
	src.trim_images(images, targets)
	for (var/atom/A as anything in targets)
		var/image/overlay = images[A]
		if (!overlay)
			overlay = areas ? src.marker(A) : image(loc = A)
			overlay.override = !areas
			images[A] = overlay
			src.owner.images += overlay
		if (areas)
			// /area/New() switches the icon to alert.dmi
			var/area/zone = A.loc
			var/resource = get_initial_icon(zone)
			if (overlay.icon != resource)
				overlay.icon = resource
			if (overlay.icon_state != initial(zone.icon_state))
				overlay.icon_state = initial(zone.icon_state)
