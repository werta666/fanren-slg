extends RefCounted
## Persistent meta-progression log stored at user://chronicles.json.

const SAVE_PATH := "user://chronicles.json"

static func load_entries() -> Array[Dictionary]:
	if not FileAccess.file_exists(SAVE_PATH):
		return []
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return []
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_ARRAY:
		return []
	var entries: Array[Dictionary] = []
	for item in parsed:
		if typeof(item) == TYPE_DICTIONARY:
			entries.append(item)
	return entries

static func append_entry(entry: Dictionary) -> Array[Dictionary]:
	var entries := load_entries()
	entries.push_front(entry)
	if entries.size() > 30:
		entries.resize(30)
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(entries, "\t"))
		f.close()
	return entries
