/*
 * Copyright (C) 2025 DisturbHerb
 * Copyright (C) 2010,2016,2020-2025 Goonstation Contributors
 *
 * Contributed to the 35 Below Project, derived at least 1.0%
 * from code in Goonstation available through the terms of the
 * CreativeCommons BY-NC-SA 3.0 United States License ONLY.
 * Full terms available in the "LICENSE" file or at:
 * http://creativecommons.org/licenses/by-nc-sa/3.0/us/
 */

var/global/datum/newsreader_article_controller/newsreader_article_controller
var/global/past_command_announcements = ""

proc/instantiate_news_system()
	global.newsreader_article_controller = new()
	global.newsreader_article_controller.article_list = global.newsreader_article_controller.get_articles(file2text('strings/newsreader_articles.txt'))

/datum/newsreader_article_controller
	var/list/datum/newsreader_article/article_list = list()
	var/list/datum/news_publisher/publisher_list = list()
	var/list/serialized_article_list = list()
	var/list/serialized_publisher_list = list()

/datum/newsreader_article_controller/disposing()
	for (var/article in src.article_list)
		qdel(article)
	..()

/datum/newsreader_article_controller/proc/get_articles(article_text)
	if (!article_text)
		logDiary("Failed to get newsreader articles.")
		CRASH("Failed to get newsreader articles.")

	for (var/datum/newsreader_article/old_article in src.article_list)
		qdel(old_article)
	for (var/datum/news_publisher/publisher in src.publisher_list)
		qdel(publisher)
	src.serialized_article_list = list()
	src.serialized_publisher_list = list()

	for (var/publisher_type in concrete_typesof(/datum/news_publisher))
		var/datum/news_publisher/instantiated_publisher = new publisher_type
		src.publisher_list += instantiated_publisher
		src.serialized_publisher_list[instantiated_publisher.id] = list(
			"name" = instantiated_publisher.name,
			"body" = instantiated_publisher.body,
		)

	var/list/lines = splittext(article_text, "\n")
	var/list/datum/newsreader_article/article_buffer = list()
	var/publisher_buffer = null
	var/headline_buffer = null
	var/subtitle_buffer = null
	var/author_buffer = null
	var/date_buffer = null
	var/body_buffer = null
	var/censored_by_buffer = null
	for (var/line_number in 1 to length(lines))
		var/line = lines[line_number]
		if (!line)
			continue
		switch(copytext(line, 1, 7))
			if ("(publ)")
				publisher_buffer = copytext(line, 7, 0)
			if ("(head)")
				headline_buffer = copytext(line, 7, 0)
			if ("(subt)")
				subtitle_buffer = copytext(line, 7, 0)
			if ("(auth)")
				author_buffer = copytext(line, 7, 0)
			if ("(cnby)")
				censored_by_buffer = copytext(line, 7, 0)
			if ("(date)")
				var/day = copytext(line, 7, 10)
				switch(day)
					if("sun")
						date_buffer += "Sunday, "
					if("mon")
						date_buffer += "Monday, "
					if("tue")
						date_buffer += "Tuesday, "
					if("wed")
						date_buffer += "Wednesday, "
					if("thu")
						date_buffer += "Thursday, "
					if("fri")
						date_buffer += "Friday, "
					if("sat")
						date_buffer += "Saturday, "
					else
						date_buffer += "Whoopsday, "
				var/month = copytext(line, 11, 14)
				switch(month)
					if("jan")
						date_buffer += "January "
					if("feb")
						date_buffer += "February "
					if("mar")
						date_buffer += "March "
					if("apr")
						date_buffer += "April "
					if("may")
						date_buffer += "May "
					if("jun")
						date_buffer += "June "
					if("jul")
						date_buffer += "July "
					if("aug")
						date_buffer += "August "
					if("sep")
						date_buffer += "September "
					if("oct")
						date_buffer += "October "
					if("nov")
						date_buffer += "November "
					if("dec")
						date_buffer += "December "
					else
						date_buffer += "Whoops"
				var/date1 = copytext(line, 15, 16)
				var/date2 = copytext(line, 16, 17)
				switch(date1)
					if("0")
						date_buffer += date2
						switch(date2)
							if("1")
								date_buffer += "st, "
							if("2")
								date_buffer += "nd, "
							if("3")
								date_buffer += "rd, "
							else
								date_buffer += "th, "
					if("1")
						date_buffer += "[date1][date2]th, "
					else
						date_buffer += date1
						date_buffer += date2
						switch(date2)
							if("1")
								date_buffer += "st, "
							if("2")
								date_buffer += "nd, "
							if("3")
								date_buffer += "rd, "
							else
								date_buffer += "th, "
				date_buffer += "20[copytext(line, 18)]"
			if ("(body)")
				if (!publisher_buffer || !date_buffer)
					CRASH("Incorrectly formatted news article input at line [line_number]! Unable to generate articles from this point onwards!")
				body_buffer = copytext(line, 7, 0)
				var/datum/newsreader_article/new_article = new(publisher_buffer, headline_buffer, subtitle_buffer, author_buffer, date_buffer, \
					body_buffer, censored_by_buffer)
				if (new_article)
					article_buffer += new_article
				else
					CRASH("Tried to generate null news article (Headline: [headline_buffer])!")
				publisher_buffer = null
				headline_buffer = null
				subtitle_buffer = null
				author_buffer = null
				date_buffer = null
				body_buffer = null
	return article_buffer

/datum/newsreader_article
	var/id = null
	var/headline = null
	var/publisher_id = "coder"
	var/subtitle = null
	var/author = null
	var/date = "Tuesday, April 01st, 2053"
	var/body = null
	var/censored_by = null

/datum/newsreader_article/New(incoming_publisher, incoming_headline, incoming_subtitle, incoming_author, incoming_date, incoming_body, incoming_censored_by)
	..()
	src.headline = incoming_headline
	src.subtitle = incoming_subtitle
	src.publisher_id = incoming_publisher
	src.author = incoming_author
	src.date = incoming_date
	src.body = incoming_body
	src.censored_by = incoming_censored_by
	if (!src.publisher_id)
		CRASH("Unable to generate /datum/newsreader_article! A mandatory parameter (publisher) is missing!")
	src.id = "[ckeyEx(src.publisher_id)]_[copytext(ckeyEx(src.headline), 1, 10)]_[ckeyEx(src.date)]"
	var/publisher_path = text2path("/datum/news_publisher/[src.publisher_id]")
	if (!ispath(publisher_path, /datum/news_publisher))
		CRASH("Publisher ([src.publisher_id]) outputed an invalid type! Unable to assign publisher to article [src.id]!")
	global.newsreader_article_controller.serialized_article_list[src.id] = list(
		"id" = src.id,
		"headline" = src.headline,
		"subtitle" = src.subtitle,
		"publisherID" = src.publisher_id,
		"author" = src.author,
		"date" = src.date,
		"body" = src.body,
		"censored_by" = src.censored_by
	)
