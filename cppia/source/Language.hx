import flixel.FlxSprite;
import flixel.util.FlxColor;

enum Shape
{
	Circle(r:Float);
	Box(w:Float, h:Float);
	Empty;
}

interface Named { function getName():String; }

class Animal implements Named
{
	public static var made:Int = 0;
	public var legs(get, never):Int;
	final name:String;

	public function new(name:String)
	{
		this.name = name;
		made++;
	}

	function get_legs():Int return 4;
	public function getName():String return name;
	public function talk(?loud:Bool = false):String return loud ? name.toUpperCase() : name;
}

class Bird extends Animal
{
	public function new() super('bird');
	override function get_legs():Int return 2;
	override public function talk(?loud:Bool = false):String return super.talk(loud) + '!';
}

class Pair<A, B>
{
	public final a:A;
	public final b:B;

	public function new(a:A, b:B)
	{
		this.a = a;
		this.b = b;
	}
}

/** What the engine calls has to reach the script, compiled or not **/
class Mover extends FlxSprite
{
	public var ran:Int = 0;
	public var drawn:Int = 0;

	public function new() super(10, 10);

	override function update(elapsed:Float):Void
	{
		super.update(elapsed);
		ran++;
	}

	override function draw():Void
	{
		super.draw();
		drawn++;
	}
}

class Language
{
	static function area(s:Shape):Float
	{
		return switch (s)
		{
			case Circle(r): 3 * r * r;
			case Box(w, h) if (w == h): -w;
			case Box(w, h): w * h;
			case Empty: 0;
		}
	}

	static function fib(n:Int):Int return n < 2 ? n : fib(n - 1) + fib(n - 2);
	static function many(a:Int, b:Float, c:String, d:Bool, e:Float, f:Int, ?g:Array<Int>):String return '$a $b $c $d $e $f ${g == null ? 0 : g.length}';

	public static function run(eq:(String, Void->Dynamic, Dynamic)->Void):Void
	{
		// Changing values, so the compiler can't work them out by itself
		final three = Std.parseInt('3'), big = Std.parseInt('2147483647'), half = Std.parseFloat('0.5');

		eq('int', () -> three * 7 - 4, 17);
		eq('int overflow', () -> big + 1, -2147483648);
		eq('int division', () -> [Std.int(7 / three), Std.int(-7 / three)], [2, -2]);
		eq('modulo', () -> '${-7 % three} ${7.5 % 2} ${-7.5 % 2}', '-1 1.5 -1.5');
		eq('bits', () -> [three << 30, -three >> 1, -three >>> 30, three & 6, three | 8, three ^ 1, ~three], [-1073741824, -2, 3, 2, 11, 2, -4]);
		eq('float', () -> Math.round((half + 0.1 * three - 7 / 2) * 1000), -2700);
		eq('nan and infinity', () -> [Math.isNaN(0 / (three - 3)), 1 / (three - 3) == Math.POSITIVE_INFINITY, Math.NaN == Math.NaN], [true, true, false]);
		eq('mixed compare', () -> [three > half, three == 3.0, half <= 0.5, three != 4], [true, true, true, true]);
		eq('assign operators', () -> { var a = three; a += 2; a *= 3; a -= 1; a <<= 1; a >>= 2; a %= 4; var f = half; f /= 2; f += three; return '$a $f'; }, '3 3.25');
		eq('increments', () -> { var a = three; final b = a++ + ++a; return [a, b, a--, --a]; }, [5, 8, 5, 3]);
		eq('big loop', () -> { var s = 0.0; for (i in 0...50000) s += i * half - (i & three); return s; }, 624912500);
		eq('nested loops', () -> { var n = 0; for (i in 0...20) for (j in 0...20) { if (j == i) continue; if (j > 15) break; n += j; } return n; }, 2280);
		eq('do while', () -> { var i = 0; do i++ while (i < 5); return i; }, 5);
		eq('recursion', () -> fib(20), 6765);
		eq('many arguments', () -> many(1, 2.5, 'c', true, half, 6, [1, 2]) + many(1, 2, null, false, 3, 4), '1 2.5 c true 0.5 6 21 2 null false 3 4 0');
		eq('enums', () -> [area(Box(2, 3)), area(Box(4, 4)), area(Circle(2)), area(Empty)], [6, -4, 12, 0]);
		eq('switch string', () -> [for (s in ['a', 'bc', 'z']) switch (s) { case 'a': 1; case 'bc' | 'cb': 2; default: 3; }], [1, 2, 3]);
		eq('strings', () -> 'a' + 1 + null + 2.5 + true + 'Hey'.substr(1, 1) + 'x,y'.split(',').length + 'é'.length, 'a1null2.5truee21');
		eq('maps', () -> { final m = ['a' => 1, 'b' => 2]; m['c'] = 3; m.remove('a'); var t = ''; final k = [for (key in m.keys()) key]; k.sort(Reflect.compare); for (key in k) t += key + m[key]; return t; }, 'b2c3');
		eq('int map', () -> { final m:Map<Int, Float> = []; for (i in 0...10) m[i] = i * half; var t = 0.0; for (v in m) t += v; return t; }, 22.5);
		eq('object map', () -> { final a = new Animal('a'), m = new Map<Animal, Int>(); m[a] = 4; return m[a]; }, 4);
		eq('arrays', () -> { final a = [3, 1, 2]; a.sort((x, y) -> x - y); a.push(9); a.insert(0, 7); return a.map(x -> x * half).filter(x -> x != 1).join('|'); }, '3.5|0.5|1.5|4.5');
		eq('float array', () -> { final a:Array<Float> = [1, 2.5]; a[3] = half; return [a.length, a[1] + a[3], a[2]]; }, [4, 3, 0]);
		eq('2d array', () -> { final a = [for (y in 0...3) [for (x in 0...3) x * y]]; a[2][1] = 50; return a[2][1] + a[2][2]; }, 54);
		eq('closures', () -> { var c = 0; final f = (d:Int) -> c += d; f(2); f(3); return c; }, 5);
		eq('loop closures', () -> { final f = [for (i in 0...3) () -> i]; return f[0]() + f[1]() * 10 + f[2]() * 100; }, 210);
		eq('bind', () -> { final f = many.bind(1, _, 'c', true, half, _, null); return f(9, 8); }, '1 9 c true 0.5 8 0');
		eq('structures', () -> { final o:Dynamic = {a: 1, b: 'x'}; o.a += 2; o.c = [1]; return '${o.a}${o.b}${o.c.length}${Reflect.hasField(o, 'z')}'; }, '3x1false');
		eq('null', () -> { var n:Null<Int> = null; final s:FlxSprite = null; return [n ?? 9, s?.x == null ? 1 : 0]; }, [9, 1]);
		eq('try', () -> { var r = ''; try throw 'boom' catch (e:String) r = e; try throw 5 catch (e:Dynamic) r += e; try { try throw 'in' catch (e:Int) r += 'no'; } catch (e:String) r += e; return r; }, 'boom5in');
		eq('try in a loop', () -> { var n = 0; for (i in 0...10) try { if (i % 2 == 0) throw i; n += 100; } catch (e:Int) n += e; return n; }, 520);
		eq('catch null access', () -> { try { final s:FlxSprite = null; s.x = 4; } catch (e:Dynamic) return 'caught'; return 'missed'; }, 'caught');
		eq('catch engine error', () -> { try haxe.Json.parse('{') catch (e:Dynamic) return 'caught'; return 'missed'; }, 'caught');
		eq('classes', () -> { final a:Animal = new Bird(); return a.talk() + a.talk(true) + a.legs + (a is Bird) + cast(a, Named).getName(); }, 'bird!BIRD!2truebird');
		eq('statics', () -> { final before = Animal.made; new Bird(); return Animal.made - before; }, 1);
		eq('generics', () -> { final p = new Pair(3, 'x'); final q = new Pair(half, p); return q.b.b + q.b.a + q.a; }, 'x30.5');
		eq('int64', () -> haxe.Int64.toStr(haxe.Int64.make(1, 2) + three), '4294967301');
		eq('bytes', () -> { final b = haxe.io.Bytes.alloc(12); b.setInt32(0, -5); b.setFloat(4, half); b.setUInt16(8, 65535); return [b.getInt32(0), b.getFloat(4), b.getUInt16(8)]; }, [-5, 0.5, 65535]);
		eq('regex', () -> { final r = ~/([0-9]+)/; return r.match('ab12c') ? r.matched(1) : ''; }, '12');
		eq('Reflect and Type', () -> { final b = new Bird(); return Type.getClassName(Type.getClass(b)) + Type.getClassName(Type.getSuperClass(Bird)) + Reflect.callMethod(b, Reflect.field(b, 'talk'), [true]); }, 'BirdAnimalBIRD!');
		eq('sprite fields', () -> { final s = new FlxSprite(3, 4); s.x += half; s.velocity.x = 9; s.color = FlxColor.RED; s.alpha = 0.25; final r = [s.x, s.velocity.x, s.color.red, s.alpha]; s.destroy(); return r; }, [3.5, 9, 255, 0.25]);
	}
}
