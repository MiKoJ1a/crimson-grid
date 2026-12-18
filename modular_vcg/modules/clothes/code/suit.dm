/obj/item/clothing/suit/vampire/toggled
	var/toggle_noun = "застегнуть или расстегнуть молнию"

/obj/item/clothing/suit/vampire/toggled/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/toggle_icon, toggle_noun)

/obj/item/clothing/suit/vampire/toggled/bomber_jacket
	name = "bomber jacket"
	desc = "Бомбер."
	icon = 'modular_vcg/modules/clothes/icons/clothing.dmi'
	worn_icon = 'modular_vcg/modules/clothes/icons/worn.dmi'
	icon_state = "fur1"
	ONFLOOR_ICON_HELPER('modular_vcg/modules/clothes/icons/clothing_onfloor.dmi')

/obj/item/clothing/suit/vampire/toggled/bomber_jacket/inverted
	name = "bomber jacket"
	desc = "Нарядный бомбер."
	icon_state = "fur2"

/obj/item/clothing/suit/vampire/toggled/bomber_jacket/black
	name = "bomber jacket"
	desc = "A fancy bomber jacket."
	icon_state = "fur3"

/obj/item/clothing/suit/vampire/toggled/plain_jacket
	name = "plain brown jacket"
	desc = "Простая коричневая куртка."
	icon = 'modular_vcg/modules/clothes/icons/clothing.dmi'
	worn_icon = 'modular_vcg/modules/clothes/icons/worn.dmi'
	icon_state = "plain1"
	ONFLOOR_ICON_HELPER('modular_vcg/modules/clothes/icons/clothing_onfloor.dmi')

/obj/item/clothing/suit/vampire/toggled/plain_jacket/black
	name = "plain black jacket"
	desc = "Простая чёрная куртка."
	icon_state = "plain2"

/obj/item/clothing/suit/vampire/toggled/plain_jacket/tan
	name = "plain tan jacket"
	desc = "A plain tan jacket."
	icon_state = "plain3"

/obj/item/clothing/suit/vampire/toggled/military_jacket
	name = "military jacket"
	desc = "Военная куртка."
	icon = 'modular_vcg/modules/clothes/icons/clothing.dmi'
	worn_icon = 'modular_vcg/modules/clothes/icons/worn.dmi'
	icon_state = "m65"
	ONFLOOR_ICON_HELPER('modular_vcg/modules/clothes/icons/clothing_onfloor.dmi')

/obj/item/clothing/suit/vampire/racing_jacket
	name = "Black and Yellow racing jacket"
	desc = "Чёрно-жёлтая японская гоночная куртка."
	icon = 'modular_vcg/modules/clothes/icons/clothing.dmi'
	worn_icon = 'modular_vcg/modules/clothes/icons/worn.dmi'
	icon_state = "blackyellow_racejacket"
	ONFLOOR_ICON_HELPER('modular_vcg/modules/clothes/icons/clothing_onfloor.dmi')
	armor_type = /datum/armor/racing_jacket

/datum/armor/racing_jacket
	melee = 30
	bullet = 25
	laser = 5
	energy = 5
	bomb = 35
	fire = 35
	acid = 10
	wound = 35

/obj/item/clothing/suit/vampire/racing_jacket/blackblue
	name = "Black and Blue racing jacket"
	desc = "Чёрно-синяя японская гоночная куртка."
	icon_state = "blackblue_racejacket"

/obj/item/clothing/suit/vampire/racing_jacket/whitered
	name = "White and Red racing jacket"
	desc = "Бело-красная японская гоночная куртка."
	icon_state = "whitered_racejacket"

/obj/item/clothing/suit/vampire/racing_jacket/whiteyellow
	name = "White and Yellow racing jacket"
	desc = "Бело-жёлтая японская гоночная куртка."
	icon_state = "whiteyellow_racejacket"

/obj/item/clothing/suit/vampire/racing_jacket/bluewhite
	name = "Blue and White racing jacket"
	desc = "Сине-белая японская гоночная куртка."
	icon_state = "bluewhite_racejacket"

/obj/item/clothing/suit/vampire/racing_jacket/redwhite
	name = "Red and White racing jacket"
	desc = "Красно-белая японская гоночная куртка."
	icon_state = "redwhite_racejacket"

// Knight Armor Changes

/obj/item/clothing/suit/armor/riot/knight
	slowdown = 0.5

/obj/item/clothing/suit/armor/riot/knight/yellow
	slowdown = 0.5

/obj/item/clothing/suit/armor/riot/knight/blue
	slowdown = 0.5

/obj/item/clothing/suit/armor/riot/knight/red
	slowdown = 0.5

/* CORVAX EDIT START
/datum/armor/highly_protective_vest
	melee = 55
	bullet = 55

/datum/armor/eod_suit
	melee = 70
	bullet = 70
CORVAX EDIT END */

// NPS Ranger gear. Uses FBI vest sprites for closer match to Ranger vests and to visually distinguish them from police. FBI markings are on the icon not visible on the sprite. Potentially placeholder.

/obj/item/clothing/suit/vampire/vest/police/ranger
	name = "NPS Ranger duty vest"
	icon_state = "fbivest"
	desc = "Лёгкий пуленепробиваемый бронежилет с маркировкой рейнджеров NPS, рассчитанный на активную службу."

/obj/item/clothing/suit/vampire/vest/police/sergeant/ranger
	name = "NPS Lead Ranger duty vest"
	icon_state = "fbivest"
	desc = "Лёгкий пуленепробиваемый бронежилет с маркировкой рейнджеров NPS, рассчитанный на активную службу. На нём знаки различия старшего рейнджера."

/obj/item/clothing/suit/vampire/vest/police/captain/ranger
	name = "NPS Chief Ranger duty vest"
	icon_state = "fbivest"
	desc = "Композитный пуленепробиваемый бронежилет с маркировкой рейнджеров NPS, обеспечивающий улучшенную защиту. На нём знаки различия главного рейнджера."

// Police riot/tactical armor, inbetween of normal police vest and eod armor
/obj/item/clothing/suit/armor/riot/police
	name = "police tactical riot suit"
	desc = "Тактический противоударный костюм, созданный для полиции: хорошо защищает от ударов ближнего боя и даже от нападений диких животных, но сильно сковывает движения."
	icon = 'modular_vcg/modules/clothes/icons/clothing.dmi'
	worn_icon = 'modular_vcg/modules/clothes/icons/worn.dmi'
	icon_state = "riot"
	ONFLOOR_ICON_HELPER('modular_vcg/modules/clothes/icons/clothing_onfloor.dmi')
	allowed = list(
		/obj/item/card/id,
		/obj/item/flashlight,
		/obj/item/melee/baton,
		/obj/item/restraints/handcuffs,
		/obj/item/gun/ballistic/shotgun/vampire,
		/obj/item/gun/ballistic/automatic/darkpack/autoshotgun,
		/obj/item/gun/ballistic/shotgun/spas12,
		/obj/item/gun/ballistic/shotgun/vamp_remington
	)
	flags_inv = HIDEJUMPSUIT
	clothing_flags = THICKMATERIAL
	slowdown = 0.25
	w_class = WEIGHT_CLASS_BULKY
	armor_type = /datum/armor/riot_suit

/datum/armor/riot_suit
	melee = 75
	bullet = 50
	laser = 10
	energy = 10
	bomb = 55
	fire = 45
	acid = 10
	wound = 50
