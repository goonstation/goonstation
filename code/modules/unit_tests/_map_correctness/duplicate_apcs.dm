/datum/map_correctness_check/duplicate_apcs
	check_name = "Station Areas With Multiple APCs"
	check_prefabs = FALSE

/datum/map_correctness_check/duplicate_apcs/run_check()
	. = list()

	var/list/list/obj/machinery/power/apc/apcs_by_area = list()
	for_by_tcl(apc, /obj/machinery/power/apc)
		if (!inonstationz(apc))
			continue

		var/area_name = null
		if (apc.areastring)
			area_name = apc.areastring
		else
			var/area/A = get_area(apc)
			area_name = A.name

		apcs_by_area[area_name] ||= list()
		apcs_by_area[area_name] += apc

	var/list/area/station/areas = global.get_accessible_station_areas()
	for (var/area_name in areas)
		var/area/station/A = areas[area_name]
		if (!A.requires_power)
			continue

		var/list/area_apcs = apcs_by_area[area_name]

		var/apc_count = length(area_apcs)
		if (apc_count > 1)
			var/list/coordinates = list()
			for (var/obj/machinery/power/apc/duplicate_apc as anything in area_apcs)
				var/turf/T = get_turf(duplicate_apc)
				coordinates += "([T.x], [T.y], [T.z])"

			. += "[area_name] ([A.type]) has [apc_count] APCs: [coordinates.Join(", ")]"
