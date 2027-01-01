# 57. The balloon and its station

By request of the user (2027-01-01), who saw it "just float around and disappear into the ground": it used to sink into the floor of the valley whenever it was not wanted.

**Station:** on the meadow across the river, by the road to the ruin, in plain view of the balcony. `BALLOON` and the names after it in `dev/props36/plan.py` say where platform, hut, lamps, mast and bench are; `station()` in `dev/props36/make_valley.py` builds them (part of the mesh `valley_land`), `terrain.py` levels the ground, `forest.py` keeps trees away and out of the view, `pots.py` knows chimney and lamps. After moving it: `bash dev/land.sh`, then `folk.py`. Ropes and wind sock are meshes of their own under `BalloonDock` in `room/valley.tscn`, since the ropes are only there while it is tied up, and the wind moves the sock.

**Flights:** `village/balloon.gd` (`Balloon`). Three a day (`FLIGHTS`, on the clock), straight up, once around the valley along `ROUND`, and down onto the platform. The first passes out of the morning mist, the last comes home at sunset; each goes by the balcony at about 100 m, where the pilot waves.
- Where it is follows from the clock alone, so everybody in company sees the same (41). When late it hurries after its timetable (`HURRY`); past half a flight it does not take off any more. It waits until the pilot is aboard.
- In wind or under clouds it stays, and if that happens in the air it flies to whichever end of the way is nearer (`FLEE`). At night and in bad weather it stands at its station, tied up, swaying around the basket. It is never hidden.
- The hourglass makes it fly faster, `slow_changes_skipped` puts it where it belongs. `Villagers.settle()` calls `Balloon.settle()` first, because where the pilot is depends on it.
- On Star Tincture whatever is low rides along with its island in the shader. `ON_LAND` is the limit of `materials/surface.gdshaderinc`; near the ground it waits while the land drifts, or it would jump.

**The pilot** is a villager, `balloonist` in `folk.py` (55), who lives in the hut: tea on the bench, ropes, flight, sandbags, flight, ropes, flight, then over the bridge to the tavern. In the place `aloft` he counts as inside and is hidden; the node `Balloon/Pilot` shows the same model in the basket. While it is out, `Villagers` lets him go nowhere else. He stands a little above the floor of the basket, or one would see only his cap.

The telescope has a sight for it (`stars/sights/balloon.tres`), whose place moves along.

## Tools

- `printf 'station130 <clock> <weather> <views>\n' | SHOT=shot130 bash dev/snap.sh`: views front high back near hut stand lens bridge2, and chase room basket, which follow the balloon.
- Test `vale` in `dev/test10.gd`: a whole day of flights, landings, height above the ground, bad weather.
