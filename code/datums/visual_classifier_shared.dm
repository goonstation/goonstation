#define CLASSIFIER_STACK_WIDE_WIDTH 122
#define CLASSIFIER_STACK_ROW_STEP 10
#define CLASSIFIER_STATIC_ROW_CACHE 64

ABSTRACT_TYPE(/datum/component/visual_classifier/shared)
/datum/component/visual_classifier/shared
	hud_type = /datum/hud/visual_classifier/shared
	var/label_group_type
	var/tmp/datum/classifier_label_group/shared_labels

	Initialize()
		. = ..()
		if (. != COMPONENT_INCOMPATIBLE)
			src.shared_labels = get_image_group(src.label_group_type)

	proc/can_read(atom/movable/target)
		var/category = src.classify(target)
		return (!src.filter_class || category == src.filter_class) && src.can_mark(target, category)

	proc/wants_label(atom/movable/target)
		return TRUE

	proc/end_focus()
		src.set_filter(src.filter_class)

	refresh_callouts(list/visible_atoms, announce = FALSE)
		if (!src.can_scan() || src.target_limit <= 0)
			src.reset_display()
			return
		visible_atoms ||= src.scan_view(src.filter_class)
		var/datum/hud/visual_classifier/shared/hud = src.classifier_hud
		var/list/targets = list()
		if (src.focused_target)
			if ((src.focused_target in visible_atoms) && src.can_read(src.focused_target))
				targets += src.focused_target
			else
				src.end_focus()

		for (var/atom/movable/target in visible_atoms)
			if (length(targets) >= src.target_limit)
				break
			if (target != src.focused_target && src.can_read(target) && src.wants_label(target))
				targets += target

		for (var/target in hud.callouts - targets)
			hud.untrack(target)
		for (var/atom/movable/target as anything in targets)
			var/datum/classifier_marker/shared/label = hud.callouts[target]
			if (!label)
				label = src.shared_labels.label_for(target)
				hud.track(label)
			label.update_image()

	clear_callouts()
		var/datum/hud/visual_classifier/shared/hud = src.classifier_hud
		for (var/target in hud?.callouts)
			hud.untrack(target)

/datum/hud/visual_classifier/shared
	proc/track(datum/classifier_marker/shared/label)
		src.callouts[label.target] = label
		label.huds += src
		for (var/client/viewer as anything in src.clients)
			label.add_viewer(viewer)

	proc/untrack(atom/movable/target)
		var/datum/classifier_marker/shared/label = src.callouts[target]
		src.callouts -= target
		label.huds -= src
		for (var/client/viewer as anything in src.clients)
			label.remove_viewer(viewer)
		label.release_if_unused()

/datum/hud/visual_classifier/shared/hover
	var/datum/classifier_marker/shared/pinned_label
	var/label_mode = CLASSIFIER_LABELS_HOVER

	add_client(client/viewer)
		if (viewer in src.clients)
			return
		for (var/target in src.callouts)
			var/datum/classifier_marker/shared/label = src.callouts[target]
			label.set_viewer_mode(viewer, null, src.label_mode)
		. = ..()
		if (src.label_mode != CLASSIFIER_LABELS_OFF)
			src.pinned_label?.add_inline_viewer(viewer)

	remove_client(client/viewer)
		if (!(viewer in src.clients))
			return
		if (src.label_mode != CLASSIFIER_LABELS_OFF)
			src.pinned_label?.remove_inline_viewer(viewer)
		. = ..()
		for (var/target in src.callouts)
			var/datum/classifier_marker/shared/label = src.callouts[target]
			label.set_viewer_mode(viewer, src.label_mode, null)

	track(datum/classifier_marker/shared/label)
		for (var/client/viewer as anything in src.clients)
			label.set_viewer_mode(viewer, null, src.label_mode)
		. = ..()

	untrack(atom/movable/target)
		var/datum/classifier_marker/shared/label = src.callouts[target]
		. = ..()
		if (!QDELETED(label))
			for (var/client/viewer as anything in src.clients)
				label.set_viewer_mode(viewer, src.label_mode, null)

	proc/set_label_mode(mode)
		if (src.label_mode == mode)
			return
		if (src.pinned_label)
			for (var/client/viewer as anything in src.clients)
				if (mode == CLASSIFIER_LABELS_OFF)
					src.pinned_label.remove_inline_viewer(viewer)
				else if (src.label_mode == CLASSIFIER_LABELS_OFF)
					src.pinned_label.add_inline_viewer(viewer)
		for (var/target in src.callouts)
			var/datum/classifier_marker/shared/label = src.callouts[target]
			for (var/client/viewer as anything in src.clients)
				label.set_viewer_mode(viewer, src.label_mode, mode)
		src.label_mode = mode

	proc/pin_label(datum/classifier_marker/shared/label)
		if (src.label_mode != CLASSIFIER_LABELS_OFF)
			for (var/client/viewer as anything in src.clients)
				src.pinned_label?.remove_inline_viewer(viewer)
				label?.add_inline_viewer(viewer)
		src.pinned_label = label

/client/var/tmp/datum/classifier_marker/classifier_hover


/client/proc/set_classifier_hover(datum/classifier_marker/label)
	if (label == src.classifier_hover || (label && !label.hover_hint_for(src)))
		return
	src.classifier_hover?.remove_inline_viewer(src)
	src.classifier_hover = label
	label?.add_inline_viewer(src)

/atom/movable/screen/classifier_hover_hint
	name = "classifier label"
	layer = FLOAT_LAYER
	vis_flags = VIS_INHERIT_PLANE
	appearance_flags = PIXEL_SCALE | RESET_COLOR | RESET_TRANSFORM | KEEP_APART
	mouse_opacity = MOUSE_OPACITY_ICON
	var/atom/movable/target

	New(loc, atom/movable/target, icon_file, state)
		. = ..()
		src.target = target
		src.icon = icon_file
		src.icon_state = state

	MouseEntered(location, control, params)
		var/client/viewer = usr?.client
		if (!viewer)
			return
		for (var/datum/hud/visual_classifier/hud in viewer.mob?.huds)
			var/datum/classifier_marker/label = hud.callouts[src.target]
			if (label?.hover_hint_for(viewer) == src)
				viewer.set_classifier_hover(label)
				return

	MouseExited(location, control, params)
		var/client/viewer = usr?.client
		if (viewer?.classifier_hover?.hover_hint_for(viewer) == src)
			viewer.set_classifier_hover(null)

	clicked(list/params)
		usr?.click(src.target, params)

// ABSTRACT_TYPE marks path ancestors too. The base image group is concrete.
ABSTRACT_TYPE(/datum/classifier_label_group)
/datum/classifier_label_group
	parent_type = /datum/client_image_group
	var/label_type
	var/glitch_chance = CLASSIFIER_GLITCH_CHANCE
	var/list/datum/classifier_marker/shared/labels = list()
	var/list/static_rows = list()

	proc/label_for(atom/movable/target)
		src.labels[target] ||= new src.label_type(src, target)
		return src.labels[target]

	proc/readout_glyphs(word, glitch_mask, row_y, width, color)
		if (glitch_mask)
			return classifier_glyphs(word, glitch_mask, 6, row_y, width, color)
		var/key = "[width],[row_y],[color],[word]"
		var/list/glyphs = src.static_rows[key]
		if (!glyphs)
			if (length(src.static_rows) == CLASSIFIER_STATIC_ROW_CACHE)
				src.static_rows.Cut(1, 2)
			glyphs = classifier_glyphs(word, 0, 6, row_y, width, color)
			src.static_rows[key] = glyphs
		return glyphs

	disposing()
		for (var/target in src.labels)
			qdel(src.labels[target])
		src.static_rows = null
		. = ..()

ABSTRACT_TYPE(/datum/classifier_marker/shared)
/datum/classifier_marker/shared
	var/datum/classifier_label_group/group
	var/list/datum/hud/visual_classifier/shared/huds = list()
	var/list/viewers = list()
	var/image/classifier_frame/image
	var/atom/movable/screen/classifier_hover_hint/hover_hint
	var/list/full_viewers
	var/list/hover_viewers
	var/image/classifier_frame/plain_frame
	var/image_type = /image/classifier_frame
	var/panel_icon
	var/hover_hint_state
	var/list/readout_colors
	var/list/readout_words
	var/list/glitch_masks
	var/mutable_appearance/readout_panel

	New(datum/classifier_label_group/group, atom/movable/target)
		. = ..()
		src.group = group
		src.target = target
		src.RegisterSignal(target, COMSIG_PARENT_PRE_DISPOSING, PROC_REF(on_target_disposed))

	add_viewer(client/viewer)
		if (++src.viewers[viewer] != 1)
			return
		if (src.image)
			viewer.images += src.frame_for(viewer)
			if (src.inline_image && src.inline_viewers?[viewer])
				viewer.images |= src.inline_image
		else
			src.update_image()

	remove_viewer(client/viewer)
		if (--src.viewers[viewer] > 0)
			return
		src.viewers -= viewer
		if (viewer.classifier_hover == src)
			viewer.set_classifier_hover(null)
		if (src.image)
			viewer.images -= src.frame_for(viewer)
		if (src.inline_image)
			viewer.images -= src.inline_image
		if (!length(src.viewers))
			src.clear_image()

	proc/set_viewer_mode(client/viewer, old_mode, new_mode)
		var/image/old_frame = src.viewers[viewer] ? src.frame_for(viewer) : null
		switch (old_mode)
			if (CLASSIFIER_LABELS_FULL)
				if (--src.full_viewers[viewer] == 0)
					src.full_viewers -= viewer
				src.remove_inline_viewer(viewer)
			if (CLASSIFIER_LABELS_HOVER)
				if (--src.hover_viewers[viewer] == 0)
					src.hover_viewers -= viewer
		switch (new_mode)
			if (CLASSIFIER_LABELS_FULL)
				LAZYLISTINIT(src.full_viewers)
				src.full_viewers[viewer]++
				src.add_inline_viewer(viewer)
			if (CLASSIFIER_LABELS_HOVER)
				LAZYLISTINIT(src.hover_viewers)
				src.hover_viewers[viewer]++
		if (!old_frame)
			return
		var/image/frame = src.frame_for(viewer)
		if (frame != old_frame)
			viewer.images -= old_frame
			viewer.images += frame
			if (viewer.classifier_hover == src && frame == src.plain_frame)
				viewer.set_classifier_hover(null)

	proc/frame_for(client/viewer)
		if (!src.hover_hint || src.hover_hint_for(viewer))
			return src.image
		if (!src.plain_frame)
			src.plain_frame = new src.image_type
			src.plain_frame.loc = src.target
			src.plain_frame.icon_state = src.image.icon_state
			src.group.add_image(src.plain_frame)
		return src.plain_frame

	hover_hint_for(client/viewer)
		return (src.hover_viewers?[viewer] && !src.full_viewers?[viewer]) ? src.hover_hint : null

	proc/update_image()
		return

	proc/has_saved_data()
		return FALSE

	proc/show_readouts(list/readouts, locked = FALSE)
		var/max_chars = floor((CLASSIFIER_STACK_WIDE_WIDTH - 4) / CLASSIFIER_GLYPH_WIDTH)
		LAZYLISTINIT(src.glitch_masks)
		for (var/row in readouts)
			if (readouts[row] != src.readout_words?[row])
				src.glitch_masks[row] = classifier_roll_glitches(fit_classifier_caption(readouts[row], max_chars), src.group.glitch_chance)
		src.readout_words = readouts
		src.readout_panel = null

		var/new_image = !src.image
		if (new_image)
			src.image = new src.image_type
			src.image.loc = src.target
		src.image.icon_state = locked ? "locked" : "brackets"
		if (src.plain_frame)
			src.plain_frame.icon_state = src.image.icon_state
		if (!src.hover_hint_state)
			src.image.overlays = list(src.get_readout_panel())
		else if (new_image)
			src.hover_hint = new(null, src.target, src.image.icon, src.hover_hint_state)
			src.image.vis_contents += src.hover_hint
		if (length(src.inline_viewers))
			src.update_inline_image()
		if (new_image)
			src.group.add_image(src.image)
			// Only HUDs that can see this target subscribe their clients.
			for (var/client/viewer as anything in src.viewers)
				viewer.images += src.frame_for(viewer)

	get_readout_panel()
		RETURN_TYPE(/mutable_appearance)
		if (src.readout_panel || !length(src.readout_words))
			return src.readout_panel

		var/width = CLASSIFIER_LABEL_WIDTH
		for (var/row in src.readout_words)
			if (length_char(src.readout_words[row]) * CLASSIFIER_GLYPH_WIDTH > width - 4)
				width = CLASSIFIER_STACK_WIDE_WIDTH
				break

		var/row_count = length(src.readout_words)
		var/panel = "[width == CLASSIFIER_LABEL_WIDTH ? "compact" : "wide"]_[row_count]"
		var/mutable_appearance/chip = mutable_appearance(src.panel_icon, panel, FLOAT_LAYER)
		chip.appearance_flags = PIXEL_SCALE | RESET_COLOR
		chip.mouse_opacity = 0
		chip.pixel_x = world.icon_size
		chip.pixel_y = world.icon_size - 3
		var/max_chars = floor((width - 4) / CLASSIFIER_GLYPH_WIDTH)
		var/row_y = 4 + (row_count - 1) * CLASSIFIER_STACK_ROW_STEP
		for (var/row in src.readout_words)
			var/word = fit_classifier_caption(src.readout_words[row], max_chars)
			chip.overlays += src.group.readout_glyphs(word, src.glitch_masks[row], row_y, width, src.readout_colors?[row])
			row_y -= CLASSIFIER_STACK_ROW_STEP
		src.readout_panel = chip
		return chip

	proc/clear_image()
		if (!src.image)
			return
		for (var/client/viewer as anything in src.viewers)
			if (viewer.classifier_hover == src)
				viewer.set_classifier_hover(null)
			viewer.images -= src.frame_for(viewer)
		src.clear_inline_image()
		if (src.plain_frame)
			src.group.remove_image(src.plain_frame)
			QDEL_NULL(src.plain_frame)
		QDEL_NULL(src.hover_hint)
		src.group.remove_image(src.image)
		qdel(src.image)
		src.image = null
		src.readout_panel = null
		src.readout_words = null
		src.glitch_masks = null

	proc/release_if_unused()
		if (!length(src.huds) && !src.has_saved_data())
			qdel(src)

	proc/on_target_disposed()
		qdel(src)

	disposing()
		src.clear_image()
		for (var/datum/hud/visual_classifier/shared/hud as anything in src.huds)
			hud.callouts -= src.target
		src.UnregisterSignal(src.target, COMSIG_PARENT_PRE_DISPOSING)
		src.group.labels -= src.target
		src.huds = null
		src.viewers = null
		src.full_viewers = null
		src.hover_viewers = null
		src.inline_viewers = null
		src.target = null
		src.group = null
		. = ..()

#undef CLASSIFIER_STACK_WIDE_WIDTH
#undef CLASSIFIER_STACK_ROW_STEP
#undef CLASSIFIER_STATIC_ROW_CACHE
