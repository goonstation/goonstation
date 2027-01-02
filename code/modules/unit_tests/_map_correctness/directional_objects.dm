/datum/map_correctness_check/directional_objects
	check_name = "Directional Objects Without Supporting Walls"
	check_prefabs = FALSE

/datum/map_correctness_check/directional_objects/run_check()
	. = list()

	for_by_tcl(directional, /datum/component/directional)
		if (directional.flags & DOES_NOT_REQUIRE_WALL)
			continue

		var/atom/A = directional.parent
		var/turf/T = get_step(A, A.dir)
		if (!isturf(T))
			continue

		// The turf is a wall.
		if (istype(T, /turf/simulated/wall) || istype(T, /turf/unsimulated/wall))
			continue

		// The turf has a window in its contents.
		if ((locate(/obj/mapping_helper/wingrille_spawn) in T) || (locate(/obj/window) in T))
			continue

		// The turf has a girder in its contents.
		if (locate(/obj/structure/girder) in T)
			continue

		// The turf has a grille in its contents.
		if (locate(/obj/mesh/grille) in T)
			continue

#ifdef MAP_OVERRIDE_PROBSTATION // Some probstation rooms have cameras and lights on random room walls, some random rooms have these as windoors instead for desks
		var/list/probstation_allowed_directional_owners = list(
			/obj/machinery/camera,
			/obj/machinery/light, // Lights aren't directional yet, but when they are they should be allowed.
		)
		if(istypes(A, probstation_allowed_directional_owners) && (locate(/obj/machinery/door/airlock/pyro/glass/windoor) in T))
			continue
#endif


		// Special areas that are permitted invalid directional objects.
		var/area/area = get_area(T)
		if (istype(area, /area/shuttle/escape))
			continue

		. += CI.format_position(A)


SET_UP_CI_TRACKING(/datum/component/directional)
