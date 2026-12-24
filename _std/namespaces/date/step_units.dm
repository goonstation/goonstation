// Concerning `global.date_controls.step_unit`. These names are what they are as these units already occupy global definitions on their own.
ADD_TO_NAMESPACE(DATE)(var/const/STEP_MILLISECOND = "millisecond")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_DECISECOND = "decisecond")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_SECOND = "second")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_MINUTE = "minute")
ADD_TO_NAMESPACE(DATE)(var/const/STEP_HOUR = "hour")

/// The list of available step units that can be selected in the Date Controls interface.
ADD_TO_NAMESPACE(DATE)(var/list/step_unit_names = list(
	DATE::STEP_MILLISECOND,
	DATE::STEP_DECISECOND,
	DATE::STEP_SECOND,
	DATE::STEP_MINUTE,
	DATE::STEP_HOUR,
))

/// An alist of step unit names to their values in deciseconds.
ADD_TO_NAMESPACE(DATE)(var/alist/names_to_step_units = list(
	DATE::STEP_MILLISECOND 	= 1 MILLI SECOND,
	DATE::STEP_DECISECOND 	= 1 DECI SECOND,
	DATE::STEP_SECOND 		= 1 SECOND,
	DATE::STEP_MINUTE 		= 1 MINUTE,
	DATE::STEP_HOUR 		= 1 HOUR,
))
