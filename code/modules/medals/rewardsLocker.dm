ABSTRACT_TYPE(/datum/achievementReward)
/datum/achievementReward
	var/title = ""
	var/desc = ""
	var/required_medal = null
	var/category = MEDAL::REWARD::CATEGORY::MISCELLANEOUS

	var/icon = 'icons/ui/jobxp.dmi'
	var/icon_state = "?"

	var/once_per_round = 1   //Can only be claimed once per round.
	var/mobonly = 1 //If the reward can only be redeemed if the player has a /mob/living.


	///Called when the reward is claimed from the locker. Spawn item here / give verbs here / do whatever for reward. Return 1 on success or bugs will happen.
	proc/rewardActivate(var/mob/activator)
		boutput(activator, "This reward is undefined. Please inform a coder.")
		//You could even make one-time reward by stripping their medal here.
		return

#define COPY_ATOM_ICON(path) icon=path::icon; icon_state=path::icon_state
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////// Rewards below
/datum/achievementReward/satchel
	title = "(Skin) Satchel"
	desc = "Converts whatever backpack you're wearing into a satchel. Requires that you're wearing a backpack."
	required_medal = "Fish"
	once_per_round = 0
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/storage/backpack/satchel)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		if (!activator.back)
			boutput(activator, SPAN_ALERT("You can't reskin a backpack if you're not wearing one!"))
			return

		var/obj/item/storage/backpack/M = activator.back

		if(!istype(M))
			boutput(activator, SPAN_ALERT("Whatever it is you've got on your back, it isn't a backpack!"))
			return

		if(!M.convert_to_satchel(TRUE))
			boutput(activator, SPAN_ALERT("Whatever it is you've got on your back, it can't be reskinned!"))
			return
		return 1

/datum/achievementReward/hightechpodskin
	title = "(Skin) HighTech Pod"
	desc = "Gives you a Kit that allows you to change the appearance of a Pod."
	required_medal = "Newton's Crew"
	icon = 'icons/obj/ship.dmi'
	icon_state = "pod_skinAc"

	rewardActivate(var/mob/activator)
		boutput(usr, SPAN_NOTICE("The Kit has been dropped at your current location."))
		new /obj/item/pod/paintjob/tronthing(get_turf(activator))
		return 1

/datum/achievementReward/respirator
	title = "(Skin) Gas Respirator"
	desc = "Turns a gas mask you're wearing into a high-tech particle-filtered version."
	required_medal = "Old Enemy"
	once_per_round = FALSE
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/mask/gas/respirator)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		if (activator.wear_mask && istype(activator.wear_mask, /obj/item/clothing/mask/gas))
			var/obj/item/clothing/mask/gas/emergency/mask = activator.wear_mask
			mask.icon_state = "respirator-gas"
			mask.item_state = "respirator-gas"
			mask.name = "gas respirator"
			mask.real_name = "gas respirator"
			mask.desc = "A close-fitting gas mask with a custom particle filter."
			mask.color_r = 0.85
			mask.color_g = 0.85
			mask.color_b = 0.95
			activator.set_clothing_icon_dirty()
			return 1

		boutput(activator, SPAN_ALERT("Unable to redeem... are you wearing a gas mask?"))
		return

/datum/achievementReward/swatgasmask
	title = "(Skin) SWAT Gas Mask"
	desc = "Turns your Gas Mask into a SWAT Gas Mask. If you're wearing one."
	required_medal = "Leave no man behind!"
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/mask/gas/swat/NT)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		if (activator.wear_mask && istype(activator.wear_mask, /obj/item/clothing/mask/gas))
			var/obj/item/clothing/mask/gas/emergency/M = activator.wear_mask
			M.icon_state = "swatNT"
			//M.item_state = "swat"
			M.name = "SWAT Gas Mask"
			M.real_name = "SWAT Gas Mask"
			M.desc = "A snazzy-looking black Gas Mask."
			M.color_r = 0.8
			M.color_g = 0.8
			M.color_b = 1
			activator.set_clothing_icon_dirty()
			return 1
		boutput(activator, SPAN_ALERT("Unable to redeem... are you wearing a gas mask?"))
		return

/datum/achievementReward/colorfulberet
	title = "(Skin) Colorful Beret"
	desc = "Turns your hat into a colorful beret. If you're wearing one."
	required_medal = "Monkey Duty"
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/head/beret)

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (!istype(H.head, /obj/item/clothing/head/helmet) && !istype(H.head, /obj/item/clothing/head/headband && istype(H.head, /obj/item/clothing/head))) // ha...
				var/obj/item/clothing/head/M = H.head
				M.icon = 'icons/obj/clothing/item_hats.dmi'
				M.icon_state = "beret_base"
				M.item_state = "beret_base"
				M.wear_state = "beret_base"
				M.wear_image_icon = 'icons/mob/clothing/head.dmi'
				M.color = random_saturated_hex_color(1)
				M.name = "beret"
				M.real_name = "beret"
				M.desc = "A colorful beret."
				activator.set_clothing_icon_dirty()
				return 1
			boutput(activator, SPAN_ALERT("Unable to redeem... are you wearing a hat?"))
		else
			boutput(activator, SPAN_ALERT("Unable to redeem... only humans can redeem this."))

		return 0

/datum/achievementReward/round_flask
	title = "(Skin) Round-bottom Flask"
	desc = "Requires you to be holding a large beaker."
	required_medal = "We didn't start the fire"
	once_per_round = 0
	category = MEDAL::REWARD::CATEGORY::ITEM
	COPY_ATOM_ICON(/obj/item/reagent_containers/glass/beaker/large/round)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		var/obj/item/reagent_containers/glass/beaker/large/skin_target = activator.find_type_in_hand(/obj/item/reagent_containers/glass/beaker/large)
		if (skin_target)
			var/prev = skin_target.name
			skin_target.name = "round-bottom flask"
			skin_target.desc = "A large round-bottom flask, for all your chemistry needs. (Base Item: [prev])"
			skin_target.icon_state = "large_flask"
			skin_target.item_state = "large_flask"
			skin_target.original_icon_state = "large_flask"
			skin_target.fluid_overlay_states = 11
			skin_target.container_style = "large_flask"
			skin_target.fluid_overlay_scaling = RC_REAGENT_OVERLAY_SCALING_SPHERICAL
			activator.set_clothing_icon_dirty()

			var/datum/component/C = skin_target.GetComponent(/datum/component/reagent_overlay)
			C?.RemoveComponent()
			skin_target.AddComponent( \
				/datum/component/reagent_overlay, \
				reagent_overlay_icon = skin_target.container_icon, \
				reagent_overlay_icon_state = skin_target.container_style, \
				reagent_overlay_states = skin_target.fluid_overlay_states, \
				reagent_overlay_scaling = skin_target.fluid_overlay_scaling, \
			)
			return 1
		else
			boutput(activator, SPAN_ALERT("Unable to redeem... you need to have a large beaker in your hands."))
			return

/datum/achievementReward/red_bucket
	title = "(Skin) Red Bucket"
	desc = "Requires you to be holding a bucket - A bucket! And it's red! Wow."
	required_medal = "Spotless"
	category = MEDAL::REWARD::CATEGORY::ITEM
	COPY_ATOM_ICON(/obj/item/reagent_containers/glass/bucket/red)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		var/obj/item/reagent_containers/glass/bucket/skin_target = activator.find_type_in_hand(/obj/item/reagent_containers/glass/bucket)

		if (skin_target)
			var/obj/item/reagent_containers/glass/bucket/red/new_bucket = new /obj/item/reagent_containers/glass/bucket/red(get_turf(activator))
			new_bucket.reagents = skin_target.reagents
			new_bucket.forensic_holder = skin_target.forensic_holder
			skin_target.reagents = null
			// Update borg's bucket in their module, don't drop it
			if (issilicon(activator))
				var/mob/living/silicon/robot/borg_activator = activator
				borg_activator.swap_individual_tool(skin_target, new_bucket)
			else
				activator.put_in_hand(new_bucket)
			qdel(skin_target)
			return 1
		else
			boutput(activator, SPAN_ALERT("Unable to redeem... you need to have a bucket in your hands."))
			return

/datum/achievementReward/orange_mop
	title = "(Skin) Orange Mop"
	desc = "Requires you to be holding a mop - A mop! And it's orange! Amazing."
	required_medal = "Spotless"
	category = MEDAL::REWARD::CATEGORY::ITEM
	COPY_ATOM_ICON(/obj/item/mop/orange)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		var/obj/item/mop/skin_target = activator.find_type_in_hand(/obj/item/mop)

		if (skin_target)
			var/obj/item/mop/orange/new_mop = new /obj/item/mop/orange(get_turf(activator))
			new_mop.reagents = skin_target.reagents
			new_mop.forensic_holder = skin_target.forensic_holder
			skin_target.reagents = null
			// Update borg's bucket in their module, don't drop it
			if (issilicon(activator))
				var/mob/living/silicon/robot/borg_activator = activator
				borg_activator.swap_individual_tool(skin_target, new_mop)
			else
				activator.put_in_hand(new_mop)
			qdel(skin_target)
			return 1
		else
			boutput(activator, SPAN_ALERT("Unable to redeem... you need to have a mop in your hands."))
			return

/datum/achievementReward/holoemitter
	title = "(Item) Holographic Signs"
	desc = "Must be a Janitor to claim. Provides a hologram emitter loaded with various warning signs."
	required_medal = "Hygiene Theory"
	category = MEDAL::REWARD::CATEGORY::ITEM
	once_per_round = FALSE
	var/list/jobs = list(/datum/job/civilian/janitor::name, /datum/job/special/nt/janitor::name)
	COPY_ATOM_ICON(/obj/holosign) // this shows the thing actually emitting

	rewardActivate(mob/activator)
		if (!ishuman(activator))
			activator.show_message(SPAN_ALERT("You must be a human to redeem this reward!"))
			return 0

		var/mob/living/carbon/human/H = activator
		if (!(H.mind.assigned_role in src.jobs))
			activator.show_message(SPAN_ALERT("You must be a janitor to redeem this reward!"))
			return 0

		var/obj/item/holoemitter/reward = new/obj/item/holoemitter(get_turf(activator))
		reward.ownerKey = activator.key
		activator.put_in_hand_or_drop(reward)
		return 1

/datum/achievementReward/head_of_sanitation_hat
	title = "(Skin) Head of Sanitation beret"
	desc = "Must be a Janitor or Civilian-module Cyborg to claim. You've seen it all. You've seen entirely too much. Was it worth it? Maybe this hat will help you forget..."
	required_medal = "Clean Getaway"
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	var/list/jobs = list(/datum/job/civilian/janitor::name, /datum/job/special/nt/janitor::name)
	COPY_ATOM_ICON(/obj/item/clothing/head/janiberet)

	rewardActivate(mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (!(H.mind.assigned_role in src.jobs))
				activator.show_message(SPAN_ALERT("You must be a janitor to redeem this reward!"))
				return 0

		else if (isrobot(activator))
			var/mob/living/silicon/robot/R = activator
			if (!istype(R.module, /obj/item/robot_module/civilian))
				activator.show_message(SPAN_ALERT("You must be have a civilian module to redeem this reward!"))
				return 0
		else
			activator.show_message("You must be human janitorial staff or a cyborg with civilian module to redeem this reward!")
			return 0

		var/obj/reward = new/obj/item/clothing/head/janiberet(get_turf(activator))
		if (issilicon(activator))
			var/mob/living/silicon/robot/R = activator
			var/obj/old = R.clothes["head"]
			if (!isnull(old))
				if (istype(R.loc, /obj/machinery/recharge_station))
					var/obj/machinery/recharge_station/dock = R.loc
					dock.clothes.Add(old)
				old.set_loc(R.loc)
			R.clothes["head"] = reward
			reward.set_loc(R)
			R.update_appearance()
		else
			activator.put_in_hand_or_drop(reward)
		return 1


/datum/achievementReward/pilotuniform
	title = "(Skin) Pilot Suit"
	desc = "Requires that you wear something in your jumpsuit slot."
	required_medal = "It's not 'Door to Heaven'"
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	icon = 'icons/obj/clothing/jumpsuits/item_js_misc.dmi'
	icon_state = "mechanic-reward"

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.w_uniform)
				var/obj/item/clothing/M = H.w_uniform
				var/prev = M.name
				M.icon = 'icons/obj/clothing/jumpsuits/item_js_misc.dmi'
				M.inhand_image_icon = 'icons/mob/inhand/jumpsuits/hand_js_misc.dmi'
				if (M.inhand_image) M.inhand_image.icon = 'icons/mob/inhand/jumpsuits/hand_js_misc.dmi'
				M.wear_image_icon = 'icons/mob/clothing/jumpsuits/worn_js_misc.dmi'
				if (M.wear_image) M.wear_image.icon = 'icons/mob/clothing/jumpsuits/worn_js_misc.dmi'
				M.icon_state = "mechanic-reward"
				M.item_state = "mechanic-reward"
				M.name = "pilot suit"
				M.real_name = "pilot suit"
				M.desc = "A sleek but comfortable pilot's jumpsuit. (Base Item: [prev])"
				H.set_clothing_icon_dirty()
				return 1
			boutput(activator, SPAN_ALERT("Unable to redeem... you need to be wearing a jumpsuit."))
			return

		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/flower_scrubs
	title = "(Skin) Flower Scrubs"
	desc = "Requires that you wear medical scrubs in your jumpsuit slot."
	required_medal = "Primum non nocere"
	once_per_round = 0
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/under/scrub/flower)

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.w_uniform)
				var/obj/item/clothing/under/scrub/M = H.w_uniform
				if (!istype(M))
					boutput(activator, SPAN_ALERT("You're not wearing medical scrubs!"))
					return
				var/prev = M.name
				M.icon = 'icons/obj/clothing/jumpsuits/item_js_misc.dmi'
				M.inhand_image_icon = 'icons/mob/inhand/jumpsuits/hand_js.dmi'
				if (M.inhand_image) M.inhand_image.icon = 'icons/mob/inhand/jumpsuits/hand_js.dmi'
				M.wear_image_icon = 'icons/mob/clothing/jumpsuits/worn_js_misc.dmi'
				if (M.wear_image) M.wear_image.icon = 'icons/mob/clothing/jumpsuits/worn_js_misc.dmi'
				M.icon_state = "scrub-f"
				M.item_state = "lightblue"
				M.name = "flower scrubs"
				M.real_name = "flower scrubs"
				M.desc = "Man, these scrubs look pretty nice. (Base Item: [prev])"
				H.set_clothing_icon_dirty()
				return 1

		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/stylish
	title = "(Skin) Relic Security Jumpsuit"
	desc = "Requires that you wear a security officer or Head of Security uniform in your jumpsuit slot."
	required_medal = "Dead or alive, you're coming with me"
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	icon = 'icons/obj/clothing/jumpsuits/item_js_rank.dmi'
	icon_state = "security-old"

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.w_uniform)
				var/obj/item/clothing/under/rank/M = H.w_uniform
				if (istype(M, /obj/item/clothing/under/rank/head_of_security))
					M.icon = get_initial_icon(M)
					M.inhand_image_icon = initial(M.inhand_image_icon)
					M.wear_image_icon = initial(M.wear_image_icon)
					M.item_state = initial(M.item_state)
					M.name = initial(M.name)
					M.real_name = initial(M.real_name)
					M.desc = initial(M.desc)
					M.icon_state = "hos-old"
					H.set_clothing_icon_dirty()
					return 1
				else if (istype(M, /obj/item/clothing/under/rank/security))
					M.icon = get_initial_icon(M)
					M.inhand_image_icon = initial(M.inhand_image_icon)
					M.wear_image_icon = initial(M.wear_image_icon)
					M.name = initial(M.name)
					M.real_name = initial(M.real_name)
					M.desc = initial(M.desc)
					M.icon_state = "security-old"
					M.item_state = "security-relic"
					H.set_clothing_icon_dirty()
					return 1

			boutput(activator, SPAN_ALERT("Unable to redeem... you need to be wearing a HoS or Security jumpsuit."))
			return
		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/med_labcoat
	title = "(Skin) Cool Medical Labcoat"
	desc = "Requires that you wear a medical labcoat in your suit slot."
	required_medal = "Patchwork"
	once_per_round = 0
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/suit/labcoat/medical/cool)

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.wear_suit)
				var/obj/item/clothing/suit/labcoat/medical/M = H.wear_suit
				if (istype(M))
					//change the icon if you've bought the alt jumpsuit thing (so the coat matches the alt medical jumpsuit)
					if (activator.mind && istype(activator.mind.purchased_bank_item, /datum/bank_purchaseable/altjumpsuit))
						M.icon_state = findtext(M.icon_state, "_o") ? "MDlabcoat-coolalt_o" : "MDlabcoat-coolalt"
						M.coat_style = "MDlabcoat-coolalt"
					else
						M.icon_state = findtext(M.icon_state, "_o") ? "MDlabcoat-cool_o" : "MDlabcoat-cool"
						M.coat_style = "MDlabcoat-cool"

					H.set_clothing_icon_dirty()
					return 1

			boutput(activator, SPAN_ALERT("Unable to redeem... you need to be wearing a medical labcoat."))
			return

		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/sci_labcoat
	title = "(Skin) Science Labcoat"
	desc = "Requires that you wear a labcoat in your suit slot."
	required_medal = "Meth is a hell of a drug"
	once_per_round = 0
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/suit/labcoat/science)

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.wear_suit)
				var/obj/item/clothing/suit/labcoat/M = H.wear_suit
				if (istype(M))
					var/prev = M.name
					M.icon = 'icons/obj/clothing/overcoats/item_suit.dmi'
					M.inhand_image_icon = 'icons/mob/inhand/overcoat/hand_suit.dmi'
					if (M.inhand_image) M.inhand_image.icon = 'icons/mob/inhand/overcoat/hand_suit.dmi'
					M.wear_image_icon = 'icons/mob/clothing/overcoats/worn_suit.dmi'
					if (M.wear_image) M.wear_image.icon = 'icons/mob/clothing/overcoats/worn_suit.dmi'

					//change the icon if you've bought the alt jumpsuit thing (so the coat matches the alt science jumpsuit)
					if (activator.mind && istype(activator.mind.purchased_bank_item, /datum/bank_purchaseable/altjumpsuit))
						M.icon_state = findtext(M.icon_state, "_o") ? "SCIlabcoat-alt_o" : "SCIlabcoat-alt"
						M.item_state = "SCIlabcoat-alt"
						M.coat_style = "SCIlabcoat-alt"
						M.desc = "A protective laboratory coat with the green markings of a fancy Scientist. (Base Item: [prev])"
					else
						M.icon_state = findtext(M.icon_state, "_o") ? "SCIlabcoat_o" : "SCIlabcoat"
						M.item_state = "SCIlabcoat"
						M.coat_style = "SCIlabcoat"
						M.desc = "A protective laboratory coat with the purple markings of a Scientist. (Base Item: [prev])"

					M.name = "scientist's labcoat"
					M.real_name = "scientist's labcoat"
					H.set_clothing_icon_dirty()
					return 1

			boutput(activator, SPAN_ALERT("Unable to redeem... you need to be wearing a labcoat."))
			return

		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/alchemistrobes
	title = "(Skin) Grand Alchemist's Robes"
	desc = "Requires that you wear a labcoat in your suit slot."
	required_medal = "Illuminated"
	once_per_round = 0
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	icon = 'icons/obj/clothing/overcoats/item_suit.dmi'
	icon_state = "alchrobe"

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.wear_suit)
				var/obj/item/clothing/suit/labcoat/M = H.wear_suit
				if (istype(M))
					var/prev = M.name
					M.icon = 'icons/obj/clothing/overcoats/item_suit.dmi'
					M.inhand_image_icon = 'icons/mob/inhand/hand_cl_suit.dmi'
					if (M.inhand_image) M.inhand_image.icon = 'icons/mob/inhand/hand_cl_suit.dmi'
					M.wear_image_icon = 'icons/mob/clothing/overcoats/worn_suit.dmi'
					if (M.wear_image) M.wear_image.icon = 'icons/mob/clothing/overcoats/worn_suit.dmi'
					M.icon_state = findtext(M.icon_state, "_o") ? "alchrobe_o" : "alchrobe"
					M.item_state = "alchrobe"
					M.coat_style = "alchrobe"
					M.name = "grand alchemist's robes"
					M.real_name = "grand alchemist's robes"
					M.desc = "Well you sure LOOK the part with these on. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					return 1
			boutput(activator, SPAN_ALERT("Unable to redeem... you need to be wearing a labcoat."))
			return

		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/dioclothes
	title = "(Skin) Strange Vampire Outfit"
	desc = "Requires that you wear a vampire cape in your suit slot."
	required_medal = "Dracula Jr."
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	icon = 'icons/obj/clothing/overcoats/item_suit.dmi'
	icon_state = "vclothes"

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.wear_suit)
				var/obj/item/clothing/M = H.wear_suit
				if (istype(M, /obj/item/clothing/suit/gimmick/vampire))
					var/prev = M.name
					M.icon = 'icons/obj/clothing/overcoats/item_suit.dmi'
					M.inhand_image_icon = 'icons/mob/inhand/hand_cl_suit.dmi'
					M.wear_image_icon = 'icons/mob/clothing/overcoats/worn_suit.dmi'
					M.icon_state = "vclothes"
					M.item_state = "vclothes"
					M.name = "strange vampire outfit"
					M.real_name = "strange vampire outfit"
					M.desc = "How many breads <i>have</i> you eaten in your life? It's a good question. (Base Item: [prev])"
					M.c_flags &= ~ONBACK // no wearing the whole suit on your back
					H.set_clothing_icon_dirty()
					return 1

		boutput(activator, SPAN_ALERT("Unable to redeem... you must be wearing a vampire cape. Guess it's the thought that <i>counts<i>."))
		return

/datum/achievementReward/clown_college
	title = "Clown College Regalia"
	desc = "Spawns you your clown college graduation cap and diploma."
	required_medal = "Unlike the director, I went to college"
	category = MEDAL::REWARD::CATEGORY::ITEM
	COPY_ATOM_ICON(/obj/item/toy/diploma)

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			if (H.traitHolder?.getTrait("training_clown"))
				H.equip_if_possible(new /obj/item/clothing/head/graduation_cap(H), SLOT_HEAD)
				var/obj/item/toy/diploma/D = new /obj/item/toy/diploma(get_turf(H))
				D.redeemer = H.ckey
				H.put_in_hand_or_drop(D)
				return 1
			boutput(H, "You're not a honking clown, you imposter!")

		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/Aerostaticjacket
	title = "(Skin) Aerostatic Pilot Jacket"
	desc = "Turns your detective's coat into an orange pilot jacket"
	required_medal = "Deep Freeze"
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	icon = 'icons/obj/clothing/overcoats/item_suit.dmi'
	icon_state = "detective_kim"

	rewardActivate(var/mob/activator)
		var/mob/living/carbon/human/H = activator
		if (H.wear_suit)
			var/obj/item/clothing/suit/det_suit/M = H.wear_suit
			if (istype(M))
				var/prev = M.name
				M.icon_state = findtext(M.icon_state, "_o") ? "detective_kim_o" : "detective_kim"
				M.coat_style = "detective_kim"
				M.name = "Aerostatic Pilot Jacket"
				M.real_name = "Aerostatic pilot jacket"
				M.desc = "You feel centered while wearing this... Maybe you could put something in the pockets? (Base Item: [prev])"
				H.set_clothing_icon_dirty()
				return 1

			if(H.mind.assigned_role == "Detective")
				boutput(activator, SPAN_ALERT("Unable to redeem... you need to be wearing your jacket, detective."))
				return

			boutput(activator, SPAN_ALERT("Unable to redeem... you need to be wearing a detective's jacket."))
		return

/datum/achievementReward/inspectorscloths
	title = "(Skin set) Inspector's Clothes"
	desc = "Will change the skin of a detective's coat, hats, gloves, shoes, jumpsuit, and holster."
	required_medal = "Neither fashionable noir stylish"
	once_per_round = FALSE
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	icon = 'icons/obj/clothing/jumpsuits/item_js_misc.dmi'
	icon_state = "inspectorj"

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			var/succ = FALSE
			if (H.wear_suit)
				var/obj/item/clothing/suit/det_suit/M = H.wear_suit
				if (istype(M))
					var/prev = M.name
					M.icon = 'icons/obj/clothing/overcoats/item_suit.dmi'
					M.inhand_image_icon = 'icons/mob/inhand/overcoat/hand_suit.dmi'
					M.wear_image_icon = 'icons/mob/clothing/overcoats/worn_suit.dmi'
					M.item_state = "inspectorc"
					M.icon_state = findtext(M.icon_state, "_o") ? "inspectorc_o" : "inspectorc"
					M.coat_style = "inspectorc"
					M.name = "inspector's short coat"
					M.real_name = "inspector's short coat"
					M.desc = "A coat for the modern detective. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.w_uniform)
				var/obj/item/clothing/M = H.w_uniform
				if (istype(M, /obj/item/clothing/under/rank/det))
					var/prev = M.name
					M.icon = 'icons/obj/clothing/jumpsuits/item_js_misc.dmi'
					M.inhand_image_icon = 'icons/mob/inhand/jumpsuits/hand_js_misc.dmi'
					M.wear_image_icon = 'icons/mob/clothing/jumpsuits/worn_js_misc.dmi'
					M.icon_state = "inspectorj"
					M.item_state = "viceG"
					M.name = "inspector's uniform"
					M.real_name = "inspector's uniform"
					M.desc = "A uniform for the modern detective. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.head)
				var/obj/item/clothing/M = H.head
				var/obj/item/clothing/head/det_hat/gadget/G = H.head
				var/obj/item/clothing/head/det_hat/folded_scuttlebot/S = H.head
				if (istype(G))
					var/prev = M.name
					G.icon_state = "inspector"
					G.item_state = "inspector"
					G.desc = "Detective's special hat you can outfit with various items for easy retrieval! (Base Item: [prev])"
					G.inspector = TRUE
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(S))
					var/prev = M.name
					S.icon_state = "inspector"
					S.item_state = "inspector"
					S.name = "inspector's hat"
					S.real_name = "inspector's hat"
					S.desc = "A hat for the modern detective. It looks a bit heavier than it should. (Base Item: [prev])"
					S.inspector = TRUE
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/head/det_hat))
					var/prev = M.name
					M.icon_state = "inspector"
					M.item_state = "inspector"
					M.name = "inspector's hat"
					M.real_name = "inspector's hat"
					M.desc = "A hat for the modern detective. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.belt)
				var/obj/item/storage/belt/M = H.belt
				if (istype(M, /obj/item/storage/belt/security/shoulder_holster))
					var/prev = M.name
					M.icon_state = "inspector_holster"
					M.item_state = "inspector_holster"
					M.name = "inspector's holster"
					M.real_name = "inspector holster"
					M.desc = "A shoulder holster for the modern detective. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.shoes)
				var/obj/item/clothing/M = H.shoes
				if (istype(M, /obj/item/clothing/shoes/detective))
					var/prev = M.name
					M.icon_state = "inspector"
					M.item_state = "inspector"
					M.name = "inspector's boots"
					M.real_name = "inspector's boots"
					M.desc = "This pair of boots has inspected it's fair share of mysteries. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.gloves)
				var/obj/item/clothing/gloves/M = H.gloves
				if (istype(M, /obj/item/clothing/gloves/black))
					var/prev = M.name
					M.icon_state = "inspector"
					M.item_state = "inspector"
					M.name = "inspector's gloves"
					M.real_name = "inspector's gloves"
					M.desc = "A pair of gloves for the modern detective. (Base Item: [prev])"
					M.fingertip_color = "#2d3c52"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (!succ)
				boutput(activator, SPAN_ALERT("Unable to redeem... now that's a case for a real detective, not you."))
			return succ

		boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
		return

/datum/achievementReward/ntso_commander
	title = "(Skin set) NT-SO Commander Uniform"
	desc = "Will change the skin of captain hats, captain armor/spacesuits, cap backpacks, captain gloves, sabres and captain uniforms."
	required_medal = "Icarus"
	once_per_round = FALSE
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/head/centhat)

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			var/succ = FALSE
			if (H.w_uniform)
				var/obj/item/clothing/M = H.w_uniform
				if (istype(M, /obj/item/clothing/under/rank/captain))
					var/prev = M.name
					M.name = "commander's uniform"
					M.desc = "A uniform specifically for NanoTrasen commanders. (Base Item: [prev])"
					if (istype(M, /obj/item/clothing/under/rank/captain/fancy))
						M.icon_state = "captain-fancy-blue"
						M.item_state = "captain-fancy-blue"
					else if (istype(M, /obj/item/clothing/under/rank/captain/dress))
						M.icon_state = "captain-dress-blue"
						M.item_state = "captain-dress-blue"
					else
						M.icon_state = "captain-blue"
						M.item_state = "captain-blue"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/under/suit/captain))
					var/prev = M.name
					M.name = "\improper Commander's suit"
					M.desc = "A uniform specifically for NanoTrasen commanders. (Base Item: [prev])"
					if (istype(M, /obj/item/clothing/under/suit/captain/dress))
						M.icon_state = "suit-capB-dress"
						M.item_state = "suit-capB-dress"
					else
						M.icon_state = "suit-capB"
						M.item_state = "suit-capB"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.wear_suit)
				var/obj/item/clothing/M = H.wear_suit
				if (istype(M, /obj/item/clothing/suit/armor/captain))
					var/prev = M.name
					M.icon_state = "centcom"
					M.item_state = "centcom"
					M.name = "commander's armor"
					M.real_name = "commander's armor"
					M.desc = "A suit of protective formal armor. It is made specifically for NanoTrasen commanders. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				if (istype(M, /obj/item/clothing/suit/armor/capcoat))
					var/obj/item/clothing/suit/armor/capcoat/coat = M
					coat.coat_style = "centcoat"
					coat.item_state = "centcoat"
					var/datum/component/toggle_coat/toggle_component = coat.GetComponent(/datum/component/toggle_coat)
					toggle_component.update_coat_icon()
					var/prev = M.name
					M.name = "commander's coat"
					M.real_name = "commander's coat"
					M.desc = "A luxurious formal coat. It is specifically made for Nanotrasen commanders.(Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/suit/space/captain))
					var/prev = M.name
					M.icon_state = "spacecap-blue"
					M.item_state = "spacecap-blue"
					M.name = "commander's space suit"
					M.real_name = "commander's space suit"
					M.desc = "A suit that protects against low pressure environments. It is made specifically for NanoTrasen commanders. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.gloves)
				var/obj/item/clothing/gloves/M = H.gloves
				if (istype(M, /obj/item/clothing/gloves/swat/captain))
					var/prev = M.name
					M.icon_state = "centcomgloves"
					M.item_state = "centcomgloves"
					M.name = "commander's gloves"
					M.real_name = "commander's gloves"
					M.desc = "A pair of formal gloves that are electrically insulated and quite heat-resistant. (Base Item: [prev])"
					M.fingertip_color = "#3c6dc3"
					H.update_gloves(H.mutantrace.hand_offset)
					succ = TRUE

			if (H.head)
				var/obj/item/clothing/M = H.head
				if (istype(M, /obj/item/clothing/head/caphat))
					var/prev = M.name
					M.icon_state = "centcom"
					M.item_state = "centcom"
					M.name = "commander's hat"
					M.real_name = "commander's hat"
					M.desc = "A fancy hat specifically for NanoTrasen commanders. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/head/helmet/space/captain))
					var/prev = M.name
					M.name = "commander's space helmet"
					M.desc = "Helps protect against vacuum. Comes in a fasionable blue befitting a commander. (Base Item: [prev])"
					M.icon_state = "space-captain-blue"
					M.item_state = "space-captain-blue"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/head/helmet/captain))
					var/prev = M.name
					M.name = "commander's helmet"
					M.desc = "Somewhat protects an important person's head from being bashed in. Comes in a stylish shade of blue befitting of a commander. (Base Item: [prev])"
					M.icon_state = "helmet-captain-blue"
					M.item_state = "helmet-captain-blue"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/head/bigcaphat))
					var/prev = M.name
					M.name = "commander of commander's hat"
					M.desc = "A symbol of the commander's rank, signifying they're the greatest commander, and the source of all their power. (Base Item: [prev])"
					M.icon_state = "captainbig-blue"
					M.item_state = "captainbig-blue"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.belt)
				var/obj/item/M = H.belt
				if (istype(M, /obj/item/swords_sheaths/captain))
					if (M.item_state == "scabbard-cap1" || M.item_state == "red_scabbard-cap1")
						qdel(M)
						H.equip_if_possible(new /obj/item/swords_sheaths/captain/blue(H), SLOT_BELT)
						succ = TRUE

			if (H.back)
				if (istype(H.back, /obj/item/storage/backpack/satchel/captain) || (H.back.icon_state == "capsatchel" || H.back.icon_state == "capsatchel_red"))
					var/obj/item/storage/backpack/satchel/captain/M = activator.back
					var/prev = M.name
					M.icon_state = "capsatchel_blue"
					M.item_state = "capsatchel_blue"
					M.desc = "A fancy designer bag made out of rare blue space snake leather and encrusted with plastic expertly made to look like gold. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				if (istype(H.back, /obj/item/storage/backpack/captain))
					if (H.back.icon_state == "capbackpack" || H.back.icon_state == "capbackpack_red")
						var/obj/item/storage/backpack/captain/M = activator.back
						var/prev = M.name
						M.icon_state = "capbackpack_blue"
						M.item_state = "capbackpack_blue"
						M.desc = "A fancy designer bag made out of rare blue space snake leather and encrusted with plastic expertly made to look like gold. (Base Item: [prev])"
						H.set_clothing_icon_dirty()
						succ = TRUE

			if(H.find_type_in_hand(/obj/item/megaphone))
				var/obj/item/megaphone/M = H.find_type_in_hand(/obj/item/megaphone)
				if (!istype(M, /obj/item/megaphone/syndicate))
					M.icon_state = "megaphone_blue"
					M.item_state = "megaphone_blue"
					M.desc = "The captain's megaphone, fancily decorated blue to induce a 'cool' and 'calming' sensation in those around. Useful for barking demands at staff assistants or getting your point across."
					M.maptext_color = "#c1ddf8"
					M.maptext_outline_color = "#02294d"
					H.update_inhands()
					succ = TRUE
				else
					boutput(H, SPAN_ALERT("That megaphone is WAY too loud to disguise."))

			if (!succ)
				boutput(activator, SPAN_ALERT("Unable to redeem... What kind of fake captain are you!?"))
			return succ
		else
			boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
			return FALSE

//red captain medal, after all this time!
/datum/achievementReward/centcom_executive
	title = "(Skin Set) CENTCOM Executive Uniform"
	desc = "Will change the skin of captain hats, captain armor/spacesuits, cap backpacks, captain gloves, sabres and captain uniforms."
	required_medal = "Brown Pants" //Red shirt, brown pants.
	once_per_round = FALSE
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/head/centhat/red)

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			var/succ = FALSE
			if (H.w_uniform)
				var/obj/item/clothing/M = H.w_uniform
				if (istype(M, /obj/item/clothing/under/rank/captain))
					var/prev = M.name
					M.name = "\improper CentCom uniform"
					M.desc = "A uniform specifically for CENTCOM executives. (Base Item: [prev])"
					if (istype(M, /obj/item/clothing/under/rank/captain/fancy))
						M.icon_state = "captain-fancy-red"
						M.item_state = "captain-fancy-red"
					else if (istype(M, /obj/item/clothing/under/rank/captain/dress))
						M.icon_state = "captain-dress-red"
						M.item_state = "captain-dress-red"
					else
						M.icon_state = "captain-red"
						M.item_state = "captain-red"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/under/suit/captain))
					var/prev = M.name
					M.name = "\improper CentCom suit"
					M.desc = "A uniform specifically for CENTCOM executives. (Base Item: [prev])"
					if (istype(M, /obj/item/clothing/under/suit/captain/dress))
						M.icon_state = "suit-capR-dress"
						M.item_state = "suit-capR-dress"
					else
						M.icon_state = "suit-capR"
						M.item_state = "suit-capR"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.wear_suit)
				var/obj/item/clothing/M = H.wear_suit
				if (istype(M, /obj/item/clothing/suit/armor/captain))
					var/prev = M.name
					M.icon_state = "centcom-red"
					M.item_state = "centcom-red"
					M.name = "\improper CentCom armor"
					M.desc = "A suit of protective formal armor. It is made specifically for CENTCOM executives. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				if (istype(M, /obj/item/clothing/suit/armor/capcoat))
					var/obj/item/clothing/suit/armor/capcoat/coat = M
					coat.coat_style = "centcoat-red"
					coat.item_state = "centcoat-red"
					var/datum/component/toggle_coat/toggle_component = coat.GetComponent(/datum/component/toggle_coat)
					toggle_component.update_coat_icon()
					var/prev = M.name
					M.name = "\improper CentCom coat"
					M.real_name = "\improper CentCom coat"
					M.desc = "A luxurious formal coat. It is specifically made for CENTCOM executives.(Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/suit/space/captain))
					var/prev = M.name
					M.icon_state = "spacecap-red"
					M.item_state = "spacecap-red"
					M.name = "\improper CentCom space suit"
					M.desc = "A suit that protects against low pressure environments. It is made specifically for CENTCOM executives. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.gloves)
				var/obj/item/clothing/gloves/M = H.gloves
				if (istype(M, /obj/item/clothing/gloves/swat/captain))
					var/prev = M.name
					M.icon_state = "centcomredgloves"
					M.item_state = "centcomredgloves"
					M.name = "CentCom gloves"
					M.real_name = "CentCom gloves"
					M.desc = "A pair of formal gloves that are electrically insulated and quite heat-resistant. (Base Item: [prev])"
					M.fingertip_color = "#d73715"
					H.update_gloves(H.mutantrace.hand_offset)
					succ = TRUE

			if (H.head)
				var/obj/item/clothing/M = H.head
				if (istype(M, /obj/item/clothing/head/caphat))
					var/prev = M.name
					M.icon_state = "centcom-red"
					M.item_state = "centcom-red"
					M.name = "\improper CentCom hat"
					M.desc = "A fancy hat specifically for CENTCOM executives. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/head/helmet/space/captain))
					var/prev = M.name
					M.name = "\improper CentCom space helmet"
					M.desc = "Helps protect against vacuum. Comes in a fasionable red befitting an executive. (Base Item: [prev])"
					M.icon_state = "space-captain-red"
					M.item_state = "space-captain-red"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/head/helmet/captain))
					var/prev = M.name
					M.name = "\improper CentCom helmet"
					M.desc = "Somewhat protects an important person's head from being bashed in. Comes in a stylish shade of red befitting an executive. (Base Item: [prev])"
					M.icon_state = "helmet-captain-red"
					M.item_state = "helmet-captain-red"
					H.set_clothing_icon_dirty()
					succ = TRUE

				else if (istype(M, /obj/item/clothing/head/bigcaphat))
					var/prev = M.name
					M.name = "\improper CentCom Executive of Executive's hat"
					M.desc = "A symbol of the CentCom Executive's rank, signifying they're the greatest VentCom Executive, and the source of all their power. (Base Item: [prev])"
					M.icon_state = "captainbig-red"
					M.item_state = "captainbig-red"
					H.set_clothing_icon_dirty()
					succ = TRUE

			if (H.belt)
				var/obj/item/M = H.belt
				if (istype(M, /obj/item/swords_sheaths/captain))
					if (M.item_state == "scabbard-cap1" || M.item_state == "blue_scabbard-cap1")
						qdel(M)
						H.equip_if_possible(new /obj/item/swords_sheaths/captain/red(H), SLOT_BELT)
						succ = TRUE

			if (H.back)
				if (istype(H.back, /obj/item/storage/backpack/satchel/captain) || (H.back.icon_state == "capsatchel" || H.back.icon_state == "capsatchel_blue"))
					var/obj/item/storage/backpack/satchel/captain/M = activator.back
					var/prev = M.name
					M.icon_state = "capsatchel_red"
					M.item_state = "capsatchel_red"
					M.desc = "A fancy designer bag made out of rare red space snake leather and encrusted with plastic expertly made to look like gold. (Base Item: [prev])"
					H.set_clothing_icon_dirty()
					succ = TRUE

				if (istype(H.back, /obj/item/storage/backpack/captain))
					if (H.back.icon_state == "capbackpack" || H.back.icon_state == "capbackpack_blue")
						var/obj/item/storage/backpack/captain/M = activator.back
						var/prev = M.name
						M.icon_state = "capbackpack_red"
						M.item_state = "capbackpack_red"
						M.desc = "A fancy designer bag made out of rare red space snake leather and encrusted with plastic expertly made to look like gold. (Base Item: [prev])"
						H.set_clothing_icon_dirty()
						succ = TRUE

			if(H.find_type_in_hand(/obj/item/megaphone))
				var/obj/item/megaphone/M = H.find_type_in_hand(/obj/item/megaphone)
				if (!istype(M, /obj/item/megaphone/syndicate))
					M.icon_state = "megaphone_red"
					M.item_state = "megaphone_red"
					M.desc = "The captain's megaphone, fancily decorated red, which helps it stand out. Useful for barking demands at staff assistants or getting your point across."
					M.maptext_color = "#fcd4d4"
					M.maptext_outline_color = "#520000"
					H.update_inhands()
					succ = TRUE
				else
					boutput(H, SPAN_ALERT("That megaphone is WAY too loud to disguise."))


			if (!succ)
				boutput(activator, SPAN_ALERT("Unable to redeem... What kind of fake captain are you!?"))
			return succ
		else
			boutput(activator, SPAN_ALERT("Unable to redeem... Only humans can redeem this."))
			return FALSE

/datum/achievementReward/ai_malf
	title = "(AI Face) Malfunction"
	desc = "Turns you into a scary malfunctioning AI! Only in appearance, of course."
	required_medal = "HUMANOID MUST NOT ESCAPE"
	category = MEDAL::REWARD::CATEGORY::SILICON
	icon = 'icons/mob/ai.dmi'
	icon_state = "ai_malf"

	rewardActivate(var/mob/activator)
		if (isAI(activator))
			var/mob/living/silicon/ai/A = activator
			if (isAIeye(activator))
				var/mob/living/intangible/aieye/AE = activator
				A = AE.mainframe
			A.custom_emotions = ai_emotions | list("ROGUE(reward)" = "ai_red")
			A.faceEmotion = "ai_red"
			A.set_color("#EE0000")
			//A.icon_state = "ai-malf"
			return 1
		else
			boutput(activator, SPAN_ALERT("You need to be an AI to use this, you goof!"))

/datum/achievementReward/ai_tetris
	title = "(AI Face) Tetris"
	desc = "Turns you into a tetris-playing machine!"
	required_medal = "Block Stacker"
	category = MEDAL::REWARD::CATEGORY::SILICON
	icon = 'icons/mob/ai.dmi'
	icon_state = "ai_tetris"

	rewardActivate(var/mob/activator)
		if (isAI(activator))
			var/mob/living/silicon/ai/A = activator
			if (isAIeye(activator))
				var/mob/living/intangible/aieye/AE = activator
				A = AE.mainframe
			A.custom_emotions = ai_emotions | list("Tetris (reward)" = "ai_tetris")
			A.faceEmotion = "ai_tetris"
			A.set_color("#111111")
			A.update_appearance()
			return 1
		else
			boutput(activator, SPAN_ALERT("You need to be an AI to use this, you goof!"))


/datum/achievementReward/borg_automoton
	title = "(Cyborg Skin) Automaton"
	desc = "Turns you into the mysterious Automaton! Only in appearance, of course. Keys not included."
	required_medal = "Icarus"
	icon = 'icons/mob/robots.dmi'
	icon_state = "automaton"
	category = MEDAL::REWARD::CATEGORY::SILICON

	rewardActivate(var/mob/activator)
		if (isrobot(activator))
			var/mob/living/silicon/robot/C = activator
			C.automaton_skin = 1
			C.update_appearance()
			return 1
		else
			boutput(activator, SPAN_ALERT("You need to be a cyborg to use this, you goof!"))

/datum/achievementReward/goldenGun
	title = "Golden Gun"
	desc = "Gold plates a shotgun, hunting rifle, detective revolver, Colt SAA, or AK-47 you're holding."
	required_medal = "Helios"
	category = MEDAL::REWARD::CATEGORY::ITEM
	icon = 'icons/obj/items/guns/kinetic.dmi'
	icon_state = "colt_saa-golden"

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			var/obj/item/gun/kinetic/gunmod
			if (istype(H.l_hand, /obj/item/gun/kinetic))
				gunmod = H.l_hand
			else if (istype(H.r_hand, /obj/item/gun/kinetic))
				gunmod = H.r_hand
			if (!gunmod)
				boutput(activator, SPAN_ALERT("You can't be the man with the golden gun if you ain't got a got dang gun!"))
				return
			if(!gunmod.gildable)
				boutput(activator, SPAN_ALERT("This gun doesn't seem to be gildable!"))
				return

			gunmod.name = "Golden [gunmod.name]"
			gunmod.icon_state = "[initial(gunmod.icon_state)]-golden"
			gunmod.item_state = "[initial(gunmod.item_state)]-golden"
			if(gunmod.wear_state)
				gunmod.wear_state = "[initial(gunmod.wear_state)]-golden"
			gunmod.gilded = TRUE
			gunmod.UpdateIcon()
			H.update_inhands()
			return 1

/datum/achievementReward/goldenCarrier
	title = "Golden Carrier"
	desc = "Gold plates a pet carrier."
	required_medal = "Noah's Shuttle"
	category = MEDAL::REWARD::CATEGORY::ITEM
	icon = 'icons/obj/items/pet_carrier.dmi'
	icon_state = "carrier-full-golden"

	rewardActivate(var/mob/activator)
		if (ishuman(activator))
			var/mob/living/carbon/human/H = activator
			var/obj/item/pet_carrier/carrier
			if (istype(H.l_hand, /obj/item/pet_carrier))
				carrier = H.l_hand
			else if (istype(H.r_hand, /obj/item/pet_carrier))
				carrier = H.r_hand
			if (!carrier)
				boutput(activator, SPAN_ALERT("You attempt to plate your non-existant pet carrier to no avail."))
				return
			if (carrier.gilded)
				boutput(activator, SPAN_ALERT("That's enough gold plating for now."))
				return

			carrier.name = "Golden [carrier.name]"
			carrier.empty_carrier_icon_state = "[initial(carrier.empty_carrier_icon_state)]-golden"
			carrier.icon_state = carrier.empty_carrier_icon_state
			carrier.carrier_open_item_state = "[initial(carrier.carrier_open_item_state)]-golden"
			carrier.carrier_closed_item_state = "[initial(carrier.carrier_closed_item_state)]-golden"
			carrier.trap_mob_icon_state = "[carrier.trap_mob_icon_state]-golden"
			carrier.release_mob_icon_state = "[carrier.release_mob_icon_state]-golden"
			carrier.gilded = TRUE
			carrier.UpdateIcon()
			H.update_inhands()
			return 1

/datum/achievementReward/smug
	title = "(Emote) Smug"
	desc = "Gives you the ability to be all smug about something. I bet nobody likes you."
	required_medal = ":10bux:"
	COPY_ATOM_ICON(/obj/effect/smug)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return
		activator.verbs += /proc/smugproc
		return 1

/datum/achievementReward/shelterbee
	title = "(Emote) Shelterbee"
	desc = "Shelterbee expresses what you cannot. And it's also pretty dang cute."
	required_medal = "Too Cool"
	COPY_ATOM_ICON(/obj/effect/shelterbee)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return
		boutput(usr, SPAN_NOTICE(":shelterbee:"))
		animate_emote(usr, /obj/effect/shelterbee)
		return 1

/obj/effect/shelterbee
	name = "shelterbee"
	icon = 'icons/mob/64.dmi'
	icon_state = "shelterbee"
	anchored = ANCHORED
	pixel_x = -16
	pixel_y = -16

/datum/achievementReward/participantribbon
	title = "(Item) Participation Ribbon"
	desc = "Receive a participation ribbon. No refunds!"
	required_medal = "Fun Times"
	category = MEDAL::REWARD::CATEGORY::ITEM
	COPY_ATOM_ICON(/obj/item/sticker/ribbon/participant)

	rewardActivate(var/mob/activator)
		var/ribbon = new/obj/item/sticker/ribbon/participant(get_turf(activator))
		activator.put_in_hand_or_drop(ribbon)
		return 1

/datum/achievementReward/xenoarcheology_hat
	title = "(Item) Xenoarchaeologist Hat"
	desc = "Receive a hat that shows your love of space relics."
	required_medal = "Licensed Archaeologist"
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	once_per_round = TRUE
	COPY_ATOM_ICON(/obj/item/clothing/head/safari/artsci)

	rewardActivate(var/mob/activator)
		var/hat = new/obj/item/clothing/head/safari/artsci(get_turf(activator))
		activator.put_in_hand_or_drop(hat)
		return TRUE

/datum/achievementReward/goldbud
	title = "(Skin) Golden PR-4 Guardbuddy Frame"
	desc = "Gold plates a held PR-4 Guardbuddy frame."
	required_medal = "Ol' buddy ol' pal"
	once_per_round = 1
	category = MEDAL::REWARD::CATEGORY::ITEM
	icon = 'icons/obj/bots/robuddy/pr-4.dmi'
	icon_state = "skin-gold"

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		var/obj/item/guardbot_frame/old/skin_target = activator.find_type_in_hand(/obj/item/guardbot_frame/old)
		if (skin_target)
			new /obj/item/guardbot_frame/old/golden(get_turf(activator))
			qdel(skin_target)
			return 1

		boutput(activator, SPAN_ALERT("You need to be holding a PR-4 Guardbuddy frame in order to claim this reward!"))
		return


/proc/smugproc()
	set name = ":smug:"
	set desc = "Allows you to show others how great you feel about yourself for having paid 10 bucks."
	set category = "Commands"

	animate_emote(usr, /obj/effect/smug)
	usr.verbs -= /proc/smugproc
	usr.verbs += /proc/smugprocCD
	SPAWN(30 SECONDS)
		boutput(usr, SPAN_NOTICE("You can now be smug again! Go hog wild."))
		usr.verbs += /proc/smugproc
		usr.verbs -= /proc/smugprocCD
	return

/proc/smugprocCD()
	set name = ":smug:"
	set desc = "Currently on cooldown."
	set category = "Commands"

	boutput(usr, SPAN_ALERT("You can't use that again just yet."))
	return

/obj/effect/smug
	name = "smug"
	icon = 'icons/mob/64.dmi'
	icon_state = "smug"
	anchored = ANCHORED
	pixel_x = -16
	pixel_y = -16

/datum/achievementReward/beefriend
	title = "(Reagent) Bee"
	desc = "You're gonna burp one up, probably."
	required_medal = "Bombini is Missing!"
	COPY_ATOM_ICON(/obj/npc/trader/bee)

	rewardActivate(var/mob/activator)
		if (!activator.reagents) return
		activator.reagents.add_reagent("bee", 5)
		boutput (activator, SPAN_ALERT("Pleeze hold, bee will bee with thee shortlee!") )
		return 1

/datum/achievementReward/bloodflood
	title = "(Fancy Gib) Plague of Blood"
	desc = "This will cleanse you of Original Sin (permanently)."
	required_medal = "Original Sin"
	COPY_ATOM_ICON(/obj/item/skull/vampire)
	// once_per_round = 0

	rewardActivate(var/mob/activator)
		if (isdead(activator))
			boutput(activator, SPAN_ALERT("You uh, yeah no- you already popped, buddy."))
			return
		if (activator.restrained() || is_incapacitated(activator))
			boutput(activator, SPAN_ALERT("Absolutely Not. You can't be incapacitated."))
			return
		var/blood_id = "blood"
		var/blood_amount = 500
		var/blood_mult = 6.9
		var/mob/living/L = activator
		if(istype(L))
			var/mob/living/carbon/human/H = activator
			if(L.blood_id)
				blood_id = L.blood_id
			if(istype(H) && H.blood_volume)
				blood_amount = H.blood_volume
		activator.suiciding = 1
		var/turf/T = get_turf(activator)
		if (L?.traitHolder?.hasTrait("hemophilia"))
			blood_mult = blood_mult + 3
		T.fluid_react_single(blood_id,blood_mult * blood_amount)
		var/result = activator.mind.get_player().clear_medal("Original Sin")
		logTheThing(LOG_COMBAT, activator, "Activated the blood flood gib reward thing (Original Sin)")
		if (result)
			boutput(activator, SPAN_ALERT("You feel your soul cleansed of sin."))
			playsound(T, 'sound/voice/farts/diarrhea.ogg', 50, TRUE)
		activator.gib()
		return 1

/datum/achievementReward/HotrodHelmet
	title = "(Skin) Hotrod Welding Helmet"
	desc = "Requires you to hold a welding helmet."
	required_medal = "Slow Burn"
	once_per_round = 0
	category = MEDAL::REWARD::CATEGORY::CLOTHING
	COPY_ATOM_ICON(/obj/item/clothing/head/helmet/welding/fire)

	rewardActivate(var/mob/activator)
		if (!istype(activator))
			return

		var/obj/item/clothing/head/helmet/welding/skin_target = activator.find_type_in_hand(/obj/item/clothing/head/helmet/welding)
		if (skin_target)
			var/obj/item/clothing/head/helmet/welding/fire/new_helmet = new /obj/item/clothing/head/helmet/welding/fire(get_turf(activator))
			new_helmet.forensic_holder = skin_target.forensic_holder
			qdel(skin_target)
			activator.put_in_hand_or_drop(new_helmet)
			return 1
		else
			boutput(activator, SPAN_ALERT("Unable to redeem... you need to have a welding helmet in your hands."))
			return

/datum/achievementReward/fishing_rod
	title = "(Skin) Gilded Fishing Rod"
	desc = "One use, requires you to hold a fishing rod."
	required_medal = "So Long, and Thanks for All the Fish"
	category = MEDAL::REWARD::CATEGORY::ITEM
	icon = 'icons/obj/items/fishing_gear.dmi'
	icon_state = "reward_icon"

	rewardActivate(mob/activator)
		var/obj/item/fishing_rod/rod = activator.find_type_in_hand(/obj/item/fishing_rod) || activator.find_type_in_hand(/obj/item/syndie_fishing_rod)
		if (!rod)
			boutput(activator, SPAN_ALERT("Unable to redeem... You must have a fishing rod in your hands!"))
			return null
		rod.gilded = TRUE
		rod.UpdateIcon()
		activator.update_inhands()
		return TRUE

// Reward management stuff

/datum/achievementReward/contributor
	title = "Contributor Rewards"
	desc = "A whole host of things and buttons to reward you for contributing!"
	required_medal = "Contributor"
	once_per_round = 0
	mobonly = 0
	COPY_ATOM_ICON(/obj/item/organ/heart)

	rewardActivate(mob/user)
		ui_interact(user)
		return 1

	/// [name, desc, callback]
	var/contrib_rewards = list(
		list("Silly Screams", "Crazy silly screams for your character!", PROC_REF(sillyscream)),
	)

	ui_state(mob/user)
		. = tgui_always_state

	ui_interact(mob/user, datum/tgui/ui)
		ui = tgui_process.try_update_ui(user, src, ui)
		if(!ui)
			ui = new(user, src, "ContributorRewards")
			ui.open()

	ui_static_data(mob/user)
		var/titles = list()
		var/descs = list()
		for (var/reward in contrib_rewards)
			titles += reward[1]
			descs += reward[2]
		. = list(
			"rewardTitles" = titles,
			"rewardDescs" = descs,
		)

	ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
		. = ..()
		if (.)
			return

		switch(action)
			if("redeem")
				var/reward_idx = text2num(params["reward_idx"])
				INVOKE_ASYNC(src, contrib_rewards[reward_idx][3], ui.user)

	proc/sillyscream(mob/M)
		var/mob/living/living = M
		if(istype( living ))
			M.bioHolder.mobAppearance.screamsounds["sillyscream"] = pick('sound/voice/screams/sillyscream1.ogg', 'sound/voice/screams/sillyscream2.ogg')
			M.bioHolder.mobAppearance.screamsound = "sillyscream"
			M.bioHolder.mobAppearance.UpdateMob()
			M.playsound_local_not_inworld(living.sound_scream, 100)
			return 1
		else
			boutput( usr, SPAN_ALERT("Hmm.. I can't set the scream sound of that!") )
			return 0

#undef COPY_ATOM_ICON
