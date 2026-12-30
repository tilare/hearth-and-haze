# 26. Opening

`ui/opening.gd` in `ui/opening.tscn`: the valley and the title, then any key glides the camera backwards through the arch into the wizard's eyes (6 s; a second key skips it). It has its own camera and disables the `Player` node meanwhile; the room carries on.

- It plays only when `main.tscn` is the running scene. Scripts that add the scene themselves (all tests and shots) never see it, unless they call `begin()`.
- The path (`PATH`) passes between raven perch and telescope; keep it free. The last point is wherever the player starts.
- The title gathers from and dissolves into smoke with `ui/opening.gdshader`. The notes are the first four of the Song of the Unfinished Nap: a hint.
- First launch (`Progress` key `opening`): its own line, and the basic keys as a hint afterwards.
