ABSTRACT_TYPE(/datum/job/special/nt)
/datum/job/special/nt
	ui_colour = TGUI_COLOUR_NAVY
	job_category = JOB_NANOTRASEN
	limit = 0
	wages = PAY::IMPORTANT
	//Emergency responders shouldn't be antags
	can_roll_antag = FALSE
	put_id_in_pda = TRUE
	badge = /obj/item/clothing/suit/security_badge/nanotrasen
	receives_implants = list(/obj/item/implant/health/security/anti_mindhack)
	access_string = "Nanotrasen Responder" // "All Access" + Centcom

	slot_back = list(/obj/item/storage/backpack/NT/ERT)
	slot_jump = list(/obj/item/clothing/under/misc/turds)
	slot_foot = list(/obj/item/clothing/shoes/swat)
	slot_glov = list(/obj/item/clothing/gloves/swat/NT)
	slot_ears = list(/obj/item/device/radio/headset/command/nt) //needs their own secret channel
	slot_card = /obj/item/card/id/nanotrasen
	faction = list(FACTION_NANOTRASEN)

	New()
		..()
		if (src.alt_names.len)
			name = pick(src.alt_names)

/datum/job/special/nt/special_operative
	name = "Nanotrasen Special Operative"
	trait_list = list("training_security")
	receives_miranda = TRUE
	slot_belt = list(/obj/item/storage/belt/security/ntso)
	slot_suit = list(/obj/item/clothing/suit/space/ntso)
	slot_head = list(/obj/item/clothing/head/helmet/space/ntso)
	slot_eyes = list(/obj/item/clothing/glasses/nightvision/sechud/flashblocking)
	slot_ears = list(/obj/item/device/radio/headset/command/nt/special_operative)
	slot_mask = list(/obj/item/clothing/mask/gas/NTSO)
	slot_poc1 = list(/obj/item/device/pda2/nt/ntso)
	slot_poc2 = list(/obj/item/storage/ntsc_pouch/ntso)
	items_in_backpack = list(/obj/item/storage/firstaid/regular)

/datum/job/special/nt/commander
	name = "Nanotrasen Commander"
	trait_list = list("training_security", "training_medical")
	wages = PAY::EXECUTIVE //The big boss
	receives_miranda = TRUE
	receives_disk = /obj/item/disk/data/floppy/sec_command/ntboss

	slot_belt = list(/obj/item/swords_sheaths/ntboss)
	slot_jump = list(/obj/item/clothing/under/misc/ntboss)
	slot_suit = list(/obj/item/clothing/suit/space/nanotrasen/pilot/commander)
	slot_head = list(/obj/item/clothing/head/NTberet/commander)
	slot_foot = list(/obj/item/clothing/shoes/swat/heavy)
	slot_eyes = list(/obj/item/clothing/glasses/nt_operative)
	slot_ears = list(/obj/item/device/radio/headset/command/nt/commander)
	slot_mask = list(/obj/item/clothing/mask/gas/NTSO)
	slot_poc1 = list(/obj/item/tank/pocket/extended/oxygen)
	slot_poc2 = list(/obj/item/gun/energy/optio1)
	// gets placed within the mob's id slot by put_id_in_pda, required because they need both of their pockets for the oxy (on spawn readiness is required) & pouch ("correct" slot for pouch)
	items_in_mob = list(/obj/item/device/pda2/nt/commander)
	items_in_backpack = list(/obj/item/storage/firstaid/regular)


/datum/job/special/nt/engineer
	name = "Nanotrasen Emergency Repair Technician"
	trait_list = list("training_engineer")

	slot_belt = list(/obj/item/storage/belt/utility/nt_engineer)
	slot_suit = list(/obj/item/clothing/suit/space/ntso/engineer)
	slot_head = list(/obj/item/clothing/head/helmet/space/ntso/engineer)
	slot_foot = list(/obj/item/clothing/shoes/magnetic)
	slot_eyes = list(/obj/item/clothing/glasses/sunglasses)
	slot_ears = list(/obj/item/device/radio/headset/command/nt/engineer)
	slot_mask = list(/obj/item/clothing/mask/gas/NTSO)
	slot_poc1 = list(/obj/item/tank/pocket/extended/oxygen)
	slot_poc2 = list(/obj/item/storage/ntsc_pouch/engineer)
	// gets placed within the mob's id slot by put_id_in_pda, required because they need both of their pockets for the oxy (on spawn readiness is required) & pouch ("correct" slot for pouch)
	items_in_mob = list(/obj/item/device/pda2/nt/engineer)
	items_in_backpack = list(/obj/item/storage/box/elecrepair,
#ifdef HOTSPOTS_ENABLED
	/obj/item/storage/box/hotspots,
#endif
	/obj/item/sheet/steel/fullstack,
	/obj/item/sheet/glass/reinforced/fullstack
)

/datum/job/special/nt/medic
	name = "Nanotrasen Emergency Paramedic"
	trait_list = list("training_medical")

	slot_back = list(/obj/item/storage/backpack/satchel/NT/ERT)
	slot_belt = list(/obj/item/storage/belt/medical/prepared/NT)
	slot_suit = list(/obj/item/clothing/suit/space/ntso/medic)
	slot_head = list(/obj/item/clothing/head/helmet/space/ntso/medic)
	slot_glov = list(/obj/item/clothing/gloves/latex)
	slot_eyes = list(/obj/item/clothing/glasses/sunglasses)
	slot_ears = list(/obj/item/device/radio/headset/command/nt/medic)
	slot_mask = list(/obj/item/clothing/mask/gas/NTSO)
	slot_poc1 = list(/obj/item/storage/ntsc_pouch/medic)
	slot_poc2 = list(/obj/item/tank/pocket/extended/oxygen)
	/// gets placed within the mob's id slot by put_id_in_pda, required because they need both of their pockets for the oxy (on spawn readiness is required) & pouch ("correct" slot for pouch)
	items_in_mob = list(/obj/item/device/pda2/nt/medical)
	items_in_backpack = list(/obj/item/storage/firstaid/docbag/field_surgeon/NT,
							/obj/item/extinguisher,
							/obj/item/storage/box/casualties)

/datum/job/special/nt/janitor
	name = "Nanotrasen Emergency Sanitizer"

	slot_belt = list(/obj/item/storage/fanny/nanotrasen/janitor)
	slot_suit = list(/obj/item/clothing/suit/space/ntso/janitor)
	slot_head = list(/obj/item/clothing/head/helmet/space/ntso/janitor)
	slot_foot = list(/obj/item/clothing/shoes/galoshes)
	slot_glov = list(/obj/item/clothing/gloves/long)
	slot_eyes = list(/obj/item/clothing/glasses/sunglasses)
	slot_ears = list(/obj/item/device/radio/headset/command/nt/janitor)
	slot_mask = list(/obj/item/clothing/mask/gas/NTSO)
	slot_poc1 = list(/obj/item/storage/ntsc_pouch/janitor)
	slot_poc2 = list(/obj/item/tank/pocket/extended/oxygen)
	/// gets placed within the mob's id slot by put_id_in_pda, required because they need both of their pockets for the oxy (on spawn readiness is required) & pouch ("correct" slot for pouch)
	items_in_mob = list(/obj/item/device/pda2/nt/janitor)
	items_in_backpack = list(/obj/item/mop/nanotrasen,
							/obj/item/broom/nanotrasen)

// Use this one for late respawns to deal with existing antags. they are weaker cause they dont get a laser rifle or frags
/datum/job/special/nt/security_consultant
	name = "Nanotrasen Security Consultant"
	limit = 1 // backup during HELL WEEK. players will probably like it
	unique = TRUE
	wages = PAY::TRADESMAN
	trait_list = list("training_security")
	access_string = "Nanotrasen Security Consultant"
	requires_whitelist = REQUIRES_WHITELIST_ALWAYS
	requires_supervisor_job = "Head of Security"
	counts_as = "Security Officer"
	disallow_respawnees = TRUE
	receives_miranda = TRUE
	put_id_in_pda = FALSE
	rounds_needed_to_play = ROUNDS_MIN_HIGHSEC

	slot_back = list(/obj/item/storage/backpack/NT)
	slot_belt = list(/obj/item/storage/belt/security/ntsc)
	slot_suit = list(/obj/item/clothing/suit/space/ntso)
	slot_head = list(/obj/item/clothing/head/NTberet)
	slot_eyes = list(/obj/item/clothing/glasses/sunglasses/sechud)
	slot_ears = list(/obj/item/device/radio/headset/command/nt/consultant)
	slot_mask = list(/obj/item/clothing/mask/gas/NTSO)
	slot_poc1 = list(/obj/item/storage/ntsc_pouch)
	slot_poc2 = list(/obj/item/device/pda2/nt/ntso)
	items_in_backpack = list(/obj/item/storage/firstaid/regular)
	wiki_link = "https://wiki.ss13.co/Nanotrasen_Security_Consultant"

/datum/job/special/nt/centcomrep
	name = "CentCom Representative" //can be renamed to something like "Corporate Liaison" for non-admins
	wages = PAY::EMBEZZLED //BIG money
	badge = /obj/item/clothing/suit/security_badge/shielded

	slot_back = list(/obj/item/storage/backpack/NT)
	slot_jump = list(/obj/item/clothing/under/misc/ntvip)
	slot_eyes = list(/obj/item/clothing/glasses/sunglasses)
	slot_glov = null
	slot_head = list(/obj/item/clothing/head/NTberet/vip)
	slot_belt = list(/obj/item/device/pda2/nt)
	slot_poc1 = list(/obj/item/device/panicbutton/medicalalert/hop)
	//slot_lhan = list(/obj/item/storage/briefcase/nanotrasen) suggestion 1
	//slot_lhan = list(/obj/item/cash_briefcase/nanotrasen) suggestion 2
	items_in_backpack = list(/obj/item/device/flash)

	//guarantees they get the fancy stamp if you give them the NT briefcase
	special_setup(var/mob/living/carbon/human/M)
		..()
		if (!M)
			return

		var/obj/item/storage/briefcase/B = M.find_type_in_hand(/obj/item/storage/briefcase/nanotrasen)
		if (B && istype(B))
			B.storage.add_contents(new /obj/item/stamp/centcom(B))
		return
