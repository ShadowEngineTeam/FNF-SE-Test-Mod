// Every library class a script can reach, used the way a mod would. Runs on its own before the results
import animate.FlxAnimate;
import animate.FlxAnimateFrames;
import flixel.FlxBasic;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxStrip;
import flixel.FlxSubState;
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxExtendedMouseSprite;
import flixel.addons.display.FlxGridOverlay;
import flixel.addons.display.FlxNestedSprite;
import flixel.addons.display.FlxPieDial;
import flixel.addons.display.FlxRadialGauge;
import flixel.addons.display.FlxRadialGauge.FlxRadialGaugeShape;
import flixel.addons.display.FlxRuntimeShader;
import flixel.addons.display.FlxShaderMaskCamera;
import flixel.addons.display.FlxSliceSprite;
import flixel.addons.display.FlxSpriteAniRot;
import flixel.addons.display.FlxStarField.FlxStarField2D;
import flixel.addons.display.FlxStarField.FlxStarField3D;
import flixel.addons.display.FlxTiledSprite;
import flixel.addons.display.FlxZoomCamera;
import flixel.addons.display.shapes.FlxShapeArrow;
import flixel.addons.display.shapes.FlxShapeBox;
import flixel.addons.display.shapes.FlxShapeCircle;
import flixel.addons.display.shapes.FlxShapeCross;
import flixel.addons.display.shapes.FlxShapeDonut;
import flixel.addons.display.shapes.FlxShapeGrid;
import flixel.addons.display.shapes.FlxShapeLightning;
import flixel.addons.display.shapes.FlxShapeLine;
import flixel.addons.effects.FlxClothSprite;
import flixel.addons.effects.FlxSkewedSprite;
import flixel.addons.effects.FlxTrail;
import flixel.addons.effects.FlxTrailArea;
import flixel.addons.effects.chainable.FlxEffectSprite;
import flixel.addons.effects.chainable.FlxGlitchEffect;
import flixel.addons.effects.chainable.FlxOutlineEffect;
import flixel.addons.effects.chainable.FlxRainbowEffect;
import flixel.addons.effects.chainable.FlxShakeEffect;
import flixel.addons.effects.chainable.FlxTrailEffect;
import flixel.addons.effects.chainable.FlxWaveEffect;
import flixel.addons.plugin.FlxScrollingText;
import flixel.addons.plugin.control.FlxControl;
import flixel.addons.text.FlxTextField;
import flixel.addons.text.FlxTypeText;
import flixel.addons.tile.FlxCaveGenerator;
import flixel.addons.tile.FlxTileSpecial;
import flixel.addons.tile.FlxTilemapExt;
import flixel.addons.transition.FlxTransitionSprite;
import flixel.addons.transition.FlxTransitionableState;
import flixel.addons.util.FlxAsyncLoop;
import flixel.addons.util.FlxFSM;
import flixel.addons.util.FlxSimplex;
import flixel.addons.util.PNGEncoder;
import flixel.addons.weapon.FlxBullet;
import flixel.effects.FlxFlicker;
import flixel.effects.particles.FlxEmitter;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.graphics.frames.FlxFilterFrames;
import flixel.graphics.frames.FlxImageFrame;
import flixel.graphics.frames.FlxTileFrames;
import flixel.group.FlxContainer;
import flixel.group.FlxGroup;
import flixel.group.FlxSpriteGroup;
import flixel.input.FlxKeyManager;
import flixel.input.actions.FlxAction.FlxActionDigital;
import flixel.util.FlxTimer.FlxTimerManager;
import flixel.input.actions.FlxActionManager;
import flixel.math.FlxAngle;
import flixel.math.FlxMath;
import flixel.math.FlxMatrix;
import flixel.math.FlxPoint;
import flixel.math.FlxRandom;
import flixel.math.FlxRect;
import flixel.math.FlxVelocity;
import flixel.path.FlxPath;
import flixel.sound.FlxSound;
import flixel.system.FlxQuadTree;
import flixel.system.scaleModes.FillScaleMode;
import flixel.system.scaleModes.FixedScaleMode;
import flixel.system.scaleModes.RatioScaleMode;
import flixel.text.FlxBitmapFont;
import flixel.text.FlxBitmapText;
import flixel.text.FlxInputText;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.text.FlxText;
import flixel.tile.FlxTilemap;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.ui.FlxAnalog;
import flixel.ui.FlxBar.FlxBarFillDirection;
import flixel.ui.FlxBar;
import flixel.ui.FlxBitmapTextButton;
import flixel.ui.FlxButton;
import flixel.ui.FlxSpriteButton;
import flixel.ui.FlxVirtualPad;
import flixel.util.FlxArrayUtil;
import flixel.util.FlxAxes;
import flixel.util.FlxBitmapDataUtil;
import flixel.util.FlxCollision;
import flixel.util.FlxColor;
import flixel.util.FlxDestroyUtil;
import flixel.util.FlxGradient;
import flixel.util.FlxPool;
import flixel.util.FlxSave;
import flixel.util.FlxSignal;
import flixel.util.FlxSort;
import flixel.util.FlxSpriteUtil;
import flixel.util.FlxStringUtil;
import flixel.util.FlxTimer;
import funkin.vis.dsp.FFT;
import haxe.io.Bytes;
import haxe.io.BytesInput;
import haxe.io.BytesOutput;
import hscript.SScript;
import hxffmpeg.flixel.FlxVideoSprite;
import hxffmpeg.openfl.Location;
import lime.app.Application;
import lime.app.Future;
import lime.app.Promise;
import lime.graphics.Image;
import lime.math.ARGB;
import lime.math.Matrix3;
import lime.math.Matrix4;
import lime.math.RGBA;
import lime.math.Vector2;
import lime.math.Vector4;
import lime.media.AudioBuffer;
import lime.media.AudioManager;
import lime.media.AudioSource;
import lime.system.ThreadPool;
import lime.system.WorkOutput;
import lime.ui.KeyCode;
import lime.utils.ArrayBuffer;
import lime.utils.Assets;
import lime.utils.DataView;
import lime.utils.Float32Array;
import lime.utils.Int32Array;
import lime.utils.Log;
import lime.utils.ObjectPool;
import lime.utils.UInt8Array;
import openfl.Lib;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.display.BlendMode;
import openfl.display.GradientType;
import openfl.display.GraphicsPath;
import openfl.display.JPEGEncoderOptions;
import openfl.display.Loader;
import openfl.display.MovieClip;
import openfl.display.PNGEncoderOptions;
import openfl.display.Shape;
import openfl.display.SimpleButton;
import openfl.display.Sprite;
import openfl.display.Tile;
import openfl.display.Tilemap;
import openfl.display.Tileset;
import openfl.errors.RangeError;
import openfl.events.Event;
import openfl.events.EventDispatcher;
import openfl.events.KeyboardEvent;
import openfl.events.MouseEvent;
import openfl.events.TimerEvent;
import openfl.filters.BevelFilter;
import openfl.filters.BlurFilter;
import openfl.filters.ColorMatrixFilter;
import openfl.filters.ConvolutionFilter;
import openfl.filters.DisplacementMapFilter;
import openfl.filters.DropShadowFilter;
import openfl.filters.GlowFilter;
import openfl.filters.ShaderFilter;
import openfl.geom.ColorTransform;
import openfl.geom.Matrix3D;
import openfl.geom.Matrix;
import openfl.geom.Orientation3D;
import openfl.geom.PerspectiveProjection;
import openfl.geom.Point;
import openfl.geom.Rectangle;
import openfl.geom.Transform;
import openfl.geom.Vector3D;
import openfl.media.Sound;
import openfl.media.SoundTransform;
import openfl.net.SharedObject;
import openfl.net.URLLoader;
import openfl.net.URLRequest;
import openfl.net.URLVariables;
import openfl.system.Capabilities;
import openfl.text.Font;
import openfl.text.StyleSheet;
import openfl.text.TextField;
import openfl.text.TextFieldType;
import openfl.text.TextFormat;
import openfl.ui.Keyboard;
import openfl.ui.Mouse;
import openfl.utils.ByteArray;
import openfl.utils.Dictionary;
import openfl.utils.Timer;
import lime.system.System as LimeSystem;
import openfl.system.System;
import flixel.addons.weapon.FlxWeapon;
import flixel.addons.ui.FlxSlider;
import flixel.addons.ui.FlxButtonPlus;
import flixel.addons.ui.FlxClickArea;
import flixel.addons.editors.tiled.TiledMap;
import openfl.desktop.Clipboard;
import openfl.desktop.ClipboardFormats;
import openfl.globalization.DateTimeFormatter;
import openfl.filesystem.FileStream;
import lime.ui.GamepadButton;
import lime.ui.ScanCode;
import lime.utils.AssetType;
import backend.io.File;
import objects.HealthIcon;
import backend.Paths;
import backend.Funkin;
import psychlua.ScriptedState;

class Counter extends FlxBasic { public var n = 0; public function new() { super(); } override function update(e) { super.update(e); n++; } }
class Box extends Sprite { public function new() { super(); addChild(new Shape()); } }
class Clip extends FlxVideoSprite { public var n = 0; public function new() { super(); } override function update(e) { super.update(e); n++; } }
class Sky extends FlxBackdrop { public var ran = [0, 0, 0]; public function new(g) { super(g); } override function update(e) { super.update(e); ran[0]++; } override function draw() { super.draw(); ran[1]++; } override function kill() { super.kill(); ran[2]++; } }
class Quiet extends HealthIcon { public var ran = 0; public function new() { super('bf'); } override function hurt(n) { ran += n; } }
class Menu extends FlxSubState { public var n = 3; public function new() { super(); } }

function pic() return new BitmapData(64, 64, true, 0xFF8040C0); // A new one each time, as flixel frees it with its last sprite
final ATLAS = Paths.getPath('images/characters/abot/systemEyes');
final line = {thickness: 2.0, color: 0xFFFFFFFF};

function put(o, ?also) { add(o); return () -> { remove(o, true); o.destroy(); if (also != null) also(); }; }
function show(o, ?also) { FlxG.stage.addChild(o); return () -> { FlxG.stage.removeChild(o); if (also != null) also(); }; }
function box() return new FlxSprite(20, 20).makeGraphic(24, 24, 0xFF336699, true);
function shape(w, h) { final s = new Sprite(); s.graphics.beginFill(0xFF0000); s.graphics.drawRoundRect(0, 0, w, h, 9, 9); s.graphics.endFill(); s.graphics.lineStyle(2, 0xFFFFFF); s.graphics.curveTo(20, 20, 40, 5); return s; }
function text(t) { final f = new TextField(); f.width = 200; f.text = t; return f; }
function wav() {
	final o = new BytesOutput(); final n = 4410;
	o.writeString('RIFF'); o.writeInt32(36 + n * 2); o.writeString('WAVEfmt '); o.writeInt32(16); o.writeUInt16(1); o.writeUInt16(1); o.writeInt32(44100); o.writeInt32(88200); o.writeUInt16(2); o.writeUInt16(16); o.writeString('data'); o.writeInt32(n * 2);
	for (i in 0...n) o.writeInt16(Std.int(Math.sin(i / 9) * 9000));
	return o.getBytes();
}
function eq(name, f, want) { try { SE.judge('libs: ' + name, true, f(), want); } catch (e:Dynamic) { SE.judge('libs: ' + name, false, 'threw ' + e, want); } }

// [name, makes it and gives back what removes it]. Each one stays for a few frames, so it is drawn too
final SHOWN = [
	['openfl: shape', i -> show(shape(40 + i, 30))],
	['openfl: gradient + bitmap fill', _ -> { final s = new Sprite(); final b = new BitmapData(16, 16, true, 0xFF00FF00); s.graphics.beginGradientFill(GradientType.LINEAR, [0xFF0000, 0x0000FF], [1, 1], [0, 255]); s.graphics.drawRect(0, 0, 50, 50); s.graphics.beginBitmapFill(b); s.graphics.drawRect(50, 0, 50, 50); return show(s, () -> b.dispose()); }],
	['openfl: bitmap', _ -> { final b = new BitmapData(64, 64, true, 0xFF00FF00); return show(new Bitmap(b), () -> b.dispose()); }],
	['openfl: bitmap not disposed', _ -> show(new Bitmap(new BitmapData(64, 64, true, 0xFF00FF00)))],
	['openfl: bitmap draw', _ -> { final b = new BitmapData(64, 64, true, 0); b.draw(shape(30, 30)); b.draw(text('hi')); return show(new Bitmap(b), () -> b.dispose()); }],
	['openfl: bitmap ops', _ -> { final b = new BitmapData(64, 64, true, 0xFF112233), c = b.clone(); b.fillRect(new Rectangle(1, 1, 20, 20), 0xFFFFFFFF); b.copyPixels(c, c.rect, new Point(5, 5)); b.colorTransform(b.rect, new ColorTransform(.5)); b.applyFilter(c, c.rect, new Point(), new BlurFilter(4, 4)); b.threshold(c, c.rect, new Point(), '>', 0xFF000000, 0); b.scroll(3, 3); b.getPixel32(3, 3); b.setPixel32(1, 1, 0xFFFF0000); return show(new Bitmap(b), () -> { b.dispose(); c.dispose(); }); }],
	['openfl: filters', _ -> { final s = shape(50, 50); s.filters = [new BlurFilter(6, 6), new GlowFilter(0xFF00FF, 1, 8, 8), new DropShadowFilter()]; return show(s); }],
	['openfl: cacheAsBitmap', _ -> { final s = shape(50, 50); s.cacheAsBitmap = true; return show(s); }],
	['openfl: mask + scrollRect', _ -> { final s = shape(50, 50), m = shape(20, 20); s.addChild(m); s.mask = m; s.scrollRect = new Rectangle(0, 0, 40, 40); return show(s); }],
	['openfl: blend', _ -> { final s = shape(50, 50); s.blendMode = BlendMode.MULTIPLY; return show(s); }],
	['openfl: text', i -> show(text('Text number ' + i))],
	['openfl: text html', i -> { final t = text(''); t.multiline = t.wordWrap = true; t.htmlText = '<b>bold $i</b> <font color="#FF0000">red</font><br>line'; return show(t); }],
	['openfl: input text', _ -> { final t = text('a'); t.type = TextFieldType.INPUT; final u = show(t); FlxG.stage.focus = t; t.replaceText(0, 1, 'hello'); return () -> { FlxG.stage.focus = null; u(); }; }],
	['openfl: tilemap', _ -> { final b = new BitmapData(16, 16, true, 0xFF00FF00); final t = new Tilemap(100, 100, new Tileset(b, [b.rect])); for (i in 0...20) t.addTile(new Tile(0, i * 4, i * 4)); return show(t, () -> b.dispose()); }],
	['openfl: shader', _ -> { final s = shape(50, 50); final sh = new FlxRuntimeShader('#pragma header\nvoid main() { gl_FragColor = flixel_texture2D(bitmap, openfl_TextureCoordv).bgra; }'); s.filters = [new ShaderFilter(sh)]; return show(s); }],
	['flixel: sprite', _ -> put(box())],
	['flixel: sprite from bitmap', _ -> put(new FlxSprite().loadGraphic(new BitmapData(20, 20, true, 0xFFFFFF00)))],
	['flixel: sprite animated', _ -> { final s = new FlxSprite().loadGraphic(pic(), true, 16, 16); s.animation.add('a', [0, 1, 2, 3], 30); s.animation.play('a'); return put(s); }],
	['flixel: text', i -> put(new FlxText(10, 10, 200, 'Hello ' + i, 16))],
	['flixel: text changing', i -> { final t = new FlxText(10, 10, 0, 'Hello', 16); t.setBorderStyle(FlxTextBorderStyle.OUTLINE, 0xFFFF0000, 2); t.text = 'Hi ' + i; t.size = 10 + i % 5; return put(t); }],
	['flixel: input text', _ -> put(new FlxInputText(10, 10, 100, 'x'))],
	['flixel: group + sprite group', _ -> { final g = new FlxSpriteGroup(); for (i in 0...5) g.add(box()); return put(g); }],
	['flixel: group and state', _ -> { final g = new FlxGroup(), c = new FlxContainer(), a = box(), b = box(); g.add(a); c.add(b); final u = put(a), v = put(b); if (g.members[0] != a) throw 'taken out of the group'; if (c.members.contains(b)) throw 'still in the container'; g.remove(a, true); return () -> { u(); v(); g.destroy(); c.destroy(); }; }],
	['flixel: tween + timer', _ -> { final s = box(); FlxTween.tween(s, {x: 100, alpha: 0}, 9); FlxTween.color(s, 9, 0xFFFFFFFF, 0xFF000000); final t = new FlxTimer().start(9); return put(s, () -> { FlxTween.cancelTweensOf(s); t.cancel(); t.destroy(); }); }],
	['flixel: flicker', _ -> { final s = box(); FlxFlicker.flicker(s, 9); return put(s, () -> FlxFlicker.stopFlickering(s)); }],
	['flixel: camera', _ -> { final c = new FlxCamera(0, 0, 100, 100); FlxG.cameras.add(c, false); final s = box(); s.cameras = [c]; final u = put(s); return () -> { u(); FlxG.cameras.remove(c); }; }],
	['flixel: camera filters', _ -> { final c = new FlxCamera(0, 0, 100, 100); FlxG.cameras.add(c, false); c.filters = [new BlurFilter()]; c.flash(); c.shake(); final s = box(); s.cameras = [c]; final u = put(s); return () -> { u(); FlxG.cameras.remove(c); }; }],
	['flixel: sprite shader', _ -> { final s = box(); s.shader = new FlxRuntimeShader('#pragma header\nvoid main() { gl_FragColor = flixel_texture2D(bitmap, openfl_TextureCoordv).gbra; }'); return put(s); }],
	['flixel: blend sprite', _ -> { final s = box(); s.blend = BlendMode.OVERLAY; return put(s); }],
	['flixel: strip', _ -> { final s = new FlxStrip(); s.makeGraphic(8, 8, 0xFFFFFFFF, true); s.vertices.push(0); s.vertices.push(0); s.vertices.push(50); s.vertices.push(0); s.vertices.push(0); s.vertices.push(50); for (u in [0., 0, 1, 0, 0, 1]) s.uvtData.push(u); for (n in 0...3) s.indices.push(n); return put(s); }],
	['flixel: bar + button', _ -> { final b = new FlxBar(0, 0, FlxBarFillDirection.LEFT_TO_RIGHT, 60, 8); b.createGradientBar([0xFF000000], [0xFFFF0000, 0xFF00FF00]); final k = new FlxButton(0, 50, 'ok', () -> {}); final u = put(b), v = put(k); return () -> { u(); v(); }; }],
	['flixel: emitter', _ -> { final e = new FlxEmitter(100, 100, 30); e.makeParticles(3, 3, 0xFFFFFFFF, 30); e.start(false, 0.01); return put(e); }],
	['flixel: tilemap', _ -> { final t = new FlxTilemap(); t.loadMapFrom2DArray([for (y in 0...8) [for (x in 0...8) (x + y) % 3]], pic(), 16, 16); return put(t); }],
	['flixel: sprite util draw', _ -> { final s = new FlxSprite().makeGraphic(60, 60, 0, true); FlxSpriteUtil.drawCircle(s, 30, 30, 20, 0xFFFF0000, line); FlxSpriteUtil.drawRoundRect(s, 2, 2, 20, 20, 5, 5); FlxSpriteUtil.fadeIn(s, 9); return put(s, () -> FlxTween.cancelTweensOf(s)); }],
	['flixel: gradient', _ -> put(FlxGradient.createGradientFlxSprite(50, 50, [0xFFFF0000, 0xFF0000FF]))],
	['flixel: substate', _ -> { persistentUpdate = true; final s = new FlxSubState(0x55000000); s.add(box()); FlxG.state.openSubState(s); return () -> s.close(); }],
	['flixel: path', _ -> { final s = box(); s.path = new FlxPath([new FlxPoint(0, 0), new FlxPoint(50, 50)]).start(null, 50); return put(s); }],
	['flixel: sound', _ -> { final a = AudioBuffer.fromBytes(wav()); final s = new FlxSound().loadEmbedded(Sound.fromAudioBuffer(a)); s.volume = 0; s.play(); return () -> { s.stop(); s.destroy(); }; }],
	['addons: backdrop', _ -> put(new FlxBackdrop(pic()))],
	['class overrides inherited functions', _ -> { final c = new Sky(pic()); final u = put(c); return () -> { c.kill(); final r = c.ran; if (r[0] < 1 || r[1] < 1 || r[2] != 1 || c.alive) throw 'the game ran them ' + r; u(); }; }],
	['addons: trail', _ -> { final s = box(); final t = new FlxTrail(s); final u = put(s), v = put(t); return () -> { v(); u(); }; }],
	['addons: trail area', _ -> { final s = box(); final t = new FlxTrailArea(0, 0, 100, 100); t.add(s); for (n in 0...3) try { t.draw(); Sys.println('trail draw $n ok'); } catch (e) Sys.println('trail draw $n ' + e + ' ' + @:privateAccess t._areaPixels + ' ' + s.graphic + s.pixels + s.framePixels); final u = put(s), v = put(t); return () -> { v(); u(); }; }],
	['addons: skewed', _ -> { final s = new FlxSkewedSprite(); s.makeGraphic(20, 20, -1, true); s.skew.x = 20; return put(s); }],
	['addons: cloth', _ -> put(new FlxClothSprite(10, 10, pic(), 5, 5))],
	['addons: effect sprite', _ -> { final s = box(); final e = new FlxEffectSprite(s, [new FlxGlitchEffect(), new FlxWaveEffect(), new FlxRainbowEffect(), new FlxOutlineEffect(), new FlxShakeEffect()]); return put(e, () -> s.destroy()); }],
	['addons: trail effect', _ -> { final s = box(); final e = new FlxEffectSprite(s); e.effects = [new FlxTrailEffect(e)]; return put(e, () -> s.destroy()); }],
	['addons: shapes', _ -> { final a:Array<FlxSprite> = [new FlxShapeBox(0, 0, 20, 20, line, 0xFFFF0000), new FlxShapeCircle(0, 0, 20, line, 0xFFFF0000), new FlxShapeCross(0, 0, 20, 5, 20, 5, .5, .5, line, 0xFFFF0000), new FlxShapeDonut(0, 0, 20, 10, line, 0xFFFF0000), new FlxShapeGrid(0, 0, 8, 8, 3, 3, line, 0xFFFF0000), new FlxShapeLine(0, 0, new FlxPoint(0, 0), new FlxPoint(20, 20), line), new FlxShapeArrow(0, 0, new FlxPoint(0, 0), new FlxPoint(20, 20), 5, line)]; final u = [for (s in a) put(s)]; return () -> for (f in u) f(); }],
	['addons: lightning', _ -> put(new FlxShapeLightning(0, 0, new FlxPoint(0, 0), new FlxPoint(60, 60), {thickness: 2., color: 0xFFFFFFFF, displacement: 20., detail: 2., halo_colors: [0xFF0000FF, 0x880000FF]}))],
	['addons: star field', _ -> { final u = put(new FlxStarField2D(0, 0, 100, 100, 50)), v = put(new FlxStarField3D(0, 0, 100, 100, 50)); return () -> { u(); v(); }; }],
	['addons: type text', _ -> { final t = new FlxTypeText(0, 0, 100, 'hello there'); t.start(0.01); return put(t); }],
	['addons: slice + tiled', _ -> { final u = put(new FlxSliceSprite(pic(), new FlxRect(10, 10, 40, 40), 100, 80)), v = put(new FlxTiledSprite(pic(), 100, 100)); return () -> { u(); v(); }; }],
	['addons: pie dial', _ -> put(new FlxPieDial(0, 0, 20, 0xFFFF0000, 12))],
	['addons: radial gauge', _ -> { final g = new FlxRadialGauge(); g.makeShapeGraphic(FlxRadialGaugeShape.CIRCLE, 20, 5, 0xFFFF0000); g.amount = 0.5; return put(g); }],
	['addons: slider', _ -> put(new FlxSlider(FlxG, 'worldDivisions', 0, 0, 0, 10))],
	['addons: button plus + click area', _ -> { final u = put(new FlxButtonPlus(0, 0, () -> {}, 'ok')), v = put(new FlxClickArea(0, 0, 20, 20)); return () -> { u(); v(); }; }],
	['addons: nested', _ -> { final g = new FlxNestedSprite(5, 5); g.makeGraphic(9, 9, -1); g.add(new FlxNestedSprite().makeGraphic(5, 5, -1)); return put(g); }],
	['addons: tilemap ext', _ -> { final t = new FlxTilemapExt(); t.loadMapFrom2DArray([[1, 2], [2, 1]], pic(), 16, 16); return put(t); }],
	['addons: text field', _ -> put(new FlxTextField(0, 0, 100, 'hi'))],
	['addons: grid overlay', _ -> put(FlxGridOverlay.create(8, 8, 64, 64))],
	['addons: zoom camera + shader mask', _ -> { final c = new FlxZoomCamera(0, 0, 100, 100, 1); FlxG.cameras.add(c, false); return () -> FlxG.cameras.remove(c); }],
	['addons: ani rot', _ -> put(new FlxSpriteAniRot(pic(), 8))],
	['addons: scrolling text', _ -> { final t = new FlxBitmapText(0, 0, 'hello'); final s = FlxScrollingText.add(t, new Rectangle(0, 0, 50, 10)); final u = put(s); return () -> { FlxScrollingText.remove(s); u(); }; }],
	['animate: atlas', _ -> { final a = new FlxAnimate(); a.frames = FlxAnimateFrames.fromAnimate(ATLAS); a.anim.addBySymbol('x', a.library.timeline.name, 24); return put(a); }],
	['animate: atlas filters', _ -> { final a = new FlxAnimate(); a.frames = FlxAnimateFrames.fromAnimate(ATLAS); a.useRenderTexture = true; a.alpha = 0.5; return put(a); }]
];

function onCreatePost() {
	for (name in File.getContent(Paths.modFolders('data/se-tests/types.txt')).split('\n')) if (name != '') {
		final s = new SScript('', true, false);
		s.doString('import ' + name + '; function f() return 1;');
		if (!s.call('f', []).succeeded) SE.judge('libs: import ' + name, false, 'not found', '');
		s.destroy();
	}

	// Things with an answer: [name, function, wanted]
	eq('FlxMath', () -> FlxMath.bound(5, 0, 3) + FlxMath.lerp(0, 10, 0.5) + FlxMath.remapToRange(1, 0, 2, 0, 4), 10);
	eq('FlxMath.roundDecimal', () -> FlxMath.roundDecimal(1.236, 2), 1.24);
	eq('FlxAngle', () -> FlxAngle.wrapAngle(190), -170);
	eq('FlxVelocity', () -> FlxVelocity.computeVelocity(0, 10, 0, 0, 1), 10);
	eq('FlxRandom', () -> { final a = new FlxRandom(5), b = new FlxRandom(5); return a.int(0, 999) == b.int(0, 999) && a.float() == b.float(); }, true);
	eq('FlxMatrix', () -> { final m = new FlxMatrix(); m.scale(2, 2); m.translate(3, 0); return m.transformX(1, 1); }, 5);
	eq('FlxPoint', () -> { final p = FlxPoint.get(3, 4); final r = p.length; p.put(); return r; }, 5);
	eq('FlxPoint overloads', () -> { final p = new FlxPoint(1, 2); p.add(new FlxPoint(1, 1)); p.add(new Point(1, 1)); p.subtract(1, 0); p.scale(3); return [p.x, p.y, p.distanceTo(new FlxPoint(6, 12)), p.distanceTo(6, 12)]; }, [6, 12, 0, 0]);
	eq('constants', () -> [FlxSort.ASCENDING, Event.CHANGE, Keyboard.A, FlxColor.RED], [-1, 'change', 65, 0xFFFF0000]);
	eq('FlxPoint operators', () -> { final p = new FlxPoint(1, 2).add(3, 4).scale(2); return p.x + p.y; }, 20);
	eq('FlxRect', () -> { final r = new FlxRect(0, 0, 10, 10); return r.containsPoint(new FlxPoint(5, 5)) && r.overlaps(new FlxRect(5, 5, 10, 10)) && r.right == 10; }, true);
	eq('FlxColor', () -> FlxColor.fromRGB(255, 0, 128), 0xFFFF0080);
	eq('FlxColor.interpolate', () -> FlxColor.interpolate(0xFF000000, 0xFFFFFFFF, 0.5), 0xFF7F7F7F);
	eq('FlxAxes', () -> FlxAxes.XY, 0x11);
	eq('FlxSort', () -> { final a = [3, 1, 2]; a.sort((x, y) -> FlxSort.byValues(FlxSort.ASCENDING, x, y)); return a; }, [1, 2, 3]);
	eq('FlxStringUtil', () -> FlxStringUtil.formatMoney(1234567, false) + FlxStringUtil.formatTime(75) + FlxStringUtil.formatBytes(2048), '1,234,5671:152kB');
	eq('FlxSave', () -> { final s = new FlxSave(); s.bind('seLibs'); s.data.x = 5; s.flush(); s.destroy(); final t = new FlxSave(); t.bind('seLibs'); final r = t.data.x; t.erase(); t.destroy(); return r; }, 5);
	eq('FlxCollision', () -> { final a = box(), b = box(); final r = FlxCollision.pixelPerfectCheck(a, b); b.x += 90; final q = FlxCollision.pixelPerfectCheck(a, b); a.destroy(); b.destroy(); return [r, q]; }, [true, false]);
	eq('FlxG.overlap + collide', () -> { final a = box(), b = box(); var n = 0; FlxG.overlap(a, b, (x, y) -> n++); a.destroy(); b.destroy(); return n; }, 1);
	eq('FlxObject.separate', () -> { final a = box(), b = box(); b.x += 20; b.immovable = true; a.velocity.x = 9; a.last.x = a.x - 5; b.last.x = b.x; final r = FlxG.collide(a, b); a.destroy(); b.destroy(); return r; }, true);
	eq('FlxDestroyUtil', () -> FlxDestroyUtil.destroy(box()), null);
	eq('FlxEase', () -> FlxEase.quadIn(0.5) + FlxEase.cubeOut(1) + FlxEase.linear(0.25), 1.5);
	eq('FlxGraphic', () -> { final g = FlxGraphic.fromBitmapData(new BitmapData(9, 7, true, -1)); final r = g.width * g.height; FlxG.bitmap.remove(g); return r; }, 63);
	eq('FlxTileFrames', () -> { final g = FlxGraphic.fromBitmapData(pic()); return FlxTileFrames.fromGraphic(g, new FlxPoint(16, 16)).frames.length; }, 16);
	eq('FlxImageFrame', () -> FlxImageFrame.fromGraphic(FlxGraphic.fromBitmapData(pic())).frame.sourceSize.x, 64);
	eq('FlxAtlasFrames', () -> { final x = '<TextureAtlas imagePath="a"><SubTexture name="a0000" x="0" y="0" width="16" height="16"/><SubTexture name="a0001" x="16" y="0" width="16" height="16"/></TextureAtlas>'; final s = new FlxSprite(); s.frames = FlxAtlasFrames.fromSparrow(pic(), x); s.animation.addByPrefix('a', 'a', 24); s.animation.play('a'); final r = s.animation.curAnim.numFrames; s.destroy(); return r; }, 2);
	eq('FlxAnimationController', () -> { final s = new FlxSprite().loadGraphic(pic(), true, 16, 16); var n = 0; s.animation.add('a', [0, 1], 10, false); s.animation.onFinish.add(_ -> n++); s.animation.play('a'); s.animation.update(0.3); s.animation.update(0.3); final r = [n, s.animation.curAnim.finished]; s.destroy(); return r; }, [1, true]);
	eq('FlxTween + ease', () -> { final o = {x: 0.0}; final t = FlxTween.tween(o, {x: 10}, 1, {ease: FlxEase.linear}); t.update(0.5); final r = o.x; t.cancel(); return r; }, 5);
	eq('FlxTimer', () -> { var n = 0; final m = new FlxTimerManager(); new FlxTimer(m).start(0.1, _ -> n++, 3); for (i in 0...5) m.update(0.11); m.destroy(); return n; }, 3);
	eq('FlxPath', () -> { final p = new FlxPath([new FlxPoint(0, 0), new FlxPoint(5, 5)]); final r = p.nodes.length; p.destroy(); return r; }, 2);
	eq('FlxGroup', () -> { final g = new FlxGroup(); g.add(new FlxBasic()); g.add(new FlxBasic()); g.members[0].kill(); final r = [g.countLiving(), g.countDead(), g.length]; g.destroy(); return r; }, [1, 1, 2]);
	eq('FlxGroup.recycle', () -> { final g = new FlxGroup(); final a = g.recycle(FlxSprite); a.kill(); final r = g.recycle(FlxSprite) == a; g.destroy(); return r; }, true);
	eq('a group keeps what the state gets', () -> { final g = new FlxGroup(), a = box(); g.add(a); add(a); final r = g.members[0] == a; remove(a, true); g.destroy(); a.destroy(); return r; }, true);
	eq('FlxTilemap', () -> { final t = new FlxTilemap(); t.loadMapFromCSV('0,1\n1,0', pic(), 16, 16); final r = [t.widthInTiles, t.heightInTiles, t.getTile(1, 0)]; t.destroy(); return r; }, [2, 2, 1]);
	eq('FlxAction', () -> { final a = new FlxActionDigital('jump', null); a.addKey('SPACE', 'justPressed'); final r = a.inputs.length; a.destroy(); return r; }, 1);
	eq('FlxKeyManager', () -> FlxG.keys.checkStatus('A', 'justPressed'), false);
	eq('scale modes', () -> { final old = FlxG.scaleMode; for (m in [new RatioScaleMode(), new FillScaleMode(), new FixedScaleMode()]) FlxG.scaleMode = m; FlxG.scaleMode = old; return FlxG.scaleMode == old; }, true);
	eq('FlxBitmapDataUtil', () -> FlxBitmapDataUtil.getMemorySize(pic()), 64 * 64 * 4);
	eq('FlxSignal', () -> { var n = 0; final s = new FlxSignal(); s.add(() -> n++); s.addOnce(() -> n += 5); s.dispatch(); s.dispatch(); return n; }, 7);
	eq('FlxCaveGenerator', () -> FlxCaveGenerator.generateCaveMatrix(8, 6).length, 6);
	eq('FlxSimplex', () -> { final v = FlxSimplex.simplex(1.5, 2.5); return v >= -1 && v <= 1; }, true);
	eq('PNGEncoder', () -> PNGEncoder.encode(pic()).length > 50, true);
	eq('BitmapData', () -> { final b = new BitmapData(4, 4, true, 0xFF112233); b.setPixel32(1, 1, 0xFFAABBCC); final r = [b.getPixel32(1, 1) == 0xFFAABBCC, b.getPixel(0, 0) == 0x112233]; b.dispose(); return r; }, [true, true]);
	eq('BitmapData.encode', () -> { final b = new BitmapData(4, 4, true, 0xFF112233); return [b.encode(b.rect, new PNGEncoderOptions()).length > 20, b.encode(b.rect, new JPEGEncoderOptions()).length > 20]; }, [true, true]);
	eq('Matrix', () -> { final m = new Matrix(); m.rotate(Math.PI); final p = m.transformPoint(new Point(1, 0)); return Math.round(p.x); }, -1);
	eq('Rectangle', () -> new Rectangle(0, 0, 10, 10).intersection(new Rectangle(5, 5, 10, 10)).width, 5);
	eq('Point', () -> Point.distance(new Point(0, 0), new Point(3, 4)), 5);
	eq('Matrix3D + Vector3D', () -> { final m = new Matrix3D(); m.appendTranslation(1, 2, 3); return m.transformVector(new Vector3D(1, 1, 1)).z; }, 4);
	eq('ColorTransform', () -> { final c = new ColorTransform(); c.color = 0x123456; return c.color; }, 0x123456);
	eq('ByteArray', () -> { final b = new ByteArray(); b.writeInt(5); b.writeUTF('hey'); b.position = 0; return b.readInt() + b.readUTF(); }, '5hey');
	eq('ByteArray.compress', () -> { final b = new ByteArray(); for (i in 0...100) b.writeInt(7); b.compress(); final small = b.length < 100; b.uncompress(); return [small, b.length]; }, [true, 400]);
	eq('EventDispatcher', () -> { var n = 0; final d = new EventDispatcher(); final f = _ -> n++; d.addEventListener(Event.CHANGE, f); d.dispatchEvent(new Event(Event.CHANGE)); d.removeEventListener(Event.CHANGE, f); d.dispatchEvent(new Event(Event.CHANGE)); return n; }, 1);
	eq('KeyboardEvent', () -> new KeyboardEvent(KeyboardEvent.KEY_DOWN, true, false, 0, Keyboard.A).keyCode, 65);
	eq('TextFormat', () -> { final t = new TextField(); t.defaultTextFormat = new TextFormat('_sans', 20, 0xFF0000, true); t.text = 'hi'; return [t.getTextFormat().size, t.textWidth > 5, t.numLines]; }, [20, true, 1]);
	eq('StyleSheet', () -> { final s = new StyleSheet(); s.parseCSS('.a { color: #FF0000; }'); return s.getStyle('.a').color; }, '#FF0000');
	eq('URLVariables', () -> new URLVariables('a=1&b=2').b, '2');
	eq('SharedObject', () -> { final s = SharedObject.getLocal('seLibs2'); s.data.a = 3; s.flush(); final r = SharedObject.getLocal('seLibs2').data.a; s.clear(); return r; }, 3);
	eq('Capabilities', () -> Capabilities.screenResolutionX > 0, true);
	eq('System.totalMemory', () -> System.totalMemory > 0, true);
	eq('SoundTransform', () -> new SoundTransform(0.5, -1).pan, -1);
	eq('MovieClip + children', () -> { final m = new MovieClip(); m.addChild(new Shape()); m.addChildAt(new Sprite(), 0); return m.numChildren; }, 2);
	eq('filters', () -> [new BlurFilter(), new GlowFilter(), new DropShadowFilter(), new BevelFilter(), new ColorMatrixFilter([for (i in 0...20) 0]), new ConvolutionFilter(3, 3, [for (i in 0...9) 1])].length, 6);
	eq('lime Vector2', () -> new Vector2(3, 4).length, 5);
	eq('lime Vector4', () -> new Vector4(1, 2, 3, 4).w, 4);
	eq('lime Matrix4', () -> new Matrix4().length, 16);
	eq('lime Matrix3', () -> new Matrix3().length, 9);
	eq('lime ARGB', () -> new ARGB(0x11223344), 0x11223344);
	eq('lime RGBA', () -> RGBA.create(1, 2, 3, 4), 0x01020304);
	eq('lime Image', () -> { final i = new Image(null, 0, 0, 8, 8, 0xFF0000FF); i.resize(16, 16); return i.encode().length > 20 ? i.width : -1; }, 16);
	eq('lime Promise + Future', () -> { final p = new Promise(); var r = 0; p.future.onComplete(v -> r = v); p.complete(4); return r; }, 4);
	eq('lime ThreadPool', () -> { final t = new ThreadPool(1, 1); final r = t.activeJobs; t.cancel(); return r; }, 0);
	eq('lime storage directory', () -> [LimeSystem.applicationStorageDirectory.indexOf('MyCompany'), LimeSystem.applicationStorageDirectory.indexOf('MyApplication')], [-1, -1]);
	eq('lime System', () -> [LimeSystem.platformName != null, LimeSystem.getDisplay(0) != null, LimeSystem.getTimer() > 0], [true, true, true]);
	eq('lime KeyCode', () -> KeyCode.RETURN, 13);
	eq('lime typed arrays by index', () -> { final f = new Float32Array([1.5, 2]), u = new UInt8Array(3), i = new Int32Array([7]); f[1] = 4.5; f[0] += 1; u[2] = 258; i[0]++; return [f[0], f[1], u[2], i[0], f[9], new Matrix4()[5]]; }, [2.5, 4.5, 2, 8, null, 1]);
	eq('lime typed arrays', () -> [new Float32Array(4).byteLength, new UInt8Array([1, 2, 3]).length, new Int32Array([5]).byteLength], [16, 3, 4]);
	eq('lime DataView', () -> { final d = new DataView(new ArrayBuffer(8)); d.setInt16(0, 513, true); return d.getUint8(0); }, 1);
	eq('lime AudioSource', () -> { final a = new AudioSource(AudioBuffer.fromBytes(wav())); final r = Math.round(a.length); a.dispose(); return r; }, 100);
	eq('lime ObjectPool', () -> { final p = new ObjectPool(() -> new Vector2()); final a = p.get(); p.release(a); return p.inactiveObjects; }, 1);
	eq('lime Application', () -> Application.current.window != null, true);
	eq('SScript in a script', () -> { final s = new SScript('', true, false); s.doString('function f(x) return x * 2;'); final r = s.call('f', [4]).returnValue; s.destroy(); return r; }, 8);
	eq('lime enums', () -> [KeyCode.RETURN, GamepadButton.A, AssetType.IMAGE], [13, 0, 'IMAGE']);
	eq('TiledMap', () -> new TiledMap(Xml.parse('<map version="1.0" width="3" height="2" tilewidth="8" tileheight="8" orientation="orthogonal"></map>')).fullWidth, 24);
	eq('haxe Bytes', () -> { final o = new BytesOutput(); o.writeInt32(9); return new BytesInput(o.getBytes()).readInt32(); }, 9);
	eq('class extends FlxBasic', () -> { final c = new Counter(); add(c); c.update(0.1); remove(c, true); return c.n; }, 1);
	eq('class extends openfl Sprite', () -> { final c = new Box(); FlxG.stage.addChild(c); FlxG.stage.removeChild(c); return c.numChildren; }, 1);
	eq('class extends FlxVideoSprite', () -> { final c = new Clip(); final r = [c.load(Paths.video('setest')), c.n]; add(c); c.update(0.1); r.push(c.n); remove(c, true); c.destroy(); return r; }, [true, 0, 1]);
	eq('a folder with the wrong case', () -> [File.getContent(Paths.modFolders('data/se-case/mixed.txt')), File.getContent(Paths.modFolders('data/se-case/none.txt'))], ['found', null]);
	eq('class overrides any inherited function', () -> { final c = new Quiet(); c.hurt(3); final r = c.ran; c.destroy(); return r; }, 3);
	eq('class extends FlxSubState', () -> { final c = new Menu(); final r = c.n; c.destroy(); return r; }, 3);
}

var at = 0;
var frames = 0;
var undo = null;
function onUpdate(elapsed) {
	if (at >= SHOWN.length) { if (SE.run().cppiaRunning == true) return; /* cppia/source runs here too */ at = -1; Funkin.switchState(ScriptedState, ['se_states/results', [7]]); }
	if (at < 0) return;
	final name = 'libs: ' + SHOWN[at][0];
	try {
		if (frames == 0) undo = SHOWN[at][1](0);
		if (++frames < 4) return;
		undo();
		SE.judge(name, true, true, true);
	} catch (e:Dynamic) SE.judge(name, false, 'threw ' + e, 'no error');
	frames = 0;
	at++;
}
