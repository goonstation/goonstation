/proc/map_editor_type_allowed(path)
	if (!ispath(path, /atom))
		return FALSE
	var/static/list/allowed = list()
	if (isnull(allowed[path]))
		allowed[path] = !IS_ABSTRACT(path) && map_editor_spawnable(path)
	return allowed[path]

/proc/map_editor_spawnable(path)
	if (ispath(path, /turf))
		return !map_editor_turf_error(path)
	if (!ispath(path, /obj) && !ispath(path, /mob))
		return FALSE
	// a lot of these qdel themselves in New()
	if (ispath(path, /obj/dmm_suite) || ispath(path, /obj/mapping_helper) || ispath(path, /obj/spawner) || ispath(path, /obj/landmark))
		return FALSE
	if (ispath(path, /obj/overlay) || ispath(path, /obj/particle) || ispath(path, /obj/effect) || \
		ispath(path, /obj/projectile) || ispath(path, /obj/machinery/power/apc))
		return FALSE
	return filter_admin_spawnable(path)

/// maps use abstract turfs like /turf/unsimulated/wall/auto. we still need to move them and put them back on undo.
/proc/map_editor_turf_error(path)
	var/static/list/editable = list()
	if (editable[path])
		return
	if (!ispath(path, /turf))
		return "[path] is not a turf"
	if (ispath(path, /turf/cordon))
		return "[path] is a map boundary"
	if (ispath(path, /turf/variableTurf) || ispath(path, /turf/dmm_suite) || ispath(path, /turf/map_gen))
		return "[path] is a map loader placeholder"
	if (!filter_admin_spawnable(path))
		return "Admin spawning is disabled for [path]"
	editable[path] = TRUE

/// the last stroke wins when we paint the same turf twice. otherwise just append to the preview
/datum/map_editor/proc/collect_batch()
	var/count = length(src.batch_strokes)
	if (count == 1)
		return src.batch_strokes[1]
	var/datum/map_edit/batch = length(src.batch_targets) ? src.pending : null
	var/list/before = batch?.selection_before
	var/list/after = batch?.selection_after
	for (var/index = batch ? count : 1, index <= count, index++)
		var/datum/map_edit/stroke = src.batch_strokes[index]
		if (stroke.selection_after)
			before ||= stroke.selection_before
			after = stroke.selection_after
		for (var/datum/map_change/change as anything in stroke.changes)
			LAGCHECK(LAG_LOW)
			if (QDELETED(src))
				return
			var/key = change.batch_key || change
			if (src.batch_targets[key])
				batch = null
			src.batch_targets[key] = change
	batch ||= new /datum/map_edit
	batch.label = "Batch of [count] strokes"
	batch.selection_before = before
	batch.selection_after = after
	for (var/index in length(batch.changes) + 1 to length(src.batch_targets))
		LAGCHECK(LAG_LOW)
		if (QDELETED(src))
			return
		var/key = src.batch_targets[index]
		batch.add(src.batch_targets[key])
	return batch

/// one entry in the undo stack
/datum/map_edit
	var/label
	var/list/changes = list()
	/// changes by turf for the preview, includes both ends of a move
	var/list/tiles = list()
	var/list/removals = list()
	var/list/moves
	var/list/mob_spawns
	var/deletions = 0
	var/list/summary = list()
	var/list/selection_before
	var/list/selection_after
	var/object_count = 0
	var/destructive = FALSE
	var/rezones = FALSE

	New(label)
		..()
		src.label = label

	proc/add(datum/map_change/change, description = change.description)
		change.description = description
		src.changes += change
		LAZYLISTADD(src.tiles[change.location], change)
		src.summary[description]++
		change.record(src)

	/// undoing a big object fill is also a bulk delete
	proc/only_removals(undo)
		if (undo)
			return src.object_count == length(src.changes) && !src.deletions && !length(src.moves)
		return src.deletions == length(src.changes)

	/// move the cable before we cover it up with a floor. undo runs backwards so we put moves last there
	proc/order_moves(undo)
		if (!length(src.moves) || length(src.moves) == length(src.changes))
			return
		var/static/list/move_types = typecacheof(/datum/map_change/move)
		var/list/rest = typecache_filter_list_reverse(src.changes, move_types)
		src.changes = undo ? rest + src.moves : src.moves + rest

	proc/subset(list/changes)
		var/datum/map_edit/part = new(src.label)
		part.destructive = src.destructive
		for (var/datum/map_change/change as anything in changes)
			part.add(change)
			LAGCHECK(LAG_LOW)
		return part

	proc/without(list/skipped)
		if (!length(skipped))
			return src
		var/datum/map_edit/remaining = src.subset(src.changes - skipped)
		remaining.selection_before = src.selection_before
		remaining.selection_after = src.selection_after
		return remaining

	proc/paint(turf/T, atom/path, direction)
		if (T.type == path && (!direction || direction == T.dir))
			return
		src.add(new /datum/map_change/terrain(T, path, direction), "Paint [path]")

	proc/assign_area(turf/T, area/zone)
		if (zone && zone != T.loc)
			src.add(new /datum/map_change/zone(T, zone), "Assign [zone.type]")

	proc/place(turf/T, datum/map_piece/brush, datum/map_change/object/replaces)
		// wingrille spawners delete themselves. track the two objects so undo leaves existing grilles alone
		if (brush.with_grille)
			var/obj/mesh/grille/steel/grille = locate() in T
			if (!grille || src.removals[grille.weakref])
				var/static/datum/map_piece/grille_brush = new /datum/map_piece(/obj/mesh/grille/steel)
				var/datum/map_change/object/base = src.place(T, grille_brush)
				base.batch_key = "[ref(T)]-grille"
			if (!replaces && (locate(brush.path) in T))
				return
		// each placement needs its own instance for undo, even when they share a brush
		var/datum/map_piece/piece = brush.template()
		piece.with_grille = FALSE
		var/datum/map_change/object/placement = new(T, piece, TRUE)
		placement.replaces = replaces
		if (brush.with_grille && !replaces)
			placement.batch_key = "[ref(T)]-[piece.path]"
		src.add(placement, "Add [piece.path]")
		return placement

	proc/remove(obj/O, datum/map_piece/piece, datum/map_piece/replacement)
		var/datum/map_change/object/removal = new(O.loc, piece, FALSE)
		src.add(removal, "Remove [piece.path]")
		if (replacement)
			src.place(O.loc, replacement, removal)

ABSTRACT_TYPE(/datum/map_change)
/datum/map_change
	var/turf/location
	var/datum/map_piece/piece
	var/description
	/// changes with the same key overwrite each other in review
	var/batch_key

	New(turf/T)
		..()
		src.location = T

	proc/record(datum/map_edit/edit)
		return

	proc/preview(datum/map_editor/editor, turf/T, undo)
		return

	proc/skip_undo(list/skipped)
		return FALSE

	proc/valid(undo, mob/user, list/approved, skip_confirmations = FALSE)
		if (!src.location || src.block_reason(undo, user))
			return FALSE
		if (skip_confirmations)
			return TRUE
		var/risk = src.warning(undo)
		return !risk || approved?[risk]

	/// anything here means we need to redo the edit
	proc/block_reason(undo, mob/user)
		return "Unsupported map edit"

	/// ask before doing things like deleting a crate with someone in it
	proc/warning(undo)
		return null

	proc/apply(datum/map_editor/editor, undo)
		return FALSE

/datum/map_change/mob_spawn
	var/path
	var/direction

	New(turf/T, path, direction)
		..(T)
		src.path = path
		src.direction = direction

	record(datum/map_edit/edit)
		LAZYLISTADD(edit.mob_spawns, src)

	preview(datum/map_editor/editor, turf/T, undo)
		editor.project(T, src.path, src.direction)

	block_reason(undo)
		if (undo || !ispath(src.path, /mob) || !map_editor_type_allowed(src.path))
			return "This mob cannot be spawned"

	warning(undo)
		if (src.location.density)
			return "Spawning a mob inside a solid turf."

	apply(datum/map_editor/editor, undo)
		var/mob/M = new src.path(src.location)
		if (QDELETED(M))
			return FALSE
		if (src.direction)
			M.set_dir(src.direction)
		return TRUE

/datum/map_change/terrain
	var/before
	var/before_dir
	var/after
	var/after_dir

	New(turf/T, atom/path, direction)
		..(T)
		src.batch_key = T
		src.before = T.type
		src.before_dir = T.dir
		src.after = path
		src.after_dir = direction || initial(path.dir)

	record(datum/map_edit/edit)
		if (ispath(src.after, /turf/space))
			edit.destructive = TRUE
		if (src.after == /turf/space)
			edit.deletions++

	preview(datum/map_editor/editor, turf/T, undo)
		editor.project(T, undo ? src.before : src.after, undo ? src.before_dir : src.after_dir)

	block_reason(undo)
		if (src.location.type != (undo ? src.after : src.before) || src.location.dir != (undo ? src.after_dir : src.before_dir))
			return "The turf changed since the edit was planned"
		return map_editor_turf_error(src.before) || map_editor_turf_error(src.after)

	warning(undo)
		var/turf/target = undo ? src.before : src.after
		if (initial(target.density) || ispath(target, /turf/space))
			for (var/mob/living/L in src.location)
				if (!isintangible(L))
					return ispath(target, /turf/space) ? "Removing the floor under a living mob." : "Placing a solid turf on a living mob."

	apply(datum/map_editor/editor, undo)
		var/path = undo ? src.before : src.after
		var/turf/T = src.location
		if (T.type != path)
			T = T.ReplaceWith(path, keep_old_material = FALSE, handle_air = TRUE, force = TRUE, defer_air = TRUE)
		if (!T)
			return FALSE
		T.set_dir(undo ? src.before_dir : src.after_dir)
		return TRUE

/datum/map_change/zone
	var/area/before
	var/area/after
	var/list/apc_names

	New(turf/T, area/zone)
		..(T)
		src.batch_key = "area \ref[T]"
		src.before = T.loc
		src.after = zone

	record(datum/map_edit/edit)
		edit.rezones = TRUE
		edit.destructive = TRUE

	preview(datum/map_editor/editor, turf/T, undo)
		editor.project(T, undo ? src.before.type : src.after.type)

	block_reason(undo)
		if (!src.before || !src.after || src.location.loc != (undo ? src.after : src.before))
			return "The area changed since the edit was planned"

	warning(undo)
		if (locate(/obj/machinery/power/apc) in src.location)
			return "Changing the area of a tile with an APC can disrupt power."

	apply(datum/map_editor/editor, undo)
		var/area/old = src.location.loc
		var/area/zone = undo ? src.before : src.after
		zone.contents += src.location
		if (!undo)
			src.apc_names = null
		for (var/obj/machinery/power/apc/apc in src.location)
			// some APCs are mapped to power a different room
			if (apc.areastring || apc.area != old || (undo && !(apc.weakref in src.apc_names)))
				continue
			if (!undo)
				src.apc_names ||= list()
				src.apc_names[get_weakref(apc)] = apc.name
			apc.area = zone
			apc.name = undo ? src.apc_names[apc.weakref] : "[zone.name] APC"
			if (old.area_apc == apc)
				old.area_apc = null
			zone.area_apc ||= apc
		// changing areas doesn't call set_loc() on any of the machinery here
		for (var/obj/machinery/machine in src.location)
			if (machine in old.machines)
				old.machines -= machine
				zone.machines |= machine
				if (istype(machine, /obj/machinery/light))
					old.remove_light(machine)
					zone.add_light(machine)
				machine.power_change()
		old.area_apc?.request_update()
		zone.area_apc?.request_update()
		return TRUE

/// undoing a delete gives us a new obj. older edits need to reference that one too
/datum/map_piece
	var/history_uses = 0
	var/atom/path
	var/direction
	var/pixel_x
	var/pixel_y
	var/state
	var/tint
	var/with_grille = FALSE
	var/datum/weakref/instance

	New(atom/path, direction)
		..()
		var/live = isobj(path)
		src.path = live ? path.type : path
		src.direction = live ? path.dir : (direction || initial(path.dir))
		src.pixel_x = live ? path.pixel_x : initial(path.pixel_x)
		src.pixel_y = live ? path.pixel_y : initial(path.pixel_y)

	proc/display_name()
		if (src.with_grille)
			return src.path == /obj/window/auto/reinforced ? "Reinforced window + grille" : "Window + grille"
		return initial(src.path.name)

	proc/display_state()
		return isnull(src.state) ? initial(src.path.icon_state) : src.state

	proc/facing()
		return src.direction || initial(src.path.dir)

	proc/matches(datum/map_piece/other)
		return src.path == other.path && src.with_grille == other.with_grille && src.facing() == other.facing() && \
			src.pixel_x == other.pixel_x && src.pixel_y == other.pixel_y && src.state == other.state && src.tint == other.tint

	proc/template() as /datum/map_piece
		var/datum/map_piece/copy = new(src.path, src.direction)
		copy.pixel_x = src.pixel_x
		copy.pixel_y = src.pixel_y
		copy.state = src.state
		copy.tint = src.tint
		copy.with_grille = src.with_grille
		return copy

	proc/read_prop(obj/O)
		src.direction = O.dir
		src.pixel_x = O.pixel_x
		src.pixel_y = O.pixel_y
		if (istype(O, /obj/machinery))
			return
		if (O.icon != get_initial_icon(O.type))
			src.state = null
		else if (O.icon_state != src.state)
			src.state = O.icon_state == initial(O.icon_state) ? null : O.icon_state
		src.tint = is_valid_color_string(O.color) ? O.color : null

	proc/check_prop(turf/T, mob/user, datum/map_piece/expected)
		var/obj/O = src.instance?.deref()
		if (!O || O.loc != T || (user && O.invisibility > user.see_invisible))
			return "[src.path] is no longer visible on this tile"
		if (O.dir != expected.direction || O.pixel_x != expected.pixel_x || O.pixel_y != expected.pixel_y)
			return "[src.path] changed facing or pixel offset"

	proc/prop_warning(removing)
		var/obj/O = src.instance.deref()
		for (var/mob/M in O.loc)
			if (M.buckled == O)
				return "Editing a seat with a buckled occupant."
		if (!length(O.contents))
			return
		if (length(get_all_mobs_in(O)))
			return removing ? "Removing a container with a mob inside. Undo cannot restore its contents." : "Moving an object with a mob inside."
		if (removing)
			return "Removing a loaded object. Undo cannot restore its contents."

	proc/apply_position(obj/O)
		if (O.dir != src.direction)
			var/old_direction = O.dir
			O.set_dir(src.direction)
			O.onVarChanged("dir", old_direction, O.dir)
			// windows go back to ini_dir when they move
			if (istype(O, /obj/window))
				var/obj/window/pane = O
				pane.align_window()
		O.pixel_x = src.pixel_x
		O.pixel_y = src.pixel_y

	proc/spawn_at(turf/T)
		var/obj/O = new src.path(T)
		if (QDELETED(O))
			return
		src.apply_position(O)
		O.initialize(TRUE)
		if (QDELETED(O))
			return
		if (!isnull(src.state))
			O.icon_state = src.state
		if (src.tint)
			O.color = src.tint
		return O

/datum/map_change/object
	var/adding
	var/datum/map_change/object/replaces
	/// where this edit left the obj. the same piece can show up in several edits
	var/datum/map_piece/expected

	New(turf/T, datum/map_piece/piece, adding)
		..(T)
		src.piece = piece
		src.adding = adding
		if (!adding)
			src.batch_key = piece.instance
			src.expected = new(piece.instance.deref())

	record(datum/map_edit/edit)
		edit.object_count++
		if (!src.adding)
			edit.removals[src.piece.instance] = TRUE
			edit.destructive = TRUE
			edit.deletions++

	preview(datum/map_editor/editor, turf/T, undo)
		if (src.adding != undo)
			editor.project_piece(T, src.piece)
		else if (!src.block_reason(undo, editor.user))
			editor.project_removal(src.piece.instance.deref())

	block_reason(undo, mob/user)
		if (!map_editor_type_allowed(src.piece.path))
			return "[src.piece.path] is protected"
		if (src.adding != undo)
			if (src.piece.instance?.deref())
				return "[src.piece.path] already exists"
			return
		return src.piece.check_prop(src.location, user, src.expected)

	skip_undo(list/skipped)
		if (!src.adding || !src.piece.check_prop(src.location, null, src.expected))
			return FALSE
		skipped += src
		// if someone picked up the replacement we don't want to respawn the original either
		if (src.replaces)
			skipped += src.replaces
		return TRUE

	warning(undo)
		if (src.adding == undo)
			return src.piece.prop_warning(removing = TRUE)

	apply(datum/map_editor/editor, undo)
		if (src.adding != undo)
			var/obj/O = src.piece.spawn_at(src.location)
			if (QDELETED(O))
				return FALSE
			src.expected = new(O)
			src.piece.instance = get_weakref(O)
			editor.pieces[src.piece.instance] = src.piece
		else
			var/obj/O = src.piece.instance.deref()
			src.piece.read_prop(O)
			editor.pieces -= src.piece.instance
			qdel(O)
		return TRUE

/// some objs start more than 32px off the tile. don't clamp that axis unless we're moving it
/proc/map_editor_offset(value, delta)
	return delta ? clamp(value + delta, -world.icon_size, world.icon_size) : value

/datum/map_change/move
	var/turf/destination
	var/datum/map_piece/before
	var/datum/map_piece/after

	New(datum/map_piece/piece, turf/destination, dx = 0, dy = 0, direction, operation)
		var/obj/O = piece.instance.deref()
		..(O.loc)
		src.piece = piece
		src.batch_key = piece.instance
		src.destination = destination
		src.before = new(O)
		src.after = new(O)
		if (operation)
			src.after.transform(operation)
		else
			src.after.pixel_x = map_editor_offset(O.pixel_x, dx)
			src.after.pixel_y = map_editor_offset(O.pixel_y, dy)
			src.after.direction = direction || O.dir

	record(datum/map_edit/edit)
		edit.object_count++
		LAZYLISTADD(edit.moves, src)
		if (src.destination != src.location)
			LAZYLISTADD(edit.tiles[src.destination], src)

	preview(datum/map_editor/editor, turf/T, undo)
		if (T == (undo ? src.location : src.destination))
			editor.project_piece(T, undo ? src.before : src.after, src.piece.instance.deref())

	proc/has_changes()
		return src.location != src.destination || !src.before.matches(src.after)

	block_reason(undo, mob/user)
		if (!src.destination)
			return "The destination no longer exists"
		if (!map_editor_type_allowed(src.piece.path))
			return "[src.piece.path] is protected"
		return src.piece.check_prop(undo ? src.destination : src.location, user, undo ? src.after : src.before)

	skip_undo(list/skipped)
		if (!src.piece.check_prop(src.destination, null, src.after))
			return FALSE
		skipped += src
		return TRUE

	warning(undo)
		return src.piece.prop_warning(removing = FALSE)

	apply(datum/map_editor/editor, undo)
		var/obj/O = src.piece.instance.deref()
		var/turf/target = undo ? src.location : src.destination
		if (O.loc != target)
			O.set_loc(target)
			if (editor.targeted == src.piece.instance && O.loc == target)
				editor.inspected = target
		var/datum/map_piece/position = undo ? src.before : src.after
		position.apply_position(O)
		if (O.loc != target)
			return FALSE
		editor.pieces[src.piece.instance] = src.piece
		return TRUE
