/datum/game_mode/salvager
	name = "Salvagers"
	config_tag = "salvager"

	shuttle_available = SHUTTLE_AVAILABLE_DELAY
	shuttle_available_threshold = 20 MINUTES
	antag_token_support = TRUE

	//NOTE: if you need to track something, put it here
	var/list/datum/mind/salvager_minds = list()
	var/const/minimum_salvagers = 3
	var/const/antags_possible = 6
	var/const/waittime_l = 600 //lower bound on time before intercept arrives (in tenths of seconds)
	var/const/waittime_h = 1800 //upper bound on time before intercept arrives (in tenths of seconds)
#ifdef RP_MODE
	var/const/pop_divisor = 6
#else
	var/const/pop_divisor = 6
#endif
	var/datum/salvager_variant/variant


/datum/game_mode/salvager/announce()
	boutput(world, "<B>The current game mode is - Salvagers!</B>")

/datum/game_mode/salvager/pre_setup()
	. = ..()
	var/list/possible_salvagers = list()

	var/num_players = src.roundstart_player_count()

	var/randomizer = rand(pop_divisor+1)
	var/target_antag_count = clamp( round((num_players + randomizer )/ pop_divisor ), 2, antags_possible)

	possible_salvagers = get_possible_enemies(ROLE_SALVAGER, target_antag_count)
	if (!length(possible_salvagers))
		//boutput(world, SPAN_ALERT("<b>ERROR: couldn't assign any players as Salvagers, aborting salvager round pre-setup.</b>"))
		return 0
	if( ( master_mode != config_tag )   \
	 && ( (length(possible_salvagers) < minimum_salvagers) || (target_antag_count < minimum_salvagers) ) )
		return 0

	// now that we've done everything that could cause the round to fail to start (in this proc, at least), we can deal with antag tokens
	token_players = antag_token_list()
	for (var/datum/mind/tplayer in token_players)
		if (!token_players.len)
			break
		salvager_minds += tplayer
		token_players.Remove(tplayer)
		target_antag_count = max(target_antag_count-1, 0)
		logTheThing(LOG_ADMIN, tplayer.current, "successfully redeemed an antag token.")
		message_admins("[key_name(tplayer.current)] successfully redeemed an antag token.")

	var/list/chosen_antags = antagWeighter.choose(pool = possible_salvagers, role = ROLE_SALVAGER, amount = target_antag_count, recordChosen = 1)
	salvager_minds |= chosen_antags
	for (var/datum/mind/salvager in salvager_minds)
		salvager.assigned_role = "MODE" //So they aren't chosen for other jobs.
		salvager.special_role = ROLE_SALVAGER
		possible_salvagers.Remove(salvager)
	return TRUE

/datum/game_mode/salvager/post_setup()
	..()
	for (var/datum/mind/salvager in salvager_minds)
		equip_antag(salvager)

	SPAWN(rand(waittime_l, waittime_h))
		send_intercept()

	if(prob(50))
		var/options = concrete_typesof(/datum/salvager_variant)
		for(var/O in options)
			var/typeinfo/datum/salvager_variant/typinfo = get_type_typeinfo(O)
			options[O] = typinfo.weight
		src.variant = weighted_pick(options)
		if(variant)
			src.variant = new variant
			logTheThing(LOG_DEBUG, null, "<b>Salvager Variant:</b> [variant]")
			variant.post_setup()



ABSTRACT_TYPE(/datum/salvager_variant)
TYPEINFO(/datum/salvager_variant)
	var/weight = 100
/datum/salvager_variant
	var/additional_sell_types
	var/additional_buy_types
	var/hat

	proc/post_setup()
		SHOULD_CALL_PARENT(TRUE)

		if(!magpie_man.magpie)
			CRASH("M4GP13 NOT FOUND")

		for(var/sell_type in (concrete_typesof(additional_sell_types)))
			magpie_man.magpie.goods_sell += new sell_type(magpie_man.magpie)

		for(var/buy_type in (concrete_typesof(additional_buy_types)))
			magpie_man.magpie.goods_buy += new buy_type(magpie_man.magpie)

		set_hat()

		return TRUE

	proc/set_hat()
		if(islist(hat))
			hat = pick(hat)
		if(hat)
			magpie_man.magpie.hat = new hat(magpie_man.magpie)
		if(istype(magpie_man.magpie.hat))
			var/icon/working_icon = icon(magpie_man.magpie.hat.wear_image_icon, magpie_man.magpie.hat.icon_state, SOUTH )
			working_icon.Shift(SOUTH, 2)
			working_icon.Shift(EAST, 8)
			var/image/working_hat = image(working_icon)
			working_hat.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | PIXEL_SCALE
			magpie_man.magpie.UpdateOverlays(working_hat, "hat")

TYPEINFO(/datum/salvager_variant/coop)
	weight = 500
/datum/salvager_variant/coop
	hat = /obj/item/clothing/head/ushanka

	post_setup()
		if(..())
			magpie_man.magpie.distribute_earnings = 0.2
			magpie_man.magpie.greeting= {"[magpie_man.magpie.name]'s light flash, and states, \"Greetings, Comrade! Please select from my available gear and share the wealth.\""}
			magpie_man.magpie.buy_dialogue = "[magpie_man.magpie.name] states,\"Please select what you would like to buy.  Together we can accomplish anything!\""
			magpie_man.magpie.successful_sale_dialogue = "[magpie_man.magpie.name] states, \"A portion of your earnings will be shared with the crew!\""


/datum/salvager_variant/cash4flesh
	hat = /obj/item/clothing/head/headmirror
	post_setup()
		if(..())
			magpie_man.magpie.goods_buy += new /datum/commodity/magpie/buy/random_buy/gross_anatomy
			magpie_man.magpie.goods_buy += new /datum/commodity/magpie/buy/random_buy/gross_anatomy
			magpie_man.magpie.goods_buy += new /datum/commodity/magpie/buy/random_buy/gross_anatomy

			var/image/blood_overlay = image('icons/effects/blood.dmi', "itemblood")
			blood_overlay.appearance_flags = PIXEL_SCALE | RESET_COLOR
			blood_overlay.color = DEFAULT_BLOOD_COLOR
			blood_overlay.alpha = min(blood_overlay.alpha, 200)
			blood_overlay.blend_mode = BLEND_INSET_OVERLAY
			magpie_man.magpie.UpdateOverlays(blood_overlay, "blood_splatter")


/datum/salvager_variant/pirate
	additional_sell_types = /datum/commodity/magpie/special/sell/pirate
	additional_buy_types = /datum/commodity/magpie/special/buy/pirate
	hat = /obj/item/clothing/head/pirate_blk

	post_setup()
		if(..())
			magpie_man.magpie.greeting= {"[magpie_man.magpie.name]'s light flash, and he states, \"Ahoy, welcome to my shop. Please select from my available gear.\""}
			magpie_man.magpie.sell_dialogue = "[magpie_man.magpie.name] states, \"There are several individuals in my database that are looking to goods to be plundered.\""
			magpie_man.magpie.buy_dialogue = "[magpie_man.magpie.name] states,\"Please select what you would like to buy from my vast stores.\""


/datum/salvager_variant/arms_dealer
	hat = /obj/item/clothing/head/helmet/hardhat/security
	additional_sell_types = /datum/commodity/magpie/special/sell/arms

	post_setup()
		if(..())
			magpie_man.magpie.sell_dialogue = "[magpie_man.magpie.name] states, \"What're ya sellin?\""
			magpie_man.magpie.buy_dialogue = "[magpie_man.magpie.name] states,\"What're ya buyin?\""
