// The other place for a global script. It only notes what it gets, se_states/results.hx looks at it
import states.PlayState;
function note(name) { var r = FlxG.save.data.seTests; if (r != null) r.globals.set(name, true); }
function onUpdate(elapsed) note(Std.isOfType(FlxG.state, PlayState) && FlxG.state.paused ? 'update while paused' : 'update');
function onUpdatePost(elapsed) note('update post');
function onStepHit() note('step ' + (curStep > 0));
function onBeatHit() note('beat ' + (curBeat >= 0));
function onSectionHit() note('section ' + (curSection > 0));
function onStateSwitchPost() note('state switch');
