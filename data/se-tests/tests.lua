-- The Lua half of the tests. Every engine function is wrapped, so the ones no test called are listed at the end.
-- T(name, function, wanted result), or W(name, function, seconds, check, wanted result) for what takes time.
local BUILTIN = {}
for word in ('assert error gcinfo getfenv getmetatable ipairs loadstring newproxy next pairs pcall print rawequal rawget rawlen rawset require select setfenv setmetatable tonumber tostring type typeof unpack xpcall collectgarbage'):gmatch('%w+') do BUILTIN[word] = true end

local called, engine = {}, {}
for name, value in pairs(_G) do
	if type(value) == 'function' and not BUILTIN[name] and not name:find('^se%u') then
		engine[#engine + 1] = name
		_G[name] = function(...) called[name] = true return value(...) end
	end
end
table.sort(engine)

local report = {pass = 0, fail = {}}
local queue, waiting, clock, running, visit = {}, nil, 0, false, 0

local function show(value)
	if type(value) ~= 'table' then return tostring(value) end
	local parts = {}
	for k, v in pairs(value) do parts[#parts + 1] = tostring(k)..'='..show(v) end
	return '{'..table.concat(parts, ', ')..'}'
end

local function same(a, b)
	if type(a) == 'number' and type(b) == 'number' then return math.abs(a - b) < 0.02 end
	if type(a) ~= type(b) then return false end
	if type(a) ~= 'table' then return a == b end
	for k, v in pairs(a) do if not same(v, b[k]) then return false end end
	for k in pairs(b) do if a[k] == nil then return false end end
	return true
end

local function judge(name, ok, result, want)
	if ok and same(result, want) then report.pass += 1
	else table.insert(report.fail, name..': '..(ok and 'got '..show(result)..', wanted '..show(want) or tostring(result))) end
end

local function T(name, run, want) queue[#queue + 1] = {name = name, run = run, want = want} end
local function W(name, run, delay, check, want) queue[#queue + 1] = {name = name, run = run, delay = delay, check = check, want = want} end

-- What the callbacks below got
local got = {}
function onTweenCompleted(tag) got['tween '..tag] = true end
function onTimerCompleted(tag, loops, left) got['timer '..tag] = {loops, left} end
function onSoundFinished(tag) got['sound '..tag] = true end
function onTypeTextCompleted(tag) got.typed = tag end
function onVideoFinished(tag) got['video '..tag] = true seHook('onVideoFinished') end
function onEvent(name, v1, v2) got['event '..name] = {v1, v2} end
function onCustomSubstateCreate(name) got.custom = name..' create' end
function onCustomSubstateCreatePost() got.custom = got.custom..' post' end
function onCustomSubstateUpdate(_, elapsed)
	if not got.custom:find('update') then got.custom = got.custom..' update' end
	seStep(elapsed) -- As the song is paused
end
function onCustomSubstateDestroy() got.custom = got.custom..' destroy' end
function seEcho(value) return value end
function seStarted(tag) got['start '..tag] = true end
function seCall(value) return seFromHx and seFromHx(value) end

local function sprite(tag, x, y)
	makeLuaSprite(tag, nil, x or 10, y or 20) makeGraphic(tag, 40, 20, 'FF0000') addLuaSprite(tag, true)
end
local function sheet(tag) makeAnimatedLuaSprite(tag, 'setest', 0, 0) addLuaSprite(tag, true) end

-- First, as another script that opened and closed must not change what the functions work on
----------------------------------------------------------------- substates
W('openScriptedSubState', function() openScriptedSubState('se_states/sub', {7}) end, 0.6, function() return runHaxeCode('return [FlxG.save.data.seTests.sub, FlxG.save.data.seTests.subArg];') end, {'lua hx', 7})
W('closeScriptedSubState', function() closeScriptedSubState() end, 0.5, function() return runHaxeCode('return game.subState == null;') end, true)
----------------------------------------------------------------- sprites
T('makeLuaSprite', function() sprite('s', 12, 34) return {getProperty('s.x'), getProperty('s.y'), luaSpriteExists('s')} end, {12, 34, true})
T('makeLuaSprite with an image', function() makeLuaSprite('img', 'setest') return {getProperty('img.width'), getProperty('img.height')} end, {64, 32})
T('makeGraphic', function() return {getProperty('s.width'), getProperty('s.height'), getPixelColor('s', 1, 1)} end, {40, 20, -65536})
T('addLuaSprite', function() return callMethod('members.indexOf', {instanceArg('s')}) >= 0 end, true)
T('makeAnimatedLuaSprite', function() sheet('a') return getProperty('a.frames.frames.length') end, 4)
T('addAnimationByPrefix', function() addAnimationByPrefix('a', 'walk', 'walk', 12, true) playAnim('a', 'walk') return {getProperty('a.animation.curAnim.name'), getProperty('a.animation.curAnim.frameRate'), getProperty('a.animation.curAnim.numFrames')} end, {'walk', 12, 2})
T('addAnimationByIndices', function() addAnimationByIndices('a', 'one', 'jump', '1', 24, false) playAnim('a', 'one') return {getProperty('a.animation.curAnim.numFrames'), getProperty('a.animation.frameName')} end, {1, 'jump0001'})
T('addAnimationByIndicesLoop', function() addAnimationByIndicesLoop('a', 'two', 'jump', '0,1', 24) playAnim('a', 'two') return {getProperty('a.animation.curAnim.numFrames'), getProperty('a.animation.curAnim.looped')} end, {2, true})
T('addAnimation', function() loadGraphic('img', 'setest', 16, 32) addAnimation('img', 'n', {0, 1, 2}, 10, true) playAnim('img', 'n') return {getProperty('img.width'), getProperty('img.animation.curAnim.numFrames')} end, {16, 3})
T('playAnim start frame', function() playAnim('a', 'walk', true, false, 1) return getProperty('a.animation.curAnim.curFrame') end, 1)
T('objectPlayAnimation', function() objectPlayAnimation('a', 'walk', true, 0) return getProperty('a.animation.curAnim.curFrame') end, 0)
T('loadGraphic', function() makeLuaSprite('lg') loadGraphic('lg', 'setest') return getProperty('lg.width') end, 64)
T('loadFrames', function() makeLuaSprite('lf') loadFrames('lf', 'setest') return getProperty('lf.frames.frames.length') end, 4)
T('addOffset', function() makeAnimatedLuaSprite('o', 'setest') addAnimationByPrefix('o', 'walk', 'walk') addOffset('o', 'walk', 7, 8) playAnim('o', 'walk', true) return {getProperty('o.offset.x'), getProperty('o.offset.y')} end, {7, 8})
T('setScrollFactor', function() setScrollFactor('s', 0.5, 0.25) return {getProperty('s.scrollFactor.x'), getProperty('s.scrollFactor.y')} end, {0.5, 0.25})
T('setGraphicSize', function() setGraphicSize('s', 80, 60) return {getProperty('s.width'), getProperty('s.height')} end, {80, 60})
T('scaleObject', function() scaleObject('s', 1, 2) return {getProperty('s.width'), getProperty('s.height')} end, {40, 40})
T('scaleObject, no hitbox', function() scaleObject('s', 3, 3, false) return {getProperty('s.scale.x'), getProperty('s.width')} end, {3, 40})
T('updateHitbox', function() updateHitbox('s') return getProperty('s.width') end, 120)
T('updateHitboxFromGroup', function() setPropertyFromGroup('strumLineNotes', 0, 'width', 1) updateHitboxFromGroup('strumLineNotes', 0) return getPropertyFromGroup('strumLineNotes', 0, 'width') > 1 end, true)
T('setObjectCamera', function() setObjectCamera('s', 'hud') return runHaxeCode("return game.modchartSprites.get('s').camera == game.camHUD;") end, true)
T('setBlendMode', function() setBlendMode('s', 'add') return runHaxeCode("return game.modchartSprites.get('s').blend == 0;") end, true)
T('screenCenter', function() scaleObject('s', 1, 1) screenCenter('s', 'x') setProperty('s.y', 5) return {getProperty('s.x'), getProperty('s.y')} end, {(screenWidth - 40) / 2, 5})
T('objectsOverlap', function() sprite('p', 0, 0) sprite('q', 10, 5) local a = objectsOverlap('p', 'q') setProperty('q.x', 500) return {a, objectsOverlap('p', 'q')} end, {true, false})
T('getPixelColor', function() return getPixelColor('p', 2, 2) end, -65536)
T('getMidpointX/Y', function() setProperty('p.x', 100) setProperty('p.y', 50) return {getMidpointX('p'), getMidpointY('p')} end, {120, 60})
T('getGraphicMidpointX/Y', function() return {getGraphicMidpointX('p'), getGraphicMidpointY('p')} end, {120, 60})
T('getScreenPositionX/Y', function() setObjectCamera('p', 'other') return {getScreenPositionX('p', 'other'), getScreenPositionY('p', 'other')} end, {100, 50})
T('getObjectOrder/setObjectOrder', function() setObjectOrder('p', 2) return getObjectOrder('p') end, 2)
T('makeLuaCamera', function() local n = getPropertyFromClass('flixel.FlxG', 'cameras.list.length') makeLuaCamera('seCam') return getPropertyFromClass('flixel.FlxG', 'cameras.list.length') - n end, 1)
T('removeLuaSprite', function() removeLuaSprite('q') return luaSpriteExists('q') end, false)
T('atlas: addAnimationBySymbol', function() makeAnimatedLuaSprite('t', 'characters/BOYFRIEND', 0, 0, 'texture') addAnimationBySymbol('t', 'idle', 'BF idle dance', 24, true) playAnim('t', 'idle') return getProperty('t.anim.curAnim.name') end, 'idle')
T('atlas: addAnimationBySymbolIndices', function() addAnimationBySymbolIndices('t', 'two', 'BF idle dance', '0,1', 24, true) playAnim('t', 'two') return getProperty('t.anim.curAnim.numFrames') end, 2)
T('atlas: addAnimationByFrameLabel', function() addAnimationByFrameLabel('t', 'left', 'Left', 24, true) playAnim('t', 'left') return {getProperty('t.anim.curAnim.name'), getProperty('t.anim.curAnim.numFrames')} end, {'left', 8})
T('atlas: addAnimationByFrameLabelIndices', function() addAnimationByFrameLabelIndices('t', 'l2', 'Left', '0,1,2', 24, true) playAnim('t', 'l2') return getProperty('t.anim.curAnim.numFrames') end, 3)
T('old names: luaSprite...', function()
	makeLuaSprite('d') luaSpriteMakeGraphic('d', 10, 10, '00FF00') addLuaSprite('d') setLuaSpriteCamera('d', 'hud') setLuaSpriteScrollFactor('d', 0.3, 0.3) scaleLuaSprite('d', 2, 2)
	setPropertyLuaSprite('d', 'x', 42)
	return {getPropertyLuaSprite('d', 'x'), getProperty('d.width'), getProperty('d.scrollFactor.x'), getPixelColor('d', 0, 0)}
end, {42, 20, 0.3, -16711936})
T('old names: luaSprite animations', function() sheet('e') luaSpriteAddAnimationByPrefix('e', 'walk', 'walk', 24, true) luaSpriteAddAnimationByIndices('e', 'j', 'jump', '0', 24) luaSpritePlayAnimation('e', 'j', true) return getProperty('e.animation.curAnim.name') end, 'j')
T('old names: characterPlayAnim', function() characterPlayAnim('bf', 'hey', true) return getProperty('boyfriend.animation.curAnim.name') or getProperty('boyfriend.anim.curAnim.name') end, 'hey')
T('characterDance', function() setProperty('dad.specialAnim', false) characterDance('dad') return stringStartsWith(callMethod('dad.getAnimationName'), 'idle') or stringStartsWith(callMethod('dad.getAnimationName'), 'dance') end, true)
----------------------------------------------------------------- text
T('makeLuaText', function() makeLuaText('x', 'hello', 300, 5, 6) addLuaText('x') return {getTextString('x'), getProperty('x.x'), getTextWidth('x'), luaTextExists('x')} end, {'hello', 5, 300, true})
T('setTextString', function() setTextString('x', 'çığ 日本') return getTextString('x') end, 'çığ 日本')
T('setTextSize', function() setTextSize('x', 24) return getTextSize('x') end, 24)
T('setTextWidth/Height', function() setTextWidth('x', 200) setTextHeight('x', 90) return {getTextWidth('x'), getProperty('x.fieldHeight')} end, {200, 90})
T('setTextAutoSize', function() setTextAutoSize('x', true) return getProperty('x.autoSize') end, true)
T('setTextBorder', function() setTextBorder('x', 3, '0000FF', 'shadow') return {getProperty('x.borderSize'), getProperty('x.borderColor'), runHaxeCode("return Std.string(game.modchartTexts.get('x').borderStyle);")} end, {3, -16776961, 'SHADOW'})
T('setTextColor', function() setTextColor('x', 'FF0000') return getProperty('x.color') end, -65536)
T('setTextFont/getTextFont', function() setTextFont('x', 'vcr.ttf') return type(getTextFont('x')) end, 'string')
T('setTextItalic', function() setTextItalic('x', true) return getProperty('x.italic') end, true)
T('setTextAlignment', function() setTextAlignment('x', 'center') return runHaxeCode("return Std.string(game.modchartTexts.get('x').alignment);") end, 'center')
T('removeLuaText', function() removeLuaText('x') return luaTextExists('x') end, false)
----------------------------------------------------------------- properties
T('getProperty/setProperty', function() setProperty('p.alpha', 0.5) return getProperty('p.alpha') end, 0.5)
T('getProperty of a map', function() return type(getProperty('boyfriend.animOffsets', true)) end, 'table')
T('PropertyFromClass', function() setPropertyFromClass('flixel.FlxG', 'timeScale', 1) return getPropertyFromClass('flixel.FlxG', 'timeScale') end, 1)
T('PropertyFromGroup', function() setPropertyFromGroup('playerStrums', 1, 'alpha', 0.7) local a = getPropertyFromGroup('playerStrums', 1, 'alpha') setPropertyFromGroup('playerStrums', 1, 'alpha', 1) return a end, 0.7)
T('addToGroup/removeFromGroup', function() makeLuaSprite('g') local n = getProperty('grpNoteSplashes.length') addToGroup('grpNoteSplashes', 'g') local m = getProperty('grpNoteSplashes.length') removeFromGroup('grpNoteSplashes', m - 1) return {m - n, getProperty('grpNoteSplashes.length') - n} end, {1, 0})
T('callMethod', function() callMethod('p.setPosition', {3, 4}) return {getProperty('p.x'), getProperty('p.y')} end, {3, 4})
T('callMethodFromClass', function() return callMethodFromClass('flixel.math.FlxMath', 'bound', {9, 1, 5}) end, 5)
T('createInstance/addInstance', function() createInstance('ci', 'flixel.FlxSprite', {5, 6}) addInstance('ci', true) return {getProperty('ci.x'), callMethod('members.indexOf', {instanceArg('ci')}) >= 0} end, {5, true})
T('createInstance: a typedef', function() createInstance('cg', 'flixel.group.FlxGroup') return getProperty('cg.length') end, 0)
-- Library classes from Lua: class, arguments, what to read, wanted
for i, c in ipairs({
	{'flixel.FlxObject', {1, 2, 30, 40}, 'width', 30}, {'flixel.text.FlxText', {0, 0, 100, 'hey', 12}, 'text', 'hey'}, {'flixel.ui.FlxBar', {5, 6}, 'x', 5},
	{'flixel.ui.FlxButton', {7, 8, 'ok'}, 'label.text', 'ok'}, {'flixel.group.FlxSpriteGroup', {9, 1}, 'x', 9}, {'flixel.math.FlxRect', {1, 2, 3, 4}, 'height', 4},
	{'flixel.math.FlxMatrix', {2, 0, 0, 3, 4, 5}, 'tx', 4}, {'flixel.math.FlxRandom', {77}, 'initialSeed', 77}, {'flixel.util.FlxTimer', {}, 'active', false},
	{'flixel.effects.particles.FlxEmitter', {3, 4, 5}, 'maxSize', 5}, {'flixel.tile.FlxTilemap', {}, 'widthInTiles', 0}, {'flixel.path.FlxPath', {}, 'speed', 0},
	{'flixel.addons.display.FlxBackdrop', {}, 'x', 0}, {'flixel.addons.effects.FlxSkewedSprite', {4, 5}, 'skew.x', 0},
	{'flixel.addons.text.FlxTypeText', {0, 0, 90, 'typed'}, '_finalText', 'typed'},
	{'openfl.geom.Point', {3, 4}, 'length', 5}, {'openfl.geom.Rectangle', {1, 2, 3, 4}, 'bottom', 6}, {'openfl.geom.ColorTransform', {0.5}, 'redMultiplier', 0.5}, {'openfl.geom.Vector3D', {0, 3, 4}, 'length', 5},
	{'openfl.display.BitmapData', {8, 9}, 'height', 9}, {'openfl.display.Shape', {}, 'visible', true}, {'openfl.text.TextFormat', {'_sans', 20}, 'size', 20}, {'openfl.media.SoundTransform', {0.5, -1}, 'pan', -1},
	{'openfl.filters.BlurFilter', {3, 5}, 'blurY', 5}, {'openfl.filters.GlowFilter', {255, 0.5}, 'alpha', 0.5}, {'openfl.net.URLRequest', {'a.txt'}, 'url', 'a.txt'}, {'openfl.events.Event', {'hi'}, 'type', 'hi'},
	{'lime.math.Vector2', {3, 4}, 'length', 5}, {'lime.math.Vector4', {1, 2, 3, 4}, 'w', 4}, {'lime.math.Rectangle', {1, 2, 3, 4}, 'right', 4},
	{'animate.FlxAnimate', {2, 3}, 'x', 2}, {'hxffmpeg.flixel.FlxVideoSprite', {6, 7}, 'x', 6}
}) do T('Lua uses ' .. c[1], function() createInstance('lc' .. i, c[1], c[2]) return getProperty('lc' .. i .. '.' .. c[3]) end, c[4]) end
T('getPropertyFromClass: constants', function() return {getPropertyFromClass('flixel.util.FlxSort', 'ASCENDING'), getPropertyFromClass('openfl.ui.Keyboard', 'A'), getPropertyFromClass('openfl.events.Event', 'CHANGE'), getPropertyFromClass('flixel.util.FlxSort', 'NOT_THERE') == nil} end, {-1, 65, 'change', true})
T('fields and methods of a FlxPoint', function() createInstance('cp', 'flixel.FlxSprite', {0, 0}) setProperty('cp.velocity.x', 3) setProperty('cp.velocity.y', 4) local l = getProperty('cp.velocity.length') callMethod('cp.velocity.scale', {2}) return {l, getProperty('cp.velocity.x')} end, {5, 6})
T('getPropertyFromClass: openfl and lime', function() return {getPropertyFromClass('openfl.system.Capabilities', 'screenResolutionX') > 0, getPropertyFromClass('lime.system.System', 'platformName') ~= nil} end, {true, true})
T('instanceArg', function() return callMethod('members.indexOf', {instanceArg('boyfriendGroup')}) >= 0 end, true)
T('setVar/getVar', function() setVar('sv', {1, 2}) return getVar('sv') end, {1, 2})
T('an error can be caught, and names the function', function() local ok, e = pcall(function() removeFromGroup('grpNoteSplashes', 99999) end) return {ok, tostring(e):find('removeFromGroup') ~= nil} end, {false, true})
----------------------------------------------------------------- tweens and timers
W('doTweenX', function() doTweenX('tx', 'p', 77, 0.05, 'linear') end, 0.4, function() return {getProperty('p.x'), got['tween tx']} end, {77, true})
W('doTweenY', function() doTweenY('ty', 'p', 66, 0.05, 'linear') end, 0.4, function() return {getProperty('p.y'), got['tween ty']} end, {66, true})
W('doTweenAngle', function() doTweenAngle('ta', 'p', 90, 0.05, 'quadOut') end, 0.4, function() return {getProperty('p.angle'), got['tween ta']} end, {90, true})
W('doTweenAlpha', function() doTweenAlpha('tl', 'p', 0.2, 0.05, 'linear') end, 0.4, function() return {getProperty('p.alpha'), got['tween tl']} end, {0.2, true})
W('doTweenZoom', function() doTweenZoom('tz', 'camOther', 1.1, 0.05, 'linear') end, 0.4, function() local z = getProperty('camOther.zoom') setProperty('camOther.zoom', 1) return {z, got['tween tz']} end, {1.1, true})
W('doTweenColor', function() doTweenColor('tc', 'p', '00FF00', 0.05, 'linear') end, 0.4, function() return {getProperty('p.color'), got['tween tc']} end, {-16711936, true})
W('startTween', function() startTween('st', 'p', {x = 11, y = 22}, 0.05, {ease = 'linear', onStart = 'seStarted', onComplete = 'seStarted'}) end, 0.4, function() return {getProperty('p.x'), getProperty('p.y')} end, {11, 22})
W('cancelTween', function() setProperty('p.x', 0) doTweenX('ct', 'p', 500, 0.2, 'linear') cancelTween('ct') end, 0.5, function() return {getProperty('p.x') < 100, got['tween ct'] == nil} end, {true, true})
for _, field in {'X', 'Y', 'Angle', 'Direction', 'Alpha'} do
	local property = field:lower()
	local want = field == 'Alpha' and 0.4 or field == 'Direction' and 80 or 33
	W('noteTween'..field, function() got.before = getPropertyFromGroup('strumLineNotes', 4, property) _G['noteTween'..field]('nt'..field, 4, want, 0.05, 'linear') end, 0.4,
		function() local v = getPropertyFromGroup('strumLineNotes', 4, property) setPropertyFromGroup('strumLineNotes', 4, property, got.before) return {v, got['tween nt'..field]} end, {want, true})
end
W('runTimer', function() runTimer('rt', 0.05, 2) end, 0.5, function() return got['timer rt'] end, {2, 0})
W('cancelTimer', function() runTimer('ctm', 0.1) cancelTimer('ctm') end, 0.4, function() return got['timer ctm'] == nil end, true)
----------------------------------------------------------------- score, health, song
T('score', function() setScore(100) addScore(50) return {getScore(), score} end, {150, 150})
T('misses', function() setMisses(2) addMisses(1) local m = getMisses() setMisses(0) return m end, 3)
T('hits', function() setHits(4) addHits(2) return getHits() end, 6)
T('health', function() setHealth(1) addHealth(0.5) local h = getHealth() setHealth(1) return h end, 1.5)
T('setRating...', function() setRatingPercent(0.5) setRatingName('Nice') setRatingFC('SE') return {getProperty('ratingPercent'), getProperty('ratingName'), getProperty('ratingFC')} end, {0.5, 'Nice', 'SE'})
T('getSongPosition', function() return math.abs(getSongPosition() - getPropertyFromClass('backend.Conductor', 'songPosition')) < 50 end, true)
T('character position', function() local x, y = getCharacterX('dad'), getCharacterY('dad') setCharacterX('dad', 12) setCharacterY('dad', 34) local r = {getCharacterX('dad'), getCharacterY('dad')} setCharacterX('dad', x) setCharacterY('dad', y) return r end, {12, 34})
T('cameraSetTarget', function() cameraSetTarget('dad') local x = getProperty('camFollow.x') cameraSetTarget('bf') return getProperty('camFollow.x') ~= x end, true)
T('setHealthBarColors', function() setHealthBarColors('FF0000', '00FF00') return {getProperty('healthBar.leftBar.color'), getProperty('healthBar.rightBar.color')} end, {-65536, -16711936})
T('setTimeBarColors', function() setTimeBarColors('0000FF', 'FF0000') return getProperty('timeBar.leftBar.color') end, -16776961)
T('triggerEvent', function() triggerEvent('Hey!', 'bf', '0.1') return got['event Hey!'] end, {'bf', '0.1'})
T('addCharacterToList', function() addCharacterToList('pico-player', 'boyfriend') return callMethod('boyfriendMap.exists', {'pico-player'}) end, true)
W('camera effects', function() cameraShake('hud', 0.01, 0.3) cameraFlash('hud', 'FFFFFF', 0.3, true) end, 0.05, function() return runHaxeCode('return [game.camHUD._fxShakeDuration > 0, game.camHUD._fxFlashAlpha > 0];') end, {true, true})
W('cameraFade', function() cameraFade('other', '000000', 0.1, true) end, 0.05, function() return runHaxeCode('return game.camOther._fxFadeAlpha > 0;') end, true)
W('after the camera effects', function() end, 0.6, function() runHaxeCode('game.camOther.stopFX(); game.camHUD.stopFX();') return true end, true)
T('startCountdown, already started', function() return startCountdown() end, false)
----------------------------------------------------------------- strings, random, files, saves
T('strings', function() return {stringStartsWith('hello', 'he'), stringEndsWith('hello', 'lo'), stringTrim(' a '), stringSplit('a,b', ',')} end, {true, true, 'a', {'a', 'b'}})
T('getRandomInt', function() for _ = 1, 50 do local v = getRandomInt(1, 4, '2,3') if v ~= 1 and v ~= 4 then return v end end return true end, true)
T('getRandomFloat', function() for _ = 1, 50 do local v = getRandomFloat(2, 3) if v < 2 or v > 3 then return v end end return true end, true)
T('getRandomBool', function() return {getRandomBool(100), getRandomBool(0)} end, {true, false})
T('getColorFromHex/Name/String', function() return {getColorFromHex('00FF00'), getColorFromName('RED'), getColorFromString('0xFF0000FF')} end, {-16711936, -65536, -16776961})
T('FlxColor', function() return FlxColor('RED') end, -65536)
T('saveFile/checkFileExists/getTextFromFile/deleteFile', function() saveFile('se_tmp.txt', 'data') local a = {checkFileExists('se_tmp.txt'), getTextFromFile('se_tmp.txt')} deleteFile('se_tmp.txt') a[3] = checkFileExists('se_tmp.txt') return a end, {true, 'data', false})
T('directoryFileList', function() local found = false for _, f in pairs(directoryFileList('mods')) do found = true end return found end, true)
T('save data', function() initSaveData('setest') setDataFromSave('setest', 'k', {1, 'b'}) flushSaveData('setest') return {getDataFromSave('setest', 'k'), getDataFromSave('setest', 'none', 'def')} end, {{1, 'b'}, 'def'})
T('eraseSaveData', function() eraseSaveData('setest') return getDataFromSave('setest', 'k', 'gone') end, 'gone')
T('mod settings', function() local a = getModSetting('seSetting') setModSetting('seSetting', 'changed') local b = getModSetting('seSetting') setModSetting('seSetting', 'default') return {a, b} end, {'default', 'changed'})
----------------------------------------------------------------- sounds
T('precacheSound/Music/Image', function() precacheSound('setest') precacheMusic('setest') precacheImage('setest') return true end, true)
T('playSound', function() playSound('setest', 0.3, 'snd') return {luaSoundExists('snd'), getSoundVolume('snd')} end, {true, 0.3})
T('sound volume, pitch, time', function() setSoundVolume('snd', 0.2) setSoundPitch('snd', 1.5) setSoundTime('snd', 300) return {getSoundVolume('snd'), getSoundPitch('snd'), math.abs(getSoundTime('snd') - 300) < 60} end, {0.2, 1.5, true})
T('pauseSound/resumeSound', function() local playing = "return game.modchartSounds.get('snd').playing;" pauseSound('snd') local a = runHaxeCode(playing) resumeSound('snd') return {a, runHaxeCode(playing)} end, {false, true})
T('sound filters', function() addSoundFilter('snd', 'lp', 'lowpass', 500, 1) setSoundFilter('snd', 'lp', 'cutoffFrequency', 400) local a = getSoundFilter('snd', 'lp', 'cutoffFrequency') removeSoundFilter('snd', 'lp') return a end, 400)
T('getSoundPeak', function() return type(getSoundPeak('snd')) end, 'number')
W('soundFadeIn', function() setSoundPitch('snd', 0.5) soundFadeIn('snd', 0.1, 0, 0.6) end, 0.4, function() return getSoundVolume('snd') end, 0.6)
W('soundFadeOut', function() soundFadeOut('snd', 0.1, 0.1) end, 0.4, function() return getSoundVolume('snd') end, 0.1)
W('soundFadeCancel', function() setSoundVolume('snd', 0.5) soundFadeIn('snd', 5, 0.5, 1) soundFadeCancel('snd') end, 0.3, function() return getSoundVolume('snd') < 0.6 end, true)
T('stopSound', function() stopSound('snd') return luaSoundExists('snd') end, false)
W('onSoundFinished', function() playSound('setest', 0.1, 'end') setSoundPitch('end', 3) end, 1.2, function() return got['sound end'] end, true)
T('musicFadeIn/Out', function() musicFadeIn(0.1, 0.9, 1) musicFadeOut(0.1, 1) return true end, true)
----------------------------------------------------------------- shaders
T('initLuaShader/setSpriteShader', function() initLuaShader('setest') setSpriteShader('p', 'setest') return getProperty('p.shader') ~= nil or runHaxeCode("return game.modchartSprites.get('p').shader != null;") end, true)
T('shader float', function() setShaderFloat('p', 'uFloat', 1.5) return getShaderFloat('p', 'uFloat') end, 1.5)
T('shader int', function() setShaderInt('p', 'uInt', 3) return getShaderInt('p', 'uInt') end, 3)
T('shader bool', function() setShaderBool('p', 'uBool', true) return getShaderBool('p', 'uBool') end, true)
T('shader arrays', function() setShaderFloatArray('p', 'uVec', {1, 2, 3}) setShaderIntArray('p', 'uIVec', {4, 5}) setShaderBoolArray('p', 'uBVec', {true, false}) return {getShaderFloatArray('p', 'uVec'), getShaderIntArray('p', 'uIVec'), getShaderBoolArray('p', 'uBVec')} end, {{1, 2, 3}, {4, 5}, {true, false}})
T('setShaderSampler2D', function() setShaderSampler2D('p', 'uImage', 'setest') return runHaxeCode("return game.modchartSprites.get('p').shader.data.uImage.input != null;") end, true)
T('removeSpriteShader', function() removeSpriteShader('p') return runHaxeCode("return game.modchartSprites.get('p').shader == null;") end, true)
T('addShaderToCam/removeCamShader', function() local count = 'return game.camOther.filters == null ? 0 : game.camOther.filters.length;' addShaderToCam('other', 'setest', 'one') local a = runHaxeCode(count) removeCamShader('other', 'one') return {a, runHaxeCode(count)} end, {1, 0})
T('clearCamShaders', function() addShaderToCam('other', 'setest') clearCamShaders('other') return runHaxeCode('return game.camOther.filters == null ? 0 : game.camOther.filters.length;') end, 0)
----------------------------------------------------------------- input, where nothing is pressed
T('keyboard', function() return {keyboardJustPressed('F9'), keyboardPressed('F9'), keyboardReleased('F9')} end, {false, false, false})
T('keys', function() return {keyJustPressed('reset'), keyPressed('reset'), keyReleased('reset')} end, {false, false, false})
T('mouse', function() return {mouseClicked('middle'), mousePressed('middle'), mouseReleased('middle')} end, {false, false, false})
T('mouse position', function() return {type(getMouseX('hud')), type(getMouseY('hud'))} end, {'number', 'number'})
T('gamepad', function() return {anyGamepadJustPressed('A'), anyGamepadPressed('A'), anyGamepadReleased('A'), gamepadJustPressed(0, 'A'), gamepadPressed(0, 'A'), gamepadReleased(0, 'A'), gamepadAnalogX(0), gamepadAnalogY(0)} end, {false, false, false, false, false, false, 0, 0})
T('touch, nothing touched', function()
	local r = {}
	for _, touch in {'JustPressed', 'Pressed', 'JustReleased'} do
		r[#r + 1] = _G['touchPad'..touch]('buttonA') or false
		r[#r + 1] = _G['touch'..touch..'Object']('p') r[#r + 1] = _G['touch'..touch..'ObjectComplex']('p')
	end
	r[#r + 1] = touchPadReleased('buttonA') or false
	r[#r + 1] = touchOverlapsObject('p') r[#r + 1] = touchOverlapsObjectComplex('p')
	touchReleasedObject('p') touchReleasedObjectComplex('p') -- true when nothing is touched on some devices
	for _, button in {'JustPressed', 'Pressed', 'JustReleased'} do r[#r + 1] = _G['extraButton'..button]('SINGLE') or false end
	extraButtonReleased('SINGLE')
	return r
end, {false, false, false, false, false, false, false, false, false, false, false, false, false, false, false})
T('addTouchPad/removeTouchPad', function() addTouchPad('LEFT_FULL', 'A_B') addTouchPadCamera() removeTouchPad() return runHaxeCode('return game.luaTouchPad == null;') end, true)
----------------------------------------------------------------- scripts
T('addLuaScript/isRunning', function() addLuaScript('extra/sub') return {isRunning('extra/sub'), isRunning('extra/nope')} end, {true, false})
T('globals of another script', function() local a = getGlobalFromScript('extra/sub', 'sv') setGlobalFromScript('extra/sub', 'sv', 9) return {a, getGlobalFromScript('extra/sub', 'sv')} end, {5, 9})
T('callScript', function() callScript('extra/sub', 'keep', {4}) return getGlobalFromScript('extra/sub', 'kept') end, 8)
T('getRunningScripts', function() for _, s in pairs(getRunningScripts()) do if tostring(s):find('extra/sub') then return true end end return false end, true)
T('callOnLuas/callOnScripts', function() callOnLuas('keep', {5}) local a = getGlobalFromScript('extra/sub', 'kept') callOnScripts('keep', {6}) return {a, getGlobalFromScript('extra/sub', 'kept')} end, {10, 12})
T('setOnLuas/setOnScripts', function() setOnLuas('gv', 6) local a = getGlobalFromScript('extra/sub', 'gv') setOnScripts('gv', 7) return {a, getGlobalFromScript('extra/sub', 'gv')} end, {6, 7})
T('removeLuaScript', function() removeLuaScript('extra/sub') return isRunning('extra/sub') end, false)
T('close', function() called.close = true addLuaScript('extra/closer') return isRunning('extra/closer') end, false)
T('scripts of the stage, event and note type', function() local r = {} for _, n in {'se-stage', 'SE Event', 'SE Note'} do r[#r + 1] = getVar(n..' lua') r[#r + 1] = getVar(n..' hx') end return r end, {true, true, true, true, true, true})
T('addHScript/callOnHScript/setOnHScript', function() addHScript('extra/subh') setOnHScript('seValue', 3) callOnHScript('seSet', {4}) return getVar('seSet') end, 12)
T('removeHScript', function() return removeHScript('extra/subh') end, true)
T('runHaxeCode', function() return {runHaxeCode('return 1 + 2;'), runHaxeCode('return v;', {v = 7}), runHaxeCode('function f(a, b) { return a * b; }', nil, 'f', {3, 4})} end, {3, 7, 12})
T('runHaxeFunction', function() return runHaxeFunction('f', {5, 6}) end, 30)
T('addHaxeLibrary', function() addHaxeLibrary('FlxSort', 'flixel.util') return runHaxeCode('return FlxSort != null;') end, true)
T('Haxe calls Lua', function() return runHaxeCode("return parentLua.call('seEcho', ['x']);") end, 'x')
T('createCallback', function() runHaxeCode("createCallback('fromHaxe', function(a) return a * 10);") return fromHaxe(4) end, 40)
for _, v in {1, 1.5, -7, 123456789012, 'text', '', 'çığ 日本', true, false} do T('through Haxe and back: '..tostring(v), function() return runHaxeCode('return v;', {v = v}) end, v) end
T('tables through Haxe and back', function() return runHaxeCode('return v;', {v = {a = 1, b = {c = 'x', d = {1, 2}}}}) end, {a = 1, b = {c = 'x', d = {1, 2}}})
T('debugPrint', function() debugPrint('SE Tests: debugPrint', 'LIME') return true end, true)
T('changeDiscordPresence', function() if changeDiscordPresence then changeDiscordPresence('SE Tests', 'running') changeDiscordClientID() end return true end, true)
----------------------------------------------------------------- mods made for Psych Engine 0.6.3
T('0.6.3: ClientPrefs', function() local a = getPropertyFromClass('ClientPrefs', 'downScroll') setPropertyFromClass('ClientPrefs', 'downScroll', not a) local b = getPropertyFromClass('backend.ClientPrefs', 'data.downScroll') setPropertyFromClass('ClientPrefs', 'downScroll', a) return {b == not a, type(getPropertyFromClass('ClientPrefs', 'globalAntialiasing')), type(getPropertyFromClass('ClientPrefs', 'keyBinds', true)), runHaxeCode('var a = ClientPrefs.downScroll; ClientPrefs.downScroll = !a; var b = ClientPrefs.data.downScroll != a; ClientPrefs.downScroll = a; return b;')} end, {true, 'boolean', 'table', true})
T('0.6.3: classes without a package', function() return {getPropertyFromClass('PlayState', 'curStage'), type(getPropertyFromClass('Conductor', 'stepCrochet')), getPropertyFromClass('GameOverSubstate', 'loopSoundName'), getPropertyFromClass('states.GameOverSubstate', 'loopSoundName'), getPropertyFromClass('Note', 'swagWidth'), callMethodFromClass('CoolUtil', 'capitalize', {'abc'})} end, {'se-stage', 'number', 'gameOver', 'gameOver', 112, 'Abc'})
T('0.6.3: camFollowPos', function() setProperty('camFollowPos.x', 500) setProperty('camFollowPos.y', 400) return {getProperty('camFollowPos.x'), getProperty('camGame.scroll.x') + screenWidth / 2, getProperty('camFollowPos.y')} end, {500, 500, 400})
T('0.6.3: healthBarBG/timeBarBG', function() setProperty('healthBarBG.alpha', 0.5) setProperty('timeBarBG.visible', false) local r = {getProperty('healthBar.bg.alpha'), getProperty('timeBar.bg.visible')} setProperty('healthBarBG.alpha', 1) setProperty('timeBarBG.visible', true) return r end, {0.5, false})
W('0.6.3: tween of healthBarBG', function() doTweenAlpha('bgt', 'healthBarBG', 0.25, 0.05, 'linear') end, 0.4, function() local a = getProperty('healthBarBG.alpha') setProperty('healthBarBG.alpha', 1) return a end, 0.25)
T('0.6.3: sicks, goods, bads, shits', function() setProperty('sicks', 7) return {getProperty('sicks'), type(getProperty('goods')), type(getProperty('bads')), type(getProperty('shits'))} end, {7, 'number', 'number', 'number'})
T('0.6.3: debugPrint with more texts', function() debugPrint('SE ', 'Tests ', 1, ' ', true) return runHaxeCode('for (t in game.luaDebugGroup.members) if (t != null && t.text == "SE Tests 1 true") return true; return false;') end, true)
T('0.6.3: order around the HUD', function()
	sprite('hud1') local strums = getObjectOrder('strumLineNotes') setObjectOrder('hud1', strums)
	local below = getObjectOrder('hud1') < getObjectOrder('strumLineNotes')
	setObjectOrder('hud1', getObjectOrder('healthBar') + 1)
	return {below, getObjectOrder('hud1') > getObjectOrder('healthBar'), getObjectOrder('strumLineNotes') > getObjectOrder('gfGroup')}
end, {true, true, true})
T('0.6.3: behind and in front of another object', function()
	for _, t in {'o1', 'o2', 'o3'} do sprite(t) end
	local function order() local l = {'o1', 'o2', 'o3'} table.sort(l, function(a, b) return callMethod('members.indexOf', {instanceArg(a)}) < callMethod('members.indexOf', {instanceArg(b)}) end) return table.concat(l, ' ') end
	setObjectOrder('o3', getObjectOrder('o2')) local a = order()
	setObjectOrder('o1', getObjectOrder('o2')) return {a, order()}
end, {'o1 o3 o2', 'o3 o2 o1'})
T('0.6.3: moving a part of the HUD', function() setObjectOrder('scoreTxt', getObjectOrder('hud1') + 1) return {getObjectOrder('scoreTxt') > getObjectOrder('hud1'), runHaxeCode('return game.scoreTxt.camera == game.camHUD;'), runHaxeCode('return game.members.indexOf(game.scoreTxt) >= 0;')} end, {true, true, true})
T('0.6.3: LuaJIT libraries', function() return {bit.band(6, 3), bit.bor(4, 1), bit.lshift(1, 31), debug.getinfo(1).short_src:find('tests') ~= nil, type(collectgarbage('count')), io.open('x') == nil} end, {2, 5, -2147483648, true, 'number', true})
T('0.6.3: skins with colors of their own', function()
	local note = 'var n = Note.getNote(0, 1); '
	return runHaxeCode(note..'var a = n.rgbShader.enabled; n.texture = "NOTE_assets"; var b = n.rgbShader.enabled; n.texture = "noteSkins/NOTE_assets"; var c = n.rgbShader.enabled; n.destroy(); return [a, b, c];')
end, {true, false, true})
T('0.6.3: strums and colorSwap', function()
	local before = getPropertyFromGroup('playerStrums', 0, 'texture')
	setPropertyFromGroup('playerStrums', 0, 'texture', 'NOTE_assets') setPropertyFromGroup('playerStrums', 0, 'colorSwap.hue', 0.5)
	local r = {getPropertyFromGroup('playerStrums', 0, 'useRGBShader'), getPropertyFromGroup('playerStrums', 0, 'colorSwap.hue')}
	setPropertyFromGroup('playerStrums', 0, 'texture', before)
	r[3] = getPropertyFromGroup('playerStrums', 0, 'useRGBShader')
	return r
end, {false, 0.5, true})
W('tweens without an ease', function() doTweenX('ne', 'p', 44, 0.05) noteTweenAngle('nn', 4, 10, 0.05) end, 0.4, function() local a = getPropertyFromGroup('strumLineNotes', 4, 'angle') setPropertyFromGroup('strumLineNotes', 4, 'angle', 0) return {getProperty('p.x'), a} end, {44, 10})
W('openCustomSubstate', function() makeLuaSprite('cs') makeGraphic('cs', 10, 10) openCustomSubstate('seSub', true) end, 0.6, function() return {got.custom, insertToCustomSubstate('cs'), getProperty('paused')} end, {'seSub create post update', true, true})
W('closeCustomSubstate', function() closeCustomSubstate() end, 0.5, function() return {got.custom:sub(-7), getProperty('paused'), closeCustomSubstate()} end, {'destroy', false, false})
----------------------------------------------------------------- mods made for Psych Engine 1.0
T('1.0: camera scroll', function() setCameraScroll(640, 360) addCameraScroll(10, 5) return {getCameraScrollX(), getCameraScrollY()} end, {650, 365})
T('1.0: camera follow point', function() setCameraFollowPoint(300, 200) addCameraFollowPoint(1, 2) return {getCameraFollowX(), getCameraFollowY(), getProperty('camFollow.x')} end, {301, 202, 301})
T('1.0: loadMultipleFrames', function() makeLuaSprite('mf') loadMultipleFrames('mf', {'setest', 'alphabet'}) return getProperty('mf.frames.frames.length') > 4 end, true)
T('1.0: animation indices in tables', function() sheet('it') addAnimationByIndices('it', 'x', 'jump', {0, 1}, 24) playAnim('it', 'x') return getProperty('it.animation.curAnim.numFrames') end, 2)
T('1.0: makeFlxAnimateSprite/loadAnimateAtlas', function() makeFlxAnimateSprite('fa', 5, 6) loadAnimateAtlas('fa', 'characters/BOYFRIEND') addAnimationBySymbol('fa', 'idle', 'BF idle dance', 24, true) playAnim('fa', 'idle') return {getProperty('fa.x'), getProperty('fa.anim.curAnim.name')} end, {5, 'idle'})
T('1.0: removeFromGroup by tag', function() makeLuaSprite('gt') addToGroup('grpNoteSplashes', 'gt') local n = getProperty('grpNoteSplashes.length') removeFromGroup('grpNoteSplashes', -1, 'gt', false) return {n - getProperty('grpNoteSplashes.length'), luaSpriteExists('gt')} end, {1, true})
T('1.0: values that are objects', function() setProperty('p.camera', instanceArg('camOther'), false, true) return runHaxeCode("return game.modchartSprites.get('p').camera == game.camOther;") end, true)
T('1.0: arguments that can be left out', function() makeLuaText('lt') triggerEvent('Hey!') startTween('nt', 'p', {x = 1}, 0.01) return {getTextString('lt'), mouseClicked(), type(getMouseX())} end, {'', false, 'number'})
T('1.0: variables', function() return {type(deaths), modFolder ~= nil, type(totalPlayed), type(totalNotesHit), type(scoreZoom), loadedSongName, difficultyNameTranslation == difficultyName} end, {'number', true, 'number', 'number', 'boolean', 'SE Tests', true})
T('1.0: updateScoreText', function() setScore(1234) updateScoreText() return getTextString('scoreTxt'):find('1,?234') ~= nil end, true)
T('1.0: no achievements or translations here', function() return {achievementExists('x'), unlockAchievement('x'), isAchievementUnlocked('x'), getAchievementScore('x'), setAchievementScore('x', 1), addAchievementScore('x', 1), getTranslationPhrase('k', 'Hi {1}', {'you'}), getFileTranslation('f')} end, {false, false, false, 0, 0, 0, 'Hi you', 'f'})
----------------------------------------------------------------- engine
T('changeNoteSkin', function() local before = getPropertyFromGroup('opponentStrums', 0, 'texture') changeNoteSkin(false, 'NOTE_assets') local a = getPropertyFromGroup('opponentStrums', 0, 'texture') changeNoteSkin(false, before) return {a, getPropertyFromGroup('opponentStrums', 0, 'texture') == before} end, {'NOTE_assets', true})
W('setSongTime', function() got.time = getSongPosition() + 3000 setSongTime(got.time) end, 0.3, function() return getSongPosition() >= got.time - 50 end, true)
----------------------------------------------------------------- flixel-addons, funkin.vis
got.top = 0 -- The highest a bar was, as the song is quiet at times
T('makeLuaBackdrop/setVelocity', function() makeLuaBackdrop('bd', 'setest', 'x', 5) setObjectCamera('bd', 'other') addLuaSprite('bd', true) setVelocity('bd', 100, 0) return {getProperty('bd.spacing.x'), getProperty('bd.velocity.x'), runHaxeCode('return Std.string(getVar("bd").repeatAxes);')} end, {5, 100, '1'})
W('a backdrop scrolls', function() end, 0.3, function() local x = getProperty('bd.x') removeLuaSprite('bd') return {x ~= 0, getProperty('bd.x') == nil} end, {true, true})
T('makeSkewedLuaSprite', function() makeSkewedLuaSprite('sk', 'setest', 3, 4, 10, 20) addLuaSprite('sk') setProperty('sk.skew.x', 15) local r = {getProperty('sk.x'), getProperty('sk.skew.x'), getProperty('sk.skew.y'), getProperty('sk.width')} removeLuaSprite('sk') return r end, {3, 15, 20, 64})
W('makeLuaTrail', function() makeLuaTrail('tr', 'dad', 3, 0.05) makeLuaTrail('tr2', 'boyfriend', 2, 0.05) got.dad = {getProperty('dad.x'), getProperty('dad.alpha'), getProperty('dad.offset.x')} end, 0.6,
	function() return {getProperty('tr.ghosts.length'), getProperty('tr2.ghosts.length'), getObjectOrder('tr') < getObjectOrder('dadGroup'), getProperty('dad.x') == got.dad[1], getProperty('dad.alpha') == got.dad[2]} end, {3, 2, true, true, true})
T('removing a trail', function() removeLuaSprite('tr') removeLuaSprite('tr2') return {getProperty('tr.x') == nil, makeLuaTrail('tr3', 'nobody')} end, {true, false})
W('makeLuaTypeText/startTypeText', function() makeLuaTypeText('ty', 'Hello', 300, 5, 5) setTextSize('ty', 20) addLuaText('ty') startTypeText('ty', 0.02, 'setest') end, 0.8, function() return {getTextString('ty'), got.typed, getTextSize('ty')} end, {'Hello', 'ty', 20})
W('resetTypeText/skipTypeText', function() resetTypeText('ty', 'Something else') startTypeText('ty', 5) got.before = getTextString('ty') skipTypeText('ty') end, 0.2, function() local t = getTextString('ty') removeLuaText('ty') return {got.before, t} end, {'', 'Something else'})
W('a visualizer while muted', function() makeLuaVisualizer('vm', 10, 20, 160, 90, 8) addLuaSprite('vm', true) setPropertyFromClass('flixel.FlxG', 'sound.muted', true) end, 0.6, function() local top = 0 for i = 0, 7 do top = math.max(top, getProperty('vm.members['..i..'].scale.y')) end setPropertyFromClass('flixel.FlxG', 'sound.muted', false) removeLuaSprite('vm') return top end, 0)
W('a visualizer at half the volume', function()
	makeLuaVisualizer('vh', 10, 20, 160, 90, 8) addLuaSprite('vh', true) oldVolume = getPropertyFromClass('flixel.FlxG', 'sound.volume') setPropertyFromClass('flixel.FlxG', 'sound.volume', 0.0316)
	got.top = 0 got.sample = function() for i = 0, 7 do got.top = math.max(got.top, getProperty('vh.members['..i..'].scale.y')) end end -- The song is quiet at times
end, 1, function() got.sample = nil setPropertyFromClass('flixel.FlxG', 'sound.volume', oldVolume) removeLuaSprite('vh') return got.top > 0 and got.top <= 45.1 end, true)
W('makeLuaVisualizer', function() makeLuaVisualizer('vi', 10, 20, 160, 90, 8, 'FF0000') setObjectCamera('vi', 'hud') addLuaSprite('vi', true) end, 1, function()
	local r = {getProperty('vi.length'), got.top > 0 and got.top <= 90, getProperty('vi.members[0].color')} removeLuaSprite('vi') return r
end, {8, true, -65536})
----------------------------------------------------------------- shapes, bars, particles and drawing
local function props(tag, ...) local r = {} for _, name in ipairs({...}) do r[#r + 1] = getProperty(tag..'.'..name) end return r end
T('makeLuaPieDial', function() makeLuaPieDial('pd', 5, 6, 20, 'FF0000', true, 5) setProperty('pd.amount', 0.5) addLuaSprite('pd') local r = props('pd', 'x', 'y', 'amount', 'width') removeLuaSprite('pd') return r end, {5, 6, 0.5, 40})
T('makeLuaRadialGauge', function() makeLuaRadialGauge('rg', 5, 6, nil, 20) makeLuaRadialGauge('ri', 0, 0, 'setest') setProperty('rg.amount', 0.25) addLuaSprite('rg') local r = {getProperty('rg.amount'), getProperty('rg.width'), getProperty('ri.width')} removeLuaSprite('rg') removeLuaSprite('ri') return r end, {0.25, 40, 64})
W('makeLuaStarField', function() makeLuaStarField('s2', 1, 2, 200, 100, 30) makeLuaStarField('s3', 0, 0, 0, 0, 30, true) setObjectCamera('s2', 'other') addLuaSprite('s2', true) addLuaSprite('s3') end, 0.2, function() local r = {getProperty('s2.width'), getProperty('s3.width') == screenWidth} removeLuaSprite('s2') removeLuaSprite('s3') return r end, {200, true})
W('makeLuaSliceSprite', function() makeLuaSliceSprite('sl', 'setest', 5, 6, 200, 100, 8, 8, 16, 16) setObjectCamera('sl', 'other') addLuaSprite('sl', true) end, 0.1, function() local r = props('sl', 'x', 'y', 'width', 'height') removeLuaSprite('sl') return r end, {5, 6, 200, 100})
W('makeLuaTiledSprite', function() makeLuaTiledSprite('ti', 'setest', 5, 6, 300, 90) setProperty('ti.scrollX', 12) setObjectCamera('ti', 'other') addLuaSprite('ti', true) end, 0.1, function() local r = props('ti', 'x', 'y', 'width', 'height', 'scrollX') removeLuaSprite('ti') return r end, {5, 6, 300, 90, 12})
W('makeLuaClothSprite', function() makeLuaClothSprite('cl', 'setest', 300, 100, 4, 4, 'left') setProperty('cl.meshVelocity.y', 100) setObjectCamera('cl', 'other') addLuaSprite('cl', true) end, 0.3, function() local r = props('cl', 'x', 'columns', 'meshVelocity.y') removeLuaSprite('cl') return r end, {300, 4, 100})
T('makeLuaGradient', function() makeLuaGradient('gr', 5, 6, 20, 30, {'FF0000', '0000FF'}) addLuaSprite('gr') local r = {getProperty('gr.width'), getProperty('gr.height'), getPixelColor('gr', 2, 0) ~= getPixelColor('gr', 2, 29)} removeLuaSprite('gr') return r end, {20, 30, true})
W('makeLuaArrow/Lightning/Donut/Grid', function()
	makeLuaArrow('ar', 300, 100, 200, 150, 'FF0000') makeLuaLightning('li', 10, 20, 100, 200) makeLuaDonut('do', 30, 40, 50, 20, '00FF00') makeLuaGrid('gd', 5, 6, 20, 10, 3, 4)
	for _, tag in ipairs({'ar', 'li', 'do', 'gd'}) do setObjectCamera(tag, 'other') addLuaSprite(tag, true) end
end, 0.2, function() local r = {getProperty('ar.x'), getProperty('ar.y'), getProperty('li.x'), getProperty('do.y'), getProperty('gd.width') >= 60} for _, tag in ipairs({'ar', 'li', 'do', 'gd'}) do removeLuaSprite(tag) end return r end, {200, 100, 10, 40, true})
T('makeLuaBar', function() makeLuaBar('br', 5, 6, 80, 12, '000000', 'FF0000', 'right_to_left', 10, 20) addLuaSprite('br') local full = getProperty('br.value') setProperty('br.value', 15) local r = {full, getProperty('br.percent'), getProperty('br.width'), getProperty('br.height')} removeLuaSprite('br') return r end, {20, 50, 80, 12})
T('makeLuaImageBar', function() makeLuaImageBar('bi', 5, 6, 'setest', 'setest', 'bottom_to_top') addLuaSprite('bi') local r = props('bi', 'value', 'width', 'height') removeLuaSprite('bi') return r end, {100, 64, 32})
W('every direction of a bar', function() for i, way in ipairs({'left_to_right', 'right_to_left', 'top_to_bottom', 'bottom_to_top', 'horizontal_inside_out', 'horizontal_outside_in', 'vertical_inside_out', 'vertical_outside_in'}) do makeLuaBar('b'..i, 0, i * 20, 80, 12, '000000', 'FF0000', way) addLuaSprite('b'..i) setProperty('b'..i..'.value', 30) end end, 0.1, function() local r = getProperty('b8.percent') for i = 1, 8 do removeLuaSprite('b'..i) end return r end, 30)
W('makeLuaEmitter/startLuaEmitter', function()
	makeLuaEmitter('em', 100, 100, 'setest', 20) setProperty('em.width', 300) setProperty('em.launchAngle.min', 80) setProperty('em.speed.start.max', 200) setProperty('em.lifespan.min', 0.2) setProperty('em.lifespan.max', 0.2) setProperty('em.scale.start.min.x', 0.5) setProperty('em.acceleration.start.min.y', 50) setProperty('em.alpha.end.min', 0)
	setObjectCamera('em', 'other') addLuaSprite('em', true) got.started = startLuaEmitter('em', false, 0.02)
end, 0.5, function() return {got.started, getProperty('em.emitting'), getProperty('em.length') > 3, getProperty('em.width'), getProperty('em.launchAngle.min'), getProperty('em.scale.start.min.x'), getProperty('em.camera') ~= nil} end, {true, true, true, 300, 80, 0.5, true})
W('stopLuaEmitter', function() got.stopped = stopLuaEmitter('em') end, 0.5, function() local r = {got.stopped, getProperty('em.emitting'), callMethod('em.countLiving', {})} removeLuaSprite('em') r[4] = getProperty('em.x') == nil r[5] = startLuaEmitter('em') r[6] = stopLuaEmitter('s') return r end, {true, false, 0, true, false, false})
W('an explosion of particles', function() makeLuaEmitter('ex', 100, 100, nil, 12, 'FF0000') addLuaSprite('ex', true) startLuaEmitter('ex', true, 0, 5) end, 0.1, function() local r = {callMethod('ex.countLiving', {}), getProperty('ex.emitting')} removeLuaSprite('ex') return r end, {5, false})
T('makeLuaCanvas and drawing', function()
	makeLuaCanvas('ca', 5, 6, 100, 80) addLuaSprite('ca')
	local r = {getPixelColor('ca', 10, 10)}
	canvasRect('ca', 0, 0, 40, 40, 'FF0000') r[2] = getPixelColor('ca', 10, 10)
	canvasCircle('ca', 70, 20, 15, '00FF00') r[3] = getPixelColor('ca', 70, 20)
	canvasEllipse('ca', 50, 45, 40, 30, '0000FF') r[4] = getPixelColor('ca', 70, 60)
	canvasTriangle('ca', 0, 45, 30, 'FFFF00') r[5] = getPixelColor('ca', 17, 70)
	canvasPolygon('ca', {0, 0, 20, 0, 0, 20}, 'FF00FF') r[6] = getPixelColor('ca', 3, 3)
	canvasLine('ca', 0, 42, 100, 42, 'FFFFFF', 4) r[7] = getPixelColor('ca', 45, 42)
	canvasRect('ca', 0, 0, 40, 40, 'FF0000', 6, '0000FF', 4) r[8] = getPixelColor('ca', 20, 1)
	r[9] = clearCanvas('ca') r[10] = getPixelColor('ca', 10, 10) r[11] = canvasLine('nothing', 0, 0, 1, 1)
	removeLuaSprite('ca') return r
end, {0, -65536, -16711936, -16776961, -256, -65281, -1, -16776961, true, 0, false})
----------------------------------------------------------------- effects and filters
W('makeLuaEffectSprite/addSpriteEffect', function()
	sheet('fxs') playAnim('fxs', 'walk') got.fx = {makeLuaEffectSprite('fx', 'fxs')} setObjectCamera('fx', 'other') addLuaSprite('fx', true)
	for _, name in ipairs({'wave', 'glitch', 'outline', 'rainbow', 'shake', 'trail'}) do table.insert(got.fx, addSpriteEffect('fx', name)) end
	table.insert(got.fx, addSpriteEffect('fx', 'wave', {strength = 4, speed = 1})) table.insert(got.fx, addSpriteEffect('fx', 'outline', {color = 'FF0000', thickness = 3}))
end, 0.4, function() return {got.fx, getProperty('fxs.visible'), getProperty('fx.effects.length'), addSpriteEffect('fx', 'nothing'), addSpriteEffect('s', 'wave')} end, {{true, true, true, true, true, true, true, true, true}, false, 8, false, false})
T('removeSpriteEffects', function() local r = {removeSpriteEffects('fx'), getProperty('fx.effects.length'), removeSpriteEffects('s'), makeLuaEffectSprite('f2', 'nobody')} removeLuaSprite('fx') removeLuaSprite('fxs') return r end, {true, 0, false, false})
T('addCameraFilter/removeCameraFilter', function()
	local count = 'return game.camOther.filters == null ? 0 : game.camOther.filters.length;'
	addShaderToCam('other', 'setest')
	local r = {addCameraFilter('blur', 'other', 'blur', {blurX = 2}), addCameraFilter('glow', 'other', 'glow'), addCameraFilter('blur', 'other', 'dropshadow', {color = 'FF0000', distance = 8})}
	r[4] = addCameraFilter('gray', 'other', 'colormatrix', {matrix = {0.3, 0.6, 0.1, 0, 0, 0.3, 0.6, 0.1, 0, 0, 0.3, 0.6, 0.1, 0, 0, 0, 0, 0, 1, 0}})
	r[5] = addCameraFilter('bad', 'other', 'colormatrix') r[6] = addCameraFilter('bad', 'other', 'nothing') r[7] = runHaxeCode(count)
	r[8] = removeCameraFilter('blur') r[9] = removeCameraFilter('blur') r[10] = runHaxeCode(count)
	removeCameraFilter('glow') removeCameraFilter('gray') r[11] = runHaxeCode(count) clearCamShaders('other') return r
end, {true, true, true, true, false, false, 4, true, false, 3, 1})
W('setSpriteFilter', function() sheet('sf') playAnim('sf', 'walk') got.width = getProperty('sf.width') got.x = getProperty('sf.x') got.sf = {setSpriteFilter('sf', 'glow', {color = 'FFCC00', blurX = 6, blurY = 6}), setSpriteFilter('sf', 'blur'), setSpriteFilter('sf', 'nothing'), setSpriteFilter('nobody', 'blur')} end, 0.2,
	function() return {got.sf, getProperty('sf.width') == got.width, getProperty('sf.animation.curAnim.name'), runHaxeCode("return Type.getClassName(Type.getClass(game.modchartSprites.get('sf').frames));")} end, {{true, true, false, false}, true, 'walk', 'flixel.graphics.frames.FlxFilterFrames'})
T('removeSpriteFilter', function() local r = {removeSpriteFilter('sf'), removeSpriteFilter('sf'), getProperty('sf.width') == got.width, getProperty('sf.x') == got.x} removeLuaSprite('sf') return r end, {true, false, true, true})
----------------------------------------------------------------- moving along paths, flickering
W('doTweenCircle', function() sprite('mo', 0, 0) got.mo = {doTweenCircle('mc', 'mo', 300, 200, 50, 0, true, 0.2), doTweenCircle('mx', 'nobody', 0, 0, 5)} end, 0.5, function() return {got.mo, getProperty('mo.x'), getProperty('mo.y'), got['tween mc']} end, {{true, false}, 350, 200, true})
W('doTweenPath', function() got.mo = {doTweenPath('mp', 'mo', {0, 0, 50, 60, 70, 80}, 0.2), doTweenPath('mx', 'mo', {0, 0}), doTweenPath('mx', 'mo', {0, 0, 1, 1}, 1, 'linear', true)} end, 0.5, function() return {got.mo, getProperty('mo.x'), getProperty('mo.y'), got['tween mp']} end, {{true, false, false}, 70, 80, true})
W('doTweenPath, curved', function() doTweenPath('mq', 'mo', {0, 0, 100, 0, 100, 100}, 0.2, 'quadOut', true) end, 0.5, function() return {getProperty('mo.x'), getProperty('mo.y'), got['tween mq']} end, {100, 100, true})
W('doTweenShake', function() got.ox = getProperty('mo.offset.x') got.mo = doTweenShake('ms', 'mo', 0.1, 0.2, 'x') end, 0.5, function() return {got.mo, getProperty('mo.offset.x') == got.ox, got['tween ms']} end, {true, true, true})
W('flickerObject', function() got.fl = {flickerObject('mo', 0.2, 0.02, false), flickerObject('nobody')} end, 0.5, function() return {got.fl, getProperty('mo.visible')} end, {{true, false}, false})
W('stopFlicker', function() setProperty('mo.visible', true) flickerObject('mo', 0, 0.02) got.fl = {stopFlicker('mo'), stopFlicker('nobody')} got.vis = getProperty('mo.visible') end, 0.2, function() local r = {got.fl, getProperty('mo.visible') == got.vis} removeLuaSprite('mo') return r end, {{true, false}, true})
----------------------------------------------------------------- more about sounds
T('sound pan and loop', function() playSound('setest', 0.1, 'pan') local r = {setSoundPan('pan', -0.5), getSoundPan('pan'), setSoundLoop('pan', true), runHaxeCode("return game.modchartSounds.get('pan').looped;"), setSoundPan('nothing', 1), setSoundLoop('nothing', true), getSoundPan('nothing')} stopSound('pan') return r end, {true, -0.5, true, true, false, false, 0})
T('pan of the music', function() local before = getSoundPan() setSoundPan(nil, 0.5) local r = {getSoundPan(), runHaxeCode('return FlxG.sound.music.pan;')} setSoundPan(nil, before) return r end, {0.5, 0.5})
T('assignSubtitles', function() playSound('setest', 0.1, 'sub') local on = getPropertyFromClass('backend.ClientPrefs', 'data.subtitles') local r = {assignSubtitles('nothing', 'sub') == on, assignSubtitles('nothing', 'no sound')} stopSound('sub') return r end, {true, false})
----------------------------------------------------------------- the window and the device
W('window title, position and size', function() got.window = {getWindowTitle(), getWindowX(), getWindowY(), getWindowWidth(), getWindowHeight()} setWindowTitle('SE Tests ş') setWindowPosition(20, 30) setWindowSize(640, 360) end, 0.5, function()
	local r = {getWindowTitle(), getWindowWidth(), getWindowHeight()}
	setWindowTitle(got.window[1]) setWindowSize(got.window[4], got.window[5]) setWindowPosition(got.window[2], got.window[3])
	return r
end, {'SE Tests ş', 640, 360})
T('window fullscreen, borderless, screen', function() setWindowBorderless(true) setWindowBorderless(false) setWindowFullscreen(isWindowFullscreen()) return {type(isWindowFullscreen()), getScreenResolutionX() > 0, getScreenResolutionY() > 0} end, {'boolean', true, true})
T('vibrate/vibratePattern', function() vibrate() vibrate(0.05, 0.2, 0.5, 0) vibratePattern({0.05, 0.05, 0.05}, {1, 0, 1}) return true end, true)
T('battery', function() local p = getBatteryPercent() return {p >= -1 and p <= 100, type(isCharging())} end, {true, 'boolean'})
T('clipboard', function() local before = getClipboard() setClipboard('SE Tests') local now = getClipboard() setClipboard(before) return now end, 'SE Tests')
T('vibrateRamp', function() vibrateRamp(0.1, 0.2, 0.05) return true end, true)
T('the device', function() return {type(getDeviceModel()), type(getDeviceVendor()), #getPlatformName() > 0, type(getPlatformVersion()), #getDeviceFormFactor() > 0, isChromebook(), isDeXMode(), isGooglePlayOnPC()} end, {'string', 'string', true, 'string', true, false, false, false})
T('the system', function() local all = getPreferredLanguages() local theme = getSystemTheme() return {type(all), getSystemLanguage() == (all[1] or ''), theme == 'light' or theme == 'dark' or theme == 'unknown'} end, {'table', true, true})
T('getSensorData', function() local a, g = getSensorData(), getSensorData('gyroscope') return {a == nil or #a == 3, g == nil or #g == 3} end, {true, true})
T('setScreenTimeout', function() local get = 'return lime.system.System.allowScreenTimeout;' local before = runHaxeCode(get) setScreenTimeout(false) local r = runHaxeCode(get) setScreenTimeout(before) return r end, false)
T('openURL, only web pages', function() return {openURL('file:///etc/passwd'), openURL('calc.exe'), openURL('javascript:x')} end, {false, false, false})
T('gamepad light and rumble, with none', function() local light = setGamepadLight('FF0000') setGamepadLight() return {type(light), gamepadRumble(0, 1, 1), gamepadRumbleTriggers(0, 1, 1, 50)} end, {'boolean', false, false})
T('gestures', function()
	got.gestures = {}
	for _, name in ipairs({'Start', 'Move', 'End', 'Cancel'}) do _G['onGesture'..name] = function(type, x, y, magnification, rotation, panX, panY) table.insert(got.gestures, {name, type, x, y, magnification, rotation, panX, panY}) end end
	runHaxeCode([[
		import lime.ui.Gesture;
		var gesture = new Gesture();
		gesture.type = Type.createEnum(Type.resolveEnum('lime.ui.GestureType'), 'PAN');
		gesture.x = 1; gesture.y = 2; gesture.magnification = 3; gesture.rotation = 4; gesture.panTranslationX = 5; gesture.panTranslationY = 6;
		for (event in [Gesture.onStart, Gesture.onMove, Gesture.onEnd, Gesture.onCancel]) event.dispatch(gesture);
	]])
	return got.gestures
end, {{'Start', 'pan', 1, 2, 3, 4, 5, 6}, {'Move', 'pan', 1, 2, 3, 4, 5, 6}, {'End', 'pan', 1, 2, 3, 4, 5, 6}, {'Cancel', 'pan', 1, 2, 3, 4, 5, 6}})
----------------------------------------------------------------- os and io
T('os: files and variables', function() local name = os.tmpname() local f = io.open(name, 'w') f:write('x') f:close() local moved = os.rename(name, name..'b') return {moved, os.remove(name..'b'), os.remove(name..'b') == nil, os.getenv('SE_NOT_THERE') == nil, type(os.getenv('PATH') or ''), type(os.time())} end, {true, true, true, true, 'string', 'number'})
T('io: writing and reading', function()
	local name = os.tmpname()
	local f = io.open(name, 'w') f:write('one\n', 2, '\n3.5 rest') f:close()
	f = io.open(name, 'a') f:write('\nlast ş') f:close()
	f = io.open(name) local r = {f:read(), f:read('*n'), f:read('*l'), f:read('*n'), f:read(2), f:seek('set', 0), f:read('*a')} f:close()
	local lines = {} for line in io.lines(name) do lines[#lines + 1] = line end
	r[8], r[9], r[10] = #lines, lines[4], io.type(f)
	os.remove(name)
	return r
end, {'one', 2, '', 3.5, ' r', 0, 'one\n2\n3.5 rest\nlast ş', 4, 'last ş', 'closed file'})
T('io: reading and writing the same file', function()
	local name = os.tmpname()
	local f = io.open(name, 'w+') f:write('abcdef') f:seek('set', 2) f:write('XY') f:seek('set', 0) local a = f:read('*a') f:close()
	f = io.open(name, 'r+') f:write('12') f:seek('set', 0) a = a..' '..f:read('*a') f:close() os.remove(name)
	return a
end, 'abXYef 12XYef')
T('io: bytes, not only text', function() local name = os.tmpname() local all = '' for i = 0, 255 do all ..= string.char(i) end local f = io.open(name, 'wb') f:write(all) f:close() f = io.open(name, 'rb') local back = f:read('*a') f:close() os.remove(name) return {#back, back == all} end, {256, true})
T('loadstring, dofile, loadfile', function() local name = os.tmpname() local f = io.open(name, 'w') f:write('return 6 * 7') f:close() local r = {loadstring('return 1 + ...')(2), dofile(name), loadfile(name)()} os.remove(name) return r end, {3, 42, 42})
T('load', function() local parts = {'return ', '6 * ', '7'} return {load(function() return table.remove(parts, 1) end)(), load('return ...', 'chunk')(3), load('x =') == nil} end, {42, 3, true})
T('require', function() local a = require('extra.module') return {a.name, a == require('extra.module'), pcall(require, 'not.there') == false, require('../../extra/module').name} end, {'extra.module', true, true, 'no name'})
T('bit', function() return {bit.tohex(-1), bit.bswap(1), bit.rol(1, 33), bit.arshift(-8, 1)} end, {'ffffffff', 16777216, 2, -4})
T('string.dump', function() local n = 5 local add = loadstring(string.dump(function(a, b) return a + b end)) return {add(3, 4), pcall(string.dump, print), loadstring((string.dump(add):sub(1, 30))) == nil} end, {7, false, true})
T('debug.sethook', function() local lines = 0 debug.sethook(function() lines = lines + 1 end, 'l') local x = os.time()
	x = x + 1
	debug.sethook() debug.sethook(function() error('too long', 0) end, '', 10000) local ok, why = pcall(function() while true do end end) debug.sethook() return {lines >= 2, ok, why, debug.gethook() == nil} end, {true, false, 'too long', true})
T('debug.getinfo', function() local i = debug.getinfo(1) return {i.source:sub(1, 1), i.short_src:find('tests.lua') ~= nil, i.what, i.currentline > 100} end, {'@', true, 'Lua', true})
T('io: what goes wrong', function() local f, problem = io.open('/not/there') local g, denied = io.open('/not/there', 'w') return {f == nil, problem:find('No such file') ~= nil, g == nil, type(denied), (pcall(io.lines, '/not/there'))} end, {true, true, true, 'string', false})
if buildTarget == 'linux' or buildTarget == 'mac' or buildTarget == 'windows' then
	T('os.execute/io.popen', function() local p = io.popen('echo hi') local out = p:read() p:close() return {out, os.execute('exit 0'), os.execute()} end, {'hi', 0, 1})
end
----------------------------------------------------------------- videos
if playLuaVideoSprite then
	W('playLuaVideoSprite', function() playLuaVideoSprite('v', 'setest', 0, 0, true) end, 1.5, function() return {luaVideoExists('v'), isLuaVideoPlaying('v'), getLuaVideoDuration('v') > 0, getLuaVideoTime('v') > 0} end, {true, true, true, true})
	T('video rate and volume', function() setLuaVideoVolume('v', 0) setLuaVideoRate('v', 0.5) return getLuaVideoRate('v') end, 0.5)
	T('video tracks and subtitles', function() setLuaVideoAudioTrack('v', 1) setLuaVideoSubtitleTrack('v', 0) return {#getLuaVideoAudioTracks('v'), #getLuaVideoSubtitleTracks('v'), getLuaVideoSubtitle('v')} end, {1, 0, ''})
	W('setLuaVideoTime', function() setLuaVideoTime('v', 1) end, 0.3, function() local t = getLuaVideoTime('v') return t >= 0.9 and t < 1.8 end, true)
	W('pauseLuaVideo', function() pauseLuaVideo('v') end, 0.4, function() return isLuaVideoPlaying('v') end, false)
	W('resumeLuaVideo', function() resumeLuaVideo('v') end, 0.4, function() return isLuaVideoPlaying('v') end, true)
	T('removeLuaVideo', function() removeLuaVideo('v') forceRemoveLuaVideo('v') return luaVideoExists('v') end, false)
	W('onVideoFinished', function() playLuaVideoSprite('v2', 'setest') end, 6, function() return {got['video v2'], luaVideoExists('v2')} end, {true, false})
	W('setLuaVideoLooped', function() got.looped = got['video v3'] playLuaVideoSprite('v3', 'setest') setLuaVideoLooped('v3', true) end, 4.5, function() local r = {got['video v3'] == nil, luaVideoExists('v3'), isLuaVideoPlaying('v3'), getLuaVideoTime('v3') < 2.5} removeLuaVideo('v3') return r end, {true, true, true, true})
	W('startVideo', function() got.video = startVideo('setest', true, true) end, 0.8, function() return {got.video, runHaxeCode('return game.videoCutscene != null;')} end, {true, true})
	W('after the video', function() end, 4, function() return true end, true)
end

----------------------------------------------------------------- functions that leave the song, one a visit
local function send(phase)
	runHaxeCode([[
		var t = FlxG.save.data.seTests;
		t.pass += pass; if (fail != '') for (f in fail.split(' ;; ')) t.fail.push('Lua ' + f); for (n in called) t.called.set(n, true); t.engine = engine; t.phase = phase; t.next = phase != 'hscript';
	]], {pass = report.pass, fail = table.concat(report.fail, ' ;; '), called = (function() local l = {} for n in pairs(called) do l[#l + 1] = n end return l end)(), engine = engine, phase = phase})
	report.pass, report.fail = 0, {}
end

local visits = {
	start = function() return true end,
	restarted = function() report.pass += 1 runTimer('se next', 0.5) got.next = function() called.loadSong = true send('loaded') loadSong('se-tests', -1) end end,
	loaded = function() report.pass += 1 runTimer('se next', 0.5) got.next = function()
		judge('startDialogue', true, startDialogue('dialogue', 'setest'), true) callOnHScript('seTalk')
	end end,
	died = function() setProperty('cpuControlled', false) runTimer('se die', 1) end,
	revived = function() report.pass += 1 runTimer('se next', 0.5) got.next = function()
		playMusic('setest', 0.5, true) judge('playMusic', true, getPropertyFromClass('flixel.FlxG', 'sound.music.volume'), 0.5) called.endSong = true send('ended') endSong()
	end end,
	results = function() callOnHScript('sePictures') end,
}

function onSongStart()
	local phase = runHaxeCode('return FlxG.save.data.seTests.phase;')
	local visiting = visits[phase]
	if visiting and visiting() then running = true end
end

-- The HScript half asks for these when it is done
function seRestart() called.restartSong = true send('restarted') restartSong(true) end
function seExit() called.exitSong = true send('exited') exitSong(true) end

function seResults() called.switchScriptedState = true send('finished') switchScriptedState('se_states/libs', {}) end

-- What the pictures are taken of, see scenes.hx
local scenes = {}
local function put(tag, scale) setObjectCamera(tag, 'other') if scale then scaleObject(tag, scale, scale) end addLuaSprite(tag, true) end
local function person(tag, x, y, scale) makeLuaSprite(tag, 'setest', x, y) put(tag, scale or 3) end
function scenes.sprites()
	makeLuaSprite('p box', nil, 40, 40) makeGraphic('p box', 160, 100, 'FF8800') put('p box')
	person('p plain', 240, 40)
	person('p flip', 460, 40) setProperty('p flip.flipX', true) setProperty('p flip.flipY', true)
	person('p angle', 700, 40) setProperty('p angle.angle', 30)
	person('p alpha', 960, 40) setProperty('p alpha.alpha', 0.4)
	person('p color', 40, 200) setProperty('p color.color', getColorFromHex('FF00FF'))
	makeLuaSprite('p back', nil, 260, 190) makeGraphic('p back', 700, 130, '4060A0') put('p back')
	for i, mode in ipairs({'add', 'multiply', 'screen'}) do person('p '..mode, 60 + i * 220, 205) setBlendMode('p '..mode, mode) end
	makeAnimatedLuaSprite('p anim', 'setest', 1010, 190) addAnimationByPrefix('p anim', 'jump', 'jump') playAnim('p anim', 'jump', true) put('p anim', 5)
	makeSkewedLuaSprite('p skew', 'setest', 80, 380, 20, 0) put('p skew', 4)
	makeLuaSprite('p first', nil, 480, 380) makeGraphic('p first', 120, 120, 'FF0000') put('p first')
	makeLuaSprite('p second', nil, 540, 430) makeGraphic('p second', 120, 120, '00FF00') put('p second')
	setObjectOrder('p first', getObjectOrder('p second') + 1)
	person('p clip', 800, 380, 4) runHaxeCode('game.modchartSprites.get("p clip").clipRect = new flixel.math.FlxRect(16, 8, 32, 16);')
	makeLuaSprite('p stretch', 'setest', 40, 590) setGraphicSize('p stretch', 1200, 90) put('p stretch')
end
function scenes.words()
	for i, align in ipairs({'left', 'center', 'right'}) do
		makeLuaText('t '..align, 'Text '..align, 380, 40 + (i - 1) * 410, 250) setTextSize('t '..align, 32) setTextAlignment('t '..align, align)
		setTextColor('t '..align, ({'FFFFFF', 'FFCC00', '00FFFF'})[i]) setObjectCamera('t '..align, 'other') addLuaText('t '..align)
	end
	for i, style in ipairs({'outline', 'shadow', 'none'}) do
		makeLuaText('b '..style, style, 380, 40 + (i - 1) * 410, 330) setTextSize('b '..style, 64) setTextBorder('b '..style, 5, 'FF0000', style) setObjectCamera('b '..style, 'other') addLuaText('b '..style)
	end
	makeLuaText('t wrap', 'A long text that has to go on in the next line, as it does not fit in this one', 500, 40, 460) setTextSize('t wrap', 28) setObjectCamera('t wrap', 'other') addLuaText('t wrap')
end
function scenes.effects()
	makeLuaBackdrop('e back', 'setest') scaleObject('e back', 2, 2) setObjectCamera('e back', 'other') setProperty('e back.alpha', 0.3) addLuaSprite('e back', true)
	person('e shader', 100, 100, 6)
	runHaxeCode([[
		var shader = new flixel.addons.display.FlxRuntimeShader('#pragma header\nvoid main() { vec4 c = flixel_texture2D(bitmap, openfl_TextureCoordv); gl_FragColor = vec4(vec3(c.a) - c.rgb, c.a); }');
		game.modchartSprites.get('e shader').shader = shader;
	]])
	makeLuaCamera('e cam') runHaxeCode([[
		var cam = game.modchartCameras.get('e cam');
		cam.setPosition(640, 60); cam.setSize(560, 300); cam.zoom = 1.5; cam.angle = 10; cam.bgColor = 0xFF204020;
	]])
	makeLuaSprite('e in cam', 'setest', 200, 100) scaleObject('e in cam', 3, 3) setObjectCamera('e in cam', 'e cam') addLuaSprite('e in cam', true)
	person('e filter', 100, 420, 6) runHaxeCode([[ game.camOther.filters = [new openfl.filters.ColorMatrixFilter([1, 0, 0, 0, 0, 0, 0.7, 0, 0, 0, 0, 0, 0.7, 0, 0, 0, 0, 0, 1, 0])]; ]])
end
function seScene(name) scenes[name]() end

local timer = onTimerCompleted
function onTimerCompleted(tag, loops, left)
	timer(tag, loops, left)
	if tag == 'se next' then got.next()
	elseif tag == 'se die' then send('dying') setHealth(0) end
end

local function finish(test, check) local ok, result = pcall(check) judge(test.name, ok, result, test.want) end
function seStep(elapsed)
	if not running then return end
	clock += elapsed
	if got.sample then got.sample() end
	if waiting then
		if clock < waiting.at then return end
		finish(waiting, waiting.check) waiting = nil
		return
	end
	local test = table.remove(queue, 1)
	if test == nil then
		running = false
		send('hscript')
	elseif test.check then
		local ok, e = pcall(test.run)
		if ok then waiting = test test.at = clock + test.delay else judge(test.name, false, e) end
	else finish(test, test.run) end
end
function onUpdate(elapsed)
	if getProperty('vi.length') then for i = 0, 7 do got.top = math.max(got.top, getProperty('vi.members['..i..'].scale.y')) end end
	seStep(elapsed)
end
