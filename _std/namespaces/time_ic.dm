// TODO: General re-name of `TIME` -> `TIME_REAL`, `TIME_IC` -> `TIME`, too bikeshed-y?

/// Pertaining to in-universe time.
CREATE_NAMESPACE(TIME_IC)

/// The year is 2053.
ADD_TO_NAMESPACE(TIME_IC)(var/const/DEFAULT_YEAR = 2053)

/// Length of a month in days at index = n.
ADD_TO_NAMESPACE(TIME_IC)(proc/months(is_leap = FALSE))
	. = list(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)

	if (!is_leap)
		return

	.[2] = 29

ADD_TO_NAMESPACE(TIME_IC)(var/list/months_names = list(
	"January",
	"February",
	"March",
	"April",
	"May",
	"June",
	"July",
	"August",
	"September",
	"October",
	"November",
	"December",
))

ADD_TO_NAMESPACE(TIME_IC)(var/alist/months_to_abbr = list(
	"January" = "Jan",
	"February" = "Feb",
	"March" = "Mar",
	"April" = "Apr",
	"May" = "May",
	"June" = "Jun",
	"July" = "Jul",
	"August" = "Aug",
	"September" = "Sep",
	"October" = "Oct",
	"November" = "Nov",
	"December" = "Dec",
))
