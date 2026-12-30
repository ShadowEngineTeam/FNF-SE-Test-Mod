import backend.IMusicState;
import backend.scripting.CppiaMain;
import backend.scripting.CppiaScript;
import psychlua.ScriptedState;

class Main extends CppiaMain
{
	public function new() super();

	override public function createScripts(state:IMusicState):Array<CppiaScript>
	{
		// The class tests of the test mod run there, so these can add to its results
		return Std.isOfType(state, ScriptedState) && cast(state, ScriptedState).scriptFile == 'se_states/libs' ? [new LibTests()] : [];
	}
}
