# 50. The self-turning book

`props/self_turning_book.gd` in `props/self_turning_book.tscn`, between mirror and record player. It gave riddles for smoke shapes until the Grimoire had those for everything; the user then agreed to a new job for it: it is a novel that writes itself, and The Wizard is its main character. Vain, a little jealous of the Grimoire, and also without a pronoun for The Wizard except "they".

- **Reading** (id `self_turning_book`): lean in and it turns to a new page and writes, with a drawing on the left. A click finishes the line, or turns on; the wheel leafs back through the last twelve. After 24 s it turns by itself. Personal in company: everybody reads their own.
- **What it writes:** `chronicle/chronicle.tres` (`chronicle/chronicle.gd`), 120 lines (`chronicle/chronicle_line.gd`), written by `python dev/chronicle70.py`: **change words there.** A line waits for a `moment`, for a state that has just begun (`foretells`), or fits whenever its `needs` hold. `{old|new}` is crossed out in front of the reader. At most 190 letters; the test finds what does not fit the page or waits for something that does not exist.
- `chronicle/chronicler.gd` (`Chronicler`) chooses: what is about to happen, then what happened within 12 minutes (the latest first, each once), then how things are. No line returns before 14 others.
- **Habits:** it crosses words out; now and then, after a few pages, it lays the last page over what it is writing (`cover()`, `REFUSALS`); and when somebody is about to come (`passer:dragon`, `passer:witch`, `raven_coming`, `fireworks`, `bite`) three pages rush by and it writes that down, about 20 s before the dragon is near. It then stays open there for 45 s; reading it is the moment `foretold`. These states begin on every computer, so nothing had to be sent.
- **Pages:** `chronicle/chronicle_page.gdshader` bends a flat mesh. Two sheets lie still, three can fly. The corner is pulled ahead and the hinge follows (`LAG`), and `stack()` keeps every sheet on the pages below: it repeats `h()` in `dev/props36/make_lectern.py`, **change both.**
- **Writing:** `chronicle/chronicle_spread.gd` in `chronicle/chronicle_spread.tscn` is a SubViewport with two facing pages; there are two of them, the open one and the next. They are drawn only while something on them changes.
- **Drawings** are the pictures of the Grimoire, turned into ink by `chronicle/ink_sketch.gdshader` (`chronicle/chronicle_drawing.gd`): lines at edges, strokes across what is dark. What is not found yet is only an outline. So a new picture there can be used here at once.
- **The lectern,** chosen by the user from three: carved desk with the phases of the moon, on roots that wind into a column, with a lantern on a branch. `bash dev/made36.sh lectern`, then `python dev/lectern70.py` (writes both scenes, overwrites hand edits), then `python dev/bumps.py`.
- The number of the page is saved as `book_page`.
- Test: `chronicle` in `dev/test15.gd`. Pictures with `SHOT=shot70 SIZE=1920x1080`: `stand70 <time>`, `read70 <time> <part of a line>`, `turn70 <time>`, `hurry70 <time>`, `cover70 <time>`.

## Tools

- The self-turning book (50 in `TECHNICAL.md`): `python dev/chronicle70.py` writes all its words, `bash dev/made36.sh lectern` and `python dev/lectern70.py` model and scenes; pictures with `SHOT=shot70`
