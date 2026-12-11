/datum/controller/process/time_ic
	hang_warning_time = 5 SECONDS
	hang_alert_time = 15 SECONDS
	hang_restart_time = 30 SECONDS

/datum/controller/process/time_ic/setup()
	name = "In-Universe Time"
	src.schedule_interval = 0.1 DECI SECONDS

/datum/controller/process/time_ic/doWork()
	time_ic_controls.process()
