/datum/db_manager_menu/record_new
	VAR_PRIVATE/datum/db_record/record = null
	VAR_PRIVATE/list/database_ids = null

/datum/db_manager_menu/record_new/load(datum/db_record/record)
	src.record = record
	src.database_ids = list()

	var/list/datum/db_record/linked_records = src.parent.current_record_group.get_linked_records(src.record)
	var/leading_zero_count = length("[length(linked_records)]")
	var/text = "Please select a section of <b>[src.record.to_display_string()]</b> to create:"

	var/i = 1
	for (var/db_id as anything in linked_records)
		var/datum/db_record/db_record = linked_records[db_id]
		if (istype(db_record))
			continue

		src.database_ids += db_id
		text += "<br><b>\[[global.add_zero(i++, leading_zero_count)]\]</b> " + db_id

	text += "<br><br>Enter a section number to create, or 0 to return."
	src.parent.print_text(text)

/datum/db_manager_menu/record_new/unload()
	src.record = null

/datum/db_manager_menu/record_new/input_text(text)
	var/command = global.text2num_safe(src.parent.parse_string(text)[1])
	var/index_number = round(max(command, 0))
	if (index_number == 0)
		src.parent.previous_menu()
		return

	if (index_number > length(src.database_ids))
		src.parent.print_text("<b>Error:</b> Invalid choice.")
		return

	var/list/datum/db_record/linked_records = src.parent.current_record_group.get_linked_records(src.record)
	var/database_id = src.database_ids[index_number]
	var/datum/computer/file/db/db = src.parent.current_record_group.get_all_databases()[database_id]

	if (!istype(db))
		src.parent.print_text("<b>Error:</b> Database could not be accessed. ([db])")
		return

	var/datum/db_record/new_record = new db.record_type(src.record)
	new_record["id"] = src.record["id"]
	db.add_record(new_record)

	var/count = -1 // Take into account the new record.
	for (var/db_id as anything in linked_records)
		if (!istype(linked_records[db_id], /datum/db_record))
			count++

	if (count)
		src.parent.switch_menu_to("record_new", src.record)
	else
		src.parent.switch_menu_to("record_view", src.record)
