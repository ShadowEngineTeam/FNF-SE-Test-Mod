// The part of the mod that lives through every state: it keeps the results and walks through the menus.
import Reflect;
import haxe.ds.StringMap;
import Type;
import flixel.input.keyboard.FlxKey;
import hscript.SScript;
import states.PlayState;
import states.FreeplayState;
import states.StoryMenuState;
import states.MainMenuState;
import states.ModsMenuState;
import states.TitleState;
import substates.Prompt;
import backend.ClientPrefs;
import backend.Funkin;
import backend.input.PreciseInput;

// Callbacks scripts must get. The second list only goes to Lua, the last one needs a touch screen.
// Not here, as the scripts of a state are not loaded yet when it calls them: onNew, onNewPost, onStateCreatePre (global scripts get that one)
final HOOKS = 'eventEarlyTrigger goodNoteHit goodNoteHitPre noteMiss noteMissPress onBeatHit onChangeDifficulty onChangeSelectedButton onChangeSelectedMod onChangeSelection onChangeWeek onCloseSubState onCountdownStarted onCountdownTick onCreate onCreatePost onDestroy onDialogueEnd onDialogueStart onDrawPost onDrawPre onEndSong onEvent onEventPushed onFocusGained onFocusLost onGameOver onGameOverConfirm onGameOverMusicStart onGameOverStart onGameResized onGhostTap onKeyPress onKeyPressPre onKeyRelease onKeyReleasePre onMoveCamera onNO onNextDialogue onOK onOpenSubState onPause onPausePost onRecalculateRating onReloadMods onResume onResumePost onSectionHit onSelectWeek onSkipDialogue onSkipIntro onSongStart onSpawnNote onStartCountdown onStartIntro onStateSwitchPre onStepHit onUpdate onUpdatePost onUpdateScore opponentNoteHit opponentNoteHitPre preUpdateScore';
final LUA_ONLY = 'onSoundFinished onTimerCompleted onTweenCompleted onVideoFinished';
final TOUCH = 'onButtonPress onButtonPressPre onButtonRelease onButtonReleasePre';

function run() return FlxG.save.data.seTests;
function key(name, down) {
	var code = FlxKey.fromStringMap.get(name);
	if (down) { FlxG.keys.getKey(code).press(); PreciseInput.onKeyDown.dispatch(code, PreciseInput.now()); }
	else { FlxG.keys.getKey(code).release(); PreciseInput.onKeyUp.dispatch(code, PreciseInput.now()); }
}
// Presses a key for real, as far as the game can tell
var held = []; // Not a timer, as those stop while the game is paused
function press(name) { key(name, true); held.push([name, 0.08]); }

final SE = { // sepictures.hx adds to it
	mine: null, run: run, press: press, HOOKS: HOOKS, LUA_ONLY: LUA_ONLY, TOUCH: TOUCH,
	judge: (name, ok, got, want) -> {
		if (ok && Std.string(got) == Std.string(want)) run().pass++;
		else run().fail.push('HScript ' + name + ': ' + (ok ? 'got ' + got + ', wanted ' + want : got));
	},
	hooks: (script) -> {
		var r = run(); // Kept here, as reloading the mods destroys this script before the states'
		if (r != null) for (name in (HOOKS + ' ' + TOUCH).split(' ')) script.set(name, Reflect.makeVarArgs((args) -> { r.hooks.set('hx ' + name, true); return null; }));
	}
};
SScript.globalVariables.set('SE', SE);

function pick() {
	var s = FlxG.state;
	for (i in 0...s.songs.length) if (s.songs[i].songName == 'SE Tests') FreeplayState.curSelected = i;
	s.changeSelection(0);
	press('ENTER');
}

// [state, what to do there, substate it needs]
var STEPS = [
	['states.FreeplayState', () -> { run().phase = 'died'; pick(); }],
	['states.PlayState', () -> { run().phase = 'revived'; press('ENTER'); }, 'substates.GameOverSubstate'],
	['states.FreeplayState', () -> { press('DOWN'); }],
	['states.FreeplayState', () -> { FlxG.state.changeDiff(1); }],
	['states.FreeplayState', () -> { press('CONTROL'); }],
	['states.FreeplayState', () -> { press('DOWN'); }, 'substates.GameplayChangersSubstate'],
	['states.FreeplayState', () -> { press('ESCAPE'); }, 'substates.GameplayChangersSubstate'],
	['states.FreeplayState', () -> { press('R'); }],
	['states.FreeplayState', () -> { press('RIGHT'); }, 'substates.ResetScoreSubState'],
	['states.FreeplayState', () -> { press('ESCAPE'); }, 'substates.ResetScoreSubState'],
	['states.FreeplayState', () -> { MainMenuState.curSelected = 0; Funkin.switchState(MainMenuState); }],
	['states.MainMenuState', () -> { FlxG.camera.snapToTarget(); SE.take('mainmenu', SE.unfreeze); }],
	['states.MainMenuState', () -> { press('DOWN'); }],
	['states.MainMenuState', () -> { FlxG.state.persistentUpdate = false; FlxG.state.switchSubState(Prompt, ['SE Tests: OK', 0, null, null, false]); }],
	['states.MainMenuState', () -> { press('ENTER'); }, 'substates.Prompt'],
	['states.MainMenuState', () -> { FlxG.state.persistentUpdate = false; FlxG.state.switchSubState(Prompt, ['SE Tests: Cancel', 1, null, null, false]); }],
	['states.MainMenuState', () -> { press('RIGHT'); press('ENTER'); }, 'substates.Prompt'],
	['states.MainMenuState', () -> { FlxG.signals.focusLost.dispatch(); FlxG.signals.focusGained.dispatch(); FlxG.signals.gameResized.dispatch(FlxG.stage.stageWidth, FlxG.stage.stageHeight); }],
	['states.MainMenuState', () -> { Funkin.switchState(ModsMenuState); }],
	['states.ModsMenuState', () -> { FlxG.state.changeSelectedMod(0); FlxG.state.changeSelectedButton(0); }],
	['states.ModsMenuState', () -> { new FlxTimer().start(0.1, (_) -> FlxG.state.reload()); }], // Later, as it destroys this script
	['states.ModsMenuState', () -> { Funkin.switchState(TitleState); }],
	['states.MainMenuState', () -> { Funkin.switchState(StoryMenuState); }],
	['states.StoryMenuState', () -> { press('DOWN'); }],
	['states.StoryMenuState', () -> { FlxG.state.changeDifficulty(1); }],
	['states.StoryMenuState', () -> {
		var s = FlxG.state;
		for (i in 0...s.loadedWeeks.length) if (s.loadedWeeks[i].fileName == 'se-tests') StoryMenuState.curWeek = i;
		s.changeWeek(0);
		run().phase = 'results';
		SE.mine = ClientPrefs.data; // The pictures are of the default settings
		ClientPrefs.data = ClientPrefs.defaultData;
		press('ENTER');
	}]
];

final TITLE = ['states.TitleState', () -> { press('ENTER'); }];
final RESULTS = ['states.PlayState', () -> { press('ENTER'); }, 'substates.ResultsScreen'];
var clock = 0.0;
function tick() {
	for (h in held.copy()) if ((h[1] -= FlxG.elapsed) <= 0) { held.remove(h); key(h[0], false); }
	var r = run();
	if (r == null || !r.next || r.step >= STEPS.length) return;
	var step = STEPS[r.step];
	var sub = FlxG.state.subState;
	if (sub != null && Type.getClassName(Type.getClass(sub)) == 'substates.ResultsScreen') step = RESULTS; // Not everyone has it on
	var here = Type.getClassName(Type.getClass(FlxG.state)) == step[0] && (step[2] == null ? sub == null : sub != null && Type.getClassName(Type.getClass(sub)) == step[2]);
	if (step[0] == 'states.MainMenuState' && Std.isOfType(FlxG.state, TitleState)) { step = TITLE; here = true; } // The intro may take one more press
	clock = here ? clock + FlxG.elapsed : 0;
	if (clock < (step[2] == 'substates.GameOverSubstate' ? 3 : 1)) return;
	clock = 0;
	if (step != RESULTS && step != TITLE) r.step++;
	try { step[1](); } catch (e) { r.fail.push('Menus, step ' + r.step + ' in ' + step[0] + ': ' + e); }
}
FlxG.signals.postUpdate.add(tick);
function onDestroy() FlxG.signals.postUpdate.remove(tick);

function onStateCreatePre(state) {
	if (Std.isOfType(state, PlayState) && PlayState.SONG != null && PlayState.SONG.song == 'SE Tests') {
		if (run() == null || !run().next)
			FlxG.save.data.seTests = {phase: 'start', pass: 0, pictures: 0, same: 0, fail: [], called: new StringMap(), engine: [], hooks: new StringMap(), step: 0, next: false, sub: '', subArg: 0};
		run().next = false;
	}
	// They only last as long as the state
	var r = run();
	createGlobalCallback('seHook', (name) -> { if (r != null) r.hooks.set('lua ' + name, true); return null; });
	var names = HOOKS + ' ' + LUA_ONLY + ' ' + TOUCH;
	createGlobalCallback('seHookNames', () -> names);
}
