
TYPEINFO(/obj/machinery/door/crash_bar)
	mat_appearances_to_ignore = list("steel")
/obj/machinery/door/crash_bar
	name = "door"
	icon = 'icons/obj/doors/door_crash.dmi'
	desc = "A door with a crash bar on one side, which requires no access to open."
	icon_state = "door1"
	flags = FLUID_DENSE
	layer = EFFECTS_LAYER_UNDER_1
	autoclose = TRUE
	autoclose_delay = 0.5 SECONDS
	material_amt = MATERIAL::AMOUNT::SHEET * 6
	default_material = "steel"
	deconstruct_flags = DECON_WRENCH | DECON_CROWBAR | DECON_SCREWDRIVER | DECON_WIRECUTTERS
	operation_time = 1 SECOND

/obj/machinery/door/gas_cross()
	return TRUE

/obj/machinery/door/crash_bar/allowed(mob/M)
	if (get_dir(M, src) & src.dir)
		return 1
	if (!density)
		return 1
	return ..()

/obj/machinery/door/crash_bar/Bumped(atom/movable/AM)
	if (get_dir(AM, src) & src.dir)
		if (isitem(AM))
			if (astype(AM, /obj/item).w_class >= W_CLASS_NORMAL)
				operation_time = 0.5 SECONDS
				return src.bumpopen(AM)
		else
			operation_time = 0.5 SECONDS
			return src.bumpopen(AM)
	..()

/obj/machinery/door/crash_bar/open()
	if(src.locked) return
	playsound(src, 'sound/machines/door_open.ogg', 50, TRUE)
	. = ..()

/obj/machinery/door/crash_bar/close()
	for(var/atom/movable/A in get_turf(src))
		if (istype(A,/obj/fluid) || A == src || istype(A, /obj/forcefield/energyshield)) continue //don't let some dumb puddle prevent us from closing!
		else if((isliving(A) && !isintangible(A)) || A.density) //Too big, let us not crush this
			return 1

	operation_time = 0.4 SECONDS
	playsound(src, 'sound/machines/door_close.ogg', 50, TRUE)
	. = ..()


/obj/machinery/door/crash_bar/red
	icon_state = "rdoor1"
	icon_base = "rdoor"

/obj/machinery/door/crash_bar/yellow
	icon_state = "edoor1"
	icon_base = "edoor"

/obj/machinery/door/crash_bar/white
	icon_state = "mdoor1"
	icon_base = "mdoor"

/obj/machinery/door/crash_bar/blue
	icon_state = "cdoor1"
	icon_base = "cdoor"

/obj/machinery/door/crash_bar/glass
	visible = FALSE
	opacity = FALSE
	icon_state = "gdoor1"
	icon_base = "gdoor"

/obj/machinery/door/crash_bar/glass/red
	icon_state = "rgdoor1"
	icon_base = "rgdoor"

/obj/machinery/door/crash_bar/glass/yellow
	icon_state = "egdoor1"
	icon_base = "egdoor"

/obj/machinery/door/crash_bar/glass/white
	icon_state = "mgdoor1"
	icon_base = "mgdoor"

/obj/machinery/door/crash_bar/glass/blue
	icon_state = "cgdoor1"
	icon_base = "cgdoor"
