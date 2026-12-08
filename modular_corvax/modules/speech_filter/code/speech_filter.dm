#define SPEECH_FILTER_FILE "config/crimson/speech_filter.json"
#define SPEECH_FILTER_CHANNEL_IC "IC"
#define SPEECH_FILTER_STREAMER_NOTICE_COOLDOWN (5 MINUTES)

/datum/config_entry/flag/enable_speech_filter

/datum/config_entry/str_list/speech_filter_bypass

/client
	COOLDOWN_DECLARE(speech_filter_streamer_notice)

/mob/living/Login()
	. = ..()
	AddElement(/datum/element/speech_filter)

/datum/element/speech_filter
	element_flags = ELEMENT_DETACH_ON_HOST_DESTROY

/datum/element/speech_filter/Attach(datum/target)
	. = ..()
	if(!isliving(target))
		return ELEMENT_INCOMPATIBLE
	var/mob/mob_to_censor = target
	if(!mob_to_censor.client)
		return ELEMENT_INCOMPATIBLE
	RegisterSignal(mob_to_censor, COMSIG_MOB_SAY, PROC_REF(filter_speech), TRUE)
	RegisterSignal(mob_to_censor, COMSIG_MOB_LOGOUT, PROC_REF(Detach), TRUE)

/datum/element/speech_filter/Detach(datum/source, force)
	. = ..()
	UnregisterSignal(source, list(COMSIG_MOB_SAY, COMSIG_MOB_LOGOUT))

/datum/element/speech_filter/proc/filter_speech(mob/speaker, list/speech_args)
	SIGNAL_HANDLER
	var/message = speech_args[SPEECH_MESSAGE]
	if(length(message) && message[1] != "*")
		speech_args[SPEECH_MESSAGE] = crimson_filter_text(message, speaker, SPEECH_FILTER_CHANNEL_IC)
	var/list/message_mods = speech_args[SPEECH_MODS]
	var/custom_say = LAZYACCESS(message_mods, MODE_CUSTOM_SAY_EMOTE)
	if(custom_say)
		message_mods[MODE_CUSTOM_SAY_EMOTE] = crimson_filter_text(custom_say, speaker, "эмоция")

/// Text a player wrote for others to see, with forbidden words replaced. `channel` names the place for admins and logs
/proc/crimson_filter_text(text, mob/user, channel)
	if(!istext(text) || !user?.client || (user.ckey in CONFIG_GET(str_list/speech_filter_bypass)))
		return text
	var/list/lists = speech_filter_lists()
	if(!lists)
		return text
	var/list/always = CONFIG_GET(flag/enable_speech_filter) ? lists["always"] : null
	var/list/streamer = GLOB.streamer_mode_active ? lists["streamer"] : null
	var/list/result = speech_filter_apply(text, always, streamer)
	if(result["always"])
		speech_filter_report_forbidden(user, channel, text)
	else if(result["streamer"])
		speech_filter_report_streamer(user, channel, text)
	return result["text"]

/proc/speech_filter_lists()
	var/static/list/lists
	var/static/loaded = FALSE
	if(loaded)
		return lists
	loaded = TRUE
	if(!fexists(SPEECH_FILTER_FILE))
		return
	lists = speech_filter_parse(file2text(SPEECH_FILTER_FILE))
	if(!lists)
		log_config("JSON parsing failure for [SPEECH_FILTER_FILE]")
	return lists

/proc/speech_filter_report_forbidden(mob/user, channel, original)
	var/static/list/ic_lines = list(
		"Почему у меня такой скудный словарный запас? Стоит сходить в библиотеку и прочесть книгу...",
		"Что, чёрт побери, я несу?",
		"Я в своём уме? Надо следить за языком.",
		"Неужели я не могу подобрать нужных слов? Позор мне...",
	)
	message_admins("[ADMIN_LOOKUPFLW(user)] использовал запрещённое слово ([channel]): [html_encode(original)]")
	log_game("[key_name(user)] has used a forbidden word in [channel]. The original text was: [original]")
	if(channel != SPEECH_FILTER_CHANNEL_IC)
		to_chat(user, span_warning("В сообщении было запрещённое слово, оно заменено"))
		return
	addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, emote), "drool"), 0.3 SECONDS)
	to_chat(user, span_priorityalert(pick(ic_lines)))

/proc/speech_filter_report_streamer(mob/user, channel, original)
	log_game("[key_name(user)] has used a word hidden in streamer mode in [channel]. The original text was: [original]")
	var/client/author = user.client
	if(!COOLDOWN_FINISHED(author, speech_filter_streamer_notice))
		return
	COOLDOWN_START(author, speech_filter_streamer_notice, SPEECH_FILTER_STREAMER_NOTICE_COOLDOWN)
	to_chat(user, span_notice("На сервере идёт трансляция, поэтому мат в ваших сообщениях заменяется"))

#undef SPEECH_FILTER_FILE
#undef SPEECH_FILTER_CHANNEL_IC
#undef SPEECH_FILTER_STREAMER_NOTICE_COOLDOWN
