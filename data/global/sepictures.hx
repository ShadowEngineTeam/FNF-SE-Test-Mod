// Compares what is on screen with the approved pictures in pictures/. What does not look the same is saved to mods/se-tests-pictures/.
import Reflect;
import lime.graphics.Image;
import backend.Main;
import backend.Paths;
import backend.io.File;
import backend.io.FileSystem;

final WIDTH = 640;
final HEIGHT = 360;
// Graphics cards round and smooth edges a little differently, so these much smaller ones are compared
final SMALL = 4;
final COLOR = 32; // How far off a color may be, of 255
final PIXELS = 20; // How many may be further off, of 160x90

function half(image) image.resize(image.width >> 1, image.height >> 1);

function different(a, b) {
	var count = 0;
	for (y in 0...a.height) for (x in 0...a.width) {
		var p = a.getPixel(x, y), q = b.getPixel(x, y);
		for (channel in [24, 16, 8]) if (Math.abs((p >> channel & 0xFF) - (q >> channel & 0xFF)) > COLOR) { count++; break; } // They are RGBA
	}
	return count;
}

function small(image) {
	var s = image.clone();
	var by = SMALL;
	while (by > 1) { half(s); by = by >> 1; }
	return s;
}

function check(name, image) {
	var r = SE.run();
	r.pictures++;
	if (Math.abs(image.width / image.height - 16 / 9) > 0.01) { r.fail.push('Picture ' + name + ': the window is not 16:9'); return; }
	if (image.width != WIDTH * 2 || image.height != HEIGHT * 2) image.resize(WIDTH * 2, HEIGHT * 2);
	half(image);
	var approved = Paths.modFolders('pictures/' + name + '.png');
	var problem = 'has no approved picture';
	if (FileSystem.exists(approved)) {
		var count = different(small(image), small(Image.fromBytes(File.getBytes(approved))));
		Sys.println('SE picture ' + name + ': ' + count);
		if (count <= PIXELS) { r.pass++; r.same++; return; }
		problem = 'looks different (' + count + ')';
	}
	var folder = Paths.mods('se-tests-pictures');
	if (!FileSystem.exists(folder)) FileSystem.createDirectory(folder);
	File.saveBytes(folder + '/' + name + '.png', image.encode());
	r.fail.push('Picture ' + name + ': ' + problem + ', see ' + folder + '/' + name + '.png');
}

// Everything on its first frame, and standing still
function still(group) for (m in group.members) if (m != null) {
	if (Reflect.getProperty(m, 'members') != null) still(m);
	else if (Std.isOfType(m, FlxSprite) && m.animation.curAnim != null) m.animation.curAnim.curFrame = 0;
}

var waiting = null;
var frames = 0;
var mouse = false;
function freeze() { FlxG.timeScale = 0; if (FlxG.sound.music != null) FlxG.sound.music.pause(); }
function unfreeze() { FlxG.timeScale = 1; if (FlxG.sound.music != null) FlxG.sound.music.resume(); }

// Phones have buttons on the screen
function take(name, done) {
	if (FlxG.onMobile) { done(); return; }
	freeze();
	still(FlxG.state);
	mouse = FlxG.mouse.visible;
	FlxG.mouse.visible = Main.fpsVar.visible = false;
	waiting = [name, done];
	frames = 0;
}

function shot() {
	if (waiting == null || ++frames != 5) return;
	var name = waiting[0], done = waiting[1];
	FlxG.stage.window.readPixelsAsync((image) -> {
		waiting = null;
		FlxG.mouse.visible = mouse;
		Main.fpsVar.visible = backend.ClientPrefs.data.showFPS;
		try { if (image == null) SE.run().fail.push('Picture ' + name + ': the renderer gave none'); else check(name, image); }
		catch (e) SE.run().fail.push('Picture ' + name + ': ' + e);
		done();
	});
}
FlxG.signals.postUpdate.add(shot);
function onDestroy() FlxG.signals.postUpdate.remove(shot);

SE.take = take;
SE.freeze = freeze;
SE.unfreeze = unfreeze;
