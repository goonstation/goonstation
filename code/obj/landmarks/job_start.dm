var/global/list/job_start_locations = list()

/obj/landmark/start
	name = "start"
	icon_state = "player-start"
	add_to_landmarks = FALSE
	var/static/list/aliases = list(
		"Mechanic" = "Engineer"
	)

	init(delay_qdel=FALSE)
		if(src.name in src.aliases)
			src.name = src.aliases[src.name]
		if (job_start_locations)
			if (!islist(job_start_locations[src.name]))
				job_start_locations[src.name] = list(src.loc)
			else
				job_start_locations[src.name] += src.loc
		..()

/* ===== Station Jobs ===== */

/obj/landmark/start/job
	icon = 'icons/map-editing/job_start.dmi'

// Command

/obj/landmark/start/job/captain
	name = "Captain"
	icon_state = "captain"

/obj/landmark/start/job/head_of_personnel
	name = "Head of Personnel"
	icon_state = "head_of_personnel"

/obj/landmark/start/job/head_of_security
	name = "Head of Security"
	icon_state = "head_of_security"

/obj/landmark/start/job/medical_director
	name = "Medical Director"
	icon_state = "medical_director"

/obj/landmark/start/job/research_director
	name = "Research Director"
	icon_state = "research_director"

/obj/landmark/start/job/chief_engineer
	name = "Chief Engineer"
	icon_state = "chief_engineer"

// Civillian

/obj/landmark/start/job/assistant
	name = "Staff Assistant"
	icon_state = "assistant"

/obj/landmark/start/job/clown
	name = "Clown"
	icon_state = "clown"

/obj/landmark/start/job/chef
	name = "Chef"
	icon_state = "chef"

/obj/landmark/start/job/bartender
	name = "Bartender"
	icon_state = "bartender"

/obj/landmark/start/job/botanist
	name = "Botanist"
	icon_state = "botanist"

/obj/landmark/start/job/rancher
	name = "Rancher"
	icon_state = "rancher"

/obj/landmark/start/job/janitor
	name = "Janitor"
	icon_state = "janitor"

/obj/landmark/start/job/chaplain
	name = "Chaplain"
	icon_state = "chaplain"

/obj/landmark/start/job/mail_courier
	name = "Mail Courier"
	icon_state = "mail_courier"

// Engineering

/obj/landmark/start/job/engineer
	name = "Engineer"
	icon_state = "engineer"

/obj/landmark/start/job/technical_trainee
	name = "Technical Trainee"
	icon_state = "technical_trainee"

/obj/landmark/start/job/miner
	name = "Miner"
	icon_state = "miner"

/obj/landmark/start/job/quartermaster
	name = "Quartermaster"
	icon_state = "quartermaster"

// Med/Sci

/obj/landmark/start/job/medical_doctor
	name = "Medical Doctor"
	icon_state = "medical_doctor"

/obj/landmark/start/job/medical_trainee
	name = "Medical Trainee"
	icon_state = "medical_trainee"

/obj/landmark/start/job/geneticist
	name = "Geneticist"
	icon_state = "geneticist"

/obj/landmark/start/job/roboticist
	name = "Roboticist"
	icon_state = "roboticist"

/obj/landmark/start/job/pharmacist
	name = "Pharmacist"
	icon_state = "pharmacist"

/obj/landmark/start/job/scientist
	name = "Scientist"
	icon_state = "scientist"

/obj/landmark/start/job/research_trainee
	name = "Research Trainee"
	icon_state = "research_trainee"

// Security
/obj/landmark/start/job/security_officer
	name = "Security Officer"
	icon_state = "security_officer"

/obj/landmark/start/job/security_assistant
	name = "Security Assistant"
	icon_state = "security_assistant"

/obj/landmark/start/job/detective
	name = "Detective"
	icon_state = "detective"

// Silicons
/obj/landmark/start/job/AI
	name = "AI"
	icon_state = "ai"

/obj/landmark/start/job/cyborg
	name = "Cyborg"
	icon_state = "cyborg"

// Gimmick / Job of the day

// Podwars
/obj/landmark/start/job/podwars/NT
	name = "NanoTrasen Pod Pilot"
	icon_state = "pod_nt"

/obj/landmark/start/job/podwars/NT/commander
	name = "NanoTrasen Pod Commander"
	icon_state = "pod_nt_commander"

/obj/landmark/start/job/podwars/syndie
	name = "Syndicate Pod Pilot"
	icon_state = "pod_syndie"

/obj/landmark/start/job/podwars/syndie/commander
	name = "Syndicate Pod Commander"
	icon_state = "pod_syndie_commander"

/* ===== Late Join ===== */

/obj/landmark/start/latejoin
	icon_state = "latejoin"
	name = LANDMARK_LATEJOIN
	add_to_landmarks = TRUE

/obj/landmark/latejoin_missile
	name = "missile latejoin spawn marker"
	name_override = LANDMARK_LATEJOIN_MISSILE
	icon_state = "x"
	dir = NORTH

	New()
		src.data = src.dir // save dir
		..()
	north
		name = "missile latejoin spawn marker (north)"
		dir = NORTH

/obj/landmark/latejoin_job
	name = "latejoin spawn marker"
	icon_state = "x"

/obj/landmark/latejoin_job/radio_show_host
	name = "Radio Show Host Spawn"
	name_override = LANDMARK_RADIO_SHOW_HOST_SPAWN

/obj/landmark/latejoin_job/journalist
	name = "Journalist Spawn"
	name_override = LANDMARK_JOURNALIST_SPAWN

/obj/landmark/latejoin_job/actor
	name = "Actor Spawn"
	name_override = LANDMARK_ACTOR_SPAWN

/obj/landmark/latejoin_job/influencer
	name = "Influencer Spawn"
	name_override = LANDMARK_INFLUENCER_SPAWN

// Santa!!!!!!!
/obj/landmark/santa
	name = LANDMARK_SANTA
	icon_state = "wizard"
