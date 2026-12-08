// TOOD:
// - eliminate CURRENT_SPACE_YEAR
// - set date time in server config?
// - generalize the lists of months
// - please get the actual year(), month(), day()

#define INDEX_YEAR 1
#define INDEX_MONTH 2
#define INDEX_DAY 3
#define INDEX_HOURS 4
#define INDEX_MINUTES 5
#define INDEX_SECONDS 6
#define INDEX_DECISECONDS 7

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
  *
  * This implementation exists primarily to avoid technical limitations with the BYOND time format which runs into the Year 2038 problem despite the
  * BYOND epoch starting on 2000-01-01 as opposed to UNIX. Likely, some back-end operation changes the time representation to a signed 32-bit integer
  * and causes the input time to overflow.
  *
  * Using round-start as the epoch, in-universe time will be calculated based on round time elapsed, pulled from `ticker.round_elapsed_ticks`,
  * starting from an arbitrary time and date. In-universe time is mutable and convertible between formats in a similar manner to vanilla BYOND time.
  */
/datum/time_ic_controls
	/// Elapsed time from designated epoch, in deciseconds.
	VAR_PROTECTED/elapsed_time = 0
	/// `ticker.round_elapsed_ticks` of the last `src.process()` call.
	VAR_PROTECTED/last_tick = 0

	/// `TRUE` if we want to show the in-universe year as `src.display_year` regardless of the epoch.
	var/use_display_year = TRUE
	/// Static year to display, regardless of the epoch. Does not affect datetime calculations.
	var/display_year = TIME_IC::DEFAULT_YEAR
	/// The size of each step in time, where one step is made per real-world second. By default, time advances by `1` step per second.
	var/step_size = 1
	/// The base unit of each step in time. By default, a step occurs every second and each step is `1 SECOND` long.
	var/step_unit = 1 SECOND

	// Epoch.
	/// `ticker.round_elapsed_ticks` when the epoch was last set.
	VAR_PROTECTED/last_reset = 0
	/// `TRUE` if the epoch has been manually overridden at all.
	var/override_epoch = FALSE
	/// May be any signed integer up to 24 bits of precision.
	var/epoch_year = TIME_IC::DEFAULT_YEAR
	/// Range of 1 to 12.
	var/epoch_month = 1
	/// Range of 1 to 31.
	var/epoch_day = 1
	/// Range of 0 to 23.
	var/epoch_hours = 0
	/// Range of 0 to 59.
	var/epoch_minutes = 0
	/// Range of 0 to 59.
	var/epoch_seconds = 0
	/// Range of 0 to 9.
	var/epoch_deciseconds = 0

/datum/time_ic_controls/New()
	. = ..()

/datum/time_ic_controls/proc/process()
	var/current_elapsed_ticks = ticker?.round_elapsed_ticks
	src.elapsed_time += src.step_size * (src.step_unit / 10) * ((current_elapsed_ticks - src.last_reset) - (src.last_tick - src.last_reset))
	src.last_tick = current_elapsed_ticks
	message_admins("<b>Time Controls:</b> The in-universe time is [src.time_as_iso8601()].")
	// message_admins("<b>Time Controls:</b> The in-universe time is [src.time_as_iso8601()] with [src.elapsed_time] elapsed deciseconds.")

/**
  * In-universe time epoch setter.
  *
  *	Arguments:
  *	* `silent`:	Defaults to `TRUE`. Will not message admins in ASay if `TRUE`.
  */
/datum/time_ic_controls/proc/set_epoch(input_year, input_month, input_day, input_hours, input_minutes, input_seconds, input_deciseconds, silent = TRUE)
	src.last_reset = ticker?.round_elapsed_ticks
	src.elapsed_time = 0

	src.epoch_year = input_year
	src.epoch_month = input_month
	src.epoch_day = input_day
	src.epoch_hours = input_hours
	src.epoch_minutes = input_minutes
	src.epoch_seconds = input_seconds
	src.epoch_deciseconds = input_deciseconds

	logTheThing(LOG_DEBUG, null, "<b>Time Controls:</b> In-universe time epoch set to [src.time_as_iso8601()].")

	if (silent)
		return

	message_admins("<b>Time Controls:</b> In-universe time epoch set to [src.time_as_iso8601()].")

/**
  * Sets in-universe date and time epoch to `global.round_time_check`.
  */
/datum/time_ic_controls/proc/set_epoch_as_roundstart()
	var/list/roundstart_dt = src.format_byond_datetime(global.round_time_check || 0)

	if (!length(roundstart_dt))
		CRASH("Could not get valid roundstart datetime!")
	src.set_epoch(roundstart_dt[INDEX_YEAR], roundstart_dt[INDEX_MONTH], roundstart_dt[INDEX_DAY], roundstart_dt[INDEX_HOURS], \
		roundstart_dt[INDEX_MINUTES], roundstart_dt[INDEX_SECONDS], roundstart_dt[INDEX_DECISECONDS], silent = FALSE)
	// src.set_epoch(roundstart_dt[INDEX_YEAR], roundstart_dt[INDEX_MONTH], roundstart_dt[INDEX_DAY], roundstart_dt[INDEX_HOURS], \
	// 	roundstart_dt[INDEX_MINUTES], roundstart_dt[INDEX_SECONDS], roundstart_dt[INDEX_DECISECONDS])

/**
  * Returns a list with datetime values calculated from a BYOND format `input_time` as deciseconds. If `input_time` is not a valid number, return a
  *	0-length list.
  */
/datum/time_ic_controls/proc/format_byond_datetime(input_time)
	. = list()

	if (!isnum(input_time))
		return

	var/year = text2num_safe(time2text(input_time, "YYYY")) || initial(src.epoch_year)
	var/month = text2num_safe(time2text(input_time, "MM")) || initial(src.epoch_month)
	var/day = text2num_safe(time2text(input_time, "DD")) || initial(src.epoch_day)

	var/hours = text2num_safe(time2text(input_time, "hh")) || initial(src.epoch_hours)
	var/minutes = text2num_safe(time2text(input_time, "mm")) || initial(src.epoch_minutes)
	var/seconds = text2num_safe(time2text(input_time, "ss")) || initial(src.epoch_seconds)
	var/deciseconds = input_time % (10 DECI SECONDS) || initial(src.epoch_deciseconds)

	. = list(year, month, day, hours, minutes, seconds, deciseconds)

/datum/time_ic_controls/proc/return_current_datetime()
	. = list()

	var/current_elapsed = src.elapsed_time

	var/deciseconds = src.epoch_deciseconds + current_elapsed
	var/seconds = src.epoch_seconds
	var/minutes = src.epoch_minutes
	var/hours = src.epoch_hours
	var/day = src.epoch_day
	var/month = src.epoch_month
	var/year = src.epoch_year

	if (deciseconds >= 10)
		seconds += floor(deciseconds / 10)
		deciseconds = floor(deciseconds % 10)

	if (seconds >= 60)
		minutes += floor(seconds / 60)
		seconds = floor(seconds % 60)

	if (minutes >= 60)
		hours += floor(minutes / 60)
		minutes = floor(minutes % 60)

	if (hours >= 24)
		day += floor(hours / 24)
		hours = floor(hours % 24)

	var/list/months_list = TIME_IC.months(isLeapYear(year))
	if (day < months_list[month])
		. = list(year, month, day, hours, minutes, seconds, deciseconds)
		return

	var/remaining_days = day - months_list[month]
	while (TRUE)
		month++
		if (month > 12)
			month = 1
			year++
			months_list = TIME_IC.months(isLeapYear(year))
		if (remaining_days <= months_list[month])
			day = remaining_days
			break
		remaining_days -= months_list[month]

	. = list(year, month, day, hours, minutes, seconds, deciseconds)

/**
  * Returns the current in-universe time as text per a given format.
  *
  *	Arguments:
  *	* `format`:	Uses native BYOND `time2text` format syntax.
  */
// /datum/time_ic_controls/proc/time_as_text(format = "DDD MMM DD hh:mm:ss YYYY")
// 	var/output_text = format

// 	output_text = replacetext(output_text, "YYYY", "[src.year]")
// 	output_text = replacetext(output_text, "YY", jointext(splittext("[src.year]", ""), "", -2))
// 	output_text = replacetext(output_text, "Month")
// 	output_text = replacetext(output_text, "MMM")
// 	output_text = replacetext(output_text, "MM")
// 	output_text = replacetext(output_text, "Day")
// 	output_text = replacetext(output_text, "DDD")
// 	output_text = replacetext(output_text, "DD")
// 	output_text = replacetext(output_text, "hh")
// 	output_text = replacetext(output_text, "mm")
// 	output_text = replacetext(output_text, "ss")

/**
  * Returns the current in-universe time as text per ISO 8601. Assumes that the current time is UTC/Zulu.
  */
/datum/time_ic_controls/proc/time_as_iso8601()
	. = ""

	var/list/datetime = src.return_current_datetime()
	if (!length(datetime))
		return

	var/years = datetime[INDEX_YEAR]
	var/months = add_zero(datetime[INDEX_MONTH], 2)
	var/days = add_zero(datetime[INDEX_DAY], 2)
	var/hours = add_zero(datetime[INDEX_HOURS], 2)
	var/minutes = add_zero(datetime[INDEX_MINUTES], 2)
	var/seconds = add_zero(datetime[INDEX_SECONDS], 2)

	. = "[years]-[months]-[days]T[hours]:[minutes]:[seconds]Z"

#undef INDEX_YEAR
#undef INDEX_MONTH
#undef INDEX_DAY
#undef INDEX_HOURS
#undef INDEX_MINUTES
#undef INDEX_SECONDS
#undef INDEX_DECISECONDS
