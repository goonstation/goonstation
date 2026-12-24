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
