/// For all things id & access
CREATE_NAMESPACE(ACCESS)

/// Sets of access to be passed to many places. use runtime accessing (A.B) instead of constant (A::B) because of lists
CREATE_NAMESPACE(ACCESS, GROUPS)

/// The default groups used within the id computers & accesspro
CREATE_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)

ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/CIVILIAN = list(access_morgue, access_maint_tunnels, access_chapel_office, access_tech_storage, access_bar, access_janitor, access_crematorium, access_kitchen, access_hydro, access_ranch))
ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/ENGINEERING = list(access_engineering, access_engineering_storage, access_engineering_power, access_engineering_engine, access_engineering_mechanic, access_engineering_atmos, access_engineering_control))
ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/SUPPLY = list(access_cargo, access_supply_console, access_mining, access_mining_outpost))
ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/RESEARCH = list(access_tox, access_tox_storage, access_research, access_chemistry, access_researchfoyer, access_artlab, access_telesci, access_robotdepot))
ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/MEDICAL = list(access_medical, access_medical_lockers, access_medlab, access_robotics, access_pharmacy))
ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/SECURITY =  list(access_security, access_brig, access_forensics_lockers, access_securitylockers, access_carrypermit, access_contrabandpermit, access_ticket, access_fine_small, access_fine_large))
ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/COMMAND = list(access_research_director, access_change_ids, access_ai_upload, access_teleporter, access_eva, access_heads, access_captain, access_engineering_chief, access_medical_director, access_head_of_personnel, access_sysadmin, access_money))
/// A list of accesses that can be set by this accessgun, but not overridden (e.g. can set armory access, but not configure any devices with armory access)
ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(var/list/MAX_SEC = list(access_armory, access_maxsec))

ADD_TO_NAMESPACE(ACCESS, GROUPS, ID_COMPUTERS)(proc/get_all(including_max_sec=FALSE))
	var/list/all_categories = list(
		ACCESS.GROUPS.ID_COMPUTERS.COMMAND,
		ACCESS.GROUPS.ID_COMPUTERS.SECURITY,
		ACCESS.GROUPS.ID_COMPUTERS.MEDICAL,
		ACCESS.GROUPS.ID_COMPUTERS.RESEARCH,
		ACCESS.GROUPS.ID_COMPUTERS.SUPPLY,
		ACCESS.GROUPS.ID_COMPUTERS.ENGINEERING,
		ACCESS.GROUPS.ID_COMPUTERS.CIVILIAN
	)

	if(including_max_sec)
		all_categories += ACCESS.GROUPS.ID_COMPUTERS.MAX_SEC

	. = list()

	for(var/list/category in all_categories)
		. += category
