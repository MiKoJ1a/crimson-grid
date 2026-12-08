#define STREAMER_MODE_AUTO "auto"
#define STREAMER_MODE_ON "on"
#define STREAMER_MODE_OFF "off"
/// A dropped connection that comes back within this time never turns the mode off
#define STREAMER_MODE_DISCONNECT_GRACE (2 MINUTES)

/datum/config_entry/str_list/streamer_ckeys

GLOBAL_VAR_INIT(streamer_mode_setting, STREAMER_MODE_AUTO)
GLOBAL_VAR_INIT(streamer_mode_active, FALSE)

ADMIN_VERB(streamer_mode, R_ADMIN, "Режим стримера", "Замена мата на время трансляции: авто, включить или выключить", ADMIN_CATEGORY_MAIN)
	var/static/list/choices = list(
		"Авто" = STREAMER_MODE_AUTO,
		"Включить" = STREAMER_MODE_ON,
		"Выключить" = STREAMER_MODE_OFF,
	)
	var/static/list/setting_names = list(
		STREAMER_MODE_AUTO = "авто",
		STREAMER_MODE_ON = "включён вручную",
		STREAMER_MODE_OFF = "выключен вручную",
	)
	var/state = "Режим стримера [GLOB.streamer_mode_active ? "включён" : "выключен"] ([setting_names[GLOB.streamer_mode_setting]]). \
		Стример [streamer_online() ? "на сервере" : "не на сервере"]"
	var/choice = tgui_input_list(user, state, "Режим стримера", choices)
	if(!choice || !choices[choice])
		return
	GLOB.streamer_mode_setting = choices[choice]
	message_admins("[key_name_admin(user)] переключил режим стримера: [setting_names[GLOB.streamer_mode_setting]]")
	log_admin("[key_name(user)] set streamer mode to [GLOB.streamer_mode_setting]")
	update_streamer_mode()
	BLACKBOX_LOG_ADMIN_VERB("Streamer Mode")

/client/New(TopicData)
	. = ..()
	update_streamer_mode()

/client/Destroy()
	. = ..()
	if(is_streamer_ckey(ckey))
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(update_streamer_mode)), STREAMER_MODE_DISCONNECT_GRACE, TIMER_UNIQUE | TIMER_OVERRIDE)

/proc/update_streamer_mode()
	var/active
	switch(GLOB.streamer_mode_setting)
		if(STREAMER_MODE_ON)
			active = TRUE
		if(STREAMER_MODE_OFF)
			active = FALSE
		else
			active = streamer_online()
	if(active == GLOB.streamer_mode_active)
		return
	GLOB.streamer_mode_active = active
	log_game("Streamer mode is now [active ? "on" : "off"]")
	if(active)
		to_chat(world, span_boldannounce("На сервере идёт трансляция: включён режим стримера, мат и запрещённые слова заменяются"))
	else
		to_chat(world, span_boldannounce("Режим стримера выключен: мат больше не заменяется"))

/proc/streamer_online()
	for(var/streamer in CONFIG_GET(str_list/streamer_ckeys))
		if(GLOB.directory[ckey(streamer)])
			return TRUE
	return FALSE

/proc/is_streamer_ckey(player_ckey)
	for(var/streamer in CONFIG_GET(str_list/streamer_ckeys))
		if(ckey(streamer) == player_ckey)
			return TRUE
	return FALSE

#undef STREAMER_MODE_AUTO
#undef STREAMER_MODE_ON
#undef STREAMER_MODE_OFF
#undef STREAMER_MODE_DISCONNECT_GRACE
