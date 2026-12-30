// What the pictures are taken of, on the last visit of the song. Everything stands still meanwhile
import backend.ClientPrefs;
import backend.Conductor;
import objects.Alphabet;
import objects.Character;
import objects.HealthIcon;
import objects.NoteSplash;

var frozen = false;
var next = 0;
var begin = 0;

function song() {
	for (c in [dad, boyfriend]) c.playAnim('idle', true);
	gf.playAnim('danceLeft', true);
	game.camFollow.setPosition(640, 400);
	FlxG.camera.follow(null);
	FlxG.camera.focusOn(game.camFollow.getPosition());
	FlxG.camera.zoom = 0.9;
	game.camHUD.zoom = 1;
	for (o in [game.timeBar, game.timeTxt]) { FlxTween.cancelTweensOf(o); o.alpha = 1; }
	game.iconP1.scale.set(1, 1);
	game.iconP2.scale.set(1, 1);
	for (s in game.strumLineNotes.members) { s.alpha = 1; s.playAnim('static'); }
	for (n in game.notes.members) if (n != null && n.strumTime < 600) n.visible = false;
}

function put(s) { s.cameras = [game.camOther]; add(s); return s; }
function lua(name) return () -> game.callOnLuas('seScene', [name]);

function characters() {
	var x = 20;
	for (c in [['dad', 'singLEFT'], ['bf', 'singUP'], ['pico-playable', 'singRIGHT'], ['bf', 'singDOWNmiss']]) {
		var who = put(new Character(0, 0, c[0]));
		who.playAnim(c[1], true);
		who.setGraphicSize(280);
		who.updateHitbox();
		who.setPosition(x, 60);
		x += 310;
	}
	x = 60;
	for (name in ['bf', 'dad', 'gf', 'pico', 'spooky', 'monster']) {
		var icon = put(new HealthIcon(name));
		icon.animation.curAnim.curFrame = 0;
		icon.setPosition(x, 540);
		x += 190;
	}
}

function words() {
	put(new Alphabet(40, 40, 'Bold: ABC xyz 123 !?', true));
	put(new FlxSprite(20, 165).makeGraphic(1240, 80, 0xFFFFFFFF));
	put(new Alphabet(40, 130, 'Thin: ABC xyz 123', false));
	game.callOnLuas('seScene', ['words']);
}

final SCENES = [['song', song], ['characters', characters], ['words', words], ['sprites', lua('sprites')], ['effects', lua('effects')]];

function step() {
	if (next >= SCENES.length) { frozen = false; SE.unfreeze(); if (SE.mine != null) ClientPrefs.data = SE.mine; game.callOnLuas('seResults'); return; }
	var scene = SCENES[next++];
	if (next > 1) for (m in game.members) if (m != null) m.visible = false;
	try scene[1]() catch (e) SE.run().fail.push('Scene ' + scene[0] + ': ' + e);
	SE.take(scene[0], step);
}

function sePictures() {
	frozen = true;
	Conductor.songPosition = 100;
	SE.freeze();
	begin = 3; // The notes and bars need a frame at that time
}
function tick() {
	if (!frozen) return;
	if (FlxG.sound.music != null && FlxG.sound.music.playing) FlxG.sound.music.pause();
	if (begin > 0 && --begin == 0) step();
}
function onUpdate(elapsed) if (frozen) Conductor.songPosition = 100;
FlxG.signals.postUpdate.add(tick);
function onDestroy() FlxG.signals.postUpdate.remove(tick);
