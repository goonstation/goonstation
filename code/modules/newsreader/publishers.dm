/*
 * Copyright (C) 2025 DisturbHerb
 * Copyright (C) 2025 CatzCatzCatz
 *
 * Originally contributed to the 35 Below Project
 * Made available under the terms of the CC BY-NC-SA 3.0
 * Full terms available in the "LICENSE" file or at:
 * http://creativecommons.org/licenses/by-nc-sa/3.0/us/
 */

ABSTRACT_TYPE(/datum/news_publisher)
/datum/news_publisher
	var/id = "coder"
	var/name = "Coder Cave"
	var/body = null
	var/frontier_native = FALSE

/datum/news_publisher/example
	id = "example"
	name = "The Examples"
	body = null
	frontier_native = FALSE
