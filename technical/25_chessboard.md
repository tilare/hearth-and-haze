# 25. Chessboard

`props/chessboard.gd` in `props/chessboard.tscn` at (-2.33, 0, -2.33), by the window seat, with a cushion on either side to sit on (seats `chess_white` and `chess_black`; the cushion gives way, and only one side can be taken at a time by the same wizard).

**Alone** it is decoration with a remark: the last position of the Immortal Game (Anderssen against Kieseritzky, 1851). **In company** it can be played, by request of the user, and only then:

- As soon as both cushions are taken, the host asks for `begin` and the pieces float to where they start. White is whoever sits on White's cushion. If somebody gets up, the match only waits, and anybody may take the free side. Moves need both seated.
- **It is never saved.** It lasts until the host is alone (`_on_party_changed()`), then the Immortal Game returns, as decided by the user. A finished match stays on the board until somebody gets up and both are seated again.
- **Rules:** `props/chess/chess_game.gd` (`ChessGame`) knows all of them and nothing of the board: castling, en passant, promotion, mate, and the automatic draws (stalemate, too little material, three times the same position, fifty moves). No draw by agreement, no clock, no score. A move is one number (`move_of()`). Test: `chessrules` counts positions against the known numbers.
- **Shared** (41): `begin` (host only), `move` with the number of moves so far, so none counts twice, and `give_up`. `may()` on the host checks who holds which cushion (`SharedRoom.holder_of()`). Whoever comes late gets the list of moves and plays them through at once (`take_state()`).
- **Use:** E on the board leans in, from the cushion or, to watch, from anywhere beside it. The one `LeanIn` is put in its place just before (`_refuse()`). The mouse moves a square of light, a click lifts, another sets down; a pawn that arrives waits for the wheel and a click. Holding the click on one's own king for `GIVE_UP_SECONDS` gives up (ring around the key in the hint: `LeanIn.ringed`), also while the other one is away, and the king lies down.
- **Light on the squares:** `props/chess/board_light.gdshader` on one quad (`%Light`): pointer and possible squares (only one's own), the last move in amber, a king in check.
- **Pieces** are found by their names (`WhiteRook2` begins on h1); the meta `square` says where each stands, "" when taken. The taken ones stand in two trays on the sides (`TRAY`; model `chess_tray` in `dev/props36/make_chess.py`, group `chess`), which are level with the table so that no robe comes through them. Only `Bump.rest_at()` may turn a piece, or the next bump turns it back.
- **Table and pieces** are models of `dev/props36/make_chessmen.py` (group `chessmen`): one table, twelve pieces for 32 nodes. The heights are those of the old pieces and the top of the board stays at .292, since light, trays and hands rely on them. White's king bears a sun, Black's a crescent.
- **Characters** comment (moments `chess_*`, see `codex/codex.gd`). `LeanIn.hears` lets them speak to whoever leans in: the line takes the place of the text for a moment (`Hud._overhear()`). State `chess`.
- Sounds: job `chess` in `dev/audio.js`. Tests: `chess` in `dev/pair.sh` (a whole match with a late watcher), `chessrules`, `board`, `chess` in `dev/test12.gd`. Pictures with `SHOT=shot71`: `old71 <time>`, `lean71 <time> [text size]`, `black71 <time>`, `two71 <time>`, `against71 <time>` with somebody opposite in every robe. `dev/chess71.py` and `dev/words71.py` ran once.

## Tools

- Chess (25 in `TECHNICAL.md`): `bash dev/pair.sh chess`, `bash dev/some.sh test15 chessrules`, models `bash dev/made36.sh chess chessmen`, pictures with `SHOT=shot71`
