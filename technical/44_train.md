# 44. The train

By request of the user: a miniature train on the high shelf that one can ride while tiny. `props/railway.gd` in `props/railway.tscn`; its root lies at the middle of the room, and it has no `Visual`, or a trip would make the rails breathe.

- **The way** is computed in `dev/props36/rail.py`, for the models and the scene alike: six stretches of points a centimeter apart. 0 the station before the small house, 2 the high shelf (through a book), 4 the mantel; 1, 3 and 5 lie below the floor (a cellar, a lake with glowing mushrooms, everything ever lost). From one to the next the train jumps, once all of it is inside the wall (`_leaves_at()`, `_enters_at()`): a rider sees only dark there, so nobody notices. A lap takes about a minute and a half, less if it was called and nobody is aboard (`SPEED_HURRY`).
- **Building:** `bash dev/made36.sh train` the models, then `bash dev/np.sh train52.py place` writes the scene and puts it and the holes into the room. That may run again, but overwrites hand edits in `props/railway.tscn`.
- **The holes are real:** `TrainCut1` to `TrainCut6` in the Shell. What is left of their sides is hidden by `props/railway/unseen.gdshader`, because the tunnels (`rail_stubs`) lie there. Bodies in the scene keep people out. `props/railway/tunnel.gdshader` is lit only by lamps, `props/railway/grotto_water.gdshader` draws the lake, `props/railway/lamp_glow.gdshader` the lamps, `props/railway/puff.gdshader` the steam.
- **In the halls** things rest on what is really there: `Sub.wall()` and `Sub.top()` in `make_train.py` say where wall and ceiling are, so what leans, leans, and lamps hang from the roof. The buttons fall one by one onto a map of heights; scattered at made-up heights they floated, which the user saw. Pictures: `lost54` in `dev/shot54.gd`.
- **Cars** (`props/railway/rail_car.gd`, `RailCar`) stand on two axles, so they cut corners, and their wheels turn as far as they went. Six kinds of freight take turns; a load of buttons leaves one at the station, up to 14 (saved as `train_buttons`).
- **When it runs:** it waits 40 to 110 s, up to a minute longer while somebody tiny is near, and leaves 4.5 s after somebody sat down. The signal (id `train`) sends it at once, or calls it back. It whistles and stops for whoever stands on the rails (`_is_blocked()`).
- **Riding:** four seats (`train_seat_1` to `train_seat_4`), offered only to the tiny while it stands. One stays tiny while aboard, even if the trip wears off, and is asked to get off at the station, away from the wall. Once it moves nobody gets off before the station, by request of the user (`_why_stay()`); before, one could float down from shelf and mantel. The view follows the rails evened out over `LOOK_SPAN`. Halls and their lamps are only there while the player rides through.
- **Company:** the host decides departures, freight and arrival and passes on place and speed every 2 s (`drift`); everybody drives the train themselves.
- State `train`; moments `train_called`, `train_boarded`, `train_ridden`. F1 "Send the train". Sounds: job `railway` in `dev/audio.js`.
- **What moved for it:** gnome, the long row of books, the ladder (steeper), the tapestry, a cobweb and two trailing vines. Rails, ledges and freight touch nothing in the room: the test `train` checks the way of the cars.
- Tests: `train` and `slip` in `dev/test15.gd`, `train` in `dev/pair.sh`. Pictures with `SHOT=shot52`: `run52 <time>`, `ride52 <time>`, `near52 <time>`, `both52 <time>` with visitors aboard, `tiny52 <time>` the view when tiny, `models52`.

## Tools

- `bash dev/np.sh train52.py place` writes the scene of the train (models: group `train`); pictures with `SHOT=shot52`, `bash dev/run.sh perf52` its cost (44 in `TECHNICAL.md`). `dev/words52.py` ran once
- Pictures with `SHOT=shot54`: `lost54` the hall of lost things, `cook54 <time>`, `stars54 <time>` and `build54 <time>` the open roof of Star Tincture (9 in `TECHNICAL.md`)
