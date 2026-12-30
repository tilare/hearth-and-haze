extends SceneTree
# Started by public.sh, inside the project of the launcher.
const Repo = preload("res://repo.gd")
const Builds = preload("res://builds.gd")
const Web = preload("res://web.gd")
var base := ""
var at := ""
var fails := 0
func ok(what: String, good: bool, extra: Variant = "") -> void:
	print("PASS " if good else "FAIL ", what, "" if good else "  -> " + str(extra))
	if not good: fails += 1
func put(p: String, t: String) -> void: DirAccess.make_dir_recursive_absolute(p.get_base_dir()); var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(t); f.close()
func fresh(n: String) -> Builds: return Builds.new(base+"/"+n+" & co", at)
func newest(v: String) -> void: put(base+"/hub/newest", v)
func asked() -> int:
	var n := 0; for l in FileAccess.get_file_as_string(base+"/hub/asked.txt").split("\n", false): if "blocks.bin" in l: n += l.get_slice(" ", 1).to_int()
	return n
func forget() -> void: DirAccess.remove_absolute(base+"/hub/asked.txt")
func same(b: Builds, v: String) -> String:
	for f in files(base+"/src/"+v):
		if FileAccess.get_file_as_bytes(b.root+"/"+f) != FileAccess.get_file_as_bytes(base+"/src/"+v+"/"+f) or not FileAccess.file_exists(b.root+"/"+f): return f
	return ""
func files(dir: String, before := "") -> PackedStringArray:
	var l: PackedStringArray = []; for f in DirAccess.get_files_at(dir): l.append(before+f)
	for d in DirAccess.get_directories_at(dir): l.append_array(files(dir+"/"+d, before+d+"/"))
	return l
func desk(b: Builds) -> Array: return Array(files(b.root+"/update")).filter(func(f): return f != "lock")
func _initialize() -> void:
	base = OS.get_cmdline_user_args()[0]; at = "http://127.0.0.1:%s/releases/" % OS.get_cmdline_user_args()[1]; var S := Repo.State; var f: Dictionary
	# nothing here, then the whole game
	newest("1.1.0"); var b := fresh("a"); f = b.look(); ok("not here yet", f.state == S.MISSING and f.newest_version == "1.1.0" and f.size > 4000000, f)
	var steps := []; b.progressed = func(s, d, a): steps.append([s, d, a])
	f = b.update(); ok("installs", f.state == S.CURRENT and f.trouble == "", f); ok("every file as it should be", same(b,"1.1.0") == "", same(b,"1.1.0")); ok("up to date", b.look().state == S.CURRENT and b.version() == "1.1.0", b.look())
	ok("told how far it was", steps.any(func(s): return s[0] == Repo.Step.DOWNLOADING and s[1] == s[2] and s[2] > 4000000), steps.slice(-5)); ok("tidy", desk(b) == ["installed.json"], desk(b))
	# a small update
	put(b.root+"/game/nvidia/nvngx_dlss.dll", "theirs"); newest("1.1.1"); forget(); f = b.look(); ok("one behind, small", f.state == S.BEHIND and f.size < 1100000 and f.newest_version == "1.1.1", f); var told: int = f.size
	ok("new notes", b.incoming() == PackedStringArray(["1.1.1"]) and b.notes()[0].title == "Title 1.1.1" and b.notes()[0].sections.fixed[0] == "A line of 1.1.1", b.notes())
	f = b.update(); ok("updates", f.state == S.CURRENT and same(b,"1.1.1") == "", [f, same(b,"1.1.1")]); ok("fetched only what changed", asked() == told, [asked(), told]); ok("what is gone is gone", not FileAccess.file_exists(b.root+"/game/old/gone.txt"))
	ok("NVIDIA's files stay", FileAccess.get_file_as_string(b.root+"/game/nvidia/nvngx_dlss.dll") == "theirs"); ok("read since", b.since("1.1.0") == PackedStringArray(["1.1.1"]))
	# two versions at once, from two packs, after a broken connection
	var c := fresh("c"); newest("1.1.0"); c.update(); newest("1.2.0"); put(base+"/hub/cut", "1000"); f = c.update(); ok("broken off: says so, changes nothing", f.state == S.FAILED and f.trouble != "" and same(c,"1.1.0") == "" and c.version() == "1.1.0", f)
	ok("still playable", c.prepare()); DirAccess.remove_absolute(base+"/hub/cut"); f = c.update(); ok("goes on, two versions at once", f.state == S.CURRENT and same(c,"1.2.0") == "" and c.version() == "1.2.0", f)
	# a load that is there already is not fetched again
	var d := fresh("d"); newest("1.1.0"); d.look(); var all: Array[String] = []; for x in d._newest.blocks: all.append(x)
	DirAccess.make_dir_recursive_absolute(d._desk("")); var had: Dictionary[String, Array] = {}; ok("a download by itself", d._download(all, had)); forget(); d.update(); ok("kept from the last try", asked() == 0 and same(d,"1.1.0") == "", asked())
	# damage
	put(d.root+"/game/lib.dll", "short"); f = d.look(); ok("damage is seen", f.state == S.BROKEN and not d.prepare(), f); forget(); f = d.update(); ok("and repaired, with only that file", f.state == S.CURRENT and same(d,"1.1.0") == "" and asked() < 800000, [f, asked()])
	put(d.root+"/update/installed.json", "garbage [[["); d = fresh("d"); f = d.look(); ok("a lost list", f.state == S.MISSING, f); forget(); f = d.update(); ok("costs no download", f.state == S.CURRENT and asked() == 0, [f, asked()])
	# no connection
	d = Builds.new(base+"/d & co", "http://127.0.0.1:1/"); f = d.look(); ok("offline, playable", f.state == S.OFFLINE and d.prepare(), f); ok("notes without a connection", d.notes().size() == 1)
	d = Builds.new(base+"/e & co", "http://127.0.0.1:1/"); f = d.look(); ok("offline and empty", f.state == S.MISSING and f.size == 0, f)
	# the game is open, another launcher works
	d = fresh("d"); newest("1.1.1"); var game: String = d.root+"/game/Hearth & Haze.exe"; DirAccess.copy_absolute("C:/Windows/System32/ping.exe", game); var pid := OS.create_process(game, ["-n","60","127.0.0.1"]); await create_timer(1.0).timeout
	f = d.update(); ok("not while the game is open", f.state == S.BUSY, f); OS.kill(pid); await create_timer(1.0).timeout; put(game, "one"); ok("open no longer", not d.is_open())
	var held := FileAccess.open(d.root+"/update/lock", FileAccess.WRITE); f = d.update(); ok("not two at once", f.state == S.LOCKED, f); held.close(); held = null
	# switched off halfway through the swap
	d.look(); d._trouble = ""; var changed: PackedStringArray = d._changed_files(); var need: Dictionary[String, bool] = {}; had = {}; for x in changed: for y in d._newest.files[x].blocks: need[y] = true
	d._find_here(changed, need, had); var miss: Array[String] = []; for y in need: if not had.has(y): miss.append(y)
	d._download(miss, had); for x in changed: d._assemble(x, had)
	d._write(d._desk("new.json"), d._newest_bytes); d._write(d._desk("swap.json"), JSON.stringify({files=changed, gone=d._gone_files()}).to_utf8_buffer()); DirAccess.rename_absolute(d._desk("new/game/Hearth & Haze.exe"), d.root+"/game/Hearth & Haze.exe")
	d = fresh("d"); f = d.look(); ok("finishes a swap that was broken off", f.state == S.CURRENT and same(d,"1.1.1") == "" and desk(d) == ["installed.json"], [f, same(d,"1.1.1"), desk(d)])
	put(d._desk("swap.json"), JSON.stringify({files=changed, gone=[]})); d = fresh("d"); ok("also when only the last step was missing", d.look().state == S.CURRENT and not FileAccess.file_exists(d._desk("swap.json")))
	# damaged or malicious lists
	ok("versions compare as numbers", Builds._is_newer("1.10.0","1.9.3") and not Builds._is_newer("1.1.0","1.1.0") and not Builds._is_newer("1.x.0","1.1.0"))
	for bad in ["../x", "a/../../x", "C:/x", "/x", "a\\..\\x", "update/installed.json", "", "a//b", "a/.. /b"]: ok("no place outside: "+bad, not Builds._is_safe(bad))
	var good := FileAccess.get_file_as_bytes(base+"/hub/v1.1.1/manifest.json"); put(base+"/hub/v1.1.1/manifest.json", good.get_string_from_utf8().replace("Title 1.1.1", "Title 6.6.6")); d = Builds.new(base+"/f & co", at); f = d.look(); ok("a changed list is refused", f.state == S.MISSING and f.trouble != "", f)
	put(base+"/hub/v1.1.1/manifest.json", good.get_string_from_utf8())
	var web := Web.new(); ok("nothing there", web.fetch(at+"download/v9.9.9/blocks.bin").code == 404); ok("no other addresses", not web.fetch("file:///C:/x").ok)
	print("FAILS ", fails); quit()
