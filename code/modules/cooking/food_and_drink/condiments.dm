// Condiments
// for salt shakers / condiment bottles, see `applicator.dm`

ABSTRACT_TYPE(/obj/item/reagent_containers/food/snacks/condiment)
/obj/item/reagent_containers/food/snacks/condiment
	name = "condiment"
	desc = "you shouldn't be able to see this"
	icon = 'icons/obj/foodNdrink/food_ingredient.dmi'
	amount = 1
	heal_amt = 0
	var/tasty = 0

	heal(var/mob/M)
		..()
		if(!tasty)
			boutput(M, SPAN_ALERT("It's just not good enough on its own..."))

	afterattack(atom/target, mob/user, flag)
		if (!src.reagents || QDELETED(src))
			return //how
		if (!src.reagents.total_volume)
			qdel (src) // if we dont do this, you get the bottomless ketchup packet.
			return
		if (istype(target, /obj/item/reagent_containers/food/snacks/condiment))
			boutput(user, "<span class='alert'>You can't flavour a condiment!</span>")
			return

		if (istype(target, /obj/item/reagent_containers/food/snacks/))
			user.visible_message(SPAN_NOTICE("[user] adds [src] to \the [target]."), SPAN_NOTICE("You add [src] to \the [target]."))
			src.reagents.trans_to(target, 100)
			qdel (src)
			return

		if (istype(target, /obj/item/reagent_containers/))
			user.visible_message(SPAN_NOTICE("<b>[user]</b> crushes up \the [src] in \the [target]."),\
			SPAN_NOTICE("You crush up \the [src] in \the [target]."))
			src.reagents.trans_to(target, 100)
			qdel (src)

		else return

/obj/item/reagent_containers/food/snacks/condiment/ironfilings
	name = "iron filings"
	desc = "You probably shouldn't eat these."
	icon_state = "ironfilings"
	heal_amt = 0

/obj/item/reagent_containers/food/snacks/condiment/ketchup
	name = "ketchup"
	desc = "Puréed tomatoes as a sauce."
	icon_state = "sachet-ketchup"
	initial_volume = 30
	initial_reagents = list("ketchup"=20)

/obj/item/reagent_containers/food/snacks/condiment/syrup
	name = "maple syrup"
	desc = "Made with real artificial maple syrup!"
	icon_state = "syrup"

/obj/item/reagent_containers/food/snacks/condiment/gravyboat
	name = "gravy boat"
	desc = "Not actually a boat, but that sure is gravy."
	icon = 'icons/obj/foodNdrink/food.dmi'
	icon_state = "gravyboat"
	initial_volume = 10
	initial_reagents = list("gravy"=10)

/obj/item/reagent_containers/food/snacks/condiment/soysauce
	name = "soy sauce"
	desc = "A dark brown sauce brewed from soybeans and wheat. Salty!"
	icon_state = "soy-sauce"
	initial_volume = 30
	initial_reagents = "soysauce"

	heal(var/mob/M)
		. = ..()
		boutput(M, SPAN_ALERT("FUCK, SALTY!"))
		M.emote("scream")

/obj/item/reagent_containers/food/snacks/condiment/mayo
	name = "mayonnaise"
	desc = "The subject of many a tiresome innuendo."
	icon_state = "mayonnaise" //why the fuck was this icon state called cookie
	initial_volume = 5
	#ifdef SECRETS_ENABLED
	initial_reagents = "mayo"
	#endif

/obj/item/reagent_containers/food/snacks/condiment/hotsauce
	name = "hot sauce"
	desc = "Dangerously spicy!"
	icon_state = "sachet-hot"
	initial_volume = 100
	initial_reagents = "capsaicin"

/obj/item/reagent_containers/food/snacks/condiment/coldsauce
	name = "cold sauce"
	desc = "This isn't very hot at all!"
	icon_state = "sachet-cold"
	initial_volume = 100
	initial_reagents = "cryostylane"

/obj/item/reagent_containers/food/snacks/condiment/hotsauce/ghostchilisauce
	name = "incredibly hot sauce"
	desc = "Extraordinarily spicy!"
	icon_state = "sachet-hot"
	initial_volume = 100
	initial_reagents = list("capsaicin"=50,"ghostchilijuice"=50)

/obj/item/reagent_containers/food/snacks/condiment/syndisauce
	name = "syndicate sauce"
	desc = "Traitorous tang."
	icon_state = "sachet-cold"
	initial_volume = 100
	initial_reagents = list("amanitin"=50)

/obj/item/reagent_containers/food/snacks/condiment/cream
	name = "cream"
	desc = "Not related to any kind of crop."
	icon_state = "cream" //ITS NOT A GODDAMN COOKIE
	food_color = "#F8F8F8"
	initial_volume = 10
	initial_reagents = list("cream"=10)

/obj/item/reagent_containers/food/snacks/condiment/custard
	name = "custard"
	desc = "A perennial favourite of clowns."
	icon_state = "custard"
	required_utensils = FOOD::UTENSIL::SPOON
	bites_left = 2
	heal_amt = 3

/obj/item/reagent_containers/food/snacks/condiment/matcha
	name = "matcha"
	desc = "A powder created from dried tea leaves."
	icon_state = "matcha"
	initial_volume = 10
	initial_reagents = "matcha"
	food_color = "#74A12E"

/obj/item/reagent_containers/food/snacks/condiment/mustard
	name = "mustard"
	desc = "A sauce of ground mustard seeds."
	icon_state = "mustard"
	initial_volume = 30
	initial_reagents = list("mustard" = 20)

/obj/item/reagent_containers/food/snacks/condiment/chocchips
	name = "chocolate chips"
	desc = "Mmm! Little bits of chocolate! Or rabbit droppings. Either or."
	icon_state = "chocchips"
	bites_left = 5
	heal_amt = 1
	initial_volume = 10
	initial_reagents = "chocolate"

	afterattack(atom/target, mob/user, flag)
		if (istype(target, /obj/item/reagent_containers/food/snacks/) && src.reagents) //Wire: fix for Cannot execute null.trans to()
			user.visible_message(SPAN_NOTICE("[user] sprinkles [src] onto [target]."), SPAN_NOTICE("You sprinkle [src] onto [target]."))
			src.reagents.trans_to(target, 20)
			qdel (src)
		else return

/obj/item/reagent_containers/food/snacks/condiment/butters
	name = "butt-er"
	desc = "Fluffy and fragrant."
	icon_state = "butters"
	heal_amt = 3
	fill_amt = 2
	initial_volume = 20

	New()
		..()
		reagents.add_reagent("cholesterol", 20)

ABSTRACT_TYPE(/obj/item/reagent_containers/food/snacks/condiment/jam)
/obj/item/reagent_containers/food/snacks/condiment/jam
	initial_reagents = list("sugar" = 50)//Contains zero percent juice
	tasty=1

/obj/item/reagent_containers/food/snacks/condiment/jam/cherryjam
	name = "cherry jam"
	desc = "The favored condiment of truth-telling founding fathers."
	icon_state = "cherry-jam"
	food_color = "#8D1422"
	initial_reagents = list("sugar"=25,"juice_cherry"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/grapejam
	name = "grape jam"
	desc = "Now with extra purple!"
	icon_state = "grape-jam"
	food_color = "#5A1D8A"
	initial_reagents = list("sugar"=25,"juice_grape"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/strawberryjam
	name = "strawberry jam"
	desc = "Now with 50% less straw."
	icon_state = "strawberry-jam"
	food_color = "#8D1422"
	initial_reagents = list("sugar"=25,"juice_strawberry"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/applejam
	name = "apple jam"
	desc = "Sweet and crisp, with a hint of tartness."
	icon_state = "apple-jam"
	food_color = "#D3CB21"
	initial_reagents = list("sugar"=25,"juice_apple"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/blueberryjam
	name = "blueberry jam"
	desc = "Dark and smooth, with a nostalgic aroma."
	icon_state = "blueberry-jam"
	food_color = "#3021C8"
	initial_reagents = list("sugar"=25,"juice_blueberry"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/pearjam
	name = "pear jam"
	desc = "No relation to any grunge bands."
	icon_state = "pear-jam"
	food_color = "#D3CB21"
	initial_reagents = list("sugar"=25,"juice_pear"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/peachjam
	name = "peach jam"
	desc = "Peachy and jammy."
	icon_state = "peach-jam"
	food_color = "#D37610"
	initial_reagents = list("sugar"=25,"juice_peach"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/orangejam
	name = "orange jam"
	desc = "Zesty and juicy."
	icon_state = "orange-jam"
	food_color = "#D37610"
	initial_reagents = list("sugar"=25,"juice_orange"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/raspberryjam
	name = "raspberry jam"
	desc = "Tangy and sweet with a floral aroma."
	icon_state = "raspberry-jam"
	food_color = "#A30325"
	initial_reagents = list("sugar"=25,"juice_raspberry"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/signaljam
	name = "signal jam"
	desc = "May contain trace amounts of noise."
	icon_state = "signal-jam"
	food_color = "#359702"
	initial_reagents = list("sugar"=25,"silicon"=20,"copper"=5)

	afterattack(atom/target, mob/user, flag)
		if (istype(target, /obj/item/device/radio/headset/))
			user.visible_message(SPAN_NOTICE("[user] spreads the jam on the headset, getting it all sticky. Gross."), SPAN_NOTICE("You spread the jam on the headset, getting it all sticky. Gross."))
			playsound(src, 'sound/impact_sounds/slimy_hit_3.ogg', 60, TRUE)
			qdel (src)
		else return

/obj/item/reagent_containers/food/snacks/condiment/jam/mintjam
	name = "mint jam"
	desc = "Tastes a little like toothpaste."
	icon_state = "mint-jam"
	food_color = "#308F5D"
	initial_reagents = list("sugar"=25,"mint"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/spacejam
	name = "space jam"
	desc = "Widely regarded as a slam dunk."
	icon_state = "space-jam"
	food_color = "#1E173D"
	initial_reagents = list("sugar"=25,"luminol"=25)

/obj/item/reagent_containers/food/snacks/condiment/jam/paperjam
	name = "paper jam"
	desc = "Nemesis of printers everywhere."
	icon_state = "paper-jam"
	food_color = "#FFFFFF"
	initial_reagents = list("sugar"=25,"paper"=25)

/obj/item/reagent_containers/food/snacks/condiment/caramelsauce
	name = "caramel sauce"
	desc = "Sweet, sticky, and deliciously golden!"
	icon_state = "vanilla-extract"
	food_color = "#D2902D"
	initial_volume = 30
	initial_reagents = "caramel"
