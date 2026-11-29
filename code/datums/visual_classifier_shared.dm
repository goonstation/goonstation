#define CLASSIFIER_STACK_WIDE_WIDTH 122
#define CLASSIFIER_STACK_ROW_STEP 10
#define CLASSIFIER_STATIC_ROW_CACHE 64

ABSTRACT_TYPE(/datum/component/visual_classifier/shared)
/datum/component/visual_classifier/shared
	hud_type = /datum/hud/visual_classifier/shared
	var/label_group_type
	var/tmp/datum/client_image_group/classifier_labels/shared_labels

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

ABSTRACT_TYPE(/datum/client_image_group/classifier_labels)
/datum/client_image_group/classifier_labels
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
	var/datum/client_image_group/classifier_labels/group
	var/list/datum/hud/visual_classifier/shared/huds = list()
	var/list/viewers = list()
	var/image/classifier_frame/image
	var/image_type = /image/classifier_frame
	var/panel_icon
	var/list/readout_colors
	var/list/readout_words
	var/list/glitch_masks

	New(datum/client_image_group/classifier_labels/group, atom/movable/target)
		. = ..()
		src.group = group
		src.target = target
		src.RegisterSignal(target, COMSIG_PARENT_PRE_DISPOSING, PROC_REF(on_target_disposed))

	add_viewer(client/viewer)
		if (++src.viewers[viewer] != 1)
			return
		if (src.image)
			viewer.images += src.image
		else
			src.update_image()

	remove_viewer(client/viewer)
		if (--src.viewers[viewer] > 0)
			return
		src.viewers -= viewer
		if (src.image)
			viewer.images -= src.image
		if (!length(src.viewers))
			src.clear_image()

	proc/update_image()
		return

	proc/has_saved_data()
		return FALSE

	proc/show_readouts(list/readouts, locked = FALSE)
		var/row_count = length(readouts)
		var/width = CLASSIFIER_LABEL_WIDTH
		for (var/row in readouts)
			if (length_char(readouts[row]) * CLASSIFIER_GLYPH_WIDTH > width - 4)
				width = CLASSIFIER_STACK_WIDE_WIDTH
				break

		var/panel = "[width == CLASSIFIER_LABEL_WIDTH ? "compact" : "wide"]_[row_count]"
		var/mutable_appearance/chip = mutable_appearance(src.panel_icon, panel, FLOAT_LAYER)
		chip.appearance_flags = PIXEL_SCALE | RESET_COLOR
		chip.pixel_x = world.icon_size
		chip.pixel_y = world.icon_size - 3
		chip.mouse_opacity = 0

		var/max_chars = floor((width - 4) / CLASSIFIER_GLYPH_WIDTH)
		LAZYLISTINIT(src.glitch_masks)
		var/row_y = 4 + (row_count - 1) * CLASSIFIER_STACK_ROW_STEP
		for (var/row in readouts)
			var/word = fit_classifier_caption(readouts[row], max_chars)
			if (readouts[row] != src.readout_words?[row])
				src.glitch_masks[row] = classifier_roll_glitches(word, src.group.glitch_chance)
			chip.overlays += src.group.readout_glyphs(word, src.glitch_masks[row], row_y, width, src.readout_colors?[row])
			row_y -= CLASSIFIER_STACK_ROW_STEP
		src.readout_words = readouts

		var/new_image = !src.image
		if (new_image)
			src.image = new src.image_type
			src.image.loc = src.target
		src.image.icon_state = locked ? "locked" : "brackets"
		src.image.overlays = list(chip)
		if (new_image)
			src.group.add_image(src.image)
			// Only HUDs that can see this target subscribe their clients.
			for (var/client/viewer as anything in src.viewers)
				viewer.images += src.image

	proc/clear_image()
		if (!src.image)
			return
		for (var/client/viewer as anything in src.viewers)
			viewer.images -= src.image
		src.group.remove_image(src.image)
		qdel(src.image)
		src.image = null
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
		src.target = null
		src.group = null
		. = ..()

#undef CLASSIFIER_STACK_WIDE_WIDTH
#undef CLASSIFIER_STACK_ROW_STEP
#undef CLASSIFIER_STATIC_ROW_CACHE
