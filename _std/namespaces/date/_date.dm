/// Pertaining to in-universe date and time.
CREATE_NAMESPACE(DATE)

/// The year is 2053.
ADD_TO_NAMESPACE(DATE)(var/const/DEFAULT_YEAR = 2053)

/// An alist of legal `global.date_controls.step_unit` values to their plaintext names. Mirror with `DATE.names_to_step_units`.
ADD_TO_NAMESPACE(DATE)(var/alist/step_units_to_names = alist(
	1 MILLI SECOND 	= "millisecond",
	1 DECI SECOND 	= "decisecond",
	1 SECOND 		= "second",
	1 MINUTE 		= "minute",
	1 HOUR 			= "hour",
	1 DAY			= "day",
))

/// An alist of plaintext names for legal `global.date_controls.step_unit`s to their values. Mirror with `DATE.step_units_to_names`.
ADD_TO_NAMESPACE(DATE)(var/alist/names_to_step_units = alist(
	"millisecond" 	= 1 MILLI SECOND,
	"decisecond" 	= 1 DECI SECOND,
	"second" 		= 1 SECOND,
	"minute" 		= 1 MINUTE,
	"hour" 			= 1 HOUR,
	"day"			= 1 DAY,
))
