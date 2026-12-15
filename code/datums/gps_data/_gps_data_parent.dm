
ABSTRACT_TYPE(/datum/gps_data)
/// Datums to store GPS locations that can show up in gps. seperates a lot of the data to seperate veriables instead of the old embedded html desc that parallax_render_source had to make future TGUI stuff or sol system stuff easier to add
/datum/gps_data
	var/name = "planet coder"
	var/desc = "a planet full of tired coders who want to teach you all about the frontier system, call them if you see this!"

	proc/get_pda_html()
		. = src.get_html_title()
		. +="<br>"
		. += "<section><p>[src.desc]</p></section>"

	proc/get_html_title()
		PROTECTED_PROC(TRUE)
		return "<b><u>[src.name]</u></b>"

ABSTRACT_TYPE(/datum/gps_data/planet)
/// includes other celestial bodies but planet is an intuative name
/datum/gps_data/planet
	/// the system its in (ie: frontier, sol)
	var/sector = "the coder system"
	/// short descriptors in capital letters like "CONTACT BINARY" or "SILICATE MOON",
	var/list/descriptors = null
	/// locations made by humans, usually NanoTrasen like: "L2 Stations: NT-13, NT-14"
	var/list/sites = null

	get_pda_html()
		. = src.get_html_title()
		. +="<br>"

		var/descriptors = src.get_html_descriptors()
		if(descriptors)
			. += "<section>[descriptors]</section>"

		. += "<section><p>[src.desc]</p></section>"

	proc/get_html_descriptors()
		PROTECTED_PROC(TRUE)
		. = ""

		if(istype(src.descriptors) && length(src.descriptors))
			.  += "DESCRIPTORS:<ul>"
			for(var/descriptor in src.descriptors)
				. += "<li>[descriptor]</li>"
			.  += "</ul>"

		if(istype(src.sites) && length(src.sites))
			.  += "SITES:<ul>"
			for(var/site in src.sites)
				. += "<li>[site]</li>"
			.  += "</ul>"

ABSTRACT_TYPE(/datum/gps_data/planet/sol)
/datum/gps_data/planet/sol
	sector = "The Solar System"

ABSTRACT_TYPE(/datum/gps_data/planet/frontier)
/datum/gps_data/planet/frontier
	sector = "The Frontier"
	/// all planets orbiting the typhon are seperated to districts based on distance from Typhon
	var/district = null
	/// a short designation of the planet based on what it orbits (ie typhon to estella is x0 to x12)
	var/designation = null

	get_html_title()
		return src.designation ? "<b><u>[src.name]</u> ([src.designation])</b>" : ..()

	get_html_descriptors()
		. = ""
		if(src.district)
			. = "DISTRICT: [src.district]<br><br>"
		. += ..()
