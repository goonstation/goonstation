/datum/controller/process/date
	hang_warning_time = 5 SECONDS
	hang_alert_time = 15 SECONDS
	hang_restart_time = 30 SECONDS

/datum/controller/process/date/setup()
	name = "In-Universe Date"
	src.schedule_interval = 0.1 DECI SECONDS

/datum/controller/process/date/doWork()
	date_controls.process()
