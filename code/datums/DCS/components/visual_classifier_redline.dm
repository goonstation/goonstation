/datum/component/visual_classifier/redline
	display_name = "REDLINE"
	boot_state = "redline"
	target_limit = 0
	control_types = list(/datum/targetable/classifier/power/redline)

/datum/targetable/classifier/power/redline
	name = "Toggle Power"
	desc = "Power the REDLINE visor on or put it on standby."
	icon_state = "redline_survey"
	standby_icon_state = "redline_standby"
