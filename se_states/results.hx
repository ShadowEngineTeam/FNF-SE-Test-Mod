import backend.Funkin;
import backend.Paths;
import backend.io.File;
import states.FreeplayState;

function onCreatePost() {
	var r = SE.run();
	SE.judge('switchScriptedState', true, getVar('results lua'), true);
	var globals = [for (n in r.globals.keys()) n];
	globals.sort((a, b) -> a < b ? -1 : 1);
	SE.judge('data/global.hx', true, globals, ['beat true', 'section true', 'state switch', 'step true', 'update', 'update post', 'update while paused']);
	var never = r.engine.filter((n) -> !r.called.exists(n));
	var all = [for (n in (SE.HOOKS + ' ' + SE.LUA_ONLY).split(' ')) 'lua ' + n].concat([for (n in SE.HOOKS.split(' ')) 'hx ' + n]);
	var hooks = all.filter((n) -> !r.hooks.exists(n));
	var text = 'SE TESTS\n' + r.pass + ' passed, ' + r.fail.length + ' failed\nFunctions: ' + (r.engine.length - never.length) + ' of ' + r.engine.length + ' called'
		+ '\nCallbacks: ' + (all.length - hooks.length) + ' of ' + all.length + ' reached\nCPPIA: ' + (r.cppia == null ? 'not built, see the README' : r.cppia + ' tests') + '\nPictures: ' + r.same + ' of ' + r.pictures + ' look the same\n\n'
		+ (r.fail.length > 0 ? 'FAILED\n' + r.fail.join('\n') + '\n\n' : '') + (never.length > 0 ? 'NEVER CALLED\n' + never.join(', ') + '\n\n' : '')
		+ (hooks.length > 0 ? 'NEVER REACHED\n' + hooks.join(', ') + '\n\n' : '') + 'Touch only, not counted: ' + SE.TOUCH;
	try File.saveContent(Paths.mods('se-tests-results.txt'), text) catch (e) {}
	Sys.println(text);
	var label = new FlxText(20, 75, FlxG.width - 40, text + '\n\nENTER or tap: back to Freeplay', 14);
	label.setFormat(Paths.font('vcr.ttf'), 14, r.fail.length > 0 ? 0xFFFF8080 : 0xFF80FF80);
	add(label);
}

function onUpdate(elapsed) if (FlxG.keys.justPressed.ENTER || FlxG.mouse.justPressed) Funkin.switchState(FreeplayState);
