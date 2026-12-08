// Builtins only: the test harness compiles this file without the rest of the codebase

#define SPEECH_FILTER_REPLACEMENT "цветочек"
#define SPEECH_FILTER_JOINERS "_.*'"

#define SPEECH_FILTER_COLLAPSED 1
#define SPEECH_FILTER_UNCOLLAPSED 2
#define SPEECH_FILTER_RUN_FIRST 3
#define SPEECH_FILTER_RUN_LAST 4

/// Null when the JSON is broken
/proc/speech_filter_parse(json_text)
	var/list/parsed
	try
		parsed = json_decode(json_text)
	catch
		return null
	// a JSON array decodes to a list too, its first item is not a key
	if(!islist(parsed) || (length(parsed) && !istext(parsed[1])))
		return null
	return list(
		"always" = speech_filter_compile(parsed["always"]),
		"streamer" = speech_filter_compile(parsed["streamer"]),
	)

/// Roots are kept with repeated letters collapsed, exceptions as written
/proc/speech_filter_compile(list/section)
	if(!islist(section))
		return null
	var/list/roots = speech_filter_normalize_entries(section["roots"], SPEECH_FILTER_COLLAPSED)
	if(!length(roots))
		return null
	return list("roots" = roots, "exceptions" = speech_filter_normalize_entries(section["exceptions"], SPEECH_FILTER_UNCOLLAPSED))

/proc/speech_filter_normalize_entries(list/entries, form)
	. = list()
	if(!islist(entries))
		return
	for(var/entry in entries)
		if(!istext(entry))
			continue
		var/list/forms = speech_filter_normalize(speech_filter_word_chars(entry))
		var/normalized = forms[form]
		if(length(normalized))
			. |= normalized

/// Returns list("text", "always", "streamer"): the text with every word holding a root replaced, and which list caught one
/proc/speech_filter_apply(text, list/always, list/streamer)
	. = list("text" = text, "always" = FALSE, "streamer" = FALSE)
	if(!istext(text) || !length(text) || (!always && !streamer))
		return
	var/filtered = ""
	var/copied_up_to = 1
	for(var/list/word as anything in speech_filter_words(text))
		if(speech_filter_word_hit(word[3], always))
			.["always"] = TRUE
		else if(speech_filter_word_hit(word[3], streamer))
			.["streamer"] = TRUE
		else
			continue
		filtered += copytext(text, copied_up_to, word[1]) + SPEECH_FILTER_REPLACEMENT
		copied_up_to = word[2]
	if(copied_up_to > 1)
		.["text"] = filtered + copytext(text, copied_up_to)

/// Each word is list(first byte, byte after it, normalized forms); a run of single letters split by dots or spaces makes one word
/proc/speech_filter_words(text)
	var/list/raw_words = list()
	var/text_length = length(text)
	var/position = 1
	while(position <= text_length)
		var/char = text[position]
		if(!speech_filter_is_word_char(char))
			position += length(char)
			continue
		var/start = position
		var/raw = char
		position += length(char)
		while(position <= text_length)
			char = text[position]
			if(speech_filter_is_word_char(char))
				raw += char
				position += length(char)
				continue
			var/next_position = position + length(char)
			if(!findtextEx(SPEECH_FILTER_JOINERS, char) || next_position > text_length)
				break
			var/next_char = text[next_position]
			if(!speech_filter_is_word_char(next_char))
				break
			raw += next_char
			position = next_position + length(next_char)
		raw_words += list(list(start, position, raw))
	return speech_filter_join_single_letters(raw_words)

/proc/speech_filter_join_single_letters(list/raw_words)
	. = list()
	var/index = 1
	while(index <= length(raw_words))
		var/list/word = raw_words[index]
		var/last = index
		if(length_char(word[3]) == 1)
			while(last < length(raw_words))
				var/list/next_word = raw_words[last + 1]
				if(length_char(next_word[3]) != 1)
					break
				last++
		var/raw = ""
		for(var/joined in index to last)
			var/list/part = raw_words[joined]
			raw += part[3]
		var/list/last_word = raw_words[last]
		. += list(list(word[1], last_word[2], speech_filter_normalize(raw)))
		index = last + 1

/// Lowercase, ё as е, lookalikes as Cyrillic in a Cyrillic word; the run lists map each collapsed character to its first and last uncollapsed one
/proc/speech_filter_normalize(raw)
	var/static/list/lookalikes = list(
		"a" = "а", "b" = "в", "c" = "с", "e" = "е", "h" = "н", "i" = "и", "k" = "к", "m" = "м",
		"n" = "п", "o" = "о", "p" = "р", "t" = "т", "u" = "и", "x" = "х", "y" = "у",
		"0" = "о", "3" = "з", "4" = "ч", "6" = "б",
	)
	var/list/chars = list()
	var/has_cyrillic = FALSE
	var/position = 1
	while(position <= length(raw))
		var/char = raw[position]
		position += length(char)
		char = speech_filter_lower_char(char)
		var/code = text2ascii(char)
		if(code >= 1072 && code <= 1103)
			has_cyrillic = TRUE
		chars += char
	var/collapsed = ""
	var/uncollapsed = ""
	var/list/run_first = list()
	var/list/run_last = list()
	var/previous
	var/index = 0
	for(var/char in chars)
		index++
		if(has_cyrillic && lookalikes[char])
			char = lookalikes[char]
		uncollapsed += char
		if(char == previous)
			run_last[length(run_last)] = index
			continue
		collapsed += char
		run_first += index
		run_last += index
		previous = char
	return list(collapsed, uncollapsed, run_first, run_last)

/proc/speech_filter_lower_char(char)
	var/code = text2ascii(char)
	switch(code)
		if(65 to 90, 1040 to 1071)
			return ascii2text(code + 32)
		if(1025, 1105)
			return "е"
		if(1030, 1110)
			return "и"
	return char

/proc/speech_filter_word_chars(text)
	. = ""
	var/position = 1
	while(position <= length(text))
		var/char = text[position]
		position += length(char)
		if(speech_filter_is_word_char(char))
			. += char

/proc/speech_filter_is_word_char(char)
	switch(text2ascii(char))
		if(48 to 57, 65 to 90, 97 to 122, 1040 to 1103, 1025, 1105, 1030, 1110)
			return TRUE
	return FALSE

/// Whether a root occurs in the collapsed word with no exception around it in the uncollapsed one
/proc/speech_filter_word_hit(list/forms, list/compiled)
	if(!compiled)
		return FALSE
	var/collapsed = forms[SPEECH_FILTER_COLLAPSED]
	var/list/run_first = forms[SPEECH_FILTER_RUN_FIRST]
	var/list/run_last = forms[SPEECH_FILTER_RUN_LAST]
	var/list/exceptions = compiled["exceptions"]
	for(var/root in compiled["roots"])
		var/position = findtextEx(collapsed, root)
		while(position)
			var/first_char = length_char(copytext(collapsed, 1, position)) + 1
			var/last_char = first_char + length_char(root) - 1
			// A doubled letter at either end of the root may lie partly outside an exception
			if(!speech_filter_excused(forms[SPEECH_FILTER_UNCOLLAPSED], run_last[first_char], run_first[last_char], exceptions))
				return TRUE
			position = findtextEx(collapsed, root, position + length(collapsed[position]))
	return FALSE

/// Whether an occurrence of some exception covers characters span_first to span_last
/proc/speech_filter_excused(uncollapsed, span_first, span_last, list/exceptions)
	for(var/exception in exceptions)
		var/position = findtextEx(uncollapsed, exception)
		while(position)
			var/first_char = length_char(copytext(uncollapsed, 1, position)) + 1
			if(first_char > span_first)
				break
			if(span_last <= first_char + length_char(exception) - 1)
				return TRUE
			position = findtextEx(uncollapsed, exception, position + length(uncollapsed[position]))
	return FALSE

#undef SPEECH_FILTER_REPLACEMENT
#undef SPEECH_FILTER_JOINERS
#undef SPEECH_FILTER_COLLAPSED
#undef SPEECH_FILTER_UNCOLLAPSED
#undef SPEECH_FILTER_RUN_FIRST
#undef SPEECH_FILTER_RUN_LAST
