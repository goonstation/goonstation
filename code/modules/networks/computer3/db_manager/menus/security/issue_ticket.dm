/datum/db_manager_menu/issue_citation/ticket
	VAR_PRIVATE/target = null

/datum/db_manager_menu/issue_citation/ticket/load(target)
	src.target = target

	var/text = ""

	text += "<b>Issuing Ticket To:</b> "
	if (src.target)
		text += src.target

	text += "<br><b>General Record:</b>    "
	if (src.target)
		text += global.data_core.get_general_record(src.target) ? "On Record" : "NONE"

	if (!src.target)
		text += "<br><br>Input ticket recipient. Enter '0' to return."

	else
		text += "<br><br>Input reason. Enter '0' to re-select recipient."

	src.parent.print_text(text)

/datum/db_manager_menu/issue_citation/ticket/unload()
	src.target = null

/datum/db_manager_menu/issue_citation/ticket/input_text(text)
	var/datum/computer/file/db/ticket_db = global.data_core.get_db(DB::TICKETS)
	if (!istype(ticket_db))
		if (text == "0")
			src.parent.previous_menu()
		else
			src.parent.print_text("<b>Error:</b> Ticket database could not be accessed. ([ticket_db])")

		return

	if (!src.target)
		text = trimtext(strip_html(text))

		if (text == "0")
			src.parent.previous_menu()
			return

		src.parent.switch_menu_to("issue_ticket", text)

	else
		text = trimtext(strip_html(text))

		if (text == "0")
			src.parent.switch_menu_to("issue_ticket")
			return

		var/datum/db_record/citation/ticket/ticket = new(
			authority = "Nanotrasen Corporate Security",
			target = src.target,
			issuer = src.parent.authenticated,
			issuer_job = src.parent.account.assignment,
			reason = text,
		)
		ticket_db.add_record(ticket)

		src.parent.switch_record_group(src.record_group, "record_view", ticket)
