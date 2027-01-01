
/mob/living/carbon/human/bullet_act(var/obj/projectile/P, mob/meatshield)
	. = ..()
	if(!.)
		return 0 //early return from parent

	if(istype(/atom, .))
		return . //meatshielded

	var/armor_value_bullet = get_ranged_protection()

	var/damage = 0
	if (P.proj_data)  //ZeWaka: Fix for null.ks_ratio
		damage = round((P.power*P.proj_data.ks_ratio), 1.0)
		armor_value_bullet = max(armor_value_bullet*(1-P.proj_data.armor_ignored),1)

	var/target_organ = pick("left_lung", "right_lung", "left_kidney", "right_kidney", "liver", "stomach", "intestines", "spleen", "pancreas", "appendix", "tail")
	if (P.proj_data) //Wire: Fix for: Cannot read null.damage_type
		switch(P.proj_data.damage_type)
			if (D_KINETIC)
				if (armor_value_bullet <= 1)
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(damage, 0, 0, target_organ)
					src.set_clothing_icon_dirty()

				if (src.wear_suit && armor_value_bullet >= 2)
					return
				else
					if (P.implanted)
						if (istext(P.implanted))
							P.implanted = text2path(P.implanted)
							if (!P.implanted)
								return
						var/obj/item/implant/projectile/implanted
						if (ispath(P.implanted))
							implanted = new P.implanted
						else
							implanted = P.implanted
						implanted.set_loc(src)
						if (istype(implanted))
							implanted.owner = src
							src.implant += implanted
							implanted.forensic_holder = P.forensic_holder // Give projectile forensics to the implanted bullet
							if (P.proj_data.coating)
								implanted.material_amt = P.material_amount_total()
								implanted.setMaterial(P.proj_data.coating)
							implanted.implanted(src, null, 60)
							//extra damage from silver for werewolves
							if (istype(implanted, /datum/material/metal/silver) && iswerewolf(src))
								src.TakeDamage("chest", 0, (damage/armor_value_bullet), 0, DAMAGE_BURN)
								if (src.organHolder)//Damage the organ again for more.
									src.organHolder.damage_organ(0, (damage/armor_value_bullet)*2, 0, target_organ)
			if (D_PIERCING)
				if (armor_value_bullet > 1)
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(damage/max(armor_value_bullet/3), 0, 0, target_organ)
				else
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(damage/1, 0, 0, target_organ)

				if (P.implanted)
					if (istext(P.implanted))
						P.implanted = text2path(P.implanted)
						if (!P.implanted)
							return
					var/obj/item/implant/projectile/implanted
					if (ispath(P.implanted))
						implanted = new P.implanted
					else
						implanted = P.implanted
					implanted.set_loc(src)
					if (istype(implanted))
						implanted.owner = src
						src.implant += implanted
						implanted.forensic_holder = P.forensic_holder
						if (P.proj_data.coating)
							implanted.material_amt = P.material_amount_total()
							implanted.setMaterial(P.proj_data.coating)
						implanted.implanted(src, null, 100)
					//extra damage from silver for werewolves
						if (istype(implanted, /datum/material/metal/silver) && iswerewolf(src))
							src.TakeDamage("chest", 0, (damage/armor_value_bullet), 0, DAMAGE_BURN)
							if (src.organHolder)//Damage the organ again for more burn.
								src.organHolder.damage_organ(0, (damage/armor_value_bullet)*2, 0, target_organ)

			if (D_SLASHING)
				if (armor_value_bullet > 1)
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(damage/armor_value_bullet, 0, 0, target_organ)
				else
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(damage*2, 0, 0, target_organ)

			if (D_ENERGY)
				if (armor_value_bullet > 1)
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(0, damage/armor_value_bullet, 0, target_organ)
				else
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(0, damage, 0, target_organ)

				if (istype(P.proj_data, /datum/projectile/laser))
					var/wound_num = rand(0, 4)
					var/image/I = image(icon = 'icons/mob/human.dmi', icon_state = "laser_wound-[wound_num]", layer = MOB_EFFECT_LAYER)
					src.AddOverlays(I, "laser_wound-[wound_num]")

			if (D_BURNING)
				if (armor_value_bullet > 1)
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(0, damage/armor_value_bullet, 0, target_organ)
				else
					if (src.organHolder && prob(50))
						src.organHolder.damage_organ(0, damage, 0, target_organ)

			if (D_TOXIC)
				if (P.reagents)
					if (P.implanted)
						if (istext(P.implanted))
							P.implanted = text2path(P.implanted)
							if (!P.implanted)
								return
						var/obj/item/implant/projectile/implanted = new P.implanted
						implanted.create_reagents(P.reagents.maximum_volume)
						P.reagents.trans_to(implanted, P.reagents.maximum_volume)
						implanted.set_loc(src)
						if (istype(implanted))
							implanted.owner = src
							implanted.forensic_holder = P.forensic_holder
							implanted.material_amt = P.material_amount_total()
							implanted.setMaterial(P.proj_data.coating)
							implanted.implanted(src, null, 0)
	return 1


/mob/living/carbon/human/ex_act(severity, lasttouched, power)
	..() // Logs.
	if (src.nodamage) return
	// there used to be mining radiation check here which increases severity by one
	// this needs to be derived from material properties instead and is disabled for now
	src.flash(3 SECONDS)

	if (isdead(src) && src.client)
		SPAWN(1 DECI SECOND)
			src.gib(1)
		return

	else if (isdead(src) && !src.client)
		var/atom/A = src.loc

		var/bdna = null // For forensics (Convair880).
		var/btype = null
		if (src.bioHolder && src.bioHolder.Uid && src.bioHolder.bloodType) //ZeWaka: Fix for null.bioHolder
			bdna = src.bioHolder.Uid
			btype = src.bioHolder.bloodType
		SPAWN(0)
			gibs(A, null, bdna, btype)

		qdel(src)
		return

	if(!power)
		switch(severity)
			if(1)
				power = 9		//gib
			if(2)
				power = 5		//100 damage total
			if(3)
				power = 3	//50 damage total

	var/exploprot = src.get_explosion_resistance()
	var/reduction = 0
	var/shielded = 0

	if (src.hasStatus("spellshield"))
		reduction += 2
		shielded = 1
		boutput(src, SPAN_ALERT("<b>Your Spell Shield absorbs some blast!</b>"))

	var/list/shield_amt = list()
	SEND_SIGNAL(src, COMSIG_MOB_SHIELD_ACTIVATE, power * 30, shield_amt)
	power *= max(0, (1-shield_amt["shield_strength"]))

	power *= clamp(1-exploprot, 0, 1)
	power -= reduction
	var/b_loss = clamp(power*15, 0, 125)
	var/f_loss = clamp((power-2.5)*10, 0, 120)

	var/delib_chance = b_loss - 30
	var/numb_chance = clamp(max(0,b_loss - 10) * 1.5, 0, 100)

	if(src.bioHolder && src.bioHolder.HasEffect("shoot_limb"))
		delib_chance += 20

	if (src.getStatusDuration("food_explosion_resist"))
		delib_chance = round(delib_chance / 2)

	if (prob(delib_chance) && !shielded)
		if (src.traitHolder && src.traitHolder.hasTrait("explolimbs"))
			if(prob(50))
				boutput(src, SPAN_NOTICE("<b>Your unusually strong bones keep your limbs attached through the blast!</b>"))
			else
				src.sever_limb(pick(list("l_arm","r_arm","l_leg","r_leg")))
		else
			src.sever_limb(pick(list("l_arm","r_arm","l_leg","r_leg"))) //max one delimb at once
	else if (prob(numb_chance) && !shielded) // a middle ground between a fully lost limb and no effect
		src.numb_limb(duration = 20 SECONDS, stack_duration = TRUE)

	switch (power)
		if (-INFINITY to 0) //blocked
			boutput(src, SPAN_ALERT("<b>You are shielded from the blast!</b>"))
			return
		if (6 to INFINITY) //gib?
			if(src.health < 0 || power >= 7)
				SPAWN(1 DECI SECOND)
					src.gib(1)
				return
	src.apply_sonic_stun(0, 0, 0, 0, 0, round(power*7), round(power*7), power*40)

	if (prob(b_loss) && !shielded && !reduction)
		src.changeStatus("unconscious", b_loss DECI SECONDS)
		src.force_laydown_standup()

	TakeDamage(zone="All", brute=b_loss, burn=f_loss, tox=0, damage_type=0, disallow_limb_loss=1)
	src.UpdateDamageIcon()

/mob/living/carbon/human/blob_act(var/power)
	logTheThing(LOG_COMBAT, src, "is hit by a blob")
	if (isdead(src) || src.nodamage)
		return
	var/shielded = 0
	if (src.hasStatus("spellshield"))
		shielded = 1

	var/modifier = power / 20
	var/damage = null
	if (!isdead(src))
		damage = rand(modifier, 12 + 8 * modifier)

	var/list/shield_amt = list()
	SEND_SIGNAL(src, COMSIG_MOB_SHIELD_ACTIVATE, damage * 2, shield_amt)
	damage *= max(0, (1-shield_amt["shield_strength"]))

	if (shielded)
		damage /= 4

		//src.paralysis += 1

	src.show_message(SPAN_ALERT("The blob attacks you!"))

	if (src.hasStatus("spellshield"))
		boutput(src, SPAN_ALERT("<b>Your Spell Shield absorbs some damage!</b>"))

	var/list/zones = list("head", "chest", "l_arm", "r_arm", "l_leg", "r_leg")

	var/zone = pick(zones)

	switch(zone)
		if ("head")
			if ((((src.head && src.head.body_parts_covered & HEAD) || (src.wear_mask && src.wear_mask.body_parts_covered & HEAD)) && prob(99)))
				if (prob(45))
					src.TakeDamage("head", damage, 0, 0, DAMAGE_BLUNT)
				else
					src.show_message(SPAN_ALERT("You have been protected from a hit to the head."))
				return
			if (damage > 4.9)
				changeStatus("knockdown", 2 SECONDS)
				for (var/mob/O in viewers(src, null))
					O.show_message(SPAN_ALERT("<B>The blob has weakened [src]!</B>"), 1, SPAN_ALERT("You hear someone fall."), 2)
			src.TakeDamage("head", damage, 0, 0, DAMAGE_BLUNT)
		if ("chest")
			if ((((src.wear_suit && src.wear_suit.body_parts_covered & TORSO) || (src.w_uniform && src.w_uniform.body_parts_covered & TORSO)) && prob(70)))
				src.show_message(SPAN_ALERT("You have been protected from a hit to the chest."))
				return
			if (damage > 4.9)
				if (prob(50))
					src.changeStatus("knockdown", 5 SECONDS)
					for (var/mob/O in viewers(src, null))
						O.show_message(SPAN_ALERT("<B>The blob has knocked down [src]!</B>"), 1, SPAN_ALERT("You hear someone fall."), 2)
				else
					changeStatus("stunned", 5 SECONDS)
					for (var/mob/O in viewers(src, null))
						if (O.client)	O.show_message(SPAN_ALERT("<B>The blob has stunned [src]!</B>"), 1)
				if (isalive(src))
					src.lastgasp() // calling lastgasp() here because we just got knocked out
			src.TakeDamage("chest", damage, 0, 0, DAMAGE_BLUNT)

		if ("l_arm")
			src.TakeDamage("l_arm", damage, 0, 0, DAMAGE_BLUNT)
			if (prob(20) && equipped())
				visible_message(SPAN_ALERT("<b>The blob has knocked [equipped()] out of [src]'s hand!</b>"))
				drop_item()
		if ("r_arm")
			src.TakeDamage("r_arm", damage, 0, 0, DAMAGE_BLUNT)
			if (prob(20) && equipped())
				visible_message(SPAN_ALERT("<b>The blob has knocked [equipped()] out of [src]'s hand!</b>"))
				drop_item()
		if ("l_leg")
			src.TakeDamage("l_leg", damage, 0, 0, DAMAGE_BLUNT)
			if (prob(5))
				visible_message(SPAN_ALERT("<b>The blob has knocked [src] off-balance!</b>"))
				drop_item()
				if (prob(50))
					src.changeStatus("knockdown", 1 SECOND)
		if ("r_leg")
			src.TakeDamage("r_leg", damage, 0, 0, DAMAGE_BLUNT)
			if (prob(5))
				visible_message(SPAN_ALERT("<b>The blob has knocked [src] off-balance!</b>"))
				drop_item()
				if (prob(50))
					src.changeStatus("knockdown", 1 SECOND)

	src.force_laydown_standup()

	src.UpdateDamageIcon()
	return

/mob/living/carbon/human/TakeDamage(zone, brute, burn, tox, damage_type, disallow_limb_loss, var/bypass_reversal = FALSE, var/mult = 1)
	if (src.nodamage || QDELETED(src)) return

	if (brute > 0)
		hit_twitch(src)
	else if((burn > 0 || tox > 0) && isalive(src) && !src.hasStatus("paralysis"))
		if (ischangeling(src))
			var/datum/abilityHolder/changeling/C = get_ability_holder(/datum/abilityHolder/changeling)
			if (!C || !C.in_fakedeath)
				hit_twitch(src)
		else
			hit_twitch(src)

	if (src.traitHolder && src.traitHolder.hasTrait("reversal") && !bypass_reversal)
		src.HealDamage(zone, brute, burn, tox, TRUE)
		return

	if (src.traitHolder && src.traitHolder.hasTrait("deathwish"))
		brute *= 2
		burn *= 2
		//tox *= 2

	if (src.hasStatus("humiliated"))
		brute *= 3
		burn *= 3

	if(src.traitHolder?.hasTrait("athletic"))
		brute *=1.33

	brute *= 1 - GET_ATOM_PROPERTY(src, PROP_MOB_TALISMAN_BRUTE_REDUCTION) / 100
	burn *= 1 - GET_ATOM_PROPERTY(src, PROP_MOB_TALISMAN_BURN_REDUCTION) / 100
	tox *= 1 - GET_ATOM_PROPERTY(src, PROP_MOB_TALISMAN_TOX_REDUCTION) / 100

	if(src.mutantrace) //HOW
		var/typemult
		if(islist(src.mutantrace.typevulns))
			typemult = src.mutantrace.typevulns[DAMAGE_TYPE_TO_STRING(damage_type)]
		if(!typemult)
			typemult = 1
		if(damage_type == DAMAGE_BURN)
			burn *= typemult
		else
			brute *= typemult

		brute *= src.mutantrace.brutevuln
		burn *= src.mutantrace.firevuln
		tox *= src.mutantrace.toxvuln


	//if (src.bioHolder && src.bioHolder.HasEffect("resist_toxic"))
		//tox = 0

	brute = max(0, brute)
	burn = max(0, burn)
	//tox = max(0, burn)

	if (brute + burn + tox <= 0) return

	if (src.bioHolder?.HasEffect("fire_resist") > 1)
		burn /= 2

	//Bandaid fix for tox damage being mysteriously unhooked in here.
	if (tox)
		tox = max(0, tox)
		take_toxin_damage(tox)


	switch(zone)
		if ("All", "chest")
			if (brute > 5 && organHolder)
				if(prob(60))
					src.organHolder.damage_organs(brute/5, 0, 0, list("liver", "left_kidney", "right_kidney", "stomach", "intestines","appendix", "pancreas", "tail"), 30)
				else if (prob(30))
					src.organHolder.damage_organs(brute/10, 0, 0, list("spleen", "left_lung", "right_lung"), 50)
		if("l_leg", "l_arm", "r_leg", "r_arm")
			var/obj/item/parts/P = src.limbs?.get_limb(zone)
			if(istype(P))
				var/tick_brute = brute / mult
				var/tick_burn = burn / mult
				var/tick_tox = tox / mult
				if (tick_brute > 30 && prob(percentmult(tick_brute - 30, mult)) && !disallow_limb_loss)
					P.sever()
				else if (tick_burn > 30 && prob(percentmult(tick_burn, mult)) && !disallow_limb_loss)
					src.visible_message(SPAN_ALERT("[src.name]'s [initial(P.name)] is burnt to ash!"))
					P.remove(FALSE)
					playsound(P, 'sound/impact_sounds/burn_sizzle.ogg', 30)
					if(prob(20))
						make_cleanable(/obj/decal/cleanable/ash, get_turf(src))
					qdel(P)
				else if (tick_tox > 30 && prob(percentmult(tick_tox, mult)) && !disallow_limb_loss)
					src.visible_message(SPAN_ALERT("[src.name]'s [initial(P.name)] turns to sludge!"))
					P.remove(FALSE)
					make_cleanable(/obj/decal/cleanable/molten_item{name="gooey green mass";color="#00AA00"}, get_turf(src))
					qdel(P)

	// roll a quick death roll if you're already really beat up
	// same as the standard death rolls, but an additional penalty percentage is added, based on damage taken:
	// The penalty is 5% at 5 damage, requiring 2x additional damage to raise another 5% (5 = 5%, 15 = 10%, 35 = 15%, 75 = 20%)
	if ((src.health - brute) <= -100 && brute >= 5 && !ON_COOLDOWN(src, "Death from Impact", 4 DECI SECONDS ) ) // stupid bullet hoses
		var/penalty = (5 * log(2, (brute+5)/5))
		var/deathchance = min(99, ((src.get_brain_damage() * -5) + (src.health + (src.get_oxygen_deprivation() / 2))) * -0.01 + penalty)
		if (prob(deathchance))
			src.death()
	src.bruteloss += brute
	src.burnloss += burn

	src.UpdateDamageIcon()
	health_update_queue |= src

/mob/living/carbon/human/TakeDamageAccountArmor(zone, brute, burn, tox, damage_type, mult = 1)
	var/armor_mod = 0
	//var/z_name = zone
	var/a_zone = zone
	if (a_zone in list("l_arm", "r_arm", "l_leg", "r_leg"))
		a_zone = "chest"

	armor_mod = get_melee_protection(zone, damage_type)
	/*switch (zone)
		if ("l_arm")
			z_name = "left arm"
		if ("r_arm")
			z_name = "right arm"
		if ("l_leg")
			z_name = "left leg"
		if ("r_leg")
			z_name = "right leg"*/

	brute = max(0, brute - armor_mod) * mult
	burn = max(0, burn - armor_mod) * mult
	/*
	if (brute + burn == 0)
		show_message(SPAN_NOTICE("You have been completely protected from damage on your [z_name]!"))
	else if (armor_mod != 0)
		show_message(SPAN_NOTICE("You have been partly protected from damage on your [z_name]!"))
	*///Begone, message spam. Nobody asked for this
	TakeDamage(zone, brute, burn, 0, damage_type, mult = mult)

/mob/living/carbon/human/HealDamage(zone, brute, burn, tox, var/bypass_reversal = FALSE)
	if (src.traitHolder && src.traitHolder.hasTrait("reversal"))
		src.TakeDamage(zone, brute, burn, tox, null, FALSE, TRUE)

	src.take_toxin_damage(-tox)
	src.bruteloss = max(bruteloss - brute, 0)
	src.burnloss = max(burnloss - burn, 0)

	if (brute > 0)
		if (brute >= 10 || src.get_brute_damage() <= 5)
			src.heal_slash_wound("all")
		else if (prob(10))
			src.heal_slash_wound("single")

	if (burn > 0)
		if (burn >= 10 || src.get_burn_damage() <= 5)
			src.heal_laser_wound("all")
		else if (prob(10))
			src.heal_laser_wound("single")

	src.UpdateDamageIcon()
	health_update_queue |= src
	return 1

/mob/living/carbon/human/proc/heal_slash_wound(type)
	if (type == "single")
		for (var/i in 0 to 2)
			if (src.GetOverlayImage("slash_wound-[i]"))
				src.ClearSpecificOverlays( "slash_wound-[i]")
				break
	else if (type == "all")
		src.ClearSpecificOverlays("slash_wound-0", "slash_wound-1", "slash_wound-2")

/mob/living/carbon/human/proc/heal_laser_wound(type)
	if (type == "single")
		for (var/i in 0 to 4)
			if (src.GetOverlayImage("laser_wound-[i]"))
				src.ClearSpecificOverlays("laser_wound-[i]")
				break
	else if (type == "all")
		src.ClearSpecificOverlays("laser_wound-0", "laser_wound-1", "laser_wound-2", "laser_wound-3", "laser_wound-4")

/mob/living/carbon/human/take_eye_damage(var/amount, var/tempblind = 0, var/side)
	if (!src || !ishuman(src) || (!isnum(amount) || amount == 0))
		return 0

	var/eyeblind = 0
	if (tempblind == 0)
		if (src.organHolder)
			var/datum/organHolder/O = src.organHolder
			if (side == "right")
				if (O.right_eye?.provides_sight)
					O.right_eye.brute_dam = max(0, O.right_eye.brute_dam + amount)
			else if (side == "left")
				if (O.left_eye?.provides_sight)
					O.left_eye.brute_dam = max(0, O.left_eye.brute_dam + amount)
			else
				if (O.right_eye?.provides_sight && O.left_eye?.provides_sight)
					O.right_eye.brute_dam = max(0, O.right_eye.brute_dam + (amount/2))
					O.left_eye.brute_dam = max(0, O.left_eye.brute_dam + (amount/2))
				else if (O.right_eye?.provides_sight)
					O.right_eye.brute_dam = max(0, O.right_eye.brute_dam + amount)
				else if (O.left_eye?.provides_sight)
					O.left_eye.brute_dam = max(0, O.left_eye.brute_dam + amount)
		else
			src.eye_damage = max(0, src.eye_damage + amount)
	else
		eyeblind = amount

	// Modify eye_damage or eye_blind if prompted, but don't perform more than we absolutely have to.
	var/blind_bypass = 0
	if (src.bioHolder && src.bioHolder.HasEffect("blind"))
		blind_bypass = 1

	if (amount > 0 && tempblind == 0 && blind_bypass == 0) // so we don't enter the damage switch thing if we're healing damage
		var/eye_dam = src.get_eye_damage()
		switch (eye_dam)
			if (10 to 12)
				src.change_eye_blurry(rand(3,6))

			if (12 to 15)
				src.show_text("Your eyes hurt.", "red")
				src.change_eye_blurry(rand(6,9))

			if (15 to 25)
				src.show_text("Your eyes are really starting to hurt.", "red")
				src.change_eye_blurry(rand(12,16))

				if (prob(eye_dam - 15 + 1))
					src.show_text("Your eyes are badly damaged!", "red")
					eyeblind = 5
					src.change_eye_blurry(5)
					src.bioHolder.AddEffect("bad_eyesight")
					SPAWN(10 SECONDS)
						src.bioHolder.RemoveEffect("bad_eyesight")

			if (25 to INFINITY)
				src.show_text("<B>Your eyes hurt something fierce!</B>", "red")

				//Only blind an eye if it individually meets the threshold
				var/left_eye_damaged = (src.get_eye_damage(side = "left") >= 25)
				var/right_eye_damaged = (src.get_eye_damage(side = "right") >= 25)
				if ((left_eye_damaged || right_eye_damaged) && prob(eye_dam - 25 + 1)) // But still scale the chance with total eye damage
					// Don't blind both eyes if only one is above the threshold (or they aren't individually above it)
					if(left_eye_damaged && right_eye_damaged)
						src.organHolder?.left_eye?.take_damage(100)
						src.organHolder?.right_eye?.take_damage(100)
						src.show_text("You go totally blind!", "red")
					else if (left_eye_damaged)
						src.organHolder?.left_eye?.take_damage(100)
						src.show_text("You go blind in your left eye!", "red")
					else if (right_eye_damaged)
						src.organHolder?.right_eye?.take_damage(100)
						src.show_text("You go blind in your right eye!", "red")
				else
					src.change_eye_blurry(rand(12,16))

	if (eyeblind != 0)
		src.eye_blind = max(0, src.eye_blind + eyeblind)

	//DEBUG_MESSAGE("Eye damage applied: [amount]. Tempblind: [tempblind == 0 ? "N" : "Y"]")
	return 1

/mob/living/carbon/human/get_brute_damage()
	return bruteloss

/mob/living/carbon/human/get_burn_damage()
	return burnloss

/mob/living/carbon/human/get_toxin_damage()
	return toxloss

/mob/living/carbon/human/get_eye_damage(var/tempblind = 0, var/side)
	if (tempblind == 0)
		var/eye_dam = 0
		if (src.organHolder)
			var/datum/organHolder/O = src.organHolder
			if (O.right_eye && side != "left")
				eye_dam += O.right_eye.brute_dam + O.right_eye.burn_dam + O.right_eye.tox_dam
			if (O.left_eye && side != "right")
				eye_dam += O.left_eye.brute_dam + O.left_eye.burn_dam + O.left_eye.tox_dam
		else
			eye_dam = src.eye_damage

		return eye_dam
	else
		return src.eye_blind

/mob/living/carbon/human/get_valid_target_zones()
	var/list/ret = list("chest")
	if(src.limbs.get_limb("l_arm"))
		ret += "l_arm"
	if(src.limbs.get_limb("r_arm"))
		ret += "r_arm"
	if(src.limbs.get_limb("l_leg"))
		ret += "l_leg"
	if(src.limbs.get_limb("r_leg"))
		ret += "r_leg"
	if(src.organHolder.get_organ("head"))
		ret += "head"
	return ret

/proc/random_brute_damage(var/mob/themob, var/damage, checkarmor=0) // do brute damage to a random organ
	if (!themob || !ismob(themob))
		return //???
	var/list/zones = themob.get_valid_target_zones()
	if(checkarmor)
		if (!zones || !length(zones))
			themob.TakeDamageAccountArmor("All", damage, 0, 0, DAMAGE_BLUNT)
		else
			if (prob(100 / zones.len + 1))
				themob.TakeDamageAccountArmor("All", damage, 0, 0, DAMAGE_BLUNT)
			else
				var/zone=pick(zones)
				themob.TakeDamageAccountArmor(zone, damage, 0, 0, DAMAGE_BLUNT)
	else
		if (!zones || !length(zones))
			themob.TakeDamage("All", damage, 0, 0, DAMAGE_BLUNT)
		else
			if (prob(100 / zones.len + 1))
				themob.TakeDamage("All", damage, 0, 0, DAMAGE_BLUNT)
			else
				var/zone=pick(zones)
				themob.TakeDamage(zone, damage, 0, 0, DAMAGE_BLUNT)

/proc/random_burn_damage(var/mob/themob, var/damage) // do burn damage to a random organ
	if (!themob || !ismob(themob))
		return //???
	var/list/zones = themob.get_valid_target_zones()
	if (!zones || !length(zones))
		themob.TakeDamage("All", 0, damage, 0, DAMAGE_BURN)
	else
		if (prob(100 / zones.len + 1))
			themob.TakeDamage("All", 0, damage, 0, DAMAGE_BURN)
		else
			themob.TakeDamage(pick(zones), 0, damage, 0, DAMAGE_BURN)

//ignore_organs if true. Needed for when non-functioning/missing kidney/liver genetates tox damage
/mob/living/carbon/human/take_toxin_damage(var/amount, var/ignore_organs = 0)
	if (..())
		return
	if (!ignore_organs)
		if (amount > 0 && src.organHolder)
			if (prob(30))
				src.organHolder.damage_organ(0, 0, amount/5, "left_kidney")
			if (prob(30))
				src.organHolder.damage_organ(0, 0, amount/5, "right_kidney")
			if (prob(30))
				src.organHolder.damage_organ(0, 0, amount/12, "liver")
	return

/mob/living/carbon/human/take_brain_damage(var/amount)
	if (!isnum(amount) || amount == 0)
		return 1

	if (src.organHolder && src.organHolder.brain)
		if (amount > 0)
			src.organHolder.damage_organ(amount, 0, 0, "brain")
		else
			src.organHolder.heal_organ(abs(amount), 0, 0, "brain")

	if (src.organHolder && src.organHolder.brain && src.organHolder.brain.get_damage() >= 120 && isalive(src))
		src.visible_message(SPAN_ALERT("<b>[src.name]</b> goes limp, their facial expression utterly blank."))
		INVOKE_ASYNC(src, TYPE_PROC_REF(/mob/living/carbon/human, death))


	if (amount > 0 && src.get_brain_damage() >= BRAIN_DAMAGE_SEVERE)
		if (src.listen_tree && !src.listen_tree.GetModifierByID(LISTEN_MODIFIER_BRAIN_DAMAGE))
			src.listen_tree.AddListenModifier(LISTEN_MODIFIER_BRAIN_DAMAGE)
			src.change_misstep_chance(66)
	else if (amount < 0 && src.get_brain_damage() < BRAIN_DAMAGE_SEVERE && src.listen_tree?.GetModifierByID(LISTEN_MODIFIER_BRAIN_DAMAGE))
		src.listen_tree.RemoveListenModifier(LISTEN_MODIFIER_BRAIN_DAMAGE)
		src.change_misstep_chance(-66)

	if (amount > 0 && src.get_brain_damage() >= BRAIN_DAMAGE_MODERATE && !src.HasElement(/datum/element/lifeprocess/brain))
		src.AddElement(/datum/element/lifeprocess/brain)
	else if (amount < 0 && src.get_brain_damage() < BRAIN_DAMAGE_MODERATE)
		src.RemoveElement(/datum/element/lifeprocess/brain)

/mob/living/carbon/human/get_brain_damage()
	if (src.organHolder && src.organHolder.brain)
		return src.organHolder.brain.get_damage()
	//leaving this just in case, should never be called I assume
	..()

/mob/living/carbon/human/UpdateDamage()
	..()
	src.hud?.update_health_indicator()
	src.update_health_monitor_icon()
