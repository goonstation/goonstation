/datum/ailment/disease/skeleton_fall_out
	name = "Skeletal Attachment Negation Syndrome" // S.A.N.S.
	spread = "Non-Contagious"
	scantype = "Medical Emergency"
	info = "The patient's skeleton has become too strong and is attempting to escape their body."
	max_stages = 5
	stage_prob = 8
	associated_reagent = "bonesfallout"
	cure_flags = CURE_INCURABLE
	cure_desc = "Defeat the empowered skeleton once it escapes from the patient's body"
	affected_species = list("Human", "Monkey")

	var/skeleton_has_escaped = FALSE

	var/mob/living/critter/skeleton/escaped = null
//
/mob/living/critter/skeleton/escaped_skeleton
	ai_type = /datum/aiHolder/escaped_skeleton
	ai_retaliates = FALSE

	var/running_from = null

	New()
		. = ..()
		SPAWN(0.5 SECONDS)
			src.say(pick("Finally","FREEDOM!","Free at last!","Run for it!", "I'M ALIVE!", "SEE YOU LATER!"))

/datum/aiHolder/escaped_skeleton
	New()
		..()

		// we need to run the hell away. now.
		default_task = get_instance(/datum/aiTask/timed/targeted/escaped_skeleton/flee, list(src))

/datum/aiTask/timed/targeted/escaped_skeleton/get_targets()
	. = list()
	if(holder.owner)
		for(var/mob/living/M in view(target_range, holder.owner))
			if(M == holder.owner) continue
			if(isalive(M))
				// run from everything that might grab it
				. += M

/datum/aiTask/timed/targeted/escaped_skeleton/frustration_check()
	.= 0
	if (!IN_RANGE(holder.owner, holder.target, target_range))
		if(frustration >= frustration_threshold) // give up already you goddamn salad.
			holder.target = null
		return 1

	if (ismob(holder.target))
		var/mob/M = holder.target
		. = !(holder.target && isalive(M))
	else
		. = !(holder.target)

// copied from human mobai code
/datum/aiTask/timed/targeted/escaped_skeleton/flee
	name = "running the hell away"
	minimum_task_ticks = 3
	maximum_task_ticks = 10
	target_range = 7
	frustration_threshold = 4
	var/last_seek = 0

	frustration_check()
		. = 0
		if (IN_RANGE(holder.owner, holder.target, target_range))
			if(frustration >= frustration_threshold) // give up already you goddamn salad.
				holder.target = null
			. = 1

	on_tick()
		if (HAS_ATOM_PROPERTY(holder.owner, PROP_MOB_CANTMOVE) || !isalive(holder.owner))
			return

		if(!holder.target)
			if (world.time > last_seek + 4 SECONDS)
				last_seek = world.time
				var/list/possible = get_targets()
				if (possible.len)
					holder.target = pick(possible)

		if(holder.target && holder.target.z == holder.owner.z)
			var/dist = GET_DIST(holder.owner, holder.target)
			if(dist <= 1)
				holder.owner.set_a_intent(INTENT_DISARM)
				holder.owner.set_dir(get_dir(holder.owner, holder.target))
				var/list/params = list()
				params["left"] = 1
				holder.owner.hand_attack(holder.target, params)

			if(dist <= target_range + 3)
				if(prob(25))
					holder.move_circ(holder.target,target_range)
				else
					holder.move_away(holder.target,target_range)
		..()

/datum/ailment/disease/skeleton_fall_out/stage_act(var/mob/living/affected_mob,  var/datum/ailment_data/D, mult)
	if (..())
		return
	if (ishuman(affected_mob))
		// cant exactly run from yourself can you
		if(isskeleton(affected_mob))
			D.state = "Asymptomatic"
			return

		if (D.state == "Asymptomatic")
			D.state = "Active"

		switch (D.stage)
			if (1)
				if(probmult(3))
					D.stage_prob = initial(D.stage_prob)
				if(probmult(2))
					boutput(affected_mob, SPAN_ALERT("You get a feeling in your bones that you are about to have a bad time."))
			if (2)
				if(probmult(1))
					affected_mob.emote("cough")
				if(probmult(1))
					boutput(affected_mob, SPAN_ALERT("Your bones ache."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)
				if(probmult(3))
					boutput(affected_mob, SPAN_ALERT("Your muscles ache."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)
				if (probmult(3))
					boutput(affected_mob, SPAN_ALERT("You feel really terrible.."))
				if(probmult(2))
					boutput(affected_mob, SPAN_ALERT("You get a feeling in your bones that you are about to have a bad time."))
			if(3)
				affected_mob.make_jittery(10)
				if(probmult(3))
					boutput(affected_mob, SPAN_ALERT("Your bones ache."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)
				if(probmult(3))
					boutput(affected_mob, SPAN_ALERT("Your muscles ache."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)

				if(probmult(10))
					boutput(affected_mob, SPAN_ALERT("Your bones start clakking."))
					playsound(affected_mob.loc, 'sound/items/Scissor.ogg', 50, 1)
				if(probmult(3))
					boutput(affected_mob, SPAN_ALERT("Your chest hurts."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)
			if(4)
				affected_mob.make_jittery(20)
				if(probmult(8))
					boutput(affected_mob, SPAN_ALERT("Your bones ache."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)
				if(probmult(5))
					boutput(affected_mob, SPAN_ALERT("Your muscles ache."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)

				if(probmult(30))
					boutput(affected_mob, SPAN_ALERT("Your bones keep clakking louder and louder."))
					playsound(affected_mob.loc, 'sound/items/Scissor.ogg', 70, 1)
				if(probmult(3))
					boutput(affected_mob, SPAN_ALERT("Your entire skeleton hurts."))
					if(prob(20))
						random_brute_damage(affected_mob, 1)
						playsound(affected_mob.loc, 'sound/impact_sounds/Flesh_Break_1.ogg', 50, 1)
			if(5)
				if (!src.skeleton_has_escaped)
					affected_mob.make_jittery(50)
					boutput(affected_mob, SPAN_ALERT("Your bones keep clakking louder and louder."))
					playsound(affected_mob.loc, 'sound/items/Scissor.ogg', 90, 1)

					if (affected_mob.get_brute_damage() < 30)
						if(probmult(40))
							affected_mob.setStatusMin("knockdown", 2 SECONDS * mult)
							boutput(affected_mob, SPAN_ALERT("Your bones start tearing their way out of you!"))
							random_brute_damage(affected_mob, 5)
							playsound(affected_mob.loc, 'sound/impact_sounds/Flesh_Break_1.ogg', 50, 1)
							affected_mob.emote("scream")

							bleed(affected_mob, 0, 5)
					else
						if(probmult(40))
							src.skeleton_escape(affected_mob, D, mult)
				else


/datum/ailment/disease/skeleton_fall_out/proc/skeleton_escape(var/mob/living/affected_mob,  var/datum/ailment_data/D, mult)
	// mimic the shambler transformation closely
	for (var/i in 0 to 5)
		affected_mob.make_jittery(1000)
		violent_standup_twitch(affected_mob)
		bleed(affected_mob, 0, 5)
		var/list/spooks = list(
			'sound/impact_sounds/Slimy_Splat_1.ogg',
			'sound/impact_sounds/Flesh_Break_1.ogg',
			'sound/impact_sounds/Flesh_Crush_1.ogg',
			'sound/impact_sounds/Flesh_Tear_1.ogg',
			'sound/impact_sounds/Flesh_Tear_2.ogg'
		)
		for (var/j in 0 to 2)
			var/spook = pick(spooks)
			spooks.Remove(spook)
			var/obj/decal/cleanable/blood/gibs/gibs = make_cleanable(/obj/decal/cleanable/blood/gibs, get_turf(affected_mob))
			gibs.streak_cleanable(pick(alldirs))
			playsound(affected_mob.loc, spook, rand(30, 50), TRUE)

		if (prob(30))
			affected_mob.emote("scream")
			affected_mob.setStatusMin("knockdown", 2 SECONDS * mult)

		sleep(ACTION_CONTROLLER_INTERVAL)

	// its all done
	boutput(affected_mob, SPAN_ALERT("Your bones escape your body and run away!"))
	src.escaped = new /mob/living/critter/skeleton/escaped_skeleton(get_turf(affected_mob))
	src.escaped.name = "[affected_mob.real_name]'s skeleton"

	// monkey skeleton exists here
	if (ismonkey(affected_mob))
		src.escaped.icon = 'icons/mob/monkey.dmi'

	src.skeleton_has_escaped = TRUE

/datum/ailment/disease/skeleton_fall_out/proc/skeletonless_stage(var/mob/living/affected_mob,  var/datum/ailment_data/D, mult)
	if(probmult(40))
		boutput(affected_mob, SPAN_ALERT("You just dont feel the same without your bones!"))
		affected_mob.changeStatus("knockdown", 2 SECONDS * mult)

	if (QDELETED(src.escaped) || isdead(src.escaped))
		boutput(affected_mob, SPAN_ALERT("You bones un-fall out."))
		src.escaped = null
		affected_mob.cure_disease_by_path(/datum/ailment/disease/skeleton_fall_out)
