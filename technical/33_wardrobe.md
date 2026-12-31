# 33. Wardrobe

`props/wardrobe.gd` in `props/wardrobe.tscn`, between toad and orb, where the old crate was (0.74 wide; the toad moved 25 cm for it). The cat likes to lie on top. It holds the clothes of the wizard (32); everything is there from the start, by request of the user, so nothing has to be found.

- Case, doors and carving come from `dev/props36/make_wardrobe.py`. The doors open before the clothes step out (`STEPS_OUT`), and their thickness never shares a plane with the case: that was the flicker the user saw.
- **Use** (id `wardrobe`): lean in; seven rows (Outfit, by request of the user no longer "Robe", Color, Trim, Hat, Trinket, Pants, Boots; see 5 for the keys). What is tried on stays on from row to row, and one click wears all of it; stepping back without one leaves it there. The mouse turns it around. The close-up moves to the chosen piece (`VIEWS`). At Pants the robe steps aside, since most robes would hide them.
- **Nobody:** inside stands a `WizardFigure` with `is_empty`: colors in `FLESH` and `BEARD` get a light below 0, for which the shader puts their points into one place, and the lining of the hat is tucked up. It does not move by itself. It waits small behind the doors (`WAITING_SCALE`), then steps out to `SHOWN_AT` and grows to `SHOWN_SCALE`, as high as the case allows. A full turn has to clear the open doors at 0.337 m; the test `wardrobe` measures all four robes.
- **What there is:** `player/wizard/wizard_clothing.gd` (`WizardClothing`), 50 files in `player/wizard/clothes/`, written by `python dev/clothes60.py`: change them there. One has a `part` (a mesh of the figure) or `dyes` (colors by their names in `WizardFigure.DYES`). The first of each slot is what the wizard starts with, and together they must equal `DYES` (tested). A new color needs no code; a new robe, trinket or boot needs its mesh in `dev/wizard56/`.
  - The robe decides whether stockings or trousers are worn (`LEGS`), and Pants colors both. Trim also colors all metal: cords, buckles, stars, trinket.
- **Wearing:** `WizardFigure.wear()` dresses one figure, `WizardFigure.wear_own()` the player's own arms (group `own_arms`: sleeve and colors). Visitors send the ids of theirs (`WizardClothing.worn_from()`).
- **The bathing suit** (`player/wizard/swimwear.tres`, outside the folder, so it does not hang here) takes the place of the robe while `swims`, saved as `swimwear`, which belongs to the wizard. The stool by the tub (38) asks with `Events.swimwear_asked`; `worn` and the key `clothes` stay as they are, so one always gets back into the same things. `kept_now()` is what others are told. Its stripes are the colors of Pants. Putting on anything here ends it. State `swimwear`, moments `swimwear_on`, `swimwear_off`. Test: `swim`; pictures `swim62`, `stool62 <time>`.
- Saved as `clothes` (slot to id), which belongs to the wizard (41). The old key `wearing`, from the wizard before, is not read any more. Moments `dressed`, and `every_robe` once all four were worn (`garment/<id>`).
- The four catches and the parcels of the raven that once brought clothes: the catches are odd things now and go back, the parcels are gone.
- Pictures with `SHOT=shot60`: `pieces60 <time>` with the text, `all60 <slot>`, `robes60` from all sides, `trousers60`, `far60 <time>`, `mixed60 <time>` eight whole wizards, `own60 <time>` the own sleeve.

## Tools

- `python dev/clothes60.py` writes everything in the wardrobe; pictures with `SHOT=shot60` (33 in `TECHNICAL.md`). `build30` built the old one and must not run again.
