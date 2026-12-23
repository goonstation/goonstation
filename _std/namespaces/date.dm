/// Pertaining to in-universe time.
CREATE_NAMESPACE(DATE)

/// The year is 2053.
ADD_TO_NAMESPACE(DATE)(var/const/DEFAULT_YEAR = 2053)

ADD_TO_NAMESPACE(DATE)(var/const/STEP_MILLISECOND = "millisecond")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_DECISECOND = "decisecond")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_SECOND = "second")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_MINUTE = "minute")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_HOUR = "hour")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_DAY = "day")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_WEEK = "week")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_MONTH = "month")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_YEAR = "year")

/// The list of available step units that can be selected in the Date Controls interface.
ADD_TO_NAMESPACE(DATE)(var/list/step_unit_names = list(
	DATE::STEP_MILLISECOND,
	DATE::STEP_DECISECOND,
	DATE::STEP_SECOND,
	DATE::STEP_MINUTE,
	DATE::STEP_HOUR,
	DATE::STEP_DAY,
	DATE::STEP_WEEK,
	DATE::STEP_MONTH,
	DATE::STEP_YEAR,
))

/// An alist of step unit names to their values in deciseconds.
ADD_TO_NAMESPACE(DATE)(var/alist/names_to_step_units = list(
	DATE::STEP_MILLISECOND 	= 1 MILLI SECOND,
	DATE::STEP_DECISECOND 	= 1 DECI SECOND,
	DATE::STEP_SECOND 		= 1 SECOND,
	DATE::STEP_MINUTE 		= 1 MINUTE,
	DATE::STEP_HOUR 		= 1 HOUR,
	DATE::STEP_DAY 			= 1 DAY,
	DATE::STEP_WEEK 		= 1 WEEK,
	DATE::STEP_MONTH 		= 1 MONTH,
	DATE::STEP_YEAR 		= 1 YEAR,
))

/// Length of a month in days at index = n.
ADD_TO_NAMESPACE(DATE)(proc/months(is_leap = FALSE))
	. = list(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)

	if (!is_leap)
		return

	.[2] = 29
