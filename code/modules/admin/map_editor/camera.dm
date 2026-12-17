/datum/map_editor
	var/turf/saved_center
	var/atom/previous_eye
	var/previous_x
	var/previous_y
	var/previous_view
	var/previous_popups
	var/previous_visibility
	var/previous_darkness
	var/previous_sight
	var/list/hidden_planes = list()
	var/previous_color
	var/list/editor_color
	var/previous_hud_mouse_opacity
	var/show_lighting = FALSE
	var/zoom = 2
	var/zoom_unlocked = FALSE
	var/const/normal_zoom_limit = 3
	var/static/list/heights = list(15, 21, 29, 41, 57)
	var/static/list/widths = list(21, 29, 41, 57, 79)
	var/view_width
	var/view_height

/// life resets sight even when we have our eye elsewhere
/datum/map_editor/proc/apply_vision()
	src.user.sight = SEE_TURFS | SEE_OBJS | SEE_MOBS | SEE_SELF
	src.user.see_invisible = max(src.previous_visibility, INVIS_ADVENTURE)
	src.user.see_in_dark = SEE_DARK_FULL
	// the mob can change client.color while we're editing
	if (src.owner.color ~! src.editor_color)
		src.previous_color = src.owner.color
		src.owner.color = src.editor_color

/datum/map_editor/proc/hide_vision_effects()
	for (var/id in list(PLANE_HUD, PLANE_BLACKNESS, PLANE_MUL_OVERLAY_EFFECTS, PLANE_SCREEN_OVERLAYS, \
		PLANE_FLOCKVISION, PLANE_MOB_OVERLAY, PLANE_DISTORTION, PLANE_LIGHTING, PLANE_SELFILLUM))
		var/atom/master = src.owner.get_plane(id)
		if (master)
			src.hidden_planes[master] = master.alpha
			master.alpha = 0
	src.update_lighting()
	// we still want their saturation and colorblind settings
	src.previous_color = src.owner.color
	src.editor_color = mult_color_matrix(src.owner.saturation_matrix, src.owner.colorblind_matrix)
	src.owner.color = src.editor_color

/// the glow is on a separate plane from the shadows
/datum/map_editor/proc/update_lighting()
	var/alpha = src.show_lighting && src.layers["Objects"] ? 255 : 0
	for (var/id in list(PLANE_LIGHTING, PLANE_SELFILLUM))
		var/atom/master = src.owner.get_plane(id)
		master?.alpha = alpha

/datum/map_editor/proc/restore_vision_effects()
	for (var/atom/master as anything in src.hidden_planes)
		master.alpha = src.hidden_planes[master]
	src.hidden_planes.Cut()
	if (src.owner && (src.owner.color ~= src.editor_color))
		src.owner.color = src.previous_color
	src.previous_color = null
	src.editor_color = null

/datum/map_editor/proc/resume()
	if (src.active || !src.authorized() || src.owner.buildmode?.is_active)
		return
	src.show_editor_panel()
	winset(src.owner, "base_macro.startemote-v", "is-disabled=true")
	src.previous_eye = src.user.eye
	src.previous_x = src.user.eye_pixel_x
	src.previous_y = src.user.eye_pixel_y
	src.previous_view = src.owner.view
	src.previous_visibility = src.user.see_invisible
	src.previous_darkness = src.user.see_in_dark
	src.previous_sight = src.user.sight
	src.hide_vision_effects()
	var/atom/hud = src.owner.get_plane(PLANE_HUD)
	src.previous_hud_mouse_opacity = hud.mouse_opacity
	hud.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	src.previous_popups = src.owner.show_popup_menus
	src.owner.show_popup_menus = FALSE
	src.apply_vision()
	src.owner.screen += src.canvas
	if (src.show_grid)
		src.owner.screen += src.grid
	src.cursor = src.marker(null, "#93eeff")
	src.cursor.maptext_width = 224
	src.cursor.maptext_height = 64
	src.cursor.maptext_y = world.icon_size
	src.owner.images += src.cursor
	src.active = TRUE
	if (src.saved_center)
		src.user.set_eye(src.saved_center)
		src.saved_center = null
	src.zoom_by(0)
	src.refresh_marks()
	src.show_controls(src.show_toolbar)

/datum/map_editor/proc/pause()
	if (!src.active)
		return
	if (src.owner)
		winset(src.owner, "base_macro.startemote-v", "is-disabled=false")
	if (src.owner && !QDELETED(src))
		src.show_stats_panel()
	src.saved_center = get_turf(src.owner?.virtual_eye)
	src.active = FALSE
	src.cancel(keep_selection = TRUE)
	src.held_key = null
	src.apply_held = FALSE
	src.panning = FALSE
	src.held_arrow = null
	src.owner?.screen -= src.canvas
	src.show_controls(FALSE)
	src.owner?.screen -= src.grid
	src.update_layers()
	src.owner?.images -= src.cursor
	src.cursor = null
	src.owner?.show_popup_menus = src.previous_popups
	src.owner?.view = src.previous_view
	src.user?.see_invisible = src.previous_visibility
	src.user?.see_in_dark = src.previous_darkness
	src.user?.sight = src.previous_sight
	var/atom/hud = src.owner?.get_plane(PLANE_HUD)
	src.restore_vision_effects()
	if (hud)
		hud.mouse_opacity = src.previous_hud_mouse_opacity
	src.user?.set_eye(src.previous_eye, src.previous_x, src.previous_y)
	if (isliving(src.user) && src.user.client == src.owner)
		var/mob/living/living_user = src.user
		living_user.update_sight()
	src.previous_eye = null

/datum/map_editor/proc/max_zoom()
	return src.zoom_unlocked ? length(src.heights) : src.normal_zoom_limit

/datum/map_editor/proc/zoom_by(amount, turf/focus)
	if (!src.active || !src.authorized() || src.anchor)
		return
	var/level = clamp(src.zoom + amount, 1, src.max_zoom())
	if (amount && level == src.zoom)
		return
	var/old_width = src.view_width
	var/old_height = src.view_height
	src.zoom = level
	src.view_height = src.heights[src.zoom]
	src.view_width = src.owner.widescreen ? src.widths[src.zoom] : src.view_height
	// set_view_size caps the height at 30 which throws off screen-loc when we zoom out
	src.owner.view = "[src.view_width]x[src.view_height]"
	// zoom around the mouse
	var/turf/center = get_turf(src.owner.virtual_eye)
	if (focus && center && old_width && old_height)
		var/x = center.x + round((focus.x - center.x) * (1 - src.view_width / old_width), 1)
		var/y = center.y + round((focus.y - center.y) * (1 - src.view_height / old_height), 1)
		src.user.set_eye(locate(clamp(x, 1, world.maxx), clamp(y, 1, world.maxy), center.z))
	src.cursor.loc = focus
	src.last = focus
	src.update_layers()

/datum/map_editor/proc/focus_view()
	if (src.anchor)
		return
	var/turf/focus = src.pending ? src.blocked_tile : (src.corner || src.inspected)
	var/list/tiles = src.pending ? src.pending.tiles : src.selection
	if (focus || !length(tiles))
		focus ||= src.cursor.loc
		if (focus)
			src.user.set_eye(focus)
			src.zoom_by(0)
		return
	var/turf/start = tiles[1]
	var/left = start.x
	var/right = start.x
	var/bottom = start.y
	var/top = start.y
	if (!src.pending)
		tiles = list(start, tiles[length(tiles)])
	for (var/turf/T as anything in tiles)
		left = min(left, T.x)
		right = max(right, T.x)
		bottom = min(bottom, T.y)
		top = max(top, T.y)
	src.user.set_eye(locate(round((left + right) / 2), round((bottom + top) / 2), start.z))
	var/level = src.max_zoom()
	for (var/i in 1 to level)
		if (right - left + 3 <= (src.owner.widescreen ? src.widths[i] : src.heights[i]) && top - bottom + 5 <= src.heights[i])
			level = i
			break
	src.zoom_by(level - src.zoom)

/datum/map_editor/proc/pan(dx, dy, dz = 0, dragging = FALSE)
	RETURN_TYPE(/turf)
	var/turf/center = get_turf(src.owner.virtual_eye)
	if (!center || !src.authorized())
		return
	var/turf/next = locate(clamp(center.x + dx, 1, world.maxx), clamp(center.y + dy, 1, world.maxy), clamp(center.z + dz, 1, world.maxz))
	if (next == center)
		return
	if (next.z != center.z)
		src.cancel_drag(clear_corner = TRUE)
		src.dismiss_inspection()
	var/turf/pointer = src.last || src.cursor.loc
	src.user.set_eye(next)
	src.update_layers()
	src.cursor.loc = null
	if (!dragging && pointer && next.z == center.z)
		var/turf/T = locate(pointer.x + next.x - center.x, pointer.y + next.y - center.y, next.z)
		if (T && src.anchor && src.drag_tool != "Pan")
			src.extend(T)
			return next
		src.cursor.loc = T
		src.last = T
	src.refresh_marks()
	return next
