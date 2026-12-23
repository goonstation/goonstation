
/obj/item/device/radio/headset
	name = "radio headset"
	icon = 'icons/obj/clothing/item_ears.dmi'
	wear_image_icon = 'icons/mob/clothing/ears.dmi'
	icon_state = "headset"
	inhand_image_icon = 'icons/mob/inhand/hand_headgear.dmi'
	item_state = "headset"
	w_class = W_CLASS_TINY
	rand_pos = 0
	var/protective_temperature = 0
	speaker_range = 0
	initial_speaker_enabled = TRUE
	desc = "A standard-issue device that can be worn on a crewmember's ear to allow hands-free communication with the rest of the crew."
	flags = TABLEPASS | CONDUCT
	icon_override = "civ"
	icon_tooltip = "Civilian"
	wear_layer = MOB_EARS_LAYER
	duration_remove = 1.5 SECONDS
	duration_put = 1.5 SECONDS
	microphone_listen_input = LISTEN_INPUT_OUTLOUD_RANGE_0
	var/obj/item/device/radio_upgrade/current_upgrade = null
	hardened = 0

	attackby(obj/item/O, mob/user)
		if (istype(O, /obj/item/device/radio_upgrade))
			var/obj/item/device/radio_upgrade/R = O
			if (src.current_upgrade)
				boutput(user, SPAN_ALERT("\The [src] already has [src.current_upgrade] installed! It doesn't have room for any more!"))
				return

			src.install_radio_upgrade(R)
			logTheThing(LOG_STATION, user, "installs [O]([O.type]) into their [src]([src.type])")
			boutput(user, SPAN_NOTICE("You install [R] into [src]."))
			playsound(src.loc , 'sound/items/Deconstruct.ogg', 80, 0)
			user.u_equip(R)

		else if (issnippingtool(O) && src.current_upgrade)
			boutput(user, SPAN_NOTICE("You begin removing [src.current_upgrade] from [src]."))
			if (!do_after(user, 2 SECONDS))
				boutput(user, SPAN_ALERT("You were interrupted!."))
				return
			boutput(user, SPAN_NOTICE("You remove [src.current_upgrade] from [src]."))
			playsound(src.loc , 'sound/items/Deconstruct.ogg', 80, 0)
			user.put_in_hand_or_drop(src.current_upgrade)
			src.remove_radio_upgrade()
		..()

	emp_act()
		. = ..()
		src.emp = TRUE
		src.visible_message(SPAN_ALERT("[src] sparks and goes silent!")) // Alert the wearer that their headset is busted

		// After a certain amount of time, toggle speaker back on
		SPAWN(90 SECONDS)
			if (src.emp)
				src.visible_message(SPAN_NOTICE("[src] automatically toggles back on!"))
				src.emp = FALSE
				src.toggle_speaker(initial_speaker_enabled)

	proc/install_radio_upgrade(var/obj/item/device/radio_upgrade/R)
		if (src.current_upgrade)
			return

		src.current_upgrade = R
		for (var/frequency in R.secure_frequencies)
			if (!(frequency in src.secure_frequencies))
				src.set_secure_frequency(frequency, R.secure_frequencies[frequency])
		for (var/class in R.secure_classes)
			if (!(class in src.secure_classes))
				src.secure_classes[class] = R.secure_classes[class]

		src.set_secure_frequencies(src)
		R.set_loc(src)

	proc/remove_radio_upgrade()
		src.current_upgrade = null

		var/obj/item/device/radio/headset/headset = new src.type
		src.secure_frequencies = headset.secure_frequencies
		src.secure_classes = headset.secure_classes
		for(var/sayToken in src.secure_connections)
			src.secure_connections[sayToken].RemoveComponent()
			src.secure_connections.Remove(sayToken)
		src.set_secure_frequencies()

/obj/item/device/radio/headset/wizard
	name = "wizard headset"
	desc = "A headset reversed engineered by only the highest of archmages for use by wizards. Immune to EMPs."
	icon_state = "wizard headset"
	secure_frequencies = list("w" = RADIO::FREQ::WIZARD)
	icon_override = "wizard"
	icon_tooltip = "Wizard"

	emp_act()
		return //hax

/obj/item/device/radio/headset/command
	name = "command headset"
	desc = "A radio headset capable of communicating over the Command frequency, for use by support staff."
	icon_state = "command headset"
	secure_frequencies = list("h" = RADIO::FREQ::COMMAND)
	icon_override = "head"
	icon_tooltip = "Head of Staff"

/obj/item/device/radio/headset/command/ai
	name = "\improper AI headset"
	desc = "A radio headset capable of communicating over additional, secure frequencies. This one seems designed for an AI."
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		"a" = RADIO::FREQ::INTERCOM::AI,
		)
	icon_override = "ai"
	icon_tooltip = "Artificial Intelligence"

/obj/item/device/radio/headset/command/nt
	name = "\improper NanoTrasen headset"
	desc = "Issued to NanoTrasen ancillaries, this radio headset can access several secure radio channels."
	icon_tooltip = "NanoTrasen Ancillary"
	icon_override = "nt"
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		)

/obj/item/device/radio/headset/command/nt/commander
	name = "\improper NanoTrasen Commander headset"
	desc = "Issued to NanoTrasen Commanders, this radio headset can access several secure radio channels."
	icon_tooltip = "NanoTrasen Commander"
	icon_override = "ntboss"
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		)

/obj/item/device/radio/headset/command/nt/consultant
	name = "\improper NanoTrasen Consultant headset"
	icon_tooltip = "NanoTrasen Security Consultant"
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		)

/obj/item/device/radio/headset/command/nt/special_operative
	name = "\improper NanoTrasen Operative headset"
	icon_tooltip = "NanoTrasen Special Operative"
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		)

/obj/item/device/radio/headset/command/nt/engineer
	name = "\improper NanoTrasen Engineer headset"
	icon_tooltip = "NanoTrasen Emergency Repair Technician"
	icon_override = "nt_eng"
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		"e" = RADIO::FREQ::ENGINEERING,
		)

/obj/item/device/radio/headset/command/nt/medic
	name = "\improper NanoTrasen Medic headset"
	icon_tooltip = "NanoTrasen Emergency Medic"
	icon_override = "nt_med"
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		"m" = RADIO::FREQ::MEDICAL,
		)

/obj/item/device/radio/headset/command/nt/janitor
	name = "\improper NanoTrasen Janitor headset"
	icon_tooltip = "NanoTrasen Emergency Sanitizer"
	icon_override = "nt" //unique sprite coming in another PR, for now this is funny
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		"c" = RADIO::FREQ::CIVILIAN
		)

/obj/item/device/radio/headset/command/inspector
	name = "inspector's headset"
	desc = "A radio headset capable of communicating over the Command frequency, for use by official Inspectors."
	icon_override = "inspector"
	icon_tooltip = "Inspector"
	secure_frequencies = list(
		"n" = RADIO::FREQ::NANOTRASEN,
		"h" = RADIO::FREQ::COMMAND,
		)

/obj/item/device/radio/headset/command/captain
	name = "captain's headset"
	desc = "So the captain can know exactly what's going on around the station while doing nothing about any of it."
	icon_state = "captain headset"
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		)
	icon_override = "cap"
	icon_tooltip = "Captain"

/obj/item/device/radio/headset/command/radio_show_host
	name = "radio show host's headphones"
	desc = "This is a pair of wireless studio headphones with a pastel retro look and a flip-down mic. Either someone's really passionate about their work, or they want to look old-school. Maybe both!"
	icon_state = "radio"
	secure_frequencies = list(
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		)
	icon_override = "rh"
	icon_tooltip = "Radio Show Host"

	setupProperties()
		..()
		setProperty("disorient_resist_ear", 20)

/obj/item/device/radio/headset/command/comm_officer
	name = "communications officer's headset"
	desc = "Used by the communications officer, this headset can communicate over multiple secure frequencies. These things have been a rare sight as of late."
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		)
	icon_override = "co"
	icon_tooltip = "Communications Officer"

/obj/item/device/radio/headset/command/hos
	name = "head of security's headset"
	desc = "This headset has been worn by selfless heroes, cold-blooded killers, and everything in between. Where do you fall on that spectrum?"
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		)
	icon_override = "hos"
	icon_tooltip = "Head of Security"

/obj/item/device/radio/headset/command/hop
	name = "head of personnel's headset"
	desc = "The HoP cannot listen or speak on the security frequency anymore, not since the incident."
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		)
	icon_override = "hop"
	icon_tooltip = "Head of Personnel"

/obj/item/device/radio/headset/command/rd
	name = "research director's headset"
	desc = "This headset can receive on the Medical channel in addition to other secure frequencies. The 'sci' part of 'medsci'."
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		)
	icon_override = "rd"
	icon_tooltip = "Research Director"

/obj/item/device/radio/headset/command/md
	name = "medical director's headset"
	desc = "This headset can receive on the Research channel in addition to other secure frequencies. The 'med' part of 'medsci'."
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		)
	icon_override = "md"
	icon_tooltip = "Medical Director"

/obj/item/device/radio/headset/command/ce
	name = "chief engineer's headset"
	desc = "Do you hear it? The fires are roaring. The generator hungers."
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"e" = RADIO::FREQ::ENGINEERING,
		)
	icon_override = "ce"
	icon_tooltip = "Chief Engineer"

/obj/item/device/radio/headset/security
	name = "security headset"
	desc = "Worn by security officers, this thing could cause real problems in the wrong ears."
	icon_state = "sec headset"
	secure_frequencies = list("g" = RADIO::FREQ::SECURITY)
	icon_override = "sec"
	icon_tooltip = "Security"
	tooltip_flags = REBUILD_USER

	get_desc(dist, mob/user)
		if (user.mind.is_antagonist())
			. += SPAN_ALERT("<b>Good.</b> ")
		else
			. += "Keep it safe! "
		. += ..()
/obj/item/device/radio/headset/detective
	name = "detective's headset"
	desc = "In addition to having access to the Security radio channel, this headset also features private frequency that's suited for only the sneakiest sleuthing."
	icon_state = "sec headset" //I see no use for a special sprite for the det headset itself.
	secure_frequencies = list(
		"g" = RADIO::FREQ::SECURITY,
		"t" = RADIO::FREQ::DETECTIVE,
		)
	icon_override = "det" //neat little magnifying glass sprite I made
	icon_tooltip = "Detective"

/obj/item/device/radio/headset/engineer
	name = "engineering headset"
	desc = "They stopped spending extra money trying to make these heat-resistant a while ago."
	icon_state = "engine headset"
	secure_frequencies = list("e" = RADIO::FREQ::ENGINEERING)
	icon_override = "eng"
	icon_tooltip = "Engineer"

/obj/item/device/radio/headset/medical
	name = "medical headset"
	desc = "Nominally worn by the trained staff of the medbay, this headset can be counted on to either be utterly silent or to be squawking constantly at any given moment."
	icon_state = "med headset"
	wear_state = "med headset"
	secure_frequencies = list("m" = RADIO::FREQ::MEDICAL)
	icon_override = "med"
	icon_tooltip = "Medical"

/obj/item/device/radio/headset/medical/genetics
	name = "genetics headset"
	desc = "Nominally worn by the statues of the genetics lab, this headset can be counted on to either be begging for scans or to be untouched the whole shift!"
	icon_state = "gene headset"
	icon_override = "gene"
	icon_tooltip = "Geneticist"

/obj/item/device/radio/headset/medical/robotics
	name = "robotics headset"
	icon_state = "robo headset"
	icon_override = "robotics"
	icon_tooltip = "Roboticist"

/obj/item/device/radio/headset/pharmacist
	name = "pharmaceutical headset"
	desc = "One of the most commonly produced headsets by Nanotrasen, despite the comparably low hire rates of pharmacists."
	icon_state = "pharmacist headset"
	wear_state = "med headset"
	secure_frequencies = list("m" = RADIO::FREQ::MEDICAL, "r" = RADIO::FREQ::RESEARCH)
	icon_override = "pharmacist"
	icon_tooltip = "Pharmacist"

/obj/item/device/radio/headset/research
	name = "research headset"
	desc = "A science headset, for science. Whether directly or by proxy, these are frequently burned, exploded, corroded, dissolved, shot, and teleported, to name a few."
	icon_state = "research headset"
	secure_frequencies = list("r" = RADIO::FREQ::RESEARCH)
	icon_override = "sci"
	icon_tooltip = "Scientist"

/obj/item/device/radio/headset/civilian
	name = "civilian headset"
	desc = "These headsets are used by the civilian staff, who are employed to keep the station clean, fed, and productive. As if."
	icon_state = "civ headset"
	wear_state = "civ headset" //So the unique ones keep the civilian worn icon
	secure_frequencies = list("c" = RADIO::FREQ::CIVILIAN)
	icon_tooltip = "Civilian"

/obj/item/device/radio/headset/civilian/chaplain
	name = "chaplain headset"
	desc = "For communication with higher powers, the clown, or both." // Higher powers, aka Command.
	icon_override = "chaplain"
	icon_state = "chaplain headset"
	secure_frequencies = list("c" = RADIO::FREQ::CIVILIAN, "m" = RADIO::FREQ::MEDICAL)
	icon_tooltip = "Chaplain"

/obj/item/device/radio/headset/civilian/hydroponics
	name = "hydroponics headset"
	desc = "Unlike money, these do not grow on trees."
	icon_override = "hydroponics"
	icon_state = "hydroponics headset"
	icon_tooltip = "Hydroponics"

/obj/item/device/radio/headset/civilian/catering
	name = "catering headset"
	desc = "Used by catering staff to request plants from hydroponics, but they're probably too busy growing weed"
	icon_override = "catering"
	icon_state = "catering headset"
	icon_tooltip = "Catering"

/obj/item/device/radio/headset/civilian/janitor
	name = "janitor headset"
	desc = "A headset perfect for hearing the clown's cry over spilt milk. It is polished so well you can see your face in it."
	icon_override = "janitor"
	icon_state = "janitor headset"
	icon_tooltip = "Janitor"

/obj/item/device/radio/headset/shipping
	name = "shipping headset"
	desc = "Used by the station's quartermasters, who move freight and master the art of watching numbers go up and down."
	icon_state = "shipping headset"
	secure_frequencies = list(
	"e" = RADIO::FREQ::ENGINEERING,
	"c" = RADIO::FREQ::CIVILIAN)
	icon_override = "qm"
	icon_tooltip = "Quartermaster"

/obj/item/device/radio/headset/miner
	name = "mining headset"
	desc = "Rumor has it that these grow naturally in space, typically alongside discarded breath masks or space suits drenched in human blood. Nature is beautiful."
	icon_state = "shipping headset"
	secure_frequencies = list(
	"e" = RADIO::FREQ::ENGINEERING)
	icon_override = "Min"
	icon_tooltip = "Miner"

/obj/item/device/radio/headset/mail
	name = "mail courier's headset"
	desc = "In a land of belt hells, the pit fiend is king."
	icon_state = "command headset"
	secure_frequencies = list(
	"h" = RADIO::FREQ::COMMAND,
	"c" = RADIO::FREQ::CIVILIAN)
	icon_override = "mail"
	icon_tooltip = "Mail Courier"

TYPEINFO(/obj/item/device/radio/headset/clown)
	start_listen_modifiers = list(LISTEN_MODIFIER_RADIO, LISTEN_MODIFIER_COMIC_SANS)

/obj/item/device/radio/headset/clown
	name = "clown's headset"
	desc = "Anybody using this headset is unlikely to be taken seriously."
	icon_state = "clown headset"
	icon_override = "clown"
	icon_tooltip = "Clown"
	secure_frequencies = list("c" = RADIO::FREQ::CIVILIAN)

/obj/item/device/radio/headset/clown/blue
	name = "blue clown's headset"
	icon_state = "blue clown headset"
	icon_override = "clown_blue"
	icon_tooltip = "Blue Clown"

/obj/item/device/radio/headset/clown/purple
	name = "purple clown's headset"
	icon_state = "purple clown headset"
	icon_override = "clown_purple"
	icon_tooltip = "Purple Clown"

/obj/item/device/radio/headset/clown/yellow
	name = "yellow clown's headset"
	icon_state = "yellow clown headset"
	icon_override = "clown_yellow"
	icon_tooltip = "Blue Clown"

/obj/item/device/radio/headset/clown/pink
	name = "pink clown's headset"
	icon_state = "pink clown headset"
	wear_state = "clown headset"
	icon_override = "clown_pink"
	icon_tooltip = "Pink Clown"

/obj/item/device/radio/headset/clown/green
	name = "green clown's headset"
	icon_state = "green clown headset"
	icon_override = "clown_green"
	icon_tooltip = "Green Clown"

/obj/item/device/radio/headset/ghost_buster
	name = "\improper Ghost Buster's headset"
	desc = "So you can hear those who are calling you when there's something strange in their department."
	icon_state = "multi headset"
	secure_frequencies = list(
		"h" = RADIO::FREQ::COMMAND,
		"g" = RADIO::FREQ::SECURITY,
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		)
	icon_override = "hunter_ghost"
	icon_tooltip = "Ghost Buster"

/obj/item/device/radio/hall_monitor
	name = "Hall monitor's radio"
	desc = "So you can listen to(eavesdrop on) station security(drama)."
	icon_state = "radio"
	has_microphone = FALSE
	frequency = RADIO::FREQ::SECURITY
	locked_frequency = TRUE
	speaker_range = 0

/obj/item/device/radio/commentator
	name = "commentator radio"
	icon_state = "radio"
	chat_class = RADIO::CSS::COMMAND
	locked_frequency = TRUE
	icon_tooltip = "Commentator Radio"

/obj/item/device/radio/headset/commentator
	name = "commentator headset"
	icon_state = "command headset"
	icon_override = "commentator"
	chat_class = RADIO::CSS::COMMAND
	locked_frequency = TRUE
	icon_tooltip = "Commentator"
	secure_frequencies = list("z" = 555)
	secure_classes = list("z" = RADIO::CSS::SYNDICATE)

/obj/item/device/radio/headset/werewolf_hunter
	name = "\improper Werewolf Hunter's headset"
	desc = "To hear the cries of the downtrodden, those defenseless against The Beast."
	icon_state = "multi headset"
	secure_frequencies = list(
		"g" = RADIO::FREQ::SECURITY,
		"e" = RADIO::FREQ::ENGINEERING,
		"r" = RADIO::FREQ::RESEARCH,
		"m" = RADIO::FREQ::MEDICAL,
		"c" = RADIO::FREQ::CIVILIAN,
		)
	icon_override = "hunter_wolf"
	icon_tooltip = "Werewolf Hunter"

/obj/item/device/radio/headset/syndicate
	name = "radio headset"
	desc = "A radio headset that is also capable of communicating over- wait, isn't that frequency illegal?"
	icon_state = "headset"
	chat_class = RADIO::CSS::SYNDICATE
	secure_frequencies = list("z" = RADIO::FREQ::SYNDICATE)
	protected_radio = TRUE // Ops can spawn with the deaf trait.
	icon_override = "syndie"
	icon_tooltip = "Syndicate Operative"

	New()
		..()
		SPAWN(1 SECOND)
			src.frequency = RADIO::FREQ::SYNDICATE // let's see if this stops rounds from being ruined every fucking time

/obj/item/device/radio/headset/syndicate/operative
	name = "\improper Syndicate Operative headset"
	desc = "The fearsome radio of a Syndicate Operative."
	icon_state = "syndie headset"

/obj/item/device/radio/headset/syndicate/leader
	name = "\improper Syndicate Commander headset"
	desc = "The fearsome radio of a Syndicate Commander."
	icon_state = "syndieboss headset"
	wear_state = "syndie headset"
	icon_override = "syndieboss"
	icon_tooltip = "Syndicate Commander"

/obj/item/device/radio/headset/syndicate/vip
	name = "\improper Syndicate VIP headset"
	desc = "The gaudy radio of a Syndicate VIP."
	icon_state = "syndievip headset"
	icon_override = "syndie_vip"
	icon_tooltip = "Syndicate VIP"

/obj/item/device/radio/headset/syndicate/infil
	name = "radio headset"
	desc = "A standard-issue device that can be worn on a crewmember's ear to allow hands-free communication with the rest of the crew."
	icon_state = "headset"
	chat_class = null
	icon_override = "civ"
	icon_tooltip = "Civilian"
	tooltip_flags = REBUILD_USER
	SYNDICATE_STEALTH_DESCRIPTION("This one is commonly issued to Syndicate Infiltrators, having access to the secure frequency while remaining discreet.")

/obj/item/device/radio/headset/syndicate/bard
	name = "modified military headset"
	desc = "A two-way radio headset designed to protect the wearer from dangerous levels of noise from guns, woofers, and tweeters."
	secure_frequencies = list("z" = RADIO::FREQ::SYNDICATE, "l"=RADIO::FREQ::LOUDSPEAKERS)
	icon_state = "bard"
	wear_state = "comtac"

	New()
		START_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

	setupProperties()
		..()
		setProperty("disorient_resist_ear", 100)

	pickup(mob/user)
		if(isvirtual(user))
			SPAWN(0)
				var/obj/item/clothing/ears/plugs = new /obj/item/clothing/ears/earmuffs/earplugs(src.loc)
				plugs.name = src.name
				plugs.desc = src.desc
				plugs.icon_state = src.icon_state
				user.u_equip(src)
				qdel(src)
				user.put_in_hand_or_drop(plugs)

	disposing()
		STOP_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

/obj/item/device/radio/headset/syndicate/comtac
	name = "military headset"
	icon_state = "comtac"
	desc = "A two-way radio headset designed to protect the wearer from dangerous levels of noise during gunfights."

	New()
		START_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

	setupProperties()
		..()
		setProperty("disorient_resist_ear", 100)

	disposing()
		STOP_TRACKING_CAT(TR_CAT_NUKE_OP_STYLE)
		..()

/obj/item/device/radio/headset/changeling //spooky
	name = "changeling headset"
	desc = "You shouldn't be seeing this. Call 1-800-IMCODER."
	icon_state = "headset"
	chat_class = RADIO::CSS::SYNDICATE
	locked_frequency = TRUE
	protected_radio = TRUE
	icon_override = "ling"
	icon_tooltip = "Unnatural Voice"

/obj/item/device/radio/headset/pirate
	name = "radio headset"
	desc = "A radio headset that is also capable of communicating over- wait, isn't that frequency illegal?"
	icon_state = "headset"
	chat_class = RADIO::CSS::SYNDICATE
	locked_frequency = TRUE
	secure_frequencies = list("p" = RADIO::FREQ::PIRATE)
	protected_radio = TRUE
	icon_override = "pirate"
	icon_tooltip = "Space Pirate"

	New()
		..()
		SPAWN(1 SECOND)
			src.frequency = RADIO::FREQ::PIRATE

	first_mate
		icon_override = "pirate_first_mate"
		icon_tooltip = "Space Pirate First Mate"

	captain
		icon_override = "pirate_captain"
		icon_tooltip = "Space Pirate Captain"

/obj/item/device/radio/headset/deaf
	name = "auditory headset"
	desc = "A radio headset that also interfaces with the ear canal, allowing the deaf to hear normally while wearing it."
	icon_state = "deaf headset"
	item_state = "headset"
	block_hearing_when_worn = HEARING_ANTIDEAF

/obj/item/device/radio/headset/multifreq
	name = "multi-frequency headset"
	desc = "A radio headset that can communicate over multiple customizable channels."
	icon_state = "multi headset"
	secure_frequencies = list("q" = RADIO::FREQ::MULTI)

/obj/item/device/radio/headset/multifreq/attack_self(mob/user as mob)
	src.add_dialog(user)
	var/t1
	if (src.b_stat)
		t1 = {"
-------<BR>
Green Wire: <A href='byond://?src=\ref[src];wires=4'>[src.wires & 4 ? "Cut" : "Mend"] Wire</A><BR>
Red Wire:   <A href='byond://?src=\ref[src];wires=2'>[src.wires & 2 ? "Cut" : "Mend"] Wire</A><BR>
Blue Wire:  <A href='byond://?src=\ref[src];wires=1'>[src.wires & 1 ? "Cut" : "Mend"] Wire</A><BR>"}
	else
		t1 = "-------"
	var/dat = {"
<TT>
Microphone [src.microphone_enabled ? "<A href='byond://?src=\ref[src];talk=0'>Always on</A>" : "<A href='byond://?src=\ref[src];talk=1'>Push to talk</A>"]<BR>
Speaker: [src.speaker_enabled ? "<A href='byond://?src=\ref[src];listen=0'>On</A>" : "<A href='byond://?src=\ref[src];listen=1'>Off</A>"]<BR>
Frequency:
<A href='byond://?src=\ref[src];freq=-10'>-</A>
<A href='byond://?src=\ref[src];freq=-2'>-</A>
[format_frequency(src.frequency)]
<A href='byond://?src=\ref[src];freq=2'>+</A>
<A href='byond://?src=\ref[src];freq=10'>+</A><BR>
Secure Frequency:
<A href='byond://?src=\ref[src];sfreq=-10'>-</A>
<A href='byond://?src=\ref[src];sfreq=-2'>-</A>
[format_frequency(src.secure_frequencies["h"])]
<A href='byond://?src=\ref[src];sfreq=2'>+</A>
<A href='byond://?src=\ref[src];sfreq=10'>+</A><BR>
[t1]
</TT>"}
	user.Browse(dat, "window=radio")
	onclose(user, "radio")
	return

/obj/item/device/radio/headset/multifreq/Topic(href, href_list)
	if (usr.stat)
		return
	if ((usr.contents.Find(src) || in_interact_range(src, usr) && istype(src.loc, /turf)) || (usr.loc == src.loc) || (issilicon(usr)))
		src.add_dialog(usr)
		if (href_list["sfreq"])
			var/new_frequency = sanitize_frequency(text2num_safe("[secure_frequencies["h"]]") + text2num_safe(href_list["sfreq"]))
			set_secure_frequency("h", new_frequency)
	return ..(href, href_list)
