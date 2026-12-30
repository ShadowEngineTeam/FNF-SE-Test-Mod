// The HScript half of the tests: the language, the engine's functions, then real key presses
import flixel.util.FlxAxes;
import haxe.ds.StringMap;
import Reflect;
import backend.ClientPrefs;
import flixel.input.keyboard.FlxKey;
using StringTools;
static var kept = 3;
public var pub = 4;
final fin = 9;
enum Col { Red; Rgb(r:Int, g:Int); }
class Animal { public var name:String; public static var made = 0; public function new(n) { name = n; made++; } public function talk() return name + '?'; public var len(get, never):Int; function get_len() return name.length; }
class Dog extends Animal { public function new(n) { super(n); } override public function talk() return super.talk() + '!'; }
class Spr extends FlxSprite { public var hits = 0; public function new(x, y) { super(x, y); makeGraphic(4, 4, 0xFFFFFFFF); } override function update(e) { super.update(e); hits++; } }
function ck(name, f, want) { try { SE.judge(name, true, f(), want); } catch (e:Dynamic) { SE.judge(name, false, 'threw ' + e, want); } }
function opt(a, ?b = 5) return a + b;
function rec(k) return k <= 1 ? 1 : k * rec(k - 1);
function checks()
{
	ck('arith', () -> (7 % 3) + (1 << 4) + (5 >> 1) + (6 & 3) + (4 | 1) + (5 ^ 1), 1 + 16 + 2 + 2 + 5 + 4);
	ck('unsigned shift', () -> -1 >>> 28, 15);
	ck('float div', () -> 7 / 2, 3.5);
	ck('precedence', () -> 2 + 3 * 4 - 1, 13);
	ck('incr', () -> { var a = 1; var b = a++ + ++a; return b * 10 + a; }, 43);
	ck('compound', () -> { var a = 5; a += 2; a *= 3; a -= 1; a = Std.int(a / 4); return a; }, 5);
	ck('ternary', () -> true ? 'y' : 'n', 'y');
	ck('null coalesce', () -> { var a = null; return a ?? 3; }, 3);
	ck('null coalesce assign', () -> { var a = null; a ??= 6; return a; }, 6);
	ck('safe nav', () -> { var a = null; return a?.b; }, null);
	ck('for range', () -> { var s = 0; for (i in 0...5) s += i; return s; }, 10);
	ck('array comp', () -> [for (i in 0...6) if (i % 2 == 0) i * i], [0, 4, 16]);
	ck('map comp', () -> { var m = [for (i in 0...3) i => i * 2]; return m.get(2); }, 4);
	ck('map literal', () -> { var m = ['a' => 1, 'b' => 2]; var s = 0; for (k => v in m) s += v; return s; }, 3);
	ck('StringMap', () -> { var m = new StringMap(); m.set('q', 1); return m.exists('q'); }, true);
	ck('while/break/continue', () -> { var i = 0; var s = 0; while (true) { i++; if (i == 2) continue; if (i > 4) break; s += i; } return s; }, 8);
	ck('do while', () -> { var i = 0; do i++ while (i < 3); return i; }, 3);
	ck('switch', () -> switch (5) { case 1 | 5: 'a'; default: 'b'; }, 'a');
	ck('switch string', () -> switch ('x') { case 'x': 1; case _: 2; }, 1);
	ck('switch guard', () -> switch (7) { case v if (v > 5): 'big'; default: 'small'; }, 'big');
	ck('enum', () -> switch (Rgb(1, 2)) { case Red: 0; case Rgb(r, g): r + g; }, 3);
	ck('string interp', () -> { var a = 2; return '$a ${a * 2}'; }, '2 4');
	ck('using', () -> 'a-b'.replace('-', '+').startsWith('a+'), true);
	ck('regex', () -> { var r = ~/([0-9]+)/; r.match('ab12c'); return r.matched(1); }, '12');
	ck('closure', () -> { var c = 0; var f = () -> ++c; f(); f(); return c; }, 2);
	ck('loop closures', () -> { var f = [for (i in 0...3) () -> i]; return f[0]() + f[1]() * 10 + f[2]() * 100; }, 210);
	ck('optional arg', () -> opt(1) + opt(1, 1), 8);
	ck('recursion', () -> rec(6), 720);
	ck('try catch', () -> { try { throw 'x'; } catch (e:String) { return 's' + e; } return 0; }, 'sx');
	ck('try catch dynamic', () -> { var r = 0; try { throw 5; } catch (e:Dynamic) { r = e; } return r; }, 5);
	ck('anon struct', () -> { var o = {a: 1, b: {c: 2}}; o.b.c += 5; return o.a + o.b.c; }, 8);
	ck('array ops', () -> { var a = [3, 1, 2]; a.sort((x, y) -> x - y); a.push(4); a.remove(1); return a.indexOf(4) + a.length * 10; }, 32);
	ck('array 2d', () -> { var a = [[1, 2], [3, 4]]; a[1][0] = 9; return a[1][0] + a[0][1]; }, 11);
	ck('class', () -> new Animal('cat').talk(), 'cat?');
	ck('class inherit + super', () -> new Dog('rex').talk(), 'rex?!');
	ck('class getter', () -> new Animal('abc').len, 3);
	ck('class static', () -> Animal.made > 0, true);
	ck('class extends FlxSprite', () -> { var s = new Spr(3, 4); s.update(0.1); s.update(0.1); var r = s.x + s.y + s.hits + s.width; s.destroy(); return r; }, 13);
	ck('is', () -> new FlxSprite() is FlxSprite, true);
	ck('static var', () -> { kept += 1; return kept; }, 4);
	ck('public var', () -> pub, 4);
	ck('final', () -> fin, 9);
	ck('import', () -> FlxAxes != null, true);
	ck('game', () -> game.dad != null && game.boyfriend.x == boyfriend.x, true);
	ck('state field set', () -> { defaultCamZoom = 0.95; var r = game.defaultCamZoom; return r; }, 0.95);
	ck('FlxColor', () -> FlxColor.fromRGB(255, 0, 0), -65536);
	ck('FlxG', () -> FlxG.width > 0, true);
	ck('add/remove', () -> { var s = new FlxSprite(); add(s); var i = game.members.indexOf(s) >= 0; remove(s, true); s.destroy(); return i; }, true);
	ck('Math/Std', () -> Math.round(2.6) + Std.int(3.9) + Std.parseInt('12'), 18);
	ck('callOnLuas', () -> game.callOnLuas('nothing', [1]) == Function_Continue, true);
	ck('error reported', () -> { var r = 'no'; try { var z = null; z.a.b(); } catch (e:Dynamic) { r = 'yes'; } return r; }, 'yes');
	ck('error says where', () -> { var e = ''; try { null_fn(); } catch (x:Dynamic) { e = Std.string(x); } return e != ''; }, true);
	ck('setVar/getVar/removeVar', () -> { setVar('hv', 3); var a = getVar('hv'); removeVar('hv'); return [a, getVar('hv')]; }, [3, null]);
	ck('mod settings', () -> { setModSetting('seSetting', 'changed'); var a = getModSetting('seSetting'); setModSetting('seSetting', 'default'); return [a, getModSetting('seSetting')]; }, ['changed', 'default']);
	ck('keyboard, nothing pressed', () -> [keyboardJustPressed('F9'), keyboardPressed('F9'), keyboardReleased('F9')], [false, false, false]);
	ck('gamepad, nothing pressed', () -> [anyGamepadJustPressed('A'), anyGamepadPressed('A'), anyGamepadReleased('A'), gamepadJustPressed(0, 'A'), gamepadPressed(0, 'A'), gamepadReleased(0, 'A'), gamepadAnalogX(0), gamepadAnalogY(0)], [false, false, false, false, false, false, 0, 0]);
	ck('keys, nothing pressed', () -> [keyJustPressed('reset'), keyPressed('reset'), keyReleased('reset')], [false, false, false]);
	ck('addHaxeLibrary', () -> { addHaxeLibrary('FlxSort', 'flixel.util'); return FlxSort != null; }, true);
	ck('insert', () -> { var s = new FlxSprite(); insert(2, s); var i = game.members.indexOf(s); remove(s, true); s.destroy(); return i; }, 2);
	for (behind in [[addBehindGF, 'gfGroup'], [addBehindDad, 'dadGroup'], [addBehindBF, 'boyfriendGroup']])
		ck('addBehind ' + behind[1], () -> { var s = new FlxSprite(); behind[0](s); var i = game.members.indexOf(s) + 1 == game.members.indexOf(Reflect.getProperty(game, behind[1])); remove(s, true); s.destroy(); return i; }, true);
	ck('createGlobalCallback', () -> { createGlobalCallback('seFromHx', (a) -> a * 2); return game.callOnLuas('seCall', [21]); }, 42);
	ck('debugPrint', () -> { debugPrint('SE Tests: HScript'); return true; }, true);
	ck('buildTarget, controls, this', () -> buildTarget != null && controls != null && this != null, true);
	ck('Function_ constants', () -> [Function_Stop, Function_StopLua, Function_StopHScript, Function_StopAll].indexOf(Function_Continue), -1);
}

// Keys are really pressed from here on: notes, misses, ghost taps, the pause menu
var steps = [];
var at = 0.0;
var clock = 0.0;
function after(seconds, f) { at += seconds; steps.push([at, f]); }
var alive = false; // Keeps the player alive while notes are missed on purpose
var ghost = true;

function playing() {
	at = clock;
	alive = true;
	ghost = ClientPrefs.data.ghostTapping;
	after(0.1, () -> game.cpuControlled = false);
	var lanes = [for (k in ['note_left', 'note_down', 'note_up', 'note_right']) FlxKey.toStringMap.get(ClientPrefs.keyBinds.get(k)[0])];
	for (tapping in [true, false]) {
		after(0.1, () -> ClientPrefs.data.ghostTapping = tapping);
		for (i in 0...24) after(0.12, () -> SE.press(lanes[i % 4]));
	}
	after(0.3, () -> SE.press('F9'));
	after(0.03, () -> ck('a pressed key', () -> keyboardPressed('F9'), true));
	after(4, () -> { ClientPrefs.data.ghostTapping = ghost; SE.press('ENTER'); });
	after(0.1, () -> ck('botplay before does not raise the accuracy', () -> game.totalPlayed > 0 && game.totalNotesHit <= game.totalPlayed, true));
	after(0.9, () -> { ck('the pause menu opens', () -> game.paused, true); SE.press('DOWN'); });
	after(0.5, () -> SE.press('UP'));
	after(0.5, () -> SE.press('ENTER'));
	after(1.5, () -> { ck('and closes', () -> game.paused, false); alive = false; game.callOnLuas('seRestart'); });
}

function talking() {
	for (i in 0...12) after(0.7, () -> if (game.psychDialogue != null) SE.press('ENTER')); // The first ones skip the typing
	after(3, () -> ck('a conversation starts', () -> game.startDialogue('conversation'), true));
	for (i in 0...6) after(1.2, () -> if (game.dialogueBox != null) SE.press('ENTER'));
	after(3, () -> { ck('and ends', () -> game.dialogueBox == null, true); game.callOnLuas('seExit'); });
}

var phase = '';
function onSongStart() if (SE.run().phase == 'start') game.cpuControlled = true;
function onUpdate(elapsed) {
	if (SE.run().phase != phase) {
		phase = SE.run().phase;
		if (phase == 'hscript') { checks(); playing(); }
	}
	if (alive) game.health = 2;
}
// Not in onUpdate, as that stops while the game is paused
function tick() {
	clock += FlxG.elapsed;
	while (steps.length > 0 && clock >= steps[0][0]) steps.shift()[1]();
}
FlxG.signals.postUpdate.add(tick);
function onDestroy() FlxG.signals.postUpdate.remove(tick);
function seTalk() { at = clock; talking(); }
