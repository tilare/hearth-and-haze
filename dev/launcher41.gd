extends SceneTree
# Started by launcher.sh, inside the project of the launcher.
const Repo = preload("res://repo.gd")
const Notes = preload("res://notes.gd")
class Tried extends Repo:
	var imports := 0
	var works := true
	func _import() -> bool: imports += 1; return works
	func is_open() -> bool: return false
var base := ""
var fails := 0
func ok(what: String, good: bool, extra: Variant = "") -> void:
	print("PASS " if good else "FAIL ", what, "" if good else "  -> " + str(extra))
	if not good: fails += 1
func at(n: String) -> Tried: return Tried.new(base+"/"+n+" & co")
func text(r: Tried, f: String) -> String: return FileAccess.get_file_as_string(r.root+"/"+f).strip_edges()
func put(p: String, t: String) -> void: var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(t); f.close()
func work(args: Array) -> void: OS.execute("git", ["-C", base+"/work"]+args)
func _initialize() -> void:
	base = OS.get_cmdline_user_args()[0]; var S := Repo.State; var r: Tried; var f: Dictionary
	r = at("current"); f = r.look(); ok("current", f.state == S.CURRENT and f.build == 3 and f.newest == 3, f)
	r = at("behind"); f = r.look(); ok("behind by two", f.state == S.BEHIND and f.behind == 2 and f.build == 1 and f.newest == 3, f)
	var all := Notes.read(r.history()); ok("all notes known before updating", all.size() == 3, all)
	var e: Dictionary = all[1]; ok("title, person, build", e.title == "A softer cat" and e.who == "Tester" and e.build == 2, e)
	ok("two lines, wrapped one joined, no trailer", e.sections.changed == PackedStringArray(["The cat is softer.", "It purrs, and goes on purring for longer."]), e.sections)
	ok("technical one marked", all[0].technical and not all[1].technical and not all[2].technical, all)
	ok("brackets stay as written", all[0].sections.changed[0] == "Nothing to see [b]here[/b].", all[0].sections)
	var sorted: Dictionary = Notes.read("\u001eabc\u001f\u001fTester\u001f0\u001fMore\u001fFixed:\n- One.\n\nAdded:\n- Two, on\n  two rows.\n- Three.\n\nCo-Authored-By: S <s@example.invalid>")[0].sections
	ok("sorted under headings, new things first", sorted.keys() == ["added", "fixed"] and sorted.added == PackedStringArray(["Two, on two rows.", "Three."]) and sorted.fixed == PackedStringArray(["One."]), sorted)
	ok("changes between two versions", r.between("HEAD", Repo.NEWEST).size() == 2 and r.between("HEAD", Repo.NEWEST).has(all[0].id))
	var steps: Array = []; r.progressed = func(s, d, a): steps.append([s, d, a])
	var old := r.head(); f = r.update(); ok("updates", f.state == S.CURRENT and not f.launcher_changed, f)
	ok("small and large files arrived", text(r,"notes.txt") == "two" and FileAccess.get_file_as_bytes(r.root+"/props/cat.res").size() == 900000, FileAccess.get_file_as_bytes(r.root+"/props/cat.res").size())
	ok("said how much to download", steps[0] == [Repo.Step.DOWNLOADING, 0, 900000], steps); ok("then placed and prepared", steps[-1][0] == Repo.Step.PREPARING and r.imports == 1, steps)
	ok("both changes are new since then", r.between(old, "HEAD").size() == 2); ok("prepared once only", r.prepare() and r.imports == 1 and r.is_prepared()); ok("now current", r.look().state == S.CURRENT)
	r = at("collide"); f = r.look(); ok("collision named", f.state == S.COLLIDING and f.files == PackedStringArray(["notes.txt"]), f)
	f = r.update(); ok("collision not updated, work kept", f.state == S.COLLIDING and text(r,"notes.txt") == "mine", f)
	r = at("apart"); f = r.update(); ok("updates around own work", f.state == S.CURRENT and text(r,"notes.txt") == "two" and text(r,"props/two words.txt") == "mine" and text(r,"own.txt") == "new", f)
	r = at("ahead"); f = r.look(); ok("own commit waits", f.state == S.AHEAD and f.ahead == 1, f)
	r = at("split"); f = r.look(); ok("both sides have news", f.state == S.SPLIT and f.ahead == 1 and f.behind == 2, f)
	old = r.head(); ok("and nothing is joined", r.update().state == S.SPLIT and r.head() == old)
	r = at("branch"); f = r.look(); ok("another branch", f.state == S.BRANCH and f.branch == "idea", f); ok("branch not updated", r.update().state == S.BRANCH)
	r = at("fails"); r.works = false; f = r.update(); ok("import fails: said so, asked again", f.state == S.FAILED and f.trouble != "" and not r.is_prepared(), f)
	r.works = true; ok("prepared at the next try", r.prepare() and r.imports == 2)
	OS.execute("git", ["-C", base+"/refused & co", "remote", "set-url", "origin", base+"/nowhere.git"])
	r = at("refused"); f = r.look(); ok("unreachable", f.state == S.OFFLINE and f.build == 1, f); ok("history without GitHub", Notes.read(r.history()).size() == 1)
	put(base+"/work/launcher/launcher.gd", "newer"); work(["commit","-qam","A better launcher"]); work(["push","-q","origin","main"])
	r = at("self"); f = r.update(); ok("knows when the launcher itself changed", f.state == S.CURRENT and f.launcher_changed, f)
	r = at("several"); f = r.look(); ok("three behind", f.behind == 3, f)
	# large files gone from the hub: the download breaks off and nothing changes
	DirAccess.rename_absolute(base+"/hub.git/lfs", base+"/hub.git/lfs_away"); old = r.head(); f = r.update()
	ok("broken download changes nothing", f.state == S.FAILED and f.trouble != "" and r.head() == old and text(r,"notes.txt") == "one", f)
	r = Tried.new("F:\\Hearth & Haze\\")
	ok("game is open", r.is_open_in("\"F:\\Godot\\Godot.exe\" --path \"F:\\Hearth & Haze\"\n")); ok("editor is open", r.is_open_in("x\nGodot.exe --editor --path \"f:/Hearth & Haze/\" -v"))
	ok("the launcher does not count", not r.is_open_in("Godot.exe --path \"F:/Hearth & Haze/launcher\"")); ok("another project does not count", not r.is_open_in("Godot.exe --path \"F:/Hearth & Haze Two\" \nGodot.exe"))
	ok("nor the folder it was asked to look at", not r.is_open_in("Godot.exe --path x/launcher -- --root \"F:/Hearth & Haze\""))
	ok("bytes add up", Repo.downloaded("download 1/2 50/100 a.res\ndownload 1/2 100/100 a.res\ndownload 2/2 30/70 props/two words.res\n") == 130)
	var L: GDScript = load("res://launcher.gd"); var wide := Vector2(1280,720)
	ok("edges to pull at", [Vector2(2,2),Vector2(600,2),Vector2(1278,2),Vector2(2,300),Vector2(600,300),Vector2(1278,300),Vector2(2,718),Vector2(600,718),Vector2(1278,718)].map(func(at): return L.edge_at(at, wide)) == [0,1,2,3,8,4,5,6,7])
	print("FAILS ", fails); quit()
