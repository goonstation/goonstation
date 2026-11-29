/mob/living/silicon/ai/proc/ai_call_shuttle()
	set category = "AI Commands"
	set name = "Call Emergency Shuttle"

	var/call_reason = tgui_input_text(usr, "Please state the nature of your current emergency.", "Emergency Shuttle Call Reason", allowEmpty = TRUE)
	if (isnull(call_reason)) // Cancel
		return
	call_reason = strip_html(call_reason)
	if(isdead(src))
		boutput(usr, "You can't call the shuttle because you are dead!")
		return
	if(get_z(src) != Z_LEVEL_STATION)
		src.show_text("Your mainframe was unable to relay this command that far away!", "red")
		return

	if(check_for_radio_jammers(src))
		src.show_text("Your mainframe's communications array is currently being jammed!", "red")
		return

	if (global.escape_shuttle.current_state.location >= SHUTTLE::ESCAPE::LOCATION::ENROUTE_STATION)
		boutput(usr, SPAN_ALERT("The emergency shuttle is currently in flight!"))
		return

	global.escape_shuttle.try_call_shuttle(usr, call_reason)
