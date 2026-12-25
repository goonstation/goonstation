/datum/controller/process/date
	hang_warning_time = 5 SECONDS
	hang_alert_time = 15 SECONDS
	hang_restart_time = 30 SECONDS
	var/last_tick = null

/datum/controller/process/date/setup()
	name = "In-Universe Date"
	src.schedule_interval = 5 DECI SECONDS

/datum/controller/process/date/doWork()
	src.last_tick ||= TIME
	global.date_controls?.process(max(TIME - src.last_tick, src.schedule_interval) / src.schedule_interval)
	src.last_tick = TIME
