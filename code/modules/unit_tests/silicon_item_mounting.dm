/datum/unit_test/silicon_item_mounting
	var/list/mount_holders = list()

/datum/unit_test/silicon_item_mounting/proc/check_deconstructor(obj/item/deconstructor/tool, atom/movable/holder)
	src.mount_holders += holder
	TEST_ASSERT(tool.cant_drop, "The signal fired before the tool was made undroppable.")
	TEST_ASSERT_EQUAL(tool.tool_flags, TOOL_DECONSTRUCTING, "The signal fired before the deconstructor lost its saw function.")

/datum/unit_test/silicon_item_mounting/Run()
	var/mob/living/silicon/robot/robot = src.allocate(/mob/living/silicon/robot/spawnable)
	sleep(0) // Let the robot's deferred PDA setup finish before installing a module.
	var/obj/item/robot_module/module = src.allocate(/obj/item/robot_module/empty)
	robot.set_module(module)

	var/obj/item/cable_coil/cable = module.add_contents(/obj/item/cable_coil)
	TEST_ASSERT(cable.cant_drop, "A tool added by path should be undroppable.")
	TEST_ASSERT_EQUAL(cable.max_stack, 300, "The cable should use the cyborg stack capacity.")

	var/obj/item/reagent_containers/glass/beaker/beaker = src.allocate(/obj/item/reagent_containers/glass/beaker)
	module.add_contents(beaker)
	TEST_ASSERT(beaker.shatter_immune, "An existing beaker should become shatter immune when mounted.")

	robot.equip_slot(2, beaker)
	var/obj/item/reagent_containers/glass/beaker/other_beaker = module.add_contents(/obj/item/reagent_containers/glass/beaker)
	robot.equip_slot(3, other_beaker)
	var/obj/item/deconstructor/replacement = src.allocate(/obj/item/deconstructor)
	src.RegisterSignal(replacement, COMSIG_ITEM_SILICON_MOUNTED, PROC_REF(check_deconstructor))
	robot.swap_individual_tool(beaker, replacement)
	src.UnregisterSignal(replacement, COMSIG_ITEM_SILICON_MOUNTED)
	TEST_ASSERT_EQUAL(length(src.mount_holders), 1, "Swapping a tool should send one mounting signal.")
	TEST_ASSERT_EQUAL(src.mount_holders[1], module, "The holder should be the module even when the tool is equipped.")
	TEST_ASSERT_EQUAL(module.tools[2], replacement, "Replacing a tool should preserve its position in the module.")
	TEST_ASSERT_EQUAL(robot.module_states[2], replacement, "The replacement should occupy the original hand slot.")
	TEST_ASSERT_EQUAL(module.tools[3], other_beaker, "The other beaker should stay in the module.")
	TEST_ASSERT_EQUAL(robot.module_states[3], other_beaker, "The other beaker should stay equipped.")
