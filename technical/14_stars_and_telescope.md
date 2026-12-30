# 14. Stars and telescope

- `stars/star_dome.gd` (`stars/star.gdshader`, `stars/star_line.gdshader`) holds the joinable stars and turns with `Climate.clock`; the painted sky follows through `star_frame`. Its radius must stay below the camera's far plane (1500 m), or whatever is straight ahead is cut away.
- `stars/star_chart.gd` knows the stars, the player's lines and the figures. A `stars/constellation_data.gd` in `stars/constellations/` is found when exactly its stars are joined, in any order. Places are in degrees around the pole; loose stars keep clear of figures by themselves.
- `props/telescope.gd` (`stars/eyepiece.gdshader`): `LeanIn` with an iris. Its eye starts 1.35 m ahead of the mount, past the railing. Things worth a remark are `stars/sight_data.gd` files in `stars/sights/`; they send `sight:<id>`, and smaller sights win. The places of `dragon` and `witch` are set every frame by whoever flies (35).
