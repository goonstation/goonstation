#define WAYBILL_NOTE_LENGTH 18

/datum/component/visual_classifier/cargo
	parent_type = /datum/component/visual_classifier/shared
	display_name = "WAYBILL#"
	boot_state = "waybill"
	hud_type = /datum/hud/visual_classifier/shared/hover
	label_group_type = /datum/classifier_label_group/cargo
	control_types = list(
		/datum/targetable/classifier/power/cargo,
		/datum/targetable/classifier/cargo_appraise,
		/datum/targetable/classifier/cargo_set_label,
		/datum/targetable/classifier/cargo_apply_label,
		/datum/targetable/classifier/cargo_toggle_labels,
	)
	var/custom_note
	var/always_show_labels = FALSE
	var/tmp/appraisal_request = 0

	start_scanning(mob/living/user)
		. = ..()
		var/datum/hud/visual_classifier/shared/hover/hud = src.classifier_hud
		if (hud)
			hud.always_show_labels = src.always_show_labels

	proc/toggle_labels()
		src.always_show_labels = !src.always_show_labels
		var/datum/hud/visual_classifier/shared/hover/hud = src.classifier_hud
		hud?.set_always_show_labels(src.always_show_labels)
		src.update_controls()
		var/message = src.always_show_labels ? "WAYBILL# labels will always show." : "WAYBILL# labels will expand on hover."
		boutput(src.wearer, SPAN_NOTICE(message))

	scan_view(category)
		return src.indexed_view(global.classifier_registry.cargo_index)

	can_read(atom/movable/target)
		return (istype(target, /obj/storage/crate) || istype(target, /obj/storage/secure/crate)) && src.can_mark(target, TRUE)

	wants_label(atom/movable/target)
		var/datum/classifier_marker/shared/cargo/label = src.shared_labels.labels[target]
		return target.delivery_destination || label?.has_saved_data()

	reset_display()
		src.end_focus()
		. = ..()

	proc/set_label_text(note)
		var/static/regex/line_breaks = regex(@"[\r\n\t]", "g")
		src.custom_note = trimtext(copytext_char(line_breaks.Replace(note, " "), 1, WAYBILL_NOTE_LENGTH + 1)) || ""
		src.clear_boot()
		src.update_controls()
		if (src.custom_note)
			boutput(src.wearer, SPAN_NOTICE("Label saved. Use Apply Label to stamp it on crates."))
		else
			boutput(src.wearer, SPAN_NOTICE("Blank label saved. Use Apply Label to erase notes from crates."))

	proc/can_target_crate(atom/target, list/visible_atoms)
		if (ismovable(target) && src.can_read(target) && (target in visible_atoms))
			return TRUE
		boutput(src.wearer, SPAN_ALERT("Aim at a visible crate."))
		return FALSE

	focus_on(atom/target)
		if (!src.can_scan() || src.focused_target == target)
			return
		var/list/visible_atoms = src.scan_view()
		if (!src.can_target_crate(target, visible_atoms))
			return

		var/obj/storage/crate = target
		src.end_focus()
		var/request = ++src.appraisal_request
		var/generation = src.scan_generation
		var/destination = crate.delivery_destination
		var/started_at = world.time
		var/estimate
		var/list/shortfalls
		if (findtext(destination, "REQ-"))
			shortfalls = list()
			estimate = src.appraise_requisition(crate, shortfalls)
		else
			estimate = round(shippingmarket.appraise_value(crate.contents, sell = FALSE), 0.01)

		if (QDELETED(src) || request != src.appraisal_request || generation != src.scan_generation || !src.can_scan())
			return
		if (QDELETED(crate) || crate.delivery_destination != destination)
			return
		if (started_at != world.time)
			visible_atoms = src.scan_view()
			if (!src.can_target_crate(crate, visible_atoms))
				return

		var/datum/classifier_marker/shared/cargo/label = src.shared_labels.label_for(crate)
		src.clear_boot()
		src.focused_target = crate
		LAZYLISTINIT(label.estimates)
		label.estimates[src] = istext(estimate) ? list("route" = destination, "readout" = estimate) : estimate
		if (length(shortfalls))
			boutput(src.wearer, SPAN_NOTICE("Requisition still needs [html_encode(jointext(shortfalls, ", "))]."))
		src.update_controls()
		var/datum/hud/visual_classifier/shared/hover/hud = src.classifier_hud
		hud.pin_label(label)
		src.refresh_callouts(visible_atoms)

	proc/appraise_requisition(obj/storage/crate, list/shortfalls)
		var/datum/req_contract/contract = src.find_requisition(crate)
		if (!contract)
			return crate.delivery_destination == "REQ-THIRDPARTY" ? "REQ SHEET NEEDED" : "REQ INACTIVE"

		// The evaluator tallies on each entry and can yield while a shipment is being processed.
		var/list/entries = list()
		for (var/datum/rc_entry/entry as anything in contract.rc_entries)
			var/datum/rc_entry/preview_entry = new entry.type
			copy_datum_vars(entry, preview_entry)
			preview_entry.rollcount = 0
			entries += preview_entry

		contract.requisify(crate, only_evaluate = TRUE, entries = entries, shortfalls = shortfalls)
		QDEL_LIST(entries)
		if (QDELETED(crate) || QDELETED(contract) || src.find_requisition(crate) != contract)
			shortfalls.Cut()
			return "REQ INACTIVE"
		if (length(shortfalls) == 1)
			return "REQ SHORT [shortfalls[1]]"
		if (length(shortfalls) > 1)
			return "REQ SHORT ([length(shortfalls)])"
		return "REQ READY [contract.payout][CREDIT_SIGN]"

	proc/find_requisition(obj/storage/crate)
		var/destination = crate.delivery_destination
		if (destination == "REQ-THIRDPARTY" && length(shippingmarket.special_orders))
			for (var/datum/req_contract/special/contract in shippingmarket.special_orders)
				if (contract.req_sheet in crate.contents)
					return contract
			return null
		for (var/datum/req_contract/contract in shippingmarket.req_contracts)
			if (contract.req_code == destination)
				return contract

	proc/apply_label(atom/target)
		if (isnull(src.custom_note) || !src.can_scan())
			return
		var/list/visible_atoms = src.scan_view()
		if (!src.can_target_crate(target, visible_atoms))
			return
		var/datum/classifier_marker/shared/cargo/label = src.shared_labels.labels[target]
		if (!label && !src.custom_note)
			return
		label ||= src.shared_labels.label_for(target)
		src.clear_boot()
		label.note = src.custom_note || null
		label.update_image()
		label.release_if_unused()
		src.refresh_callouts(visible_atoms)

	end_focus()
		if (!src.focused_target)
			return
		var/datum/classifier_marker/shared/cargo/label = src.shared_labels.labels[src.focused_target]
		var/datum/hud/visual_classifier/shared/hover/hud = src.classifier_hud
		hud.pin_label(null)
		src.focused_target = null
		label.estimates -= src
		label.update_image()
		label.release_if_unused()
		src.update_controls()

/datum/targetable/classifier/power/cargo
	icon_state = "waybill_survey"
	standby_icon_state = "waybill_standby"

/datum/targetable/classifier/cargo_appraise
	name = "Appraise"
	desc = "Click a visible crate to appraise its contents. Click Appraise again to release the lock."
	icon_state = "appraise"
	targeted = TRUE
	target_anything = TRUE
	check_range = FALSE

	refresh_state()
		var/datum/component/visual_classifier/cargo/scanner = src.scanner
		src.targeted = scanner.enabled && !scanner.focused_target
		src.icon_state = scanner.focused_target ? "appraise_locked" : "appraise"

	cast(atom/target)
		. = ..()
		var/datum/component/visual_classifier/cargo/scanner = src.scanner
		if (!scanner.enabled)
			boutput(src.holder.owner, SPAN_ALERT("WAYBILL# is on standby."))
		else if (scanner.focused_target)
			scanner.end_focus()
		else
			scanner.focus_on(target)

/datum/targetable/classifier/cargo_set_label
	name = "Set Label"
	desc = "Write the note to stamp on crates. Save a blank label to erase notes."
	icon_state = "set_label"
	var/tmp/editing_label = FALSE

	cast()
		. = ..()
		if (src.editing_label)
			return
		var/datum/component/visual_classifier/cargo/scanner = src.scanner
		if (!scanner.enabled)
			boutput(src.holder.owner, SPAN_ALERT("WAYBILL# is on standby."))
			return

		src.editing_label = TRUE
		scanner.cancel_targeting()
		var/mob/user = src.holder.owner
		var/generation = scanner.scan_generation
		var/note = tgui_input_text(user, "Enter a note to stamp on crates. Save it blank to erase notes.", "WAYBILL# Set Label", scanner.custom_note, max_length = WAYBILL_NOTE_LENGTH, allowEmpty = TRUE)
		if (QDELETED(src))
			return
		src.editing_label = FALSE
		if (istext(note) && generation == scanner.scan_generation && src.castcheck() && scanner.can_scan())
			scanner.set_label_text(note)

/datum/targetable/classifier/cargo_apply_label
	name = "Apply Label"
	desc = "Stamp the saved label on visible crates. A blank label erases the crate's note. Click Apply Label again to stop."
	icon_state = "apply_label"
	targeted = TRUE
	target_anything = TRUE
	check_range = FALSE
	ignore_sticky_cooldown = TRUE

	refresh_state()
		var/datum/component/visual_classifier/cargo/scanner = src.scanner
		src.targeted = scanner.enabled && !isnull(scanner.custom_note)
		src.sticky = src.targeted

	cast(atom/target)
		. = ..()
		var/datum/component/visual_classifier/cargo/scanner = src.scanner
		if (!scanner.enabled)
			boutput(src.holder.owner, SPAN_ALERT("WAYBILL# is on standby."))
		else if (isnull(scanner.custom_note))
			boutput(src.holder.owner, SPAN_NOTICE("Use Set Label to write a note or save a blank label."))
		else
			scanner.apply_label(target)

/datum/targetable/classifier/cargo_toggle_labels
	name = "Toggle Labels"
	desc = "Switch between full crate labels and barcodes that expand on hover."
	icon_state = "labels_auto_hide"

	refresh_state()
		var/datum/component/visual_classifier/cargo/scanner = src.scanner
		src.icon_state = scanner.always_show_labels ? "labels_always_show" : "labels_auto_hide"

	cast()
		. = ..()
		var/datum/component/visual_classifier/cargo/scanner = src.scanner
		scanner.toggle_labels()

/datum/classifier_label_group/cargo
	label_type = /datum/classifier_marker/shared/cargo

/datum/classifier_marker/shared/cargo
	image_type = /image/classifier_frame/waybill
	panel_icon = 'icons/effects/classifier_waybill_callout.dmi'
	hover_hint_state = "hover_hint"
	readout_colors = list("route" = "#ffe338", "note" = "#fff3d3", "estimate" = "#4affe7")
	var/list/estimates
	var/note
	var/displayed_route
	var/displayed_note
	var/displayed_estimate

	has_saved_data()
		return src.note || length(src.estimates)

	update_image()
		if (!length(src.viewers))
			return
		var/route = src.target.delivery_destination
		var/estimate
		if (length(src.estimates))
			var/datum/component/visual_classifier/cargo/latest = src.estimates[length(src.estimates)]
			estimate = src.estimates[latest]
			if (islist(estimate))
				var/list/requisition = estimate
				estimate = requisition["route"] == route ? requisition["readout"] : "REQ TAG CHANGED"
		if (!route && !src.note && isnull(estimate))
			src.clear_image()
			return
		if (src.image && src.displayed_route == route && src.displayed_note == src.note && src.displayed_estimate == estimate)
			return

		src.displayed_route = route
		src.displayed_note = src.note
		src.displayed_estimate = estimate
		var/list/readouts = list()
		if (route)
			readouts["route"] = route
		if (src.note)
			readouts["note"] = src.note
		if (!isnull(estimate))
			readouts["estimate"] = isnum(estimate) ? "EST [estimate][CREDIT_SIGN]" : estimate
		src.show_readouts(readouts, !isnull(estimate))

	disposing()
		for (var/datum/component/visual_classifier/cargo/scanner as anything in src.estimates)
			scanner.focused_target = null
			var/datum/hud/visual_classifier/shared/hover/hud = scanner.classifier_hud
			hud.pin_label(null)
			scanner.update_controls()
		src.estimates = null
		. = ..()

/image/classifier_frame/waybill
	icon = 'icons/effects/classifier_waybill_brackets.dmi'

#undef WAYBILL_NOTE_LENGTH
