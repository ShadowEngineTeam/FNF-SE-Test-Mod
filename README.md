# SE Test Mod

Tests every Lua and HScript function and callback of Shadow Engine.

1. Put this folder in `mods/` and turn it on in the Mods menu.
2. Play **SE Tests** in Freeplay and don't touch anything. It takes about 7 minutes: it plays, dies, restarts and walks through the menus by itself. The window moves and resizes once, that is a test too.
3. The results show on screen and are saved to `mods/se-tests-results.txt`.

## Pictures

The mod also looks at the game: it takes a picture of the main menu, of the song and of some scenes, and compares them with the approved ones in `pictures/`. A picture that does not look the same is a failed test, and is saved to `mods/se-tests-pictures/`.

Look at it. If the game is right, for example because you changed how it looks on purpose, move it to `pictures/`. If not, it is a bug.

The window has to be 16:9. Phones are left out, as they have buttons on the screen.

- `data/se-tests/tests.lua`: the Lua tests. Add one with `T(name, function, wanted result)`, or `W(...)` for things that take time.
- `data/se-tests/tests.hx`: the HScript tests, and the key presses.
- `data/se-tests/scenes.hx`: what the pictures are taken of, with `scenes` in `tests.lua`.
- `se_states/libs.hx`: every library class a script can reach (flixel, flixel-addons, flixel-animate, OpenFL, lime, hxffmpeg, funkin.vis, SScript), used the way a mod would. `data/se-tests/types.txt` is the list of types that must stay importable.
- `data/global/sepictures.hx`: takes and compares them.
- `data/global.hx`: checks that a single global script gets everything too.
- `data/global/se.hx`: keeps the results and walks through the menus. The list of callbacks is here.

An engine function no test calls is listed as NEVER CALLED, so new ones can't be forgotten.

## CPPIA

`cppia/source` has the same library tests in compiled Haxe, and tests of the language itself. They run by themselves with the others once they are built, for the exact version of the engine they run on:

```bash
haxe --cwd cppia --class-path source <stubs.hxml> Main -debug --cppia ../<name of this folder>.cppia
```

Shadow Code writes `stubs.hxml` when it opens a mod from the engine (Master Editor Menu), and can build it too.
