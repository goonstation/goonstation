/client/var/datum/map_editor/map_editor
/client/var/list/map_editor_brushes

/client/proc/toggle_map_editor()
	set name = "Map Editor"
	set desc = "Paint tiles and objects, edit properties and transform selections on the live map."
	SET_ADMIN_CAT(ADMIN_CAT_SELF)
	ADMIN_ONLY
	SHOW_VERB_DESC

	if (src.map_editor)
		src.map_editor.close()
		return
	if (tgui_admin_state.can_use_topic(null, src.mob) != UI_INTERACTIVE)
		return
	if (!config.allow_admin_spawning)
		boutput(src, SPAN_ALERT("Admin spawning is disabled."))
		return
	if (src.buildmode?.is_active)
		boutput(src, SPAN_ALERT("Exit Build Mode to use the Map Editor."))
		return
	src.map_editor = new
	src.map_editor.attach(src)
	src.map_editor.ui_interact(src.mob)

/datum/map_editor
	var/client/owner
	var/mob/user
	var/atom/movable/screen/map_editor/canvas
	var/active = FALSE
	var/busy = FALSE
	var/status = "Drag to paint. Right-click a tile to inspect it."
	var/tool = "Add"
	var/held_key
	var/pick_id = 0
	var/static/list/paint_tools = list("Add", "Fill", "Line", "Replace", "Flood")
	var/static/list/tools = list("Add" = "1", "Fill" = "2", "Grab" = "3", "Move" = "4", \
		"Pick" = "S", "Delete" = "D", "Replace" = "R", "Line" = null, "Flood" = null)
	var/datum/map_piece/brush = new /datum/map_piece(/turf/simulated/floor)
	var/list/variants
	var/list/recent = list()
	var/list/brush_slots = list()
	var/area/brush_area
	var/list/layers = list("Areas" = FALSE, "Turfs" = TRUE, "Objects" = TRUE, "Mobs" = TRUE)
	var/borders = FALSE
	var/review = FALSE
	var/skip_confirmations = FALSE

	/// don't Cut() this, undo and redo can still be using it
	var/list/selection = list()
	var/datum/map_stamp/clipboard
	var/turf/inspected
	var/datum/weakref/targeted
	var/target_from_click = FALSE
	var/list/stack = list()
	var/list/pieces = list()
	var/datum/map_edit/pending
	var/list/batch_strokes = list()
	var/list/batch_targets = list()
	var/confirming = FALSE
	var/pending_replay
	var/review_id = 0
	var/list/review_warnings
	var/turf/blocked_tile
	var/list/undo_stack = list()
	var/list/redo_stack = list()
	var/const/history_size = 25
	var/const/max_tiles = 400
	var/const/max_fill_tiles = 4096
	var/const/max_objects = 100
	var/const/max_mobs = 12
	var/const/review_threshold = 64

	New()
		..()
		for (var/tool in src.tools)
			if (src.tools[tool])
				src.shortcuts[src.tools[tool]] = tool

/datum/map_editor/proc/attach(client/owner)
	src.owner = owner
	src.user = owner.mob
	owner.map_editor_stamps ||= src.stamps
	src.stamps = owner.map_editor_stamps
	src.default_brushes()
	owner.map_editor_brushes ||= src.brush_slots
	src.brush_slots = owner.map_editor_brushes
	src.remember_brush()
	src.canvas = new
	src.canvas.editor = src
	src.create_toolbar()
	RegisterSignal(src.user, COMSIG_MOB_LOGOUT, PROC_REF(close))

/datum/map_editor/proc/authorized()
	return src.owner && src.owner.map_editor == src && src.user?.client == src.owner && \
		config.allow_admin_spawning && tgui_admin_state.can_use_topic(src, src.user) == UI_INTERACTIVE

/datum/map_editor/proc/close()
	tgui_process.close_uis(src)
	if (!QDELETED(src))
		qdel(src)

/datum/map_editor/disposing()
	if (!(src.owner in global.clients))
		src.owner = null
	src.pause()
	if (src.owner?.map_editor == src)
		src.undock_panel()
		src.owner.map_editor = null
	src.canvas?.editor = null
	qdel(src.canvas)
	QDEL_LIST(src.buttons)
	QDEL_LIST(src.context_buttons)
	qdel(src.hint_display)
	qdel(src.grid)
	src.canvas = null
	src.owner = null
	src.user = null
	src.pieces = null
	src.undo_stack = null
	src.redo_stack = null
	src.clipboard = null
	..()

/datum/map_editor/proc/current_tool()
	return src.shortcuts[src.held_key] || src.tool

/datum/map_editor/proc/select_tool(tool)
	if (tool == "Paste" ? !src.clipboard : !(tool in src.tools))
		return
	src.cancel_drag(clear_corner = TRUE)
	src.held_key = null
	src.tool = tool
	src.flood_preview = null
	src.variants = null
	if (!src.targeted || !(tool in list("Move", "Pick", "Delete", "Replace")))
		src.dismiss_inspection()
	src.status = null

/datum/map_editor/proc/set_brush(atom/path, direction, area/zone, atom/sample, datum/map_piece/preset)
	if (!map_editor_type_allowed(path) && !zone)
		src.status = "This type cannot be used as a brush."
		return
	if (sample)
		src.pick_id++
	if (isobj(sample))
		src.brush = src.sample_piece(sample)
	else if (preset)
		src.brush = preset.template()
	else
		src.brush = new(path, sample ? sample.dir : direction)
	src.variants = null
	src.brush_area = zone
	var/layer = src.brush.layer()
	if (!src.layers[layer])
		src.toggle_layer(layer)
	if (!zone)
		src.remember_brush()
	if (!(src.tool in src.paint_tools))
		src.select_tool("Add")
	src.status = "Selected [zone ? zone.name : path]."
	src.dismiss_inspection()

/datum/map_editor/proc/default_brushes()
	var/static/list/default_slots = list(/turf/simulated/floor, /turf/space, /turf/simulated/floor/plating, \
		/turf/simulated/wall/auto/supernorn, /turf/simulated/wall/auto/reinforced/supernorn, /obj/window/auto, /obj/table, /obj/stool)
	for (var/path in default_slots + list(/obj/window/auto/reinforced, /obj/storage/crate, /obj/storage/closet, /obj/machinery/door/airlock, /obj/machinery/light))
		if (!map_editor_type_allowed(path))
			continue
		var/datum/map_piece/preset = new(path)
		preset.with_grille = ispath(path, /obj/window/auto)
		src.palette[path] = preset
		if (path in default_slots)
			src.brush_slots += preset

/datum/map_editor/proc/brush_slot(index, save)
	if (index < 1 || index > length(src.brush_slots))
		return
	if (save)
		if (src.brush_area)
			src.status = "Pick an object, turf or mob to save a brush."
			return
		src.brush_slots[index] = src.brush.template()
		src.status = "Saved [src.brush.path] to Alt+[index]."
	else
		var/datum/map_piece/preset = src.brush_slots[index]
		src.set_brush(preset.path, preset = preset)

/datum/map_editor/proc/remember_brush()
	var/const/recent_limit = 8
	src.recent -= src.brush.path
	src.recent.Insert(1, src.brush.path)
	src.recent[src.brush.path] = src.brush
	if (length(src.recent) > recent_limit)
		src.recent.Cut(recent_limit + 1)

/datum/map_editor/proc/save_brush_settings(status)
	src.status = status
	if (src.brush.path in src.palette)
		src.palette[src.brush.path] = src.brush

/datum/map_editor/proc/swap_brush()
	var/index = src.brush_area ? 1 : 2
	if (length(src.recent) < index)
		src.status = "Choose a second brush to swap between them."
		return
	var/path = src.recent[index]
	src.set_brush(path, preset = src.recent[path])

/// we may still need the original for undo
/datum/map_editor/proc/sample_piece(obj/O)
	var/datum/map_piece/placed = src.pieces[O.weakref]
	var/datum/map_piece/sample = placed ? placed.template() : new /datum/map_piece(O.type)
	sample.read_prop(O)
	return sample

/datum/map_editor/proc/get_piece(obj/O)
	var/datum/weakref/key = get_weakref(O)
	var/datum/map_piece/piece = src.pieces[key]
	if (!piece)
		piece = new(O.type, O.dir)
		piece.instance = key
	return piece

/datum/map_editor/proc/cancel_current()
	if (src.anchor || src.corner)
		src.cancel_drag(clear_corner = TRUE)
		src.status = "Stroke cancelled."
	else if (src.pending)
		src.clear_review()
		if (src.inspected)
			src.inspect_tile(src.inspected)
		src.status = "Edit cancelled."
	else if (src.inspected || src.variants)
		src.dismiss_inspection()
		src.variants = null
		src.status = null
	else if (src.tool == "Paste")
		src.select_tool("Grab")
	else
		src.cancel()

/datum/map_editor/proc/cancel(keep_selection = FALSE)
	src.cancel_drag(clear_corner = TRUE)
	src.clear_review()
	src.cursor?.loc = null
	src.variants = null
	if (!keep_selection)
		src.selection = list()
		src.mask_enabled = FALSE
		if (src.tool == "Paste")
			src.tool = "Grab"
	src.flood_preview = null
	src.dismiss_inspection()
	src.status = null
	src.refresh_marks()

/datum/map_editor/proc/clear_review()
	src.pending = null
	src.clear_review_blocks()
	src.stamp_review_origin = null
	src.batch_strokes.Cut()
	src.batch_targets.Cut()
	src.confirming = FALSE
	src.pending_replay = null
	src.review_warnings = null
	src.blocked_tile = null

/datum/map_editor/proc/review_locked()
	return src.pending && !length(src.batch_strokes)

/// don't let a second click change the selection halfway through a lagcheck
/datum/map_editor/proc/start_edit(datum/callback/work)
	if (src.busy)
		return
	src.busy = TRUE
	SPAWN(0)
		try
			if (src.active && src.authorized())
				work.Invoke()
		catch (var/exception/error)
			src.cancel_drag()
			src.status = "Edit interrupted. Check the map."
			logTheThing(LOG_DEBUG, src.user, "Map editor stopped at [error.file]:[error.line] [error.name]")
		src.busy = FALSE
		if (src.active && src.authorized())
			src.refresh()

/datum/map_editor/proc/submit(datum/map_edit/edit)
	if (!edit || src.review_locked() || !src.active || !src.authorized())
		return
	if (!length(edit.changes))
		src.status = "Nothing to change on the enabled layers."
		return
	if (src.review)
		src.batch_strokes += edit
		src.review_batch()
		return
	var/review_first = edit.rezones || edit.mob_spawns || length(edit.changes) > src.review_threshold
	src.run_edit(edit, review_first = review_first && !src.skip_confirmations)

/datum/map_editor/proc/review_batch()
	if (length(src.batch_strokes))
		var/datum/map_edit/batch = src.collect_batch()
		if (!QDELETED(src))
			src.check_targets(batch, review_first = TRUE)
	else
		src.clear_review()
		src.status = "Batch cleared."
	if (src.inspected)
		src.inspect_tile(src.inspected)

/datum/map_editor/proc/history(replay)
	if (src.pending)
		if (replay == "Undo" && length(src.batch_strokes))
			list_pop(src.batch_strokes)
			src.batch_targets.Cut()
			src.review_batch()
		return
	var/list/history = replay == "Undo" ? src.undo_stack : src.redo_stack
	if (length(history))
		src.run_edit(history[length(history)], replay)

/// Button.Confirm doesn't do us much good if they're using the hotkey
/datum/map_editor/proc/apply_review(expected_id)
	if (!src.pending || (!isnull(expected_id) && expected_id != src.review_id))
		return
	if (isnull(expected_id) && length(src.review_warnings) && !src.confirming)
		src.confirming = TRUE
		src.status = "Press Y again to accept the warnings."
		return
	src.run_edit(src.pending, src.pending_replay, src.review_warnings)

/datum/map_editor/proc/toggle_confirmations()
	src.skip_confirmations = !src.skip_confirmations
	if (src.pending)
		src.check_targets(src.pending, src.pending_replay, review_first = TRUE)

/datum/map_editor/proc/size_warnings(datum/map_edit/edit, list/warnings)
	if (length(edit.tiles) > src.max_tiles)
		warnings["Affected tiles (limit [src.max_tiles])"] = length(edit.tiles)
	if (edit.object_count > src.max_objects)
		warnings["Object changes (limit [src.max_objects])"] = edit.object_count
	if (length(edit.mob_spawns) > src.max_mobs)
		warnings["Mobs (limit [src.max_mobs])"] = length(edit.mob_spawns)

/datum/map_editor/proc/check_targets(datum/map_edit/edit, replay, list/approved, review_first = FALSE)
	var/undo = replay == "Undo"
	var/list/warnings = list()
	var/list/skipped = list()
	var/turf/first
	var/failure
	for (var/datum/map_change/change as anything in edit.changes)
		LAGCHECK(LAG_LOW)
		if (QDELETED(src))
			return FALSE
		if (!change.location)
			src.clear_review()
			src.status = "The target tile no longer exists."
			return FALSE
		failure = change.block_reason(undo, src.user)
		if (failure && undo && change.skip_undo(skipped))
			failure = null
			continue
		if (!failure && src.skip_confirmations)
			continue
		var/risk = failure || change.warning(undo)
		if (!risk)
			continue
		if (!first || failure)
			first = change.location
			if (undo && istype(change, /datum/map_change/move))
				var/datum/map_change/move/move = change
				first = move.destination || first
		if (failure)
			break
		warnings[risk]++

	var/datum/map_edit/ready = edit.without(skipped)
	if (QDELETED(src))
		return FALSE
	if (!src.skip_confirmations)
		src.size_warnings(ready, warnings)
	// did someone climb in the locker since we asked?
	for (var/risk in warnings)
		if (warnings[risk] > approved?[risk])
			review_first = TRUE
			break
	if (!failure && !review_first)
		return ready

	src.clear_review_blocks()
	src.pending = ready
	src.pending_replay = replay
	src.blocked_tile = first
	src.review_id++
	src.confirming = FALSE
	src.review_warnings = failure ? null : warnings
	if (failure)
		src.status = "[failure] ([first.x], [first.y], [first.z])."
	else if (first)
		src.status = "First warning at [first.x], [first.y], [first.z]. Press F to locate."
	else if (length(warnings))
		src.status = "Check the warnings before applying."
	else if (length(src.batch_strokes))
		src.status = "Keep editing or press Y to apply the batch."
	else
		src.status = "Review the highlighted changes before applying."
	return FALSE

/datum/map_editor/proc/run_edit(datum/map_edit/edit, replay, list/approved, review_first = FALSE)
	if (!src.active || !src.authorized() || !edit || (src.pending && src.pending != edit))
		return
	src.cancel_drag(clear_corner = TRUE)
	var/datum/map_edit/ready = src.check_targets(edit, replay, approved, review_first)
	if (!ready || !src.active || !src.authorized())
		return
	src.clear_review()
	var/undo = replay == "Undo"
	var/label = replay ? "[replay] [edit.label]" : edit.label
	var/override_log = src.skip_confirmations ? " Confirmations off." : ""
	if (length(approved))
		override_log = " Override [json_encode(approved)]."
	var/total = length(ready.changes)
	if (total > src.review_threshold)
		var/datum/tgui/ui = tgui_process.get_open_ui(src.user, src)
		ui?.send_update(list("busy" = TRUE))
	ready.order_moves(undo)
	if (total)
		var/datum/map_change/first = ready.changes[1]
		var/datum/map_change/last = ready.changes[total]
		logTheThing(LOG_ADMIN, src.user, \
			"Map Editor [label] at [log_loc(first.location)] through [log_loc(last.location)] ([total] changes).[override_log] [json_encode(ready.summary)]")

	var/list/skipped = list()
	var/completed = 0
	var/next_update = TIME
	try
		for (var/index in 1 to total)
			LAGCHECK(LAG_LOW)
			var/datum/map_change/change = ready.changes[undo ? total + 1 - index : index]
			if (change in skipped)
				continue
			// ReplaceWith returns null and queues the space turf for later if atmos is busy
			if (air_master?.is_busy && istype(change, /datum/map_change/terrain))
				UNTIL(!air_master?.is_busy || !src.active, 0)
			if (!src.active || !src.authorized())
				break
			if (total > src.max_tiles && src.hint_display && TIME >= next_update)
				src.set_hint("[label] - [completed] / [total] changes")
				next_update = TIME + 0.25 SECONDS
			if (!change.valid(undo, src.user, approved, src.skip_confirmations))
				// they can still pick the obj up during a lagcheck
				if (undo && change.skip_undo(skipped))
					continue
				break
			if (!change.apply(src, undo))
				break
			if (!replay && change.piece)
				change.piece.history_uses++
			completed++
	catch (var/exception/error)
		logTheThing(LOG_DEBUG, src.user, "Map editor stopped at [error.file]:[error.line] [error.name]")
	ready = ready.without(skipped)
	if (QDELETED(src))
		return
	total = length(ready.changes)
	var/datum/map_edit/original = undo ? src.undo_stack[length(src.undo_stack)] : edit
	var/skipped_count = length(original.changes) - total
	if (!total)
		src.status = "[label] - Nothing left to undo."
	else if (completed == total)
		src.status = "[label] - [completed] change[s_es(completed)]."
		if (ready.selection_after)
			src.selection = undo ? ready.selection_before : ready.selection_after
	else
		src.status = "Stopped after [completed] of [total] changes. Check the map."
	if (skipped_count)
		src.status += " Skipped [skipped_count]."
	if (completed != total || skipped_count)
		logTheThing(LOG_ADMIN, src.user, "Map Editor [src.status]")
	src.record_history(ready, completed, replay)
	if (QDELETED(src))
		return
	src.update_layers()
	src.flood_preview = null
	if (src.inspected)
		src.inspect_tile(src.inspected)

/datum/map_editor/proc/forget_edit(datum/map_edit/edit, datum/map_edit/keep)
	if (!edit.object_count)
		return
	for (var/datum/map_change/change as anything in edit.changes)
		LAGCHECK(LAG_LOW)
		if (QDELETED(src))
			return
		var/datum/map_piece/piece = change.piece
		if (!piece || (keep && (change in keep.tiles[change.location])))
			continue
		piece.history_uses--
		if (!piece.history_uses)
			src.pieces -= piece.instance

/datum/map_editor/proc/record_history(datum/map_edit/edit, completed, replay)
	var/total = length(edit.changes)
	if ((!completed && total) || QDELETED(src))
		return
	var/undo = replay == "Undo"
	var/list/source = undo ? src.undo_stack : src.redo_stack
	var/list/destination = undo ? src.redo_stack : src.undo_stack
	if (replay)
		var/datum/map_edit/original = list_pop(source)
		if (original != edit)
			src.forget_edit(original, edit)
	else
		for (var/datum/map_edit/undone as anything in source)
			src.forget_edit(undone)
		source.Cut()

	// undo works backwards so what's left is at the start
	if (completed < total)
		var/split = undo ? total - completed + 1 : completed + 1
		var/list/first = edit.changes.Copy(1, split)
		var/list/last = replay ? edit.changes.Copy(split) : null
		if (replay)
			source += edit.subset(undo ? first : last)
		edit = edit.subset(undo ? last : first)
	// someone could be playing the mob at this point
	edit = edit.without(edit.mob_spawns)
	if (!length(edit.changes))
		return
	destination += edit
	if (length(destination) > src.history_size)
		src.forget_edit(destination[1])
		destination.Cut(1, 2)
