package;

import citro.CitroGame;
import citro.CitroG;
import backend.ClientPrefs;
import backend.CrashHandler;
import states.ThreeDSMainMenuState;
import states.LoadingState;

class Main {
	public static function main():Void {
		CrashHandler.init();

		if (CitroG.save.data == null) {
			CitroG.save.data = {};
		}

		ClientPrefs.init();

		try {
			CitroGame.start(new ThreeDSMainMenuState());
		} catch (e:Dynamic) {
			CrashHandler.logException(e, "Uncaught Fatal Exception in Main Game Loop!");
		}
	}
}
