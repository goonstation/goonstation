// TODO: General re-name of `TIME` -> `TIME_REAL`, `TIME_IC` -> `TIME`, too bikeshed-y?

/// Pertaining to in-universe time.
CREATE_NAMESPACE(TIME_IC)

/// The year is 2053.
ADD_TO_NAMESPACE(TIME_IC)(var/const/DEFAULT_YEAR = 2053)

/// An alist of step units to their names, for the Time Controls interface.
ADD_TO_NAMESPACE(TIME_IC)(var/alist/step_units_to_names = alist(
	1 MILLI SECOND 	= "millisecond",
	1 DECI SECOND 	= "decisecond",
	1 SECOND 		= "second",
	1 MINUTE 		= "minute",
	1 HOUR 			= "hour",
	1 DAY 			= "day",
	1 WEEK 			= "week",
	1 MONTH 		= "month",
	1 YEAR 			= "year",
))

/// Length of a month in days at index = n.
ADD_TO_NAMESPACE(TIME_IC)(proc/months(is_leap = FALSE))
	. = list(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)

	if (!is_leap)
		return

	.[2] = 29
