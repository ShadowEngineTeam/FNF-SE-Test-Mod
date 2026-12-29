# SE Test Mod

Tests every Lua and HScript function and callback of Shadow Engine.

1. Put this folder in `mods/` and turn it on in the Mods menu.
2. Play **SE Tests** in Freeplay and don't touch anything. It takes about 6 minutes: it plays, dies, restarts and walks through the menus by itself. The window moves and resizes once, that is a test too.
3. The results show on screen and are saved to `mods/se-tests-results.txt`.

- `data/se-tests/tests.lua`: the Lua tests. Add one with `T(name, function, wanted result)`, or `W(...)` for things that take time.
- `data/se-tests/tests.hx`: the HScript tests, and the key presses.
- `data/global/se.hx`: keeps the results and walks through the menus. The list of callbacks is here.

An engine function no test calls is listed as NEVER CALLED, so new ones can't be forgotten.
