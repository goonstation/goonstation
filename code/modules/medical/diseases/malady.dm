
/datum/ailment/malady
	name = "Malady"
	scantype = "Medical Malady"
	cure_flags = CURE_UNKNOWN
	strain_type = /datum/ailment_data/malady

/datum/ailment_data/malady
	var/robo_restart = 0 // used for cyberheart stuff
	var/affected_area = null // used for bloodclots, can be chest (heart, eventually lung), head (brain), limb

	copy_other(datum/ailment_data/malady/other)
		..()
		src.affected_area = other.affected_area

	New()
		..()
		master = get_disease_from_path(/datum/ailment/malady)
		master.tickcount = 0

	stage_act(mult)
		if (!affected_mob || disposed)
			return 1

		if (!istype(master,/datum/ailment/))
			affected_mob.ailments -= src
			qdel(src)
			return 1

		if (stage > master.max_stages)
			stage = master.max_stages

		if (stage < 1) // if it's less than one just get rid of it, goddamn
			affected_mob.cure_disease(src)
			return 1

		var/is_suppressed = src.is_suppressed()
		var/advance_prob = stage_prob
		if (state == "Acute")
			advance_prob *= 2

		if (probmult(advance_prob))
			if (state == "Remissive")
				var/previous_stage = src.stage
				src.stage--
				if (src.stage < 1)
					affected_mob.cure_disease(src)
				else
					src.master.on_stage_change(src.affected_mob, src, previous_stage)
				return 1
			else if (is_suppressed || master.tickcount >= master.min_advance_ticks)
				// The minimum delay limits worsening, while suppression can regress on any successful roll
				if (src.advance_stage(is_suppressed))
					master.tickcount = 0

		// Common cures
		if (!(cure_flags & CURE_INCURABLE))
			if ((cure_flags & CURE_SLEEP) && affected_mob.sleeping && probmult(33))
				state = "Remissive"
				return 1

			else if ((cure_flags & CURE_TIME) && probmult(5))
				state = "Remissive"
				return 1

			else if (affected_mob.bodytemperature >= temperature_cure)
				state = "Remissive"
				return 1

			if (reagentcure.len && affected_mob.reagents)
				for (var/current_id in affected_mob.reagents.reagent_list)
					if (reagentcure.Find(current_id))
						var/we_are_cured = 0
						var/reagcure_prob = reagentcure[current_id]
						if (isnum(reagcure_prob))
							if (probmult(reagcure_prob))
								we_are_cured = 1
						else if (probmult(recureprob))
							we_are_cured = 1
						if (we_are_cured)
							state = "Remissive"
							return 1

		if (state == "Asymptomatic")
			return 1

		SPAWN(rand(1,5))
			// vary it up a bit so the processing doesnt look quite as transparent
			if (master)
				master.stage_act(affected_mob, src, mult)

		master.tickcount++

		return 0

/* -------------------- Shock -------------------- */
/datum/ailment/malady/shock
	name = "Shock"
	scantype = "Medical Emergency"
	info = "The patient is in shock."
	max_stages = 3
	cure_flags = CURE_CUSTOM
	cure_desc = "Saline solution"
	reagentcure = list("saline")
	recureprob = 10
	affected_species = list("Human","Monkey")
	stage_prob = 6
	min_advance_ticks = 5 //delay!!

/datum/ailment/malady/shock/stage_act(var/mob/living/affected_mob, var/datum/ailment_data/malady/D, mult)
	if (..())
		return
	if (affected_mob.health >= 25 && affected_mob.nutrition >= 0)
		var/mob/living/carbon/human/H = null
		if(ishuman(affected_mob))
			H = affected_mob
		if(!H || H.blood_volume > 250)
			boutput(affected_mob, SPAN_NOTICE("You feel better."))
			affected_mob.cure_disease(D)
			return
	switch(D.stage)
		if (1)
			if (probmult(0.1))
				boutput(affected_mob, SPAN_NOTICE("You feel better."))
				affected_mob.cure_disease(D)
				return
			if (probmult(8))
				affected_mob.emote(pick("shiver", "pale", "moan"))
			if (probmult(5))
				boutput(affected_mob, SPAN_ALERT("You feel weak!"))
		if (2)
			if (probmult(0.1))
				boutput(affected_mob, SPAN_NOTICE("You feel better."))
				affected_mob.cure_disease(D)
				return
			if (probmult(8))
				affected_mob.emote(pick("shiver", "pale", "moan", "shudder", "tremble"))
			if (probmult(5))
				affected_mob.emote("faint", "collapse", "groan")
			if (probmult(5))
				boutput(affected_mob, SPAN_ALERT("You feel absolutely terrible!"))
		if (3)
			if (probmult(0.1))
				boutput(affected_mob, SPAN_NOTICE("You feel better."))
				affected_mob.cure_disease(D)
				return
			if (probmult(8))
				affected_mob.emote(pick("shudder", "pale", "tremble", "groan", "shake"))
			if (probmult(5))
				affected_mob.emote(pick("faint", "collapse", "groan"))
			if (probmult(5))
				boutput(affected_mob, SPAN_ALERT("You feel horrible!"))
			if (probmult(7))
				boutput(affected_mob, SPAN_ALERT("You can't breathe!"))
				affected_mob.losebreath++
			if (probmult(5))
				affected_mob.contract_disease(/datum/ailment/malady/heartfailure,null,null,1)

/*------------------- Hypoglycemia -------------------*/
/datum/ailment/malady/hypoglycemia
	name = "Hypoglycemia"
	scantype = "Medical Emergency"
	max_stages = 3
	info = "The patient has low blood sugar."
	cure_flags = CURE_CUSTOM
	cure_desc = "Deactivation of implants/augments combined with eating or glucose treatment"
	affected_species = list("Human")
	stage_prob = 1

/datum/ailment/malady/hypoglycemia/stage_act(var/mob/living/affected_mob, var/datum/ailment_data/malady/D, mult)
	if(..())
		return
	if(affected_mob.nutrition > 0)
		boutput(affected_mob, SPAN_NOTICE("You feel a lot better!"))
		affected_mob.cure_disease(D)
		return
	switch(D.stage)
		if (1)
			if (probmult(4))
				boutput(affected_mob, SPAN_ALERT("You feel hungry!"))
			if (probmult(2))
				boutput(affected_mob, SPAN_ALERT("You have a headache!"))
			if (probmult(2))
				boutput(affected_mob, SPAN_ALERT("You feel [pick("anxious","depressed")]!"))
		if(2)
			if (probmult(4))
				boutput(affected_mob, SPAN_ALERT("You feel like everything is wrong with your life!"))
			if (probmult(5))
				affected_mob.changeStatus("slowed", rand(8,32) SECONDS)
				boutput(affected_mob, SPAN_ALERT("You feel [pick("tired", "exhausted", "sluggish")]."))
			if (probmult(5))
				affected_mob.changeStatus("knockdown", 12 SECONDS)
				affected_mob.stuttering = max(10, affected_mob.stuttering)
				boutput(affected_mob, SPAN_ALERT("You feel [pick("numb", "confused", "dizzy", "lightheaded")]."))
				affected_mob.emote("collapse")
		if(3)
			if(probmult(8))
				affected_mob.contract_disease(/datum/ailment/malady/shock,null,null,1)
			if(probmult(12))
				affected_mob.changeStatus("knockdown", 12 SECONDS)
				affected_mob.stuttering = max(10, affected_mob.stuttering)
				boutput(affected_mob, SPAN_ALERT("You feel [pick("numb", "confused", "dizzy", "lightheaded")]."))
				affected_mob.emote("collapse")
			if (probmult(12))
				boutput(affected_mob, SPAN_ALERT("You feel [pick("tired", "exhausted", "sluggish")]."))
				affected_mob.changeStatus("slowed", rand(8,32) SECONDS)



/* -------------------- Blood Clot -------------------- */
/datum/ailment/malady/bloodclot
	name = "Blood Clot"
	scantype = "Potential Medical Emergency"
	max_stages = 1
	info = "The patient has a blood clot."
	cure_flags = CURE_CUSTOM
	cure_desc = "Anticoagulants"
	reagentcure = list("heparin"=10, "acetylsalicylic_acid"=5)
	affected_species = list("Human","Monkey")
	stage_prob = 5

/datum/ailment/malady/bloodclot/on_infection(var/mob/living/affected_mob,var/datum/ailment_data/malady/D)
	..()
	if (D)
		D.state = "Asymptomatic" // not doing anything at first

/datum/ailment/malady/bloodclot/on_remove(var/mob/living/affected_mob,var/datum/ailment_data/malady/D)
	..()
	if (iscarbon(affected_mob))
		var/mob/living/carbon/C = affected_mob
		REMOVE_ATOM_PROPERTY(C, PROP_MOB_STAMINA_REGEN_BONUS, "bloodclot")
		C.remove_stam_mod_max("bloodclot")

/datum/ailment/malady/bloodclot/stage_act(var/mob/living/affected_mob, var/datum/ailment_data/malady/D, mult)
	if (D?.state == "Asymptomatic")
		if (prob(1) && (prob(1) || affected_mob.find_ailment_by_type(/datum/ailment/malady/heartdisease) || affected_mob.reagents && affected_mob.reagents.has_reagent("proconvertin"))) // very low prob to become...
			D.state = "Active"
			D.scantype = "Medical Emergency"
	if (..())
		return
	if (D?.state == "Active")
		if (!ishuman(affected_mob))
			affected_mob.cure_disease(D)
			return
		var/mob/living/carbon/human/H = affected_mob
		if (!D.affected_area && probmult(20))
			var/list/possible_areas = list()
			if (H.organHolder)
				if (H.organHolder.heart)
					possible_areas += "chest"
				if (H.organHolder.brain)
					possible_areas += "head"
			if (H.limbs)
				if (H.limbs.l_arm)
					possible_areas += "left arm"
				if (H.limbs.r_arm)
					possible_areas += "right arm"
				if (H.limbs.l_leg)
					possible_areas += "left leg"
				if (H.limbs.r_leg)
					possible_areas += "right leg"
			D.affected_area = pick(possible_areas)
			if (!D.affected_area)
				affected_mob.cure_disease(D)
				return
			boutput(affected_mob, SPAN_ALERT("Your [D.affected_area] starts hurting!"))
		else if (probmult(3))
			boutput(affected_mob, SPAN_ALERT("Your [D.affected_area] hurts!"))

		switch (D.affected_area)
			if ("chest")
				if (H.organHolder && !H.organHolder.heart) // you need a heart to have an embolism in it
					affected_mob.cure_disease(D)
					return
				if (probmult(5) && iscarbon(affected_mob))
					var/mob/living/carbon/C = affected_mob
					APPLY_ATOM_PROPERTY(C, PROP_MOB_STAMINA_REGEN_BONUS, "bloodclot", -2)
					C.add_stam_mod_max("bloodclot", -10)
				if (probmult(5))
					affected_mob.losebreath ++
				if (probmult(5))
					affected_mob.take_oxygen_deprivation(rand(1,2))
				if (probmult(5))
					affected_mob?.organHolder.damage_organ(tox=2*mult, organ="heart")
				if (probmult(5))
					affected_mob.emote(pick("twitch", "groan", "gasp"))
				if (probmult(1))
					affected_mob.contract_disease(/datum/ailment/malady/heartfailure,null,null,1)
			if ("head")
				if (H.organHolder && !H.organHolder.head || !H.organHolder.brain) // you need a brain to have an embolism in it
					affected_mob.cure_disease(D)
					return
				if (probmult(5) && iscarbon(affected_mob))
					var/mob/living/carbon/C = affected_mob
					APPLY_ATOM_PROPERTY(C, PROP_MOB_STAMINA_REGEN_BONUS, "bloodclot", -2)
					C.add_stam_mod_max("bloodclot", -10)
				if (probmult(8))
					affected_mob.take_brain_damage(10)
				if (probmult(5))
					affected_mob.stuttering += 1
				if (probmult(2))
					affected_mob.changeStatus("drowsy", 5 SECONDS)
				if (probmult(5))
					affected_mob.emote(pick("faint", "collapse", "twitch", "groan"))
			else // a limb or whatever
				if (H.limbs)
					if (D.affected_area == "left arm" && !H.limbs.l_arm)
						affected_mob.cure_disease(D)
						return
					else if (D.affected_area == "right arm" && !H.limbs.r_arm)
						affected_mob.cure_disease(D)
						return
					else if (D.affected_area == "left leg" && !H.limbs.l_leg)
						affected_mob.cure_disease(D)
						return
					else if (D.affected_area == "right leg" && !H.limbs.r_leg)
						affected_mob.cure_disease(D)
						return
				if (probmult(2)) // the clot moves
					boutput(affected_mob, SPAN_NOTICE("Your [D.affected_area] stops hurting."))
					if (prob(1))
						affected_mob.cure_disease(D)
						return
					D.affected_area = null
					if (iscarbon(affected_mob))
						var/mob/living/carbon/C = affected_mob
						REMOVE_ATOM_PROPERTY(C, PROP_MOB_STAMINA_REGEN_BONUS, "bloodclot")
						C.remove_stam_mod_max("bloodclot")

/* -------------------- Heart Disease -------------------- */
/datum/ailment/malady/heartdisease
	name = "Heart Disease"
	scantype = "Medical Concern"
	info = "The patient's arteries have narrowed."
	max_stages = 2
	cure_flags = CURE_CUSTOM
	cure_desc = "Lifestyle Changes, Anticoagulants or Aspirin"
	reagentcure = list("heparin"=1, "salicylic_acid"=2, "acetylsalicylic_acid"=4)
	affected_species = list("Human","Monkey")
	stage_prob = 1

/datum/ailment/malady/heartdisease/on_infection(var/mob/living/affected_mob,var/datum/ailment_data/malady/D)
	..()
	if (iscarbon(affected_mob))
		var/mob/living/carbon/C = affected_mob
		APPLY_ATOM_PROPERTY(C, PROP_MOB_STAMINA_REGEN_BONUS, "heartdisease", -2)
		C.add_stam_mod_max("heartdisease", -10)

/datum/ailment/malady/heartdisease/on_remove(var/mob/living/affected_mob,var/datum/ailment_data/malady/D)
	..()
	if (iscarbon(affected_mob))
		var/mob/living/carbon/C = affected_mob
		REMOVE_ATOM_PROPERTY(C, PROP_MOB_STAMINA_REGEN_BONUS, "heartdisease")
		C.remove_stam_mod_max("heartdisease")

/datum/ailment/malady/heartdisease/stage_act(var/mob/living/affected_mob, var/datum/ailment_data/malady/D, mult)
	if (..())
		return
	// chest pains, heartburn, shortness of breath (losebreath)
	if (ishuman(affected_mob))
		var/mob/living/carbon/human/H = affected_mob
		if (H.organHolder)
			var/datum/organHolder/oH = H.organHolder
			if (!oH.heart) // where it go??  I don't know but it can't be diseased and hurt you if you don't have one sorry
				affected_mob.cure_disease(D)
				return
			if (oH.heart.robotic) // robit heart can't get disease!! not this kind at least
				affected_mob.cure_disease(D)
				return
		else // no organholder? shruuug
			affected_mob.cure_disease(D)
			return

		var/cureprob = 0
		if (H.blood_pressure["total"] < 666) // very high bp
			cureprob += 5
		if (H.blood_pressure["total"] < 585) // high bp
			cureprob += 5
		if (!H.bioHolder)
			cureprob += 5
		if (!H.reagents || !H.reagents.has_reagent("cholesterol"))
			cureprob += 5
		if (D.stage >= 2)
			cureprob -= 10

		if (probmult(cureprob))
			affected_mob.cure_disease(D)
			return
		else if (cureprob > 10 && src.reagentcure["heparin"] < 2)
			reagentcure = list("heparin"=2, "salicylic_acid"=4, "acetylsalicylic_acid"=8)

		if (D.stage >= 1) // chest pain, heartburn, shortness of breath and a little bit of damage from heart not getting enough oxygen
			if (probmult(5))
				var/msg = pick("Your chest hurts[prob(20) ? ". The pain radiates down your [pick("left arm", "back")]" : null].</span>",\
				"You feel a burning pain in your chest.</span>",\
				"Your chest feels tight.</span>",\
				"You feel a squeezing pressure in your chest.</span>",\
				"You feel short of breath.</span>")
				if (prob(1) && prob(10))
					msg = "It feels like you're being hugged real hard by a bear! Or maybe a robot! Maybe a robot bear!!</span><br>Point is that your chest hurts and it's hard to breath.[prob(5) ? "<br>A robot bear would be kinda cool though. Do they make those?" : null]"
				boutput(affected_mob, SPAN_ALERT("[msg]"))
			if (probmult(2))
				affected_mob.losebreath = max(affected_mob.losebreath, 1)
			if (probmult(2))
				affected_mob.take_oxygen_deprivation(1)
			if (probmult(2))
				affected_mob.emote("gasp")

		if (D.stage >= 2) // danger zone!! chance of heart attack!!
			if (probmult(1))
				affected_mob.contract_disease(/datum/ailment/malady/heartfailure,null,null,1)

/* -------------------- Cardiac Failure -------------------- */
/datum/ailment/malady/heartfailure
	name = "Cardiac Failure"
	scantype = "Medical Emergency"
	info = "The patient is having a cardiac emergency."
	max_stages = 3
	cure_flags = CURE_CUSTOM
	cure_desc = "Cardiac Stimulants"
	reagentcure = list("atropine"=8,"epinephrine"=10,"heparin"=5)
	recureprob = 10
	affected_species = list("Human","Monkey")
	stage_prob = 5

/datum/ailment/malady/heartfailure/stage_act(var/mob/living/affected_mob, var/datum/ailment_data/malady/D, mult)
	if (..())
		return

	if (ishuman(affected_mob))
		var/mob/living/carbon/human/H = affected_mob
		if (!H.organHolder)
			H.cure_disease(D)
			return
		if (!H.organHolder.heart)
			H.cure_disease(D)
			return
		else if (H.organHolder.heart && H.organHolder.heart.robotic && !H.organHolder.heart.broken && !D.robo_restart)
			var/datum/organHolder/oH = H.organHolder
			boutput(H, SPAN_ALERT("Your cyberheart detects a cardiac event and attempts to return to its normal rhythm!"))
			if (probmult(40) && oH.heart.emagged)
				D.robo_restart = 1
				SPAWN(oH.heart.emagged ? 200 : 300)
					D.robo_restart = 0
				SPAWN(3 SECONDS)
					if (H)
						H.cure_disease(D)
						boutput(H, SPAN_ALERT("Your cyberheart returns to its normal rhythm!"))
					return
			else if (probmult(25))
				D.robo_restart = 1
				SPAWN(oH.heart.emagged ? 200 : 300)
					D?.robo_restart = 0
				SPAWN(3 SECONDS)
					if (H)
						H.cure_disease(D)
						boutput(H, SPAN_ALERT("Your cyberheart returns to its normal rhythm!"))
					return
			else
				D.robo_restart = 1
				SPAWN(oH.heart.emagged ? 200 : 300)
					D?.robo_restart = 0
				SPAWN(3 SECONDS)
					if (H)
						boutput(H, SPAN_ALERT("Your cyberheart fails to return to its normal rhythm!"))

	switch (D.stage)
		if (1)
			if (probmult(0.1))
				boutput(affected_mob, SPAN_NOTICE("You feel better."))
				affected_mob.cure_disease(D)
				return
			if (probmult(8))
				affected_mob.emote(pick("pale", "shudder"))
			if (probmult(5))
				boutput(affected_mob, SPAN_ALERT("Your arm hurts!"))
			else if (probmult(5))
				boutput(affected_mob, SPAN_ALERT("Your chest hurts!"))
		if (2)
			if (probmult(0.1))
				boutput(affected_mob, SPAN_NOTICE("You feel better."))
				affected_mob.add_ailment_resistance(src.type, src.type)
				affected_mob.ailments -= src
				return
			if(!ON_COOLDOWN(affected_mob, "heartbeat_noise", 32 SECONDS) && !affected_mob.find_ailment_by_type(/datum/ailment/malady/flatline))
				affected_mob.playsound_local(affected_mob, 'sound/effects/heartbeat_critical.ogg', 30, FALSE)
			if (probmult(8))
				affected_mob.emote(pick("pale", "groan"))
			if (probmult(5))
				boutput(affected_mob, SPAN_ALERT("Your heart lurches in your chest!"))
				affected_mob.losebreath++
			if (probmult(3))
				boutput(affected_mob, SPAN_ALERT("Your heart stops beating!"))
				affected_mob.losebreath+=3
			if (probmult(5))
				affected_mob.emote(pick("faint", "collapse", "groan"))
		if (3)
			affected_mob.take_oxygen_deprivation(1)
			if(!ON_COOLDOWN(affected_mob, "heartbeat_noise", 32 SECONDS) && !affected_mob.find_ailment_by_type(/datum/ailment/malady/flatline))
				affected_mob.playsound_local(affected_mob, 'sound/effects/heartbeat_critical.ogg', 30, FALSE)
			if (probmult(8))
				affected_mob.emote(pick("twitch", "gasp"))
			if (probmult(1) && !affected_mob.hasStatus("defibbed")) // down from 5
				affected_mob.contract_disease(/datum/ailment/malady/flatline,null,null,1)

/* -------------------- Cardiac Arrest -------------------- */
/datum/ailment/malady/flatline
	name = "Cardiac Arrest"
	scantype = "Medical Emergency"
	info = "The patient's heart has stopped."
	max_stages = 1
	cure_flags = CURE_ELEC_SHOCK
	affected_species = list("Human","Monkey")
	reagentcure = list("atropine" = 0.01, // atropine is not recommended for use in treating cardiac arrest anymore but SHRUG
	"epinephrine" = 0.1) // epi is recommended though

/datum/ailment/malady/flatline/stage_act(var/mob/living/affected_mob, var/datum/ailment_data/malady/D, mult)
	if (..())
		return
	if (ishuman(affected_mob))
		var/mob/living/carbon/human/H = affected_mob
		if (!H.organHolder)
			H.cure_disease(D)
			return
		if (!H.organHolder.heart)
			H.cure_disease(D)
			return
		// cardiac failure is now superceeded by cardiac arrest, with a chance to return to that state when the heart starts again
		if(H.find_ailment_by_type(/datum/ailment/malady/flatline))
			H.cure_disease_by_path(/datum/ailment/malady/heartfailure)

		if (H.organHolder.heart.robotic && !H.organHolder.heart.broken && !D.robo_restart)
			boutput(H, SPAN_ALERT("Your cyberheart detects a cardiac event and attempts to return to its normal rhythm!"))

			if (probmult(20) && H.organHolder.heart.emagged)
				H.cure_disease(D)
				D.robo_restart = 1
				if (H.organHolder.heart.emagged)
					SPAWN(20 SECONDS)
						D.robo_restart = 0
				else
					SPAWN(30 SECONDS)
						D.robo_restart = 0
				SPAWN(3 SECONDS)
					boutput(H, SPAN_ALERT("Your cyberheart returns to its normal rhythm!"))
					return

			else if (probmult(10))
				H.cure_disease(D)
				D.robo_restart = 1
				if (H.organHolder.heart.emagged)
					SPAWN(20 SECONDS)
						D?.robo_restart = 0
				else
					SPAWN(30 SECONDS)
						D?.robo_restart = 0
				SPAWN(3 SECONDS)
					boutput(H, SPAN_ALERT("Your cyberheart returns to its normal rhythm!"))
					return

			else
				D.robo_restart = 1
				if (H.organHolder.heart.emagged)
					SPAWN(20 SECONDS)
						D?.robo_restart = 0
				else
					SPAWN(30 SECONDS)
						D?.robo_restart = 0
				SPAWN(3 SECONDS)
					boutput(H, SPAN_ALERT("Your cyberheart fails to return to its normal rhythm!"))
		else
			if (H.get_oxygen_deprivation())
				H.take_brain_damage(3 * mult)
			else if (prob(10))
				H.take_brain_damage(1 * mult)

		H.bleeding = 0
		H.bleeding_internal = 0
		H.changeStatus("knockdown", 6 * mult SECONDS)
		H.losebreath+=20 * mult
		H.take_oxygen_deprivation(20 * mult)
		if (prob(50))
			H.organHolder?.damage_organ(tox=1 * mult, organ="heart")
		else // blood ain't gettin to those other organs
			H.organHolder?.damage_organs(tox=1 * mult, organs=H.organHolder.organ_list)

/datum/ailment/malady/flatline/on_remove(var/mob/living/affected_mob,var/datum/ailment_data/D)
	if(prob(33)) // one in three chance you return to heart failure
		affected_mob?.contract_disease(/datum/ailment/malady/heartfailure, null, null, TRUE)
	..()
