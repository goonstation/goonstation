/**
  * Returns the current date as text per a given format. By default, the date is formatted as `"Wed, May 23 15:41:13 2001"`, identical to BYOND
  * `time2text()` default behaviour. Wrapper for `global.date_controls.date_as_text()`.
  *
  *	Arguments:
  * * `format` :	String representing the format to return the current date as. Only supports strftime.
  *	*							See https://docs.rs/chrono/latest/chrono/format/strftime/index.html.
  */
ADD_TO_NAMESPACE(DATE)(proc/current_date_as_text(format = "%a %b %d %T %Y"))
	. = ""
	if (!global.date_controls)
		return

	. = global.date_controls.date_as_text(format = format)

/**
  * Returns the current date as text per ISO 8601; `2001-05-23T15:41:13+00:00`. Wrapper for `global.date_controls.date_as_iso8601()`.
  */
ADD_TO_NAMESPACE(DATE)(proc/current_date_as_iso8601())
	. = ""
	if (!global.date_controls)
		return

	. = global.date_controls.date_as_iso8601()

/**
  * Returns the current time in o'clock form; `twenty-six minutes past three o'clock`.
  */
ADD_TO_NAMESPACE(DATE)(proc/current_o_clock_time())
	. = ""
	if (!global.date_controls)
		return

	var/list/parts = splittext(global.date_controls.date_as_text(format = "%H,%M"), ",")
	var/prefix = text2num(parts[2])
	var/suffix = text2num(parts[1])

	switch (prefix)
		if (0)
			prefix = ""
		if (15)
			prefix = "quarter past "
		if (30)
			prefix = "half past "
		if (45)
			prefix = "quarter 'til "
			suffix += 1
		else
			prefix = "[get_english_num(prefix)] minutes past "

	. = "[prefix][get_english_num(suffix > 12 ? suffix - 12 : suffix)] o'clock"

/**
  * Returns a list where each index `n` contains the number of days within month `n`.
  *
  * Arguments:
  * * `is_leap`: 	If `TRUE`, return the correct number of days for a leap year. Ideally use a `global.isLeapYear(year)` check somewhere as it
  *	*							returns `TRUE` when `year` is a leap year on the Gregorian calendar.
  */
ADD_TO_NAMESPACE(DATE)(proc/months(is_leap = FALSE))
	. = list(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)

	if (!is_leap)
		return

	.[2] = 29
