// TOOD:
// - eliminate CURRENT_SPACE_YEAR
// - set date time in server config?
// - rename everything to date controls, `time_ic` is stupid

/*
 * This is the file for in-universe time controls.
 * Day-night cycles are governed by code\datums\controllers\daynight_controls.dm.
 */

var/global/datum/time_ic_controls/time_ic_controls

/**
  * # In-Universe Time Controls
  * Authored by @DisturbHerb, @Laboredih123.
  *
  * Controller for in-universe time. Distinct from `world.timeofday` and `world.realtime`, this governs the times and dates that are displayed to
  * players such as in-game clocks, timestamps, etc.
  */
/datum/time_ic_controls
	/// 1970-12-24T13:49:21.512+0000 format (YYYY-MM-DDTHH:MM:SS.FFF+TTTT).
	VAR_PROTECTED/format = "%FT%T%.3f%z"

	// Current date settings.
	/// The current in-universe date.
	VAR_PROTECTED/date = "2053-01-01T00:00:00.0+0000"
	/// `TRUE` if we want to mirror real time.
	VAR_PROTECTED/use_real_time = TRUE
	/// `TRUE` if we want to show the in-universe year as `src.display_year` instead of the real time year when mirroring.
	VAR_PROTECTED/use_display_year = TRUE
	/// Static year to display, regardless of the real time. Does not affect datetime calculations.
	VAR_PROTECTED/display_year = TIME_IC::DEFAULT_YEAR
	/// The size of each step in time, where one step is made per real-world second. By default, time advances by `1` step per second.
	VAR_PROTECTED/step_size = 1
	/// The base unit of each step in time, in deciseconds. By default, each step is `1 SECOND` long.
	VAR_PROTECTED/step_unit = 1 SECOND

	// Overrides. All below values should be `null` if not currently being edited in Time Controls.
	/// The override for `src.date`.
	VAR_PROTECTED/date_override = null
	/// The override for `src.use_real_time`.
	VAR_PROTECTED/use_real_time_override = null
	/// The override for `src.use_display_year`.
	VAR_PROTECTED/use_display_year_override = null
	/// The override for `src.display_year`.
	VAR_PROTECTED/display_year_override = null
	// The override for `src.step_size`.-
	VAR_PROTECTED/step_size_override = null
	// The override for `src.step_unit`.
	VAR_PROTECTED/step_unit_override = null

/datum/time_ic_controls/proc/process()
	if (src.use_real_time)
		src.set_date_to_real_time()
		return

	src.date = rustg_adjust_date(src.date, src.format, "[step_size * (step_unit / 1 SECOND)]")

/**
  * Set current date from a UNIX timestamp. Defaults to `src.date_override`.
  *
  *	Arguments:
  *	* `input_date`:	UNIX timestamp as string. Default value is `src.override`, which is set by the Time Controls interface. Must be formatted as per
  *	*				`src.format`.
  *	* `silent`:		Defaults to `TRUE`. Will not message admins in ASay if `TRUE`.
  */
/datum/time_ic_controls/proc/set_date(input_date = src.date_override, silent = TRUE, mob/user)
	PRIVATE_PROC(TRUE)
	src.date = input_date

	logTheThing(LOG_ADMIN, user, "<b>Time Controls:</b> In-universe date has been set to [src.date_as_iso8601()][src.use_real_time ? " (mirroring real time)" : " (1 real second = [src.step_size] [src.step_unit])"].")

	if (silent)
		return

	message_admins("<b>Time Controls:</b> In-universe date set to [src.date_as_iso8601()][ismob(user) ? " by [key_name(user.ckey)]" : ""][src.use_real_time ? " (mirroring real time)" : " (1 real second = [src.step_size] [src.step_unit])"].")

/**
  * Sets in-universe date to current real time.
  */
/datum/time_ic_controls/proc/set_date_to_real_time()
	PRIVATE_PROC(TRUE)
	src.date = rustg_formatted_timestamp_tz(src.format, world.timezone)

/**
  * Returns a timezone formatted as `±HHMM` taking `input_timezone` as an offset from UTC.
  *
  *	Arguments:
  * * `input_offset` :	Timezone offset from UTC in hours.
  */
/datum/time_ic_controls/proc/format_timezone(input_offset)
	PRIVATE_PROC(TRUE)
	return "[input_offset < 0 ? "-" : "+"][add_zero(floor(abs(input_offset)), 2)][add_zero(60 * (input_offset % 1), 2)]"

/**
  *	Returns a `±HHMM` formatted timezone as hours offset from UTC.
  *
  *	Arguments:
  *	* `input_timezone` :	String formatted timezone as `±HHMM`.
  */
/datum/time_ic_controls/proc/timezone_as_hours(input_timezone)
	PRIVATE_PROC(TRUE)
	. = 0

	if (length(input_timezone) != 5)
		return

	var/list/parts = splittext(input_timezone)
	var/integer = text2num("[input_timezone[2]][input_timezone[3]]")
	var/fraction = text2num("[input_timezone[4]][input_timezone[5]]") / 60

	. = text2num("[input_timezone[1]][integer + fraction]")

/**
  * Returns the given date adjusted by a given amount of time. Does NOT change the value of `src.date`.
  *
  *	Arguments:
  *	* `input_date` :	UNIX timestamp as string. Default value is `src.date`. Must be formatted as per `src.format`.
  *	* `input_offset` :	In deciseconds. Ideally use the time units found in `_std\defines\_units.dm`.
  */
/datum/time_ic_controls/proc/adjust_date(input_date = src.date, input_offset = 0)
	if (!input_date)
		return null

	. = rustg_adjust_date(input_date, src.format, "[input_offset]")

/**
  *	Returns the given date as a list.
  *
  *	Arguments:
  *	* `input_date` :	UNIX timestamp as string. Default value is `src.date`. Must be formatted as per `src.format`.
  *	* `in_universe` :	Default value corresponds to `src.use_display_year`. If `TRUE`, replace output year with `src.display_year`.
  */
/datum/time_ic_controls/proc/date_as_list(input_date = src.date, in_universe = src.use_display_year)
	if (!input_date)
		return null

	var/date_string = rustg_convert_date_format(input_date, src.format, "[in_universe ? add_zero(src.display_year, 4) : "%Y"],%m,%d,%H,%M,%S,%z")
	var/list/date_list = splittext(date_string, ",")

	. = date_list

/**
  * Returns the given date as text per a given format, using `src.display_year` if applicable.
  *
  *	Arguments:
  * * `format` : 		String representing the format to return the current time as. Only supports strftime.
  *	*					See https://docs.rs/chrono/latest/chrono/format/strftime/index.html.
  *	* `input_date` :	UNIX timestamp as string. Default value is `src.date`. Must be formatted as per `src.format`.
  *	* `in_universe` :	Default value corresponds to `src.use_display_year`. If `TRUE`, replace output year with `src.display_year`.
  */
/datum/time_ic_controls/proc/date_as_text(input_date = src.date, format = "%a, %b %d %T %Y", in_universe = src.use_display_year)
	if (!input_date)
		return null

	var/output_text = format
	if (in_universe)
		output_text = replacetext(output_text, "%Y", "[src.display_year]")
		output_text = replacetext(output_text, "%y", "[copytext("[src.display_year]", -2)]")

	. = rustg_convert_date_format(input_date, src.format, output_text)

/**
  * Returns the given date as text per ISO 8601; `2001-05-23T15:41:13+00:00`, using `src.display_year` if applicable.
  *
  *	Arguments:
  *	* `input_date` :	UNIX timestamp as string. Default value is `src.date`. Must be formatted as per `src.format`.
  *	* `in_universe` :	Default value corresponds to `src.use_display_year`. If `TRUE`, replace output year with `src.display_year`.
  */
/datum/time_ic_controls/proc/date_as_iso8601(input_date = src.date, in_universe = src.use_display_year)
	if (!input_date)
		return null

	. = rustg_convert_date_format(input_date, src.format, "[in_universe ? add_zero(src.display_year, 4) : "%Y"]-%m-%dT%T%z")

/**
  * Returns the given date as text formatted as `"Wed, May 23 15:41:13 2001"`, using `src.display_year` if applicable.
  *
  * Arguments:
  *	* `input_date` :	UNIX timestamp as string. Default value is `src.date`. Must be formatted as per `src.format`.
  *	* `in_universe` :	Default value corresponds to `src.use_display_year`. If `TRUE`, replace output year with `src.display_year`.
  */
/datum/time_ic_controls/proc/date_as_byond(input_date = src.date, in_universe = src.use_display_year)
	if (!input_date)
		return null

	. = rustg_convert_date_format(input_date, src.format, "%a, %b %d %T [in_universe ? add_zero(src.display_year, 4) : "%Y"]")

/**
  * Setter for `src.date_override`. Should only ever be called by the Time Controls ui.
  */
/datum/time_ic_controls/proc/set_date_override(input_year, input_month, input_day, input_hours, input_minutes, input_seconds, input_timezone)
	PRIVATE_PROC(TRUE)
	var/date_to_use = src.date_override ? src.date_override : src.date

	if (!input_year)
		input_year = rustg_convert_date_format(date_to_use, src.format, "%Y")
	if (!input_month)
		input_month = rustg_convert_date_format(date_to_use, src.format, "%m")
	if (!input_day)
		input_day = rustg_convert_date_format(date_to_use, src.format, "%d")
	if (!input_hours)
		input_hours = rustg_convert_date_format(date_to_use, src.format, "%H")
	if (!input_minutes)
		input_minutes = rustg_convert_date_format(date_to_use, src.format, "%M")
	if (!input_seconds)
		input_seconds = rustg_convert_date_format(date_to_use, src.format, "%S")

	if (isnum(input_timezone))
		input_timezone = "[src.format_timezone(input_timezone)]"
	else
		input_timezone = rustg_convert_date_format(date_to_use, src.format, "%z")

	src.date_override = "[add_zero(input_year, 4)]-[add_zero(input_month, 2)]-[add_zero(input_day, 2)]T[add_zero(input_hours, 2)]:[add_zero(input_minutes, 2)]:[floor(add_zero(floor(input_seconds)), 2)].[input_seconds % 1][input_timezone]"

/**
  * Handles user input and validation for editing `src.date_override` in the Time Controls ui.
  */
/datum/time_ic_controls/proc/input_override(mob/user, element, value = 1)
	PRIVATE_PROC(TRUE)
	. = FALSE

	if (!ismob(user) || !element)
		return

	var/override = null
	var/date_to_use = src.date_override ? src.date_override : src.date

	switch (element)
		if ("year")
			override = tgui_input_number(user, "Enter a year value.", "Enter Year", value, 9999, -9999, round_input = TRUE)
			if (!override)
				return
			src.set_date_override(input_year = override)
		if ("month")
			override = tgui_input_number(user, "Enter a month value.", "Month", value, 12, 1, round_input = TRUE)
			if (!override)
				return
			src.set_date_override(input_month = override)
		if ("day")
			var/list/months_list = TIME_IC.months(isLeapYear(text2num_safe(rustg_convert_date_format(date_to_use, src.format, "%Y"))))
			var/current_month_days = months_list[text2num_safe(rustg_convert_date_format(date_to_use, src.format, "%m"))]
			override = tgui_input_number(user, "Enter a day value.", "Day", value > current_month_days ? current_month_days : value, current_month_days, 1, round_input = TRUE)
			if (!override)
				return
			src.set_date_override(input_day = override)
		if ("hours")
			override = tgui_input_number(user, "Enter an hour value.", "Hours", value, 23, 1, round_input = TRUE)
			if (!override)
				return
			src.set_date_override(input_hours = override)
		if ("minutes")
			override = tgui_input_number(user, "Enter a minute value.", "Minutes", value, 59, 1, round_input = TRUE)
			if (!override)
				return
			src.set_date_override(input_minutes = override)
		if ("seconds")
			override = tgui_input_number(user, "Enter a second value.", "Seconds", value, 59, 1, round_input = TRUE)
			if (!override)
				return
			src.set_date_override(input_seconds = override)
		if ("timezone")
			override = tgui_input_number(user, "Enter a timezone value.", "Timezone", isnum(value) ? value : src.timezone_as_hours(value), 12, -12, round_input = TRUE)
			if (!override)
				return
			src.set_date_override(input_timezone = override)

	. = TRUE

/**
  * Applies all the override values used in the Time Controls ui to the current date settings.
  */
/datum/time_ic_controls/proc/apply_overrides(mob/user)
	PROTECTED_PROC(TRUE)
	src.use_real_time = src.use_real_time_override
	src.use_display_year = src.use_display_year_override
	src.display_year = src.display_year_override
	src.step_size = src.step_size_override
	src.step_unit = src.step_unit_override

	if (!src.use_real_time_override)
		src.set_date(src.date_override, FALSE, user)
		src.reset_overrides()
		return

	src.use_real_time = TRUE
	src.reset_overrides()

	logTheThing(LOG_ADMIN, user, "<b>Time Controls:</b> In-universe date set to mirror real time.")
	message_admins("<b>Time Controls:</b> [key_name(user?.ckey)] has in-universe date set to mirror real time.")

/**
  * Resets all the override values used in the Time Controls ui.
  */
/datum/time_ic_controls/proc/reset_overrides()
	PROTECTED_PROC(TRUE)
	src.date_override = null
	src.use_real_time_override = null
	src.use_display_year_override = null
	src.display_year_override = null
	src.step_size_override = null
	src.step_unit_override = null

/datum/time_ic_controls/ui_state(mob/user)
	return global.tgui_admin_state

/datum/time_ic_controls/ui_interact(mob/user, datum/tgui/ui)
	ui = global.tgui_process.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "TimeController")
		ui.open()

/datum/time_ic_controls/ui_data(mob/user)
	var/real_date = rustg_formatted_timestamp_tz(src.format, world.timezone)

	. = list(
		"dateRealtime" = real_date,
		"dateRealtimeValues" = src.date_as_list(real_date, FALSE),
		"dateRealtimeText" = src.date_as_byond(real_date, FALSE),

		"date" = src.date,
		"dateValues" = src.date_as_list(src.date),
		"dateText" = src.date_as_byond(src.date),

		"dateOverride" = src.date_override,
		"dateValues" = src.date_as_list(src.date_override),
		"dateOverrideText" = src.date_as_byond(src.date_override),

		"useRealTime" = src.use_real_time_override ? src.use_real_time_override : src.use_real_time,
		"useDisplayYear" = src.use_display_year_override ? src.use_display_year_override : src.use_display_year,
		"displayYear" = src.display_year_override ? src.display_year_override : src.display_year,
		"stepSize" = src.step_size_override ? src.step_size_override : src.step_size,
		"stepUnit" = src.step_unit_override ? src.step_unit_override : src.step_unit,
	)

/datum/time_ic_controls/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if (.)
		return

	USR_ADMIN_ONLY
	var/mob/user = ui.user

	switch (action)
		if ("override")
			if (!src.input_override(user, params["elem"], params["value"]))
				return
			. = TRUE
		if ("apply")
			src.apply_overrides(user)
			. = TRUE
		if ("revert")
			src.reset_overrides()
			. = TRUE
		if ("reset")
			src.reset_overrides()
			src.use_real_time = initial(src.use_real_time)
			src.use_display_year = initial(src.use_display_year)
			src.display_year = initial(src.display_year)
			src.step_size = initial(src.step_size)
			src.step_unit = initial(src.step_unit)
			logTheThing(LOG_ADMIN, user, "<b>Time Controls:</b> In-universe date settings have been reset to their defaults.")
			message_admins("<b>Time Controls:</b> [key_name(user.ckey)] has reset in-universe date settings to their defaults.")
			. = TRUE

/client/proc/cmd_time_ic_controls()
	SET_ADMIN_CAT(ADMIN_CAT_SERVER)
	set name = "Time Controls"
	set desc = "Manage in-universe time."
	ADMIN_ONLY
	SHOW_VERB_DESC

	if (src.holder.level >= LEVEL_MOD)
		global.time_ic_controls?.ui_interact(src.mob)
