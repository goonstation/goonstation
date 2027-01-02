/obj/item/tool/omnitool/artifact
	name = "artifact tool"
	icon = 'icons/obj/artifacts/artifactsitem.dmi'
	inhand_image_icon = 'icons/mob/inhand/hand_general.dmi'
	mode_types = list()
	mode = null
	tool_flags = 0
	artifact = 1
	var/datum/artifact/associated_datum = /datum/artifact/tool/
	var/switch_sound // Sound it makes when switching modes

	change_mode(datum/omnimode/mode_new, mob/holder)
		if(!src.ArtifactSanityCheck() || !src.artifact:activated)
			return
		var/old_icon_state = src.icon_state
		. = ..()
		src.set_icon_state(old_icon_state)
		if(holder)
			holder.update_inhands()
		if(src.switch_sound)
			playsound(get_turf(src), src.switch_sound, 50, TRUE, -1)

	attack_self(mob/user)
		if(src.artifact && !src.artifact:activated)
			return
		return ..()

	afterattack(atom/target, mob/user, reach, params)
		var/old_icon_state = src.icon_state
		. = ..()
		src.set_icon_state(old_icon_state)

	get_desc()
		return

	// Copying this over from /obj/item/artifact does not seem to be the most optimal way to do this
	New(var/loc, var/forceartiorigin)
		..()
		var/datum/artifact/AS = new src.associated_datum(src)
		if (forceartiorigin)
			AS.validtypes = list("[forceartiorigin]")
		src.artifact = AS

		SPAWN(0)
			src.ArtifactSetup()

	disposing()
		artifact_controls.artifacts -= src
		..()

	examine()
		. = list("You have no idea what this thing is!")
		if (!src.ArtifactSanityCheck())
			return
		var/datum/artifact/A = src.artifact
		if (istext(A.examine_hint) && (usr && (usr.traitHolder?.hasTrait("training_scientist")) || isobserver(usr)))
			if (A.activated)
				. += SPAN_ARTHINT("Seems like it's set to some sort of [src.mode?.mode_name] configuration.")
			else
				. += SPAN_ARTHINT(A.examine_hint)

	UpdateName()
		src.name = "[src.name_prefix(null, 1)][src.real_name][src.name_suffix(null, 1)]"

	attackby(obj/item/W, mob/user)
		if (src.Artifact_attackby(W,user))
			..()

	emp_act()
		src.Artifact_emp_act()

	reagent_act(reagent_id,volume)
		if (..())
			return
		src.Artifact_reagent_act(reagent_id, volume)
		return

	hitby(atom/movable/M, datum/thrown_thing/thr)
		if (isitem(M))
			var/obj/item/ITM = M
			for (var/obj/machinery/networked/test_apparatus/impact_pad/I in src.loc.contents)
				I.impactpad_senseforce(src, ITM)
		..()

/datum/artifact/tool
	associated_object = /obj/item/tool/omnitool/artifact
	type_name = "Tool"
	type_size = ARTIFACT_SIZE_MEDIUM
	rarity_weight = 400
	validtypes = list("ancient","precursor","clockwork")
	react_xray = list(16,78,90,9,"COMPLEX")
	validtriggers = list(/datum/artifact_trigger/force, /datum/artifact_trigger/electric, /datum/artifact_trigger/heat, /datum/artifact_trigger/cold,
	/datum/artifact_trigger/radiation, /datum/artifact_trigger/carbon_touch, /datum/artifact_trigger/silicon_touch)
	examine_hint = "It seems to have a handle you're supposed to hold it by."
	var/list/possible_modes = list(/datum/omnimode/crowbar, /datum/omnimode/screwdriver, /datum/omnimode/multitool,
		/datum/omnimode/wrench, /datum/omnimode/wirecutters, /datum/omnimode/knife,
		/datum/omnimode/welder, /datum/omnimode/deconstruct, /datum/omnimode/solder)

	post_setup()
		..()
		var/obj/item/tool/omnitool/artifact/O = src.holder
		switch(src.artitype.name)
			if ("ancient")
				O.switch_sound = pick('sound/effects/electric_shock_short.ogg', 'sound/machines/weapons-reloading.ogg', 'sound/machines/scan.ogg', 'sound/items/pickup_gun.ogg')
			if ("precursor")
				O.switch_sound  = pick('sound/effects/singsuck.ogg', 'sound/effects/screech_tone.ogg', 'sound/effects/sparks4.ogg', 'sound/effects/sparks5.ogg')
			if ("clockwork")
				O.switch_sound  = pick('sound/misc/automaton_scratch.ogg', 'sound/items/penclick.ogg', 'sound/items/can_open.ogg', 'sound/items/plate_tap.ogg', 'sound/effects/spring.ogg')
			else
				O.switch_sound  = 'sound/machines/click.ogg'

	effect_activate(var/obj/O)
		..()
		var/obj/item/tool/omnitool/artifact/I = O
		if (!length(I.list_modes))
			for (var/mode_type in src.possible_modes)
				if(prob(50))
					I.mode_types += mode_type
			if(!length(I.mode_types))
				I.mode_types += pick(src.possible_modes)
			for(var/mode_type in I.mode_types)
				var/datum/omnimode/mode_instance = new mode_type(I)
				I.list_modes += mode_instance
				I.contexts += new /datum/contextAction/omnitool(mode_instance)
			if(/datum/omnimode/welder in I.mode_types)
				I.create_reagents(rand(10, 100))
				I.reagents.add_reagent("fuel", rand(1, I.reagents.maximum_volume))
			if(/datum/omnimode/solder in I.mode_types)
				I.AddComponent(/datum/component/soldering, 1.5 SECONDS)
			if(/datum/omnimode/deconstruct in I.mode_types)
				I.AddComponent(/datum/component/deconstructing, 0.5 SECONDS, 1)
		I.change_mode(I.list_modes[1], null)

	effect_deactivate(var/obj/O)
		. = ..()
		var/obj/item/tool/omnitool/artifact/I = O
		I.mode?.on_mode_exit(null, I)
		I.mode = null
		I.tool_flags = 0
		I.welding = FALSE
		I.force = initial(I.force)
		I.throwforce = initial(I.throwforce)
		I.hit_type = initial(I.hit_type)
		I.hitsound = initial(I.hitsound)
		I.stamina_damage = initial(I.stamina_damage)
		I.stamina_cost = initial(I.stamina_cost)
		I.stamina_crit_chance = initial(I.stamina_crit_chance)
		I.setItemSpecial(/datum/item_special/simple)
