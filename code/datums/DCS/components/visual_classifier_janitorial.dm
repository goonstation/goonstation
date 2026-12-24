#define RATSCAN_MESS "MESS"
#define RATSCAN_WET "WET"
#define RATSCAN_PEST "PEST"
#define IS_RATSCAN_INDEXED_TYPE(path) (ispath(path, /obj/decal/cleanable) || ispath(path, /mob/living/critter) || ispath(path, /obj/critter))

/datum/component/visual_classifier/janitorial
	display_name = "RAT//SCAN"
	boot_state = "ratscan"
	control_types = list(
		/datum/targetable/classifier/power/ratscan,
		/datum/targetable/classifier/focus/ratscan,
		/datum/targetable/classifier/filter/ratscan,
		/datum/targetable/classifier/toggle_labels/ratscan,
	)
	priority_category = RATSCAN_PEST
	category_types = list(
		RATSCAN_MESS = list(/obj/decal/cleanable),
		RATSCAN_PEST = list(
			/mob/living/critter/small_animal/mouse,
			/mob/living/critter/small_animal/cockroach,
			/mob/living/critter/small_animal/fly,
			/mob/living/critter/small_animal/mosquito,
			/mob/living/critter/small_animal/wasp,
			/mob/living/critter/small_animal/bat/angry,
			/mob/living/critter/small_animal/raccoon,
			/mob/living/critter/spider,
			/mob/living/critter/wraith/plaguerat,
			/obj/critter/bat,
			/obj/critter/raccoon,
			/obj/critter/fake_bee,
		),
		RATSCAN_WET = list(/obj/fluid, /obj/decal/cleanable/water),
	)
	filter_order = list(RATSCAN_MESS, RATSCAN_WET, RATSCAN_PEST)
	projection_types = list(
		RATSCAN_MESS = /obj/overlay/classifier_projection,
		RATSCAN_WET = /obj/overlay/classifier_projection,
		RATSCAN_PEST = /obj/overlay/classifier_projection/pest,
	)
	category_colors = list(RATSCAN_MESS = "#d1ff47", RATSCAN_WET = "#4df5ff", RATSCAN_PEST = "#ff269d")
	excluded_types = list(
		/mob/living/critter/small_animal/mouse/remy,
		/mob/living/critter/small_animal/cockroach/robo,
		/mob/living/critter/spider/nice,
		/mob/living/critter/spider/baby/nice,
		/mob/living/critter/spider/ice/nice,
		/obj/critter/bat/doctor,
	)
	flavor_labels = list(
		/mob/living/critter/small_animal/cockroach = "TENANT",
		/obj/decal/cleanable/blood = "EVIDENCE",
	)
	var/mentor_mouse_label = "FRIEND"
	var/admin_mouse_label = "HAZARD"
	var/admin_mouse_glitch_chance = 100
	var/tmp/list/unindexed_categories

	build_rules()
		..()
		src.unindexed_categories = list()
		for (var/atom/movable/path as anything in src.categories_by_type)
			var/category = src.categories_by_type[path]
			if (category && !IS_RATSCAN_INDEXED_TYPE(path) && !ispath(path, /obj/fluid))
				src.unindexed_categories[category] = TRUE

	scan_view(category)
		if (isnull(src.categories_by_type))
			src.build_rules()
		if (category ? src.unindexed_categories[category] : length(src.unindexed_categories))
			return ..()
		return src.indexed_view(global.classifier_registry.janitorial_index)

	classify(atom/movable/target)
		. = ..()
		if (. != RATSCAN_PEST)
			return
		var/mob/living/critter/small_animal/animal = target
		var/obj/critter/critter = target
		if ((istype(animal) && animal.is_pet) || (istype(critter) && critter.is_pet))
			return null

	caption_for(atom/movable/target, category)
		var/mob/living/critter/small_animal/mouse/weak/mentor/mouse = target
		if (istype(mouse))
			return mouse.is_admin ? src.admin_mouse_label : src.mentor_mouse_label
		return ..()

	glitch_chance_for(atom/movable/target)
		var/mob/living/critter/small_animal/mouse/weak/mentor/mouse = target
		if (istype(mouse) && mouse.is_admin)
			return src.admin_mouse_glitch_chance
		return ..()

/datum/targetable/classifier/power/ratscan
	icon_state = "ratscan_survey"
	standby_icon_state = "ratscan_standby"
	online_message = "online. Blink to accept the terms of service."
	standby_message = "on standby. Eyeballs restored to factory settings."

/datum/targetable/classifier/focus/ratscan
	icon_state = "ratscan_focus"

/datum/targetable/classifier/filter/ratscan
	icon_state = "ratscan_filter_all"
	filter_icons = list(
		RATSCAN_MESS = "ratscan_filter_mess",
		RATSCAN_WET = "ratscan_filter_wet",
		RATSCAN_PEST = "ratscan_filter_pest",
	)

/datum/targetable/classifier/toggle_labels/ratscan
	icon_state = "ratscan_labels"

#undef RATSCAN_MESS
#undef RATSCAN_WET
#undef RATSCAN_PEST
#undef IS_RATSCAN_INDEXED_TYPE

/obj/overlay/classifier_projection
	name = "projected classifier callout"
	icon = null
	mouse_opacity = 0
	var/duration = 0
	var/datum/component/visual_classifier/scanner
	var/atom/movable/subject

	New(loc, datum/component/visual_classifier/scanner, atom/movable/subject)
		. = ..()
		if (!scanner || !subject)
			qdel(src)
			return
		src.scanner = scanner
		src.subject = subject
		subject.vis_contents += src
		src.RegisterSignal(subject, COMSIG_PARENT_PRE_DISPOSING, PROC_REF(expire))
		if (src.duration > 0)
			SPAWN(src.duration)
				if (!QDELETED(src))
					src.expire()

	proc/expire()
		if (src.scanner?.projection == src)
			src.scanner.set_filter(src.scanner.filter_class)

	disposing()
		if (src.subject)
			src.UnregisterSignal(src.subject, COMSIG_PARENT_PRE_DISPOSING)
			src.subject.vis_contents -= src
			src.subject = null
		if (src.scanner?.projection == src)
			src.scanner.projection = null
		src.scanner = null
		. = ..()

/obj/overlay/classifier_projection/pest
	duration = 10 SECONDS
