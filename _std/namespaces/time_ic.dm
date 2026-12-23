/// Pertaining to in-universe time.
CREATE_NAMESPACE(TIME_IC)

/// The year is 2053.
ADD_TO_NAMESPACE(TIME_IC)(var/const/DEFAULT_YEAR = 2053)

ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_MILLISECOND = "millisecond")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_DECISECOND = "decisecond")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_SECOND = "second")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_MINUTE = "minute")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_HOUR = "hour")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_DAY = "day")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_WEEK = "week")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_MONTH = "month")
ADD_TO_NAMESPACE(TIME_IC)(var/const/STEP_YEAR = "year")

/// The list of available step units that can be selected in the Time Controls interface.
ADD_TO_NAMESPACE(TIME_IC)(var/list/step_unit_names = list(
	TIME_IC::STEP_MILLISECOND,
	TIME_IC::STEP_DECISECOND,
	TIME_IC::STEP_SECOND,
	TIME_IC::STEP_MINUTE,
	TIME_IC::STEP_HOUR,
	TIME_IC::STEP_DAY,
	TIME_IC::STEP_WEEK,
	TIME_IC::STEP_MONTH,
	TIME_IC::STEP_YEAR,
))

/// An alist of step unit names to their values in deciseconds.
ADD_TO_NAMESPACE(TIME_IC)(var/alist/names_to_step_units = list(
	TIME_IC::STEP_MILLISECOND 	= 1 MILLI SECOND,
	TIME_IC::STEP_DECISECOND 	= 1 DECI SECOND,
	TIME_IC::STEP_SECOND 		= 1 SECOND,
	TIME_IC::STEP_MINUTE 		= 1 MINUTE,
	TIME_IC::STEP_HOUR 			= 1 HOUR,
	TIME_IC::STEP_DAY 			= 1 DAY,
	TIME_IC::STEP_WEEK 			= 1 WEEK,
	TIME_IC::STEP_MONTH 		= 1 MONTH,
	TIME_IC::STEP_YEAR 			= 1 YEAR,
))

/// Length of a month in days at index = n.
ADD_TO_NAMESPACE(TIME_IC)(proc/months(is_leap = FALSE))
	. = list(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)

	if (!is_leap)
		return

	.[2] = 29
