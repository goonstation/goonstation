/datum/computer/file/db
	name = "database"
	extension = "DB"
	size = 10

	/**
	 *	A list of records index by their keys and values. Used for quick lookups. \
	 *	Type structure: `/alist<key, /alist<value, /list/datum/db_record>>`
	 */
	var/tmp/alist/indices = null

	/// The key names to track in the `indices` lookup.
	var/tmp/index_keys = null
	/// The record type that this database can store.
	var/tmp/record_type = /datum/db_record
	/// A list of all records contained within this database.
	var/tmp/list/datum/db_record/records = null

/datum/computer/file/db/New()
	. = ..()
	src.records = list()
	src.indices = alist()

	if (!length(src.index_keys))
		return

	for (var/key as anything in src.index_keys)
		src.indices[key] = alist()

	src.index_keys = null

/datum/computer/file/db/disposing()
	for (var/datum/db_record/record as anything in src.records)
		record.delete()

	src.records = null
	src.indices = null
	. = ..()

/datum/computer/file/db/copy_file()
	var/datum/computer/file/db/copy = ..()

	for (var/datum/db_record/record as anything in src.records)
		copy.add_record(record.copy())

	return copy

/// Whether this database contains the specified record.
/datum/computer/file/db/proc/has_record(datum/db_record/record)
	return (record?.get_db() == src)

/// Find all records within this database that match the specified key-value pair.
/datum/computer/file/db/proc/find_records(key, value)
	RETURN_TYPE(/list/datum/db_record)

	if (src.indices[key])
		return src.indices[key][value] || list()

	. = list()
	for (var/datum/db_record/record as anything in src.records)
		if (record[key] == value)
			. += record

/// A regex-supported, multi-key variant of `find_records`.
/datum/computer/file/db/proc/adv_find_records(list/keys, regex/value_regex)
	RETURN_TYPE(/list/datum/db_record)
	. = list()

	for (var/datum/db_record/record as anything in src.records)
		for (var/key as anything in keys)
			var/value = record[key]
			if (matchtext(value, value_regex))
				. += record
				break

/// Find the first record within this database that matches the specified key-value pair.
/datum/computer/file/db/proc/find_record(key, value)
	RETURN_TYPE(/datum/db_record)

	if (src.indices[key])
		return src.indices[key][value]?[1]

	for (var/datum/db_record/record as anything in src.records)
		if (record[key] == value)
			return record

/// Delete the specified record from this database.
/datum/computer/file/db/proc/delete_record(datum/db_record/record)
	for (var/key as anything in src.indices)
		if (!record.has_field(key))
			continue

		var/value = record[key]
		var/list/datum/db_record/indexed_records = src.indices[key][value]
		indexed_records -= record
		if (!length(indexed_records))
			src.indices[key] -= value

	src.records -= record

/// Add the specified record to this database.
/datum/computer/file/db/proc/add_record(datum/db_record/record)
	if (!isnull(record.get_db()))
		CRASH("Attempt to insert a record already belonging to a database.")

	record.set_db(src)
	src.records += record

	for (var/key as anything in src.indices)
		if (!record.has_field(key))
			continue

		var/value = record[key]
		var/list/datum/db_record/indexed_records = (src.indices[key][value] ||= list())
		indexed_records += record

/// Notify this database that one of its records has had a value updated.
/datum/computer/file/db/proc/notify_field_change(datum/db_record/record, key, old_value, new_value)
	var/alist/records_by_value = src.indices[key]
	if (!records_by_value)
		return

	// Remove the record from the index for the old value.
	var/list/datum/db_record/old_records = records_by_value[old_value]
	old_records -= record
	if (!length(old_records))
		records_by_value -= old_value

	// Add the record to the index for the new value.
	var/list/datum/db_record/new_records = (records_by_value[new_value] ||= list())
	new_records += record


/datum/computer/file/db/general
	name = "general"
	index_keys = list("id", "name")
	record_type = /datum/db_record/personnel/general

/datum/computer/file/db/medical
	name = "medical"
	index_keys = list("id")
	record_type = /datum/db_record/personnel/medical

/datum/computer/file/db/security
	name = "security"
	index_keys = list("id")
	record_type = /datum/db_record/personnel/security

/datum/computer/file/db/bank
	name = "bank"
	index_keys = list("id")
	record_type = /datum/db_record/personnel/bank

/datum/computer/file/db/disease
	name = "disease"
	index_keys = null
	record_type = /datum/db_record/disease

/datum/computer/file/db/tickets
	name = "tickets"
	index_keys = list("id", "target")
	record_type = /datum/db_record/citation/ticket

/datum/computer/file/db/fines
	name = "fines"
	index_keys = list("id", "target", "status")
	record_type = /datum/db_record/citation/fine

/datum/computer/file/db/arrests
	name = "arrests"
	index_keys = list("id", "target", "status")
	record_type = /datum/db_record/citation/arrest

