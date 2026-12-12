// TOOD:
// - eliminate CURRENT_SPACE_YEAR
// - set date time in server config?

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
	/// The current in-universe date and time.
	VAR_PROTECTED/date = "2053-01-01T00:00:00.0+0000"
	/// The date and time to replace `date` with. Should be `null` if `src.date` is not currently being edited in Time Controls.
	VAR_PROTECTED/date_override = null
	/// 1970-12-24T13:49:21.512+0000 format (YYYY-MM-DDTHH:MM:SS.FFF+TTTT).
	VAR_PROTECTED/format = "%FT%T%.3f%z"

	/// `TRUE` if we want to mirror real time.
	VAR_PROTECTED/mirror_real_time = TRUE
	/// `TRUE` if we want to show the in-universe year as `src.display_year` instead of the real time year when mirroring.
	VAR_PROTECTED/use_display_year = TRUE
	/// Static year to display, regardless of the real time. Does not affect datetime calculations.
	VAR_PROTECTED/display_year = TIME_IC::DEFAULT_YEAR
	/// The size of each step in time, where one step is made per real-world second. By default, time advances by `1` step per second.
	VAR_PROTECTED/step_size = 1
	/// The base unit of each step in time, in seconds. By default, each step is `1` second long.
	VAR_PROTECTED/step_unit = 1

/datum/time_ic_controls/proc/process()
	if (src.mirror_real_time)
		src.set_date_to_real_time()
		return

	src.date = rustg_adjust_date(src.date, src.format, "[step_unit * step_size]")

/**
  * In-universe time epoch setter.
  *
  *	Arguments:
  * * `input_timezone` : 	Timezone offset from UTC in hours. Assumes `world.timezone` by default.
  *	* `silent`:				Defaults to `TRUE`. Will not message admins in ASay if `TRUE`.
  */
/datum/time_ic_controls/proc/set_date(input_year, input_month, input_day, input_hours, input_minutes, input_seconds, input_milliseconds, input_timezone = world.timezone, silent = TRUE)
	src.date = "[add_zero(input_year, 4)]-[add_zero(input_month, 2)]-[add_zero(input_day, 2)]T[add_zero(input_hours, 2)]:[add_zero(input_minutes, 2)]:[add_zero(input_seconds, 2)].[add_zero(input_milliseconds, 3)][src.format_timezone(input_timezone)]"

	logTheThing(LOG_DEBUG, null, "<b>Time Controls:</b> In-universe date set to [src.time_as_iso8601()].")

	if (silent)
		return

	message_admins("<b>Time Controls:</b> In-universe date set to [src.time_as_iso8601()].")

/**
  * Sets in-universe date to current real time.
  */
/datum/time_ic_controls/proc/set_date_to_real_time()
	src.date = rustg_formatted_timestamp_tz(src.format, world.timezone)

/**
  * Returns a timezone formatted as `±HHMM` taking `input_timezone` as an offset from UTC.
  *
  *	Arguments:
  * * `input_timezone` :	Timezone offset from UTC in hours.
  */
/datum/time_ic_controls/proc/format_timezone(input_timezone)
	return "[input_timezone < 0 ? "-" : "+"][add_zero(floor(abs(input_timezone)), 2)][add_zero(60 * (input_timezone % 1), 2)]"

/**
  * Returns the current in-universe time as text per a given format.
  *	Arguments:
  * * `format` : 	String representing the format to return the current time as. Only supports strftime.
  *					See https://docs.rs/chrono/latest/chrono/format/strftime/index.html.
  */
/datum/time_ic_controls/proc/time_as_text(format = "%a, %b %d %T %Y")
	var/output_text = format

	if (src.use_display_year)
		output_text = replacetext(output_text, "%Y", "[src.display_year]")
		output_text = replacetext(output_text, "%y", "[copytext("[src.display_year]", -2)]")

	return rustg_convert_date_format(src.date, src.format, output_text)

/**
  * Returns the current in-universe time as text per ISO 8601; `2001-05-23T15:41:13+00:00`.
  */
/datum/time_ic_controls/proc/time_as_iso8601()
	return rustg_convert_date_format(src.date, src.format, "[src.use_display_year ? add_zero(src.display_year, 4) : "%Y"]-%m-%dT%T%z")

/**
  * Returns the current in-universe time as text formatted as `"Wed, May 23 15:41:13 2001"`.
  */
/datum/time_ic_controls/proc/time_as_byond()
	return rustg_convert_date_format(src.date, src.format, "%a, %b %d %T [src.use_display_year ? add_zero(src.display_year, 4) : "%Y"]")

/datum/time_ic_controls/ui_state(mob/user)
	return tgui_admin_state

/datum/time_ic_controls/ui_interact(mob/user, datum/tgui/ui)
	ui = tgui_process.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "TimeController")
		ui.open()

/datum/time_ic_controls/ui_data(mob/user)
	var/real_date = rustg_formatted_timestamp_tz(src.format, world.timezone)

	. = list(
		"dateRealTime" = real_date,
		"dateRealTimeText" = rustg_convert_date_format(real_date, src.format, "%a, %b %d %T %Y"),

		"date" = src.date,
		"dateText" = rustg_convert_date_format(real_date, src.format, "%a, %b %d %T [src.use_display_year ? add_zero(src.display_year, 4) : "%Y"]"),

		"dateOverride" = src.date_override,
		"dateOverrideText" = src.date_override ? rustg_convert_date_format(src.date_override, src.format, "%a, %b %d %T [src.use_display_year ? add_zero(src.display_year, 4) : "%Y"]") : "",

		"mirrorRealTime" = src.mirror_real_time,
		"useDisplayYear" = src.use_display_year,
		"displayYear" = src.display_year,

		"stepSize" = src.step_size,
		"stepUnit" = src.step_unit,
	)

/datum/time_ic_controls/ui_act(action, params)
	. = ..()
	if (.)
		return
	switch (action)
		if ("override")
			. = TRUE
		if ("apply")
			src.date = src.date_override
			src.date_override = null
			. = TRUE
		if ("reset")
			src.date_override = null
			. = TRUE

/client/proc/cmd_time_ic_controls()
	SET_ADMIN_CAT(ADMIN_CAT_SERVER)
	set name = "Time Controls"
	set desc = "Manage in-universe time."
	ADMIN_ONLY
	SHOW_VERB_DESC

	if (src.holder.level >= LEVEL_MOD)
		global.time_ic_controls?.ui_interact(src.mob)
