# 16. Codex and Grimoire

`codex/codex.gd` is the memory of the game. **Moments** happen once (`used:<id>`, `melody:<id>`, `sight:<id>`, `constellation:<id>`, or anything sent through `Events.happened`); **states** last (`fire_lit`, `music`, `time:<id>`, `weather:<id>`, `seated:<prop>`, `tripping`, `raven_here`, ...). Systems report lasting states with `Codex.set_state()`, ask with `Codex.holds()`, and react to moments through `Codex.moment_passed`. The file's header lists them all.

A `codex/codex_entry.gd` in `codex/entries/` has a trigger moment and optional needed states. Characters, cat spots and visions use the same vocabulary, so one new state is available to all of them.

**The Grimoire is a picture book,** by request of the user, who found 94 short texts in six sections unusable: hard to search, always writing, nothing significant.

- **Two kinds of entries.** 60 *pictures* in seven chapters (`Chapter`: smoke, creatures, brews, sky, water, curiosities, music; at most nine each, since a page shows 3 × 3), and 45 *notes* (`note_of` names their picture), written in the margin beside it, at most five per picture. Only pictures are announced ("The Grimoire: The Witch"); notes appear without a word. A note also finds its picture. `tally` is a small count below the text.
- **Words** are in `dev/book69.py`, which rewrites all files: change them there. It calls the player "The Wizard" and uses no pronoun except "they". What must keep its `id` is every entry ever shared: that is what saves remember (`codex/<id>`, and `seen/<id>` once looked at). `_catch_up()` in the codex quietly gives old saves what they had earned.
- **Before a picture is found** it is a plain silhouette with "?" and one riddle. The user chose silhouettes over blots of ink. Finishing a chapter changes nothing in the room, as decided by the user.
- **Pictures** are `grimoire/pictures/<id>.png`: photographs of the game's own models, alone and in even light (`dev/pics69.gd`), trimmed and partly painted by `dev/pics69.py` (constellations out of their files, fireworks, portal, bubble, ward, mirror, notes around melodies). `bash dev/pics69.sh [names]` does both, then Godot has to import and `python dev/pics69.py <name>` sets how they are kept (`settle()`). **Take one again when its model changes.** Tests delete the raw photographs, so name what is to be made anew.
- `grimoire/grimoire.gd` is the book in hand (G): a spread per chapter, first "Lately" with the nine newest pictures. It opens at whatever is new. **Mouse:** it stays captured, and its movement goes to a quill over the book (`_pointer`, in meters from the middle); a click on a picture shows it large on the right, a click on a tab turns there. Wheel and A/D go through the chapters, W/S through the pictures. `_reading_place()` brings the book as near as the shape of the window allows. `ReadingLight` shines only on layer 7, so pages are readable by day and night alike.
- `grimoire/grimoire_chapter.gd` (`GrimoireChapter`) knows title, remark and pictures of a chapter; `grimoire/page_view.gd` draws a page in a SubViewport onto `grimoire/page.gdshader`; `grimoire/page_picture.gd` is one picture with its name, `grimoire/page_plate.gd` the picture itself with `grimoire/plate.gdshader`, where color spreads out of the silhouette (`found`). Only what is new is written by the quill, once.
- While reading, remarks are dropped, since they would lie across the pages.
- Tabs and quill: `dev/props36/make_book.py` (group `book`). Its hands: `book` in `dev/grips59.json`, moved out by hand so that no thumb covers a picture.
- Tests: `codex` and `book` in `dev/test6.gd`. Pictures with `SHOT=shot69 SIZE=1920x1080`: `book69 <time> <chapter 0-7> [share found]`, `fresh69 <time>` a first find, `odd69 <sit|tiny|mirror>`; `reads47 <time>` a visitor with it (`SHOT=shot47`).

**The body of the book:** binding in `make_instruments.py`, tabs and quill in `make_book.py`, the edges of its leaves and the ribbon in `dev/props36/make_post.py`. `grimoire.gd` squeezes the height of the two stacks as one reads on.

## Tools

- The Grimoire (16 in `TECHNICAL.md`): `python dev/book69.py` writes all its words, `bash dev/pics69.sh [names]` photographs its pictures, `bash dev/made36.sh book` tabs and quill; pictures with `SHOT=shot69`: `book69 <time> <chapter>`, `fresh69 <time>`, `odd69 <sit|tiny|mirror>`
