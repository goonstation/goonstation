// Component defines for atoms.


// ---- atom signals ----

	// ---- generic ----

	/// when an atom changes dir (olddir, newdir)
	#define COMSIG_ATOM_DIR_CHANGED "atom_dir_changed"
	/// when an atom is collided by a projectile (/obj/projectile)
	#define COMSIG_ATOM_HITBY_PROJ "atom_hitby_proj"
	/// when an atom is hit by a thrown thing (hit_target, thrown_atom, /datum/thrown_thing)
	#define COMSIG_ATOM_HITBY_THROWN "atom_hitby_thrown"
	/// when an atom is examined (/mob/examiner, /list/lines), append to lines for more description
	#define COMSIG_ATOM_EXAMINE "atom_examine"
	/// When an atom is examined for its help message (/mob/examiner, /list/lines), append to lines for more description
	/// Use [RegisterHelpMessageHandler] instead as it adds the help verb on registration
	#define COMSIG_ATOM_HELP_MESSAGE "atom_help_message"
	/// when something happens that should trigger an icon update. Or something.
	#define COMSIG_UPDATE_ICON "atom_update_icon"
	/// when something triggers Crossed by entering this atom's turf (/atom/movable)
	#define COMSIG_ATOM_CROSSED "atom_crossed"
	/// when something triggers Uncrossed by exiting this atom's turf (/atom/movable)
	#define COMSIG_ATOM_UNCROSSED "atom_uncrossed"
	/// When this atom enters a turf with a fluid. (/atom, /obj/fluid)
	#define COMSIG_ATOM_FLUID_ENTERED "atom_fluid_entered"
	/// When this atom leaves a turf with a fluid. (/atom, /obj/fluid)
	#define COMSIG_ATOM_FLUID_EXITED "atom_fluid_exited"
	/// When something that's caused an AM to be slipped ends that slip. (thing, /atom/movable/victim)
	#define COMSIG_ATOM_SLIP_END "mov_throw_end"
	/// When something calls UpdateIcon, before the icon is updated
	#define COMSIG_ATOM_PRE_UPDATE_ICON "atom_before_update_icon"
	/// When something calls UpdateIcon, after the icon is updated
	#define COMSIG_ATOM_POST_UPDATE_ICON "atom_after_update_icon"
	/// When reagents change
	#define COMSIG_ATOM_REAGENT_CHANGE "atm_reag"
	/// When an atom is dragged onto something (usr, over_object, src_location, over_location, src_control, over_control, params)
	#define COMSIG_ATOM_MOUSEDROP "atom_mousedrop"
	/// When something is dragged onto an atom (object, usr, src_location, over_location, over_control, params)
	#define COMSIG_ATOM_MOUSEDROP_T "atom_mousedrop_t"
	/// When the atom is a source of an explosion (object, args_to_explode_at)
	#define COMSIG_ATOM_EXPLODE "atom_explode"
	/// When the atom somewhere (possibly nested deep) in contents is a source of an explosion (object, args_to_explode_at)
	#define COMSIG_ATOM_EXPLODE_INSIDE "atom_explode_inside"
	/// When the atom reflects a projectile
	#define COMSIG_ATOM_PROJECTILE_REFLECTED "atom_reflect_projectile"
	/// When something enters the contents of this atom (i.e. Entered()'s args: atom/movable, atom/OldLoc)
	#define COMSIG_ATOM_ENTERED "atom_entered"
	/// When this atom is analyzed with a device analyzer (item, user)
	#define COMSIG_ATOM_ANALYZE "atom_analyze"
	/// Attacking with an item in-hand (item, attacker, params, is_special)
	#define COMSIG_ATTACKBY "attackby"
	/// Attacking without an item in-hand (attacker)
	#define COMSIG_ATTACKHAND "attackhand"
	/// when an atom changes its opacity (thing, previous_opacity)
	#define COMSIG_ATOM_SET_OPACITY "atom_set_opacity"
	/// get radioactivity level of atom (0 if signal not registered - ie, has no radioactive component) (return_val as a list)
	#define COMSIG_ATOM_RADIOACTIVITY "atom_get_radioactivity"
	/// tries to remove some % of whatever cleanable radioactivity is present
	/// args: category, percent_to_remove = 0.1, return_list, doNeutron = FALSE
	/// arg explanation: "contamination type" (required), % (0-1) of cleanable contamination to try to remove, return_list of washed-off reagents (optional), apply to specifically neutron radiation
	#define COMSIG_ATOM_DECONTAMINATE_RADS "atom_decontaminate_rads"
	/// when an atom is washed in some way (likely missing multiple washing methods) (intentionally doesn't count handwashing)
	/// (reagent_list (optional), caller (optional))
	#define COMSIG_ATOM_WASHED "atom_washed"
	/// when an atom say()s anything
	/// I swear if you use this to modify a message when you should be using a speech_module, I will hurt you - Amylizzle
	#define COMSIG_ATOM_SAY "atom_say"
	/// when this atom has clean_forensic called, send this signal.
	#define COMSIG_ATOM_CLEANED "atom_cleaned"
	/// sent to the parent object when its handset retracts, see /datum/component/cord
	#define COMSIG_CORD_RETRACT "cord_retract"
	/// sent to the signal jamming thing when it successfully blocks a signal (signal)
	#define COMSIG_SIGNAL_JAMMED "signal_jammed"
	/// sent when something was build out of a frame (thing, user, newly_build)
	#define COMSIG_BUILD_FROM_FRAME "build_from_frame"

// ---- minimap ----

/// When an atom requires to create a single minimap marker for a specific minimap.
#define COMSIG_NEW_MINIMAP_MARKER "new_minimap_marker"

// ---- laser sink ----

/// Sent to an object when a laser hits it (laser)
#define COMSIG_LASER_INCIDENT "laser_incident"
/// Sent to a sink's parent when a laser successfully connects to it (laser) - return COMPONENT_LASER_BLOCKED to reject connection
#define COMSIG_LASER_CONNECTED "laser_connected"
/// Sent to an object when a laser stops hitting it (laser)
#define COMSIG_LASER_EXIDENT "laser_exident"
/// Sent to a sink's parent when a laser disconnects from it (laser)
#define COMSIG_LASER_DISCONNECTED "laser_disconnected"
/// Sent to a parent when laser traversal is requested (proc_to_call)
#define COMSIG_LASER_TRAVERSE "laser_traverse"
/// Return flag for COMSIG_LASER_CONNECTED: reject the laser
#define COMPONENT_LASER_BLOCKED (1<<0)

// ---- machinery ----

/// When this piece of machinery calls its process function
#define COMSIG_MACHINERY_PROCESS "machinery_process"
/// When the HPD wants to check if this machine has a node it can remove (thing, used_HPD). returns TRUE is it is the case.
#define COMSIG_MACHINERY_HAS_REMOVEABLE_FLUID_NODE "machinery_has_removeable_fluid_node"
/// When the HPD wants to check if this machine could potentionally have a node (thing, used_HPD). returns TRUE is it is the case.
#define COMSIG_MACHINERY_CAN_RECEIVE_FLUID_NODE "machinery_can_receive_fluid_node"
/// When the HPD tries to order the object to remove their internal fluid node (thing, used_HPD). returns TRUE if sucessfull.
#define COMSIG_MACHINERY_REMOVE_FLUID_NODE "machinery_remove_fluid_node"
/// sent when the fluid pipe gets initialized (thing)
#define COMSIG_FLUID_PIPE_ON_INIT "fluid_pipe_on_init"


// ---- atom/movable signals ----

	// ---- generic ----

	/// when an AM moves on the map (thing, previous_loc, direction)
	#define COMSIG_MOVABLE_MOVED "mov_moved"
	/// when a movable is about to move, return true to prevent (thing, new_loc, direction)
	#define COMSIG_MOVABLE_PRE_MOVE "mov_pre_move"
	/// when an AM changes its loc (thing, previous_loc)
	#define COMSIG_MOVABLE_SET_LOC "mov_set_loc"
	/// when an AM ends throw (thing, /datum/thrown_thing)
	#define COMSIG_MOVABLE_THROW_END "mov_throw_end"
	/// when an AM receives a packet (datum/signal/signal, receive_method, receive_param / range, connection_id)
	#define COMSIG_MOVABLE_RECEIVE_PACKET "mov_receive_packet"
	/// send this signal to send a radio packet (datum/signal/signal, receive_param / range, frequency), if frequency is null all registered frequencies are used
	#define COMSIG_MOVABLE_POST_RADIO_PACKET "mov_post_radio_packet"
	/// when an atom hits something when being thrown (thrown_atom, hit_target, /datum/thrown_thing)
	#define COMSIG_MOVABLE_HIT_THROWN "mov_hit_thrown"
	/// when an AM is teleported by do_teleport or mechcomp
	#define COMSIG_MOVABLE_TELEPORTED "mov_teleport"
	/// when an AM changes contraband level (self_applied)
	#define COMSIG_MOVABLE_CONTRABAND_CHANGED "mov_contraband_changed"
	/// when an AM is revealed from under a floor tile (turf revealed from)
	#define COMSIG_MOVABLE_FLOOR_REVEALED "mov_floor_revealed"

// ---- turf signals ----
	/// when an atom inside the turfs contents changes opacity (turf, previous_opacity, thing)
	#define COMSIG_TURF_CONTENTS_SET_OPACITY "turf_contents_set_opacity"
	/// when an atom inside the turfs contents changes opacity, but only called when it would actually do a meaningful change (turf, previous_opacity, thing)
	#define COMSIG_TURF_CONTENTS_SET_OPACITY_SMART "turf_contents_set_opacity_smart"
	/// when a turf is replaced by another turf (what)
	#define COMSIG_TURF_REPLACED "turf_replaced"
	/// when an atom inside the turfs contents changes density (turf, previous_density, thing)
	#define COMSIG_TURF_CONTENTS_SET_DENSITY "turf_contents_set_density"
	/// when a fluid port is created on this turf
	#define COMSIG_TURF_FLUID_PORT_CREATED "turf_fluid_port_created"
	/// this is used to receive a list with all fluid ports on a tile (thing, list_for_pipes)
	#define COMSIG_TURF_FLUID_PORT_PING "turf_fluid_fluid_port_ping"

// ---- obj signals ----

// ---- obj/critter signals ----

	// When an obj/critter dies
	#define COMSIG_OBJ_CRITTER_DEATH "obj_critter_death"

// ---- obj/storage signals ----

	/// When the storage closes
	#define COMSIG_OBJ_STORAGE_CLOSED "storage_closed"

// ---- obj/projectile signals ----

	/// After a projectile makes a valid hit on an atom (after immunity/other early returns, before other effects)
	#define COMSIG_OBJ_PROJ_COLLIDE "proj_collide_atom"

// ---- item signals ----

	//	---- generic ----

	/// When an item is equipped (user, slot)
	#define COMSIG_ITEM_EQUIPPED "itm_equip"
	/// When an item is unequipped (user)
	#define COMSIG_ITEM_UNEQUIPPED "itm_unequip"
	/// When an item is picked up (user)
	#define COMSIG_ITEM_PICKUP "itm_pickup"
	/// When an item is dropped (user)
	#define COMSIG_ITEM_DROPPED "itm_drop"
	/// When an item is used to attack a mob
	#define COMSIG_ITEM_ATTACK_POST "itm_atk_post"
	/// Just before an item is eaten (eater,item)
	#define COMSIG_ITEM_CONSUMED_PRE "itm_atk_consumed_pre"
	/// When an item is eaten (eater,item)
	#define COMSIG_ITEM_CONSUMED "itm_atk_consumed"
	/// After an item's been eaten, but there's still some left (eater,item)
	#define COMSIG_ITEM_CONSUMED_PARTIAL "itm_atk_consumed_partial"
	/// Called before an attackby that uses this item (target, user)
	#define COMSIG_ITEM_ATTACKBY_PRE "itm_atkby_pre"
	/// When an item is used to attack a mob before it actually hurts the mob
	#define COMSIG_ITEM_ATTACK_PRE "itm_atk_pre"
	/// When an item is used in-hand
	#define COMSIG_ITEM_ATTACK_SELF "itm_atk_self"
	/// When an item is swapped to [does not include being picked up/taken out of bags/etc] (user)
	#define COMSIG_ITEM_SWAP_TO "itm_swap_to"
	/// When an item is swapped away from [does not include being picked up/taken out of bags/etc] (user)
	#define COMSIG_ITEM_SWAP_AWAY "itm_swap_away"
	/// After an item's itemspecial is used (user)
	#define COMSIG_ITEM_SPECIAL_POST "itm_special_post"
	/// When items process ticks on an item
	#define COMSIG_ITEM_PROCESS "itm_process"
	/// After attacking any atom (not just mob) with this item (item, atom/target, mob/user, reach, params)
	#define COMSIG_ITEM_AFTERATTACK "itm_afterattack"
	/// When the item in hand is twirl emoted and spun in hand. (user, item)
	#define COMSIG_ITEM_TWIRLED "itm_twirled"
	/// After an item has been placed into another item (backpack, satchel, toolbox, etc)
	#define COMSIG_ITEM_STORED "itm_stored"
	/// When an item reacting to being seen in a storage or dumped out of it (e.g. mousetraps)
	#define COMSIG_ITEM_STORAGE_INTERACTION "itm_storage_interaction"
	/// Send out to every item directly in and on the person on no-suicide-death
	#define COMSIG_ITEM_ON_OWNER_DEATH "itm_on_owner_death"
	/// Send out to the item whenever it is attached to a human as a limb (target, human_attached_to)
	#define COMSIG_LIMB_ATTACHED_TO_HUMAN "itm_limb_attached_to_human"
	/// Send out to the item whenever it is inserted into an limb (target, limb_inserted_into)
	#define COMSIG_ITEM_SET_AS_LIMB "itm_item_set_as_limb"
	/// After an item is altered by being removed and replaced with another item, sent shortly before being removed. The original is not always
	/// deleted but instead treated as if it were a part of the new item, see assemblies. (item or list of items produced by conversion, user)
	#define COMSIG_ITEM_CONVERTED "itm_converted"

	// ---- bomb assembly signals ----

	/// Triggers on the start of signalling the opening of an assembly bomb
	#define COMSIG_ITEM_BOMB_SIGNAL_START "bomb_signal_start"
	/// Triggers when an assembly bomb's signalling is cancelled
	#define COMSIG_ITEM_BOMB_SIGNAL_CANCEL "bomb_signal_cancel"

	// ---- general assembly signals ----

	/// Triggers on attack_self of the assembly if it is unsecured
	#define COMSIG_ITEM_ASSEMBLY_MANIPULATION "assembly_manipulation"
	/// Triggers on attack_self of the assembly if it is secured
	#define COMSIG_ITEM_ASSEMBLY_ACTIVATION "assembly_activation"
	/// Triggers if the assembly fires it's applier
	#define COMSIG_ITEM_ASSEMBLY_APPLY "assembly_apply"
	/// Triggers on an item when it is build into an assembly. Used in case something needs to behave differently in an assembly than for itself
	#define COMSIG_ITEM_ASSEMBLY_ITEM_SETUP "assembly_item_setup"
	/// Triggers on an item when a target is build into an assembly. Used when special combinations are enabled through certain components
	#define COMSIG_ITEM_ASSEMBLY_ITEM_ON_TARGET_ADDITION "assembly_item_on_target_addition"
	/// Triggers on an item when a target is build into an assembly. Used when special combinations are enabled through certain components
	#define COMSIG_ITEM_ASSEMBLY_ITEM_ON_MISC_ADDITION "assembly_item_on_misc_addition"
	/// Triggers on an item when it is removed from an assembly. Used in case something needs to behave differently in an assembly than for itself
	#define COMSIG_ITEM_ASSEMBLY_ITEM_REMOVAL "assembly_item_removal"
	/// Checks on any item if they have special conditions under which they cannot be used in the assembly, e.g. igniters needing to be unsecured
	#define COMSIG_ITEM_ASSEMBLY_COMBINATION_CHECK "assembly_combination_check"
	/// Checks if that item, as additional component, adds any odd overlays on the assembly
	#define COMSIG_ITEM_ASSEMBLY_OVERLAY_ADDITIONS "assembly_overlay_additions"
	/// Returns the state of the trigger of the assembly
	#define COMSIG_ITEM_ASSEMBLY_GET_TRIGGER_STATE "assembly_get_trigger_state"
	/// Pass here a assembly_signal_helper datum here to get the time left on the trigger of the assembly (if it has any, else its 0)
	#define COMSIG_ITEM_ASSEMBLY_GET_TRIGGER_TIME_LEFT "assembly_get_trigger_time_left"
	/// Set's the timer of the trigger to the respectable time (if it is able to)
	#define COMSIG_ITEM_ASSEMBLY_SET_TRIGGER_TIME "assembly_set_trigger_time"
	/// Will be send to the assembly if one of its components gets disposed
	#define COMSIG_ITEM_ASSEMBLY_ON_PART_DISPOSAL "assembly_on_part_disposal"
	/// Will be send to the attacking_component of the assembly when it is about to be used. If it returns TRUE, the attack proc will prevent the attack entirely
	#define COMSIG_ITEM_ASSEMBLY_ON_ATTACK_OVERRIDE "assembly_on_attack_override"
	/// Will be send to the attacking_component of the assembly when it is being used. If it returns TRUE, the attack proc will not call the attack parent of the assembly
	#define COMSIG_ITEM_ASSEMBLY_DO_ATTACK_OVERRIDE "assembly_do_attack_override"

	// ---- implant signals ----

	/// When implanted
	#define COMSIG_ITEM_IMPLANT_IMPLANTED "implant_implanted"
	/// When removed
	#define COMSIG_ITEM_IMPLANT_REMOVED "implant_removed"


// ---- mob signals ----

	// ---- generic ----

	/// When a client logs into a mob
	#define COMSIG_MOB_LOGIN "mob_login"
	/// When a client logs out of a mob
	#define COMSIG_MOB_LOGOUT "mob_logout"
	/// When a target observer starts observing this mob
	#define COMSIG_MOB_OBSERVER_ATTACHED "mob_observer_attached"
	/// When a target observer stops observing this mob
	#define COMSIG_MOB_OBSERVER_DETACHED "mob_observer_detached"
	/// At the beginning of when an attackresults datum is being set up
	#define COMSIG_MOB_ATTACKED_PRE "attacked_pre"
	/// When a mob dies (gibbed bool)
	#define COMSIG_MOB_DEATH "mob_death"
	/// When a mob fakes death
	#define COMSIG_MOB_FAKE_DEATH "mob_fake_death"
	/// When a mob picks up an item
	#define COMSIG_MOB_PICKUP "mob_pickup"
	/// When a mob drops an item
	#define COMSIG_MOB_DROPPED "mob_drop"
	/// Just before an item is eaten (feeder,item)
	#define COMSIG_MOB_ITEM_CONSUMED_PRE "mob_itm_atk_consumed_pre"
	/// When an item is eaten (feeder,item)
	#define COMSIG_MOB_ITEM_CONSUMED "mob_itm_atk_consumed"
	/// Sent when a mob throws something (target, params)
	#define COMSIG_MOB_THROW_ITEM "throw_item"
	/// Sent when a mob throws something that lands nearby
	#define COMSIG_MOB_THROW_ITEM_NEARBY "throw_item_nearby"
	/// Sent after the trow has been created (mob/thrower, /datum/thrown_thing/thr)
	#define COMSIG_MOB_THROW_ADJUST "throw_adjust"
	/// Sent when a mob sets their a_intent var, returning anything will cancel the intent change (mob, intent)
	#define COMSIG_MOB_SET_A_INTENT "mob_set_a_intent"
	/// Sent when radiation status ticks on mob (stage)
	#define COMSIG_MOB_GEIGER_TICK "mob_geiger"
	/// When the mob vomits
	#define COMSIG_MOB_VOMIT "mob_vomit"
	/// Sent when defibbed status is added to a mob
	#define COMSIG_MOB_SHOCKED_DEFIB "mob_shocked"
	/// Sent to mob when client lifts the mouse button
	#define COMSIG_MOB_MOUSEUP "mob_mouseup"
	/// sent when a mob's client click drags
	#define COMSIG_MOB_MOUSEDROP "mob_mousedrop"
	/// Sent when a mob is grabbed by another mob, and when the grab is upgraded (grab object)
	#define COMSIG_MOB_GRABBED "mob_grabbed"
	/// Sent when a mob emotes (emote, voluntary, emote target)
	#define COMSIG_MOB_EMOTE "mob_emote"
	/// Sent when a mob is checking for an active energy shield
	#define COMSIG_MOB_SHIELD_ACTIVATE "mob_shield_activate"
	/// Sent when a mob flips, return TRUE to skip the rest of the flip emote coded, argument is (voluntary)
	#define COMSIG_MOB_FLIP "mob_flip"
	/// Sent when UpdateDamage() is called (prev_health)
	#define COMSIG_MOB_UPDATE_DAMAGE "mob_update_damage"
	/// Sent when a mob resists, return TRUE to prevent other resist code from running
	#define COMSIG_MOB_RESIST "mob_resist"
	/// Sent when the mob is affected by an explosion
	#define COMSIG_MOB_EX_ACT "mob_explosion_act"
	/// Sent when the mob points at something (point target)
	#define COMSIG_MOB_POINT "mob_point"
	/// Sent when a mob is pulled
	#define COMSIG_MOB_PULL_TRIGGER "pull_trigger"
	/// Sent when the mob starts sprinting, return TRUE to prevent other sprint code from running
	#define COMSIG_MOB_SPRINT "mob_sprint"
	/// Sent when the mob should trigger a threat grab (yes this is really specific but shush)
	#define COMSIG_MOB_TRIGGER_THREAT "mob_threat"
	/// Sent when a mob changes its lying state (lying)
	#define COMSIG_MOB_LAYDOWN_STANDUP "mob_laydown"
	/// Sent to cancel a mob viewing a camera
	#define COMSIG_MOB_CANCEL_CAMERA "mob_cancel_camera"
	/// Sent when a disease is cured from a mob (cured disease master, cured strain)
	#define COMSIG_MOB_DISEASE_CURED "mob_disease_cured"

	// ---- cloaking device signal ----

	/// Make cloaking devices turn off - sent to the mob
	#define COMSIG_MOB_CLOAKING_DEVICE_DEACTIVATE "cloak_deactivate"

	// ---- disguiser device signal ----

	/// Make disguiser devices turn off - sent to the mob
	#define COMSIG_MOB_DISGUISER_DEACTIVATE "disguiser_deactivate"

// ---- living signals ----
		/// When `Life()` ticks, irrespective of whether the mob is dead. (mob, mult, datum/gas_mixture/environment)
		#define COMSIG_LIVING_LIFEPROCESS_TICK "mob_lifeprocess_tick"
		/// When Life() ticks (mult)
		#define COMSIG_LIVING_LIFE_TICK "mob_life_tick"

// ---- aquatic signals ----
		/// If the mob has an aquatic breathing component, returns the water need.
		#define COMSIG_AQUATIC_GET_WATER_NEED "aquatic_get_water_need"

// ---- human signals ----
		/// When an limb is lost (target, limb_lost)
		#define COMSIG_HUMAN_LOST_LIMB "human_lost_limb"
		/// Send out to a human whenever their update_hands() is called (hud_owner, hud_element, zone)
		#define COMSIG_HUMAN_ARM_IS_HUD_UPDATED "itm_arm_is_hud_updated"


// ---- cross server message signals
	/// Sent when a server sync response is received
	#define COMSIG_SERVER_DATA_SYNCED "server_data_synced"
